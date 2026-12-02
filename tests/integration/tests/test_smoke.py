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


def _verify_strict_pod_confinement(instance: harness.Instance) -> None:
    """Verify pod AppArmor profiles and that a kubectl exec process can signal the workload."""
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

    # Non-root with NoNewPrivileges, which only allows stacking a profile, not replacing it.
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
            "cri-containerd.apparmor.d" in attr and "snap.k8s.containerd" in attr
        ), f"Expected {path} stacked on cri-containerd and the snap profile, got {attr!r}"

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
