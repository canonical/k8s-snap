#
# Copyright 2026 Canonical, Ltd.
#
import json
import logging
from typing import List

import pytest
from test_util import config, harness, tags, util

LOG = logging.getLogger(__name__)

STATUS_PATTERNS = [
    r"cluster status:\s*ready",
    r"control plane nodes:\s*(\d{1,3}(?:\.\d{1,3}){3}:\d{1,5})\s\(voter\)",
    r"high availability:\s*no",
    r"datastore:\s*etcd",
    r"network:\s*enabled",
    r"dns:\s*enabled at (\d{1,3}(?:\.\d{1,3}){3})",
    r"ingress:\s*enabled",
    r"load-balancer:\s*enabled, L2 mode",
    r"local-storage:\s*enabled at /var/snap/k8s/common/rawfile-storage",
    r"gateway\s*enabled",
]


@pytest.mark.node_count(1)
@pytest.mark.bootstrap_config(
    (config.MANIFESTS_DIR / "bootstrap-smoke.yaml").read_text()
)
@pytest.mark.tags(tags.PULL_REQUEST)
def test_smoke(instances: List[harness.Instance]):
    instance = instances[0]

    # Verify the functionality of the k8s config command during the smoke test.
    # It would be excessive to deploy a cluster solely for this purpose.
    result = instance.exec(
        "k8s config --server 192.168.210.41".split(), capture_output=True
    )
    kubeconfig = result.stdout.decode()
    assert len(kubeconfig) > 0
    assert "server: https://192.168.210.41" in kubeconfig

    # Verify extra node configs
    content = instance.exec(
        ["cat", "/var/snap/k8s/common/args/conf.d/bootstrap-extra-file.yaml"],
        capture_output=True,
    )
    assert content.stdout.decode() == "extra-args-test-file-content"

    # For each service, verify that the extra arg was written to the args file.
    for service, value in {
        "kube-apiserver": '--request-timeout="2m"',
        "kube-controller-manager": '--leader-elect-retry-period="3s"',
        "kube-scheduler": '--authorization-webhook-cache-authorized-ttl="11s"',
        "kubelet": '--authentication-token-webhook-cache-ttl="3m"',
        "containerd": '--log-level="debug"',
        "etcd": '--log-level="info"',
    }.items():
        args = instance.exec(
            ["cat", f"/var/snap/k8s/common/args/{service}"], capture_output=True
        )
        assert value in args.stdout.decode()

    LOG.info("Verify the functionality of the CAPI endpoints.")
    instance.exec("k8s x-capi set-auth-token my-secret-token".split())
    instance.exec("k8s x-capi set-node-token my-node-token".split())

    body = {
        "name": "my-node",
        "worker": False,
    }

    resp = instance.exec(
        util.http_request_cmd(
            "http://localhost/1.0/x/capi/generate-join-token",
            method="POST",
            headers={
                "Content-Type": "application/json",
                "capi-auth-token": "my-secret-token",
            },
            data=json.dumps(body),
            unix_socket="/var/snap/k8s/common/var/lib/k8sd/state/control.socket",
        ),
        capture_output=True,
    )
    response = json.loads(resp.stdout.decode())
    assert (
        response["error_code"] == 0
    ), "Failed to generate join token using CAPI endpoints."
    metadata = response.get("metadata")
    assert metadata, "Metadata not found in the generate-join-token response."
    assert metadata.get("token"), "Token not found in the generate-join-token response."

    resp = instance.exec(
        util.http_request_cmd(
            "http://localhost/1.0/x/capi/certificates-expiry",
            method="POST",
            headers={
                "Content-Type": "application/json",
                "node-token": "my-node-token",
            },
            unix_socket="/var/snap/k8s/common/var/lib/k8sd/state/control.socket",
        ),
        capture_output=True,
    )
    response = json.loads(resp.stdout.decode())
    assert (
        response["error_code"] == 0
    ), "Failed to get certificate expiry using CAPI endpoints."
    metadata = response.get("metadata")
    assert metadata, "Metadata not found in the certificate expiry response."
    assert util.is_valid_rfc3339(
        metadata.get("expiry-date")
    ), "Token not found in the certificate expiry response."

    LOG.info("Verifying the output of `k8s status`")
    util.stubbornly(retries=15, delay_s=10).on(instance).until(
        condition=lambda p: util.status_output_matches(p, STATUS_PATTERNS),
    ).exec(["k8s", "status", "--wait-ready"])

    LOG.info("Verifying snap service health")
    util.check_snap_services_ready(instance)
    util.check_service_restarts(instance)
    util.check_service_logs_for_panics(instance)

    if config.VARIANT == "strict":
        _verify_strict_pod_confinement(instance)


# Capabilities dropped from strict containerd's bounding set:
# SYS_MODULE(16), SYS_RAWIO(17), SYS_PACCT(20), SYS_BOOT(22), AUDIT_CONTROL(30), MAC_OVERRIDE(32), MAC_ADMIN(33).
STRICT_DROPPED_CAPS_MASK = (
    (1 << 16) | (1 << 17) | (1 << 20) | (1 << 22) | (1 << 30) | (1 << 32) | (1 << 33)
)
# Capabilities preserved for CNI, NTP/PTP edge daemons, and privileged eBPF agents:
# SYS_ADMIN(21), SYS_TIME(25), PERFMON(38), BPF(39).
STRICT_RETAINED_CAPS_MASK = (1 << 21) | (1 << 25) | (1 << 38) | (1 << 39)


def _parse_proc_status(raw: str) -> dict:
    fields = {}
    for line in raw.splitlines():
        if ":" in line:
            key, val = line.split(":", 1)
            fields[key.strip()] = val.strip()
    return fields


def _verify_strict_pod_confinement(instance: harness.Instance) -> None:
    """Verify strict pod AppArmor stacking, default seccomp, and capability ceiling."""
    cilium_attr = instance.exec(
        [
            "k8s",
            "kubectl",
            "exec",
            "-n",
            "kube-system",
            "ds/cilium",
            "-c",
            "cilium-agent",
            "--",
            "cat",
            "/proc/1/attr/current",
        ],
        capture_output=True,
        text=True,
    ).stdout.strip()
    LOG.info("Strict privileged cilium-agent AppArmor label: %s", cilium_attr)
    assert (
        "snap.k8s.containerd" in cilium_attr
    ), f"Expected privileged cilium-agent under snap.k8s.containerd, got {cilium_attr!r}"

    # Non-root with NoNewPrivileges, which allows stacking a profile but not replacing it.
    pod_manifest = """apiVersion: v1
kind: Pod
metadata:
  name: strict-apparmor-check
  namespace: default
spec:
  restartPolicy: Never
  securityContext:
    runAsUser: 1000
    runAsNonRoot: true
  containers:
    - name: app
      image: ghcr.io/containerd/busybox:1.28
      command: ["sh", "-c", "trap 'exit 0' TERM; while true; do sleep 1; done"]
      securityContext:
        allowPrivilegeEscalation: false
"""
    instance.exec(
        ["k8s", "kubectl", "apply", "-f", "-"],
        input=pod_manifest.encode(),
    )
    instance.exec(
        [
            "k8s",
            "kubectl",
            "wait",
            "--for=condition=Ready",
            "pod/strict-apparmor-check",
            "--timeout=180s",
        ]
    )
    for path in ("/proc/1/attr/current", "/proc/self/attr/current"):
        attr = instance.exec(
            ["k8s", "kubectl", "exec", "strict-apparmor-check", "--", "cat", path],
            capture_output=True,
            text=True,
        ).stdout.strip()
        LOG.info("Strict non-root pod AppArmor label of %s: %s", path, attr)
        assert (
            attr == "cri-containerd.apparmor.d//&snap.k8s.containerd (enforce)"
        ), f"Expected {path} stacked on the snap profile, got {attr!r}"

    pod_status = _parse_proc_status(
        instance.exec(
            [
                "k8s",
                "kubectl",
                "exec",
                "strict-apparmor-check",
                "--",
                "cat",
                "/proc/1/status",
            ],
            capture_output=True,
            text=True,
        ).stdout
    )
    LOG.info(
        "Strict non-root pod Seccomp=%s CapBnd=%s",
        pod_status.get("Seccomp"),
        pod_status.get("CapBnd"),
    )
    assert (
        pod_status.get("Seccomp") == "2"
    ), f"Expected RuntimeDefault seccomp (Seccomp=2) on unprivileged pod, got {pod_status.get('Seccomp')!r}"
    assert (
        int(pod_status["CapBnd"], 16) & STRICT_DROPPED_CAPS_MASK == 0
    ), f"Expected unprivileged CapBnd to exclude dropped caps, got {pod_status['CapBnd']}"
    instance.exec(
        ["k8s", "kubectl", "exec", "strict-apparmor-check", "--", "kill", "-TERM", "1"]
    )
    instance.exec(
        [
            "k8s",
            "kubectl",
            "wait",
            "--for=jsonpath={.status.phase}=Succeeded",
            "pod/strict-apparmor-check",
            "--timeout=60s",
        ]
    )
    instance.exec(
        ["k8s", "kubectl", "delete", "pod", "strict-apparmor-check", "--wait=true"]
    )

    priv_manifest = """apiVersion: v1
kind: Pod
metadata:
  name: strict-privileged-check
  namespace: default
spec:
  restartPolicy: Never
  containers:
    - name: app
      image: ghcr.io/containerd/busybox:1.28
      command: ["sh", "-c", "trap 'exit 0' TERM; while true; do sleep 1; done"]
      securityContext:
        privileged: true
"""
    instance.exec(
        ["k8s", "kubectl", "apply", "-f", "-"],
        input=priv_manifest.encode(),
    )
    instance.exec(
        [
            "k8s",
            "kubectl",
            "wait",
            "--for=condition=Ready",
            "pod/strict-privileged-check",
            "--timeout=180s",
        ]
    )
    priv_status = _parse_proc_status(
        instance.exec(
            [
                "k8s",
                "kubectl",
                "exec",
                "strict-privileged-check",
                "--",
                "cat",
                "/proc/1/status",
            ],
            capture_output=True,
            text=True,
        ).stdout
    )
    LOG.info(
        "Strict privileged pod Seccomp=%s CapBnd=%s CapEff=%s",
        priv_status.get("Seccomp"),
        priv_status.get("CapBnd"),
        priv_status.get("CapEff"),
    )
    for field in ("CapBnd", "CapEff", "CapPrm"):
        mask = int(priv_status[field], 16)
        assert (
            mask & STRICT_DROPPED_CAPS_MASK == 0
        ), f"Expected privileged {field} to lack dropped caps, got {priv_status[field]}"
        assert (
            mask & STRICT_RETAINED_CAPS_MASK == STRICT_RETAINED_CAPS_MASK
        ), f"Expected privileged {field} to retain CNI/eBPF/time caps, got {priv_status[field]}"

    try:
        insmod = instance.exec(
            [
                "k8s",
                "kubectl",
                "exec",
                "strict-privileged-check",
                "--",
                "insmod",
                "/bin/busybox",
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        output = insmod.stderr + insmod.stdout
        LOG.info("Strict privileged insmod rc=%s output=%r", insmod.returncode, output)
        assert (
            insmod.returncode != 0 and "Operation not permitted" in output
        ), f"Expected privileged insmod to fail with EPERM, got rc={insmod.returncode}: {output!r}"
    finally:
        instance.exec(
            [
                "k8s",
                "kubectl",
                "delete",
                "pod",
                "strict-privileged-check",
                "--wait=true",
            ]
        )
