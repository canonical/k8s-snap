#
# Copyright 2026 Canonical, Ltd.
#
import json
import logging
import os
import re
from typing import Dict, List, Tuple

import pytest
from test_util import config, harness, tags, util

LOG = logging.getLogger(__name__)

TLS_HOST = "foo.bar.com"
TLS_KEY_PATH = "/tmp/ku6946-tls.key"  # nosec B108
TLS_CERT_PATH = "/tmp/ku6946-tls.crt"  # nosec B108
NONFIPS_OPENSSL_CONF = "/tmp/ku6946-nonfips-openssl.cnf"  # nosec B108

# Force the test client on FIPS hosts to use OpenSSL's default provider so it can send X25519/ChaCha20 ClientHellos.
NONFIPS_OPENSSL_CONF_CONTENT = """openssl_conf = openssl_init
[openssl_init]
providers = provider_sect
alg_section = evp_properties
[provider_sect]
default = default_sect
[default_sect]
activate = 1
[evp_properties]
default_properties = -fips
"""

GATEWAY_TLS_MANIFEST = """apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-nginx
spec:
  selector:
    matchLabels:
      run: my-nginx
  replicas: 1
  template:
    metadata:
      labels:
        run: my-nginx
    spec:
      containers:
      - name: my-nginx
        image: ghcr.io/containerd/nginx:1.27.0
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: my-nginx
  labels:
    run: my-nginx
spec:
  type: ClusterIP
  ports:
  - port: 80
    protocol: TCP
  selector:
    run: my-nginx
---
apiVersion: gateway.networking.k8s.io/v1beta1
kind: Gateway
metadata:
  name: tls-gateway
spec:
  gatewayClassName: ck-gateway
  listeners:
  - protocol: HTTPS
    port: 443
    name: https-gw
    hostname: foo.bar.com
    tls:
      mode: Terminate
      certificateRefs:
      - kind: Secret
        name: tls-gateway-cert
    allowedRoutes:
      namespaces:
        from: Same
---
apiVersion: gateway.networking.k8s.io/v1beta1
kind: HTTPRoute
metadata:
  name: https-app
spec:
  parentRefs:
  - name: tls-gateway
    namespace: default
  hostnames:
  - foo.bar.com
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: my-nginx
      port: 80
"""

HANDSHAKES: List[Tuple[str, List[str]]] = [
    ("tls1.3-x25519", ["-tls1_3", "-groups", "X25519"]),
    ("tls1.3-p256", ["-tls1_3", "-groups", "P-256"]),
    (
        "tls1.3-chacha20",
        [
            "-tls1_3",
            "-ciphersuites",
            "TLS_CHACHA20_POLY1305_SHA256",
            "-groups",
            "P-256:X25519",
        ],
    ),
    (
        "tls1.2-ecdhe-ecdsa-chacha20",
        [
            "-tls1_2",
            "-cipher",
            "ECDHE-ECDSA-CHACHA20-POLY1305",
            "-groups",
            "P-256:X25519",
        ],
    ),
    (
        "aes-gcm-p256",
        [
            "-tls1_3",
            "-ciphersuites",
            "TLS_AES_128_GCM_SHA256:TLS_AES_256_GCM_SHA384",
            "-groups",
            "P-256",
        ],
    ),
]

FIPS_PANIC_PATTERNS = ("FIPS mode requested", "panic: opensslcrypto", "panic:")


def _read_node_fips_state(instance: harness.Instance) -> str:
    setup_log = instance.exec(
        ["head", "-n", "120", "/var/log/ku6946-fips-setup.log"],
        capture_output=True,
        check=False,
        text=True,
    )
    if setup_log.returncode == 0 and setup_log.stdout:
        LOG.info("[KU-6946] fips-setup.log:\n%s", setup_log.stdout.strip())

    uname = instance.exec(
        ["uname", "-r"], capture_output=True, text=True
    ).stdout.strip()
    cmdline = instance.exec(
        ["cat", "/proc/cmdline"], capture_output=True, text=True
    ).stdout.strip()
    fips_proc = instance.exec(
        ["cat", "/proc/sys/crypto/fips_enabled"],
        capture_output=True,
        check=False,
        text=True,
    )
    fips_val = fips_proc.stdout.strip() if fips_proc.returncode == 0 else "missing"
    providers = instance.exec(
        ["openssl", "list", "-providers"],
        capture_output=True,
        check=False,
        text=True,
    )
    LOG.info(
        "[KU-6946] NODE kernel=%s fips_enabled=%s is_fips_enabled=%s cmdline=%s",
        uname,
        fips_val,
        util.is_fips_enabled(instance),
        cmdline,
    )
    LOG.info("[KU-6946] NODE openssl providers:\n%s", (providers.stdout or "").strip())
    return fips_val


def _verify_cilium_healthy(instance: harness.Instance, log_envoy: bool = False) -> None:
    res = instance.exec(
        ["k8s", "kubectl", "get", "pods", "-n", "kube-system", "-o", "json"],
        capture_output=True,
        text=True,
    )
    pods = [
        p
        for p in json.loads(res.stdout).get("items", [])
        if p["metadata"]["name"].startswith("cilium-")
    ]
    assert (
        len(pods) >= 2
    ), f"Expected cilium agent and operator pods, got {[p['metadata']['name'] for p in pods]}"

    agent_pod_name = None
    for pod in pods:
        name = pod["metadata"]["name"]
        phase = pod["status"].get("phase")
        statuses = pod["status"].get("containerStatuses", [])
        restarts = sum(cs.get("restartCount", 0) for cs in statuses)
        images = [cs.get("image") for cs in statuses]
        LOG.info(
            "[KU-6946] POD name=%s phase=%s restarts=%d images=%s",
            name,
            phase,
            restarts,
            images,
        )
        assert phase == "Running", f"Cilium pod {name} is not Running (phase={phase})"
        assert statuses and all(
            cs.get("ready") for cs in statuses
        ), f"Cilium pod {name} has unready containers: {statuses}"

        for previous in (False, True):
            if previous and restarts == 0:
                continue
            cmd = [
                "k8s",
                "kubectl",
                "logs",
                name,
                "-n",
                "kube-system",
                "--all-containers=true",
                "--tail=200",
            ]
            if previous:
                cmd.append("--previous")
            logs_res = instance.exec(cmd, capture_output=True, check=False, text=True)
            logs = f"{logs_res.stdout or ''}\n{logs_res.stderr or ''}"
            for pat in FIPS_PANIC_PATTERNS:
                assert (
                    pat not in logs
                ), f"Found {pat!r} in {'previous ' if previous else ''}logs of {name}"

        if any(
            o.get("kind") == "DaemonSet" and o.get("name") == "cilium"
            for o in pod["metadata"].get("ownerReferences", [])
        ):
            agent_pod_name = name

    if log_envoy and agent_pod_name:
        pod_fips = instance.exec(
            [
                "k8s",
                "kubectl",
                "exec",
                "-n",
                "kube-system",
                agent_pod_name,
                "-c",
                "cilium-agent",
                "--",
                "cat",
                "/proc/sys/crypto/fips_enabled",
            ],
            capture_output=True,
            check=False,
            text=True,
        )
        pod_fips_val = (
            pod_fips.stdout.strip() if pod_fips.returncode == 0 else "missing"
        )
        LOG.info("[KU-6946] POD fips_enabled=%s", pod_fips_val)

        envoy_ver = instance.exec(
            [
                "k8s",
                "kubectl",
                "exec",
                "-n",
                "kube-system",
                agent_pod_name,
                "-c",
                "cilium-agent",
                "--",
                "/usr/bin/cilium-envoy",
                "--version",
            ],
            capture_output=True,
            check=False,
            text=True,
        )
        LOG.info(
            "[KU-6946] CILIUM-ENVOY version: %s",
            (envoy_ver.stdout or envoy_ver.stderr or "").strip(),
        )

        for ossl_bin in ("openssl", "/usr/lib/cilium-envoy/openssl/bin/openssl"):
            prov = instance.exec(
                [
                    "k8s",
                    "kubectl",
                    "exec",
                    "-n",
                    "kube-system",
                    agent_pod_name,
                    "-c",
                    "cilium-agent",
                    "--",
                    ossl_bin,
                    "list",
                    "-providers",
                ],
                capture_output=True,
                check=False,
                text=True,
            )
            if prov.returncode == 0:
                LOG.info(
                    "[KU-6946] POD %s providers:\n%s",
                    ossl_bin,
                    (prov.stdout or "").strip(),
                )


def _wait_for_gateway_ip(instance: harness.Instance, gateway_name: str) -> str:
    result = (
        util.stubbornly(retries=60, delay_s=5)
        .on(instance)
        .until(lambda p: bool(p.stdout.decode().replace("'", "").strip()))
        .exec(
            [
                "k8s",
                "kubectl",
                "get",
                "gateway",
                gateway_name,
                "-o=jsonpath={.status.addresses[0].value}",
            ]
        )
    )
    return result.stdout.decode().replace("'", "").strip()


def _run_handshake(
    instance: harness.Instance, gateway_ip: str, extra_args: List[str]
) -> Dict[str, object]:
    res = instance.exec(
        [
            "env",
            f"OPENSSL_CONF={NONFIPS_OPENSSL_CONF}",
            "timeout",
            "10",
            "openssl",
            "s_client",
            "-ign_eof",
            *extra_args,
            "-servername",
            TLS_HOST,
            "-connect",
            f"{gateway_ip}:443",
        ],
        input=f"GET / HTTP/1.1\r\nHost: {TLS_HOST}\r\nConnection: close\r\n\r\n",
        capture_output=True,
        check=False,
        text=True,
    )
    out = f"{res.stdout or ''}\n{res.stderr or ''}"

    for client_err in (
        "library has no ciphers",
        "cannot be set",
        "no cipher match",
        "Connection refused",
    ):
        assert (
            client_err not in out
        ), f"Client-side setup or connection error during s_client ({extra_args}):\n{out}"

    proto_match = re.search(r"Protocol\s*:\s*(\S+)", out)
    cipher_match = re.search(r"Cipher\s*:\s*(\S+)", out)
    group_match = re.search(
        r"(?:Server|Peer) Temp Key:\s*([^\r\n]+)", out
    ) or re.search(r"Negotiated TLS1\.3 group:\s*([^\r\n]+)", out)
    err_lines = [line.strip() for line in out.splitlines() if ":error:" in line]

    protocol = proto_match.group(1) if proto_match else "-"
    cipher = cipher_match.group(1) if cipher_match else "-"
    group = group_match.group(1).strip() if group_match else "-"
    accepted = (
        res.returncode == 0
        and cipher not in ("-", "0000", "(NONE)")
        and "Welcome to nginx!" in out
    )

    return {
        "accepted": accepted,
        "protocol": protocol,
        "cipher": cipher,
        "group": group,
        "detail": err_lines[-1] if err_lines and not accepted else "HTTP 200 OK",
    }


@pytest.mark.node_count(1)
@pytest.mark.bootstrap_config((config.MANIFESTS_DIR / "bootstrap-all.yaml").read_text())
@pytest.mark.tags(tags.PULL_REQUEST, tags.KU6946)
def test_ku6946_envoy_fips_tls(instances: List[harness.Instance]):
    """Verify Cilium Envoy TLS handshakes and FIPS health through Gateway API."""
    instance = instances[0]
    fips_val = _read_node_fips_state(instance)

    instance_default_ip = util.get_default_ip(instance)
    instance_default_cidr = util.get_default_cidr(instance, instance_default_ip)
    lb_cidr = util.find_suitable_cidr(
        parent_cidr=instance_default_cidr,
        excluded_ips=[instance_default_ip],
        instance=instance,
    )
    instance.exec(
        ["k8s", "set", f"load-balancer.cidrs={lb_cidr}", "load-balancer.l2-mode=true"]
    )
    util.wait_until_k8s_ready(instance, [instance])
    util.wait_for_network(instance)
    util.wait_for_dns(instance)

    _verify_cilium_healthy(instance, log_envoy=True)

    util.stubbornly(retries=30, delay_s=10).on(instance).until(
        lambda p: "True" in p.stdout.decode()
    ).exec(
        [
            "k8s",
            "kubectl",
            "get",
            "gatewayclass",
            "ck-gateway",
            "-o=jsonpath={.status.conditions[?(@.type=='Accepted')].status}",
        ]
    )

    instance.exec(
        [
            "openssl",
            "ecparam",
            "-name",
            "prime256v1",
            "-genkey",
            "-noout",
            "-out",
            TLS_KEY_PATH,
        ]
    )
    instance.exec(
        [
            "openssl",
            "req",
            "-new",
            "-x509",
            "-sha256",
            "-key",
            TLS_KEY_PATH,
            "-subj",
            f"/CN={TLS_HOST}",
            "-addext",
            f"subjectAltName=DNS:{TLS_HOST}",
            "-days",
            "1",
            "-out",
            TLS_CERT_PATH,
        ]
    )
    secret_yaml = instance.exec(
        [
            "k8s",
            "kubectl",
            "create",
            "secret",
            "tls",
            "tls-gateway-cert",
            f"--cert={TLS_CERT_PATH}",
            f"--key={TLS_KEY_PATH}",
            "--dry-run=client",
            "-o",
            "yaml",
        ],
        capture_output=True,
    ).stdout
    instance.exec(["k8s", "kubectl", "apply", "-f", "-"], input=secret_yaml)
    instance.exec(
        ["k8s", "kubectl", "apply", "-f", "-"], input=GATEWAY_TLS_MANIFEST.encode()
    )

    util.stubbornly(retries=30, delay_s=10).on(instance).until(
        lambda p: "True" in p.stdout.decode()
    ).exec(
        [
            "k8s",
            "kubectl",
            "get",
            "gateway",
            "tls-gateway",
            "-o=jsonpath={.status.conditions[?(@.type=='Programmed')].status}",
        ]
    )
    util.stubbornly(retries=5, delay_s=10).on(instance).until(
        lambda p: "my-nginx" in p.stdout.decode()
    ).exec(["k8s", "kubectl", "get", "pod", "-o", "json"])
    util.stubbornly(retries=3, delay_s=1).on(instance).exec(
        [
            "k8s",
            "kubectl",
            "wait",
            "--for=condition=ready",
            "pod",
            "-l",
            "run=my-nginx",
            "--timeout",
            "180s",
        ]
    )

    gateway_ip = _wait_for_gateway_ip(instance, "tls-gateway")
    LOG.info("[KU-6946] Gateway IP: %s", gateway_ip)

    instance.exec(
        ["tee", NONFIPS_OPENSSL_CONF],
        input=NONFIPS_OPENSSL_CONF_CONTENT.encode(),
        capture_output=True,
    )

    # Wait until Envoy's xDS listener starts serving HTTPS for tls-gateway before probing individual ciphers.
    util.stubbornly(retries=30, delay_s=3).on(instance).until(
        lambda p: "Welcome to nginx!" in p.stdout.decode()
    ).exec(
        [
            "curl",
            "-fsS",
            "--cacert",
            TLS_CERT_PATH,
            "--resolve",
            f"{TLS_HOST}:443:{gateway_ip}",
            f"https://{TLS_HOST}/",
        ]
    )

    results: Dict[str, Dict[str, object]] = {}
    for name, flags in HANDSHAKES:
        res = _run_handshake(instance, gateway_ip, flags)
        results[name] = res
        status_str = "ACCEPTED" if res["accepted"] else "REFUSED"
        LOG.info(
            "[KU-6946] HANDSHAKE %-28s %-8s protocol=%s cipher=%s group=%s detail=%s",
            name,
            status_str,
            res["protocol"],
            res["cipher"],
            res["group"],
            res["detail"],
        )

    _verify_cilium_healthy(instance, log_envoy=False)
    assert results["aes-gcm-p256"][
        "accepted"
    ], f"Expected AES-GCM/P-256 handshake to succeed: {results['aes-gcm-p256']}"

    expected_fips = os.getenv("TEST_EXPECT_FIPS")
    if expected_fips is not None:
        assert (
            fips_val == expected_fips
        ), f"Expected node fips_enabled={expected_fips}, got {fips_val!r}"
