#
# Copyright 2026 Canonical, Ltd.
#
import json
import logging
import subprocess
from pathlib import Path
from typing import List, Optional

import pytest
from test_util import config, harness, tags, util
from test_util.config import MANIFESTS_DIR
from test_util.registry import Registry

LOG = logging.getLogger(__name__)


def check_pvc_bound(p: subprocess.CompletedProcess) -> bool:
    out = json.loads(p.stdout.decode())
    for pvc in out["items"]:
        if pvc["metadata"]["name"] == "myclaim" and pvc["status"]["phase"] == "Bound":
            return True
    return False


def _wait_for_storage_pods_ready(instance: harness.Instance) -> None:
    """Wait until both rawfile-localpv controller and node pods exist and are Ready."""
    for component in ("controller", "node"):
        util.wait_for_pods_ready(
            instance,
            namespace="kube-system",
            label_selector=(
                f"app.kubernetes.io/instance=ck-storage,component={component}"
            ),
            retries=36,
            delay_s=5,
        )


def _parse_df_k_size_kb(output: str, mount_path: str = "/mnt") -> int:
    """Parse total 1K-blocks for mount_path from `df -k` output."""
    lines = output.strip().splitlines()
    assert len(lines) >= 2, f"Unexpected df output: {output!r}"
    tokens = " ".join(lines[1:]).split()
    assert (
        len(tokens) >= 6 and tokens[-1] == mount_path
    ), f"Unexpected df tokens for {mount_path}: {tokens!r} (raw: {output!r})"
    return int(tokens[-5])


def _get_mount_size_kb(
    instance: harness.Instance, pod_name: str, mount_path: str = "/mnt"
) -> int:
    res = (
        util.stubbornly(retries=6, delay_s=5)
        .on(instance)
        .exec(
            ["k8s", "kubectl", "exec", pod_name, "--", "df", "-k", mount_path],
            text=True,
        )
    )
    return _parse_df_k_size_kb(res.stdout, mount_path)


def _wait_for_mount_growth(
    instance: harness.Instance,
    pod_name: str,
    initial_kb: int,
    min_expected_kb: int = 1_500_000,
    mount_path: str = "/mnt",
) -> int:
    """Poll `df -k` inside pod_name until the filesystem reflects online growth."""
    res = (
        util.stubbornly(retries=12, delay_s=5)
        .on(instance)
        .until(
            lambda p: (
                (size := _parse_df_k_size_kb(p.stdout, mount_path)) > initial_kb
                and size > min_expected_kb
            )
        )
        .exec(
            ["k8s", "kubectl", "exec", pod_name, "--", "df", "-k", mount_path],
            text=True,
        )
    )
    return _parse_df_k_size_kb(res.stdout, mount_path)


def _is_pvc_resized(p: subprocess.CompletedProcess, expected_size: str) -> bool:
    stdout = p.stdout.decode() if isinstance(p.stdout, bytes) else p.stdout
    pvc = json.loads(stdout)
    status = pvc.get("status", {})
    capacity = status.get("capacity", {}).get("storage")
    if capacity != expected_size:
        LOG.info("Waiting for PVC capacity %s (current: %s)", expected_size, capacity)
        return False
    conditions = status.get("conditions", [])
    fs_pending = any(
        c.get("type") == "FileSystemResizePending"
        and str(c.get("status")).lower() == "true"
        for c in conditions
    )
    if fs_pending:
        LOG.info("Waiting for FileSystemResizePending condition to clear")
        return False
    return True


def _wait_for_pvc_resized(
    instance: harness.Instance, pvc_name: str, expected_size: str
) -> None:
    util.stubbornly(retries=36, delay_s=5).on(instance).until(
        lambda p: _is_pvc_resized(p, expected_size)
    ).exec(["k8s", "kubectl", "get", "pvc", pvc_name, "-o", "json"], text=True)


def _get_storage_class(
    instance: harness.Instance, name: str = "csi-rawfile-default"
) -> dict:
    res = instance.exec(
        ["k8s", "kubectl", "get", "storageclass", name, "-o", "json"],
        capture_output=True,
        text=True,
    )
    return json.loads(res.stdout)


@pytest.mark.bootstrap_config((config.MANIFESTS_DIR / "bootstrap-all.yaml").read_text())
@pytest.mark.tags(tags.PULL_REQUEST)
def test_storage(instances: List[harness.Instance]):
    instance = instances[0]
    util.wait_until_k8s_ready(instance, [instance])
    util.wait_for_network(instance)
    util.wait_for_dns(instance)

    LOG.info("Waiting for storage controller and node pods to be ready...")
    _wait_for_storage_pods_ready(instance)
    LOG.info("Storage controller and node pods are ready.")

    manifest = MANIFESTS_DIR / "storage-setup.yaml"
    instance.exec(
        ["k8s", "kubectl", "apply", "-f", "-"],
        input=Path(manifest).read_bytes(),
    )

    LOG.info("Waiting for storage writer pod to show up...")
    util.stubbornly(retries=3, delay_s=10).on(instance).until(
        lambda p: "storage-writer-pod" in p.stdout.decode()
    ).exec(["k8s", "kubectl", "get", "pod", "-o", "json"])
    LOG.info("Storage writer pod showed up.")

    util.stubbornly(retries=3, delay_s=1).on(instance).exec(
        [
            "k8s",
            "kubectl",
            "wait",
            "--for=condition=ready",
            "pod",
            "-l",
            "k8s-app=storage-writer-pod",
            "--timeout",
            "180s",
        ]
    )

    LOG.info("Waiting for storage to get provisioned...")
    util.stubbornly(retries=3, delay_s=1).on(instance).until(check_pvc_bound).exec(
        ["k8s", "kubectl", "get", "pvc", "-o", "json"]
    )
    LOG.info("Storage got provisioned and pvc is bound.")

    util.stubbornly(retries=5, delay_s=10).on(instance).until(
        lambda p: "LOREM IPSUM" in p.stdout.decode()
    ).exec(["k8s", "kubectl", "logs", "storage-writer-pod"])

    util.stubbornly(retries=3, delay_s=1).on(instance).exec(
        [
            "k8s",
            "kubectl",
            "delete",
            "pod",
            "-l",
            "k8s-app=storage-writer-pod",
            "--force",
        ]
    )

    manifest = MANIFESTS_DIR / "storage-test.yaml"
    instance.exec(
        ["k8s", "kubectl", "apply", "-f", "-"],
        input=Path(manifest).read_bytes(),
    )

    LOG.info("Waiting for storage reader pod to show up...")
    util.stubbornly(retries=3, delay_s=10).on(instance).until(
        lambda p: "storage-reader-pod" in p.stdout.decode()
    ).exec(["k8s", "kubectl", "get", "pod", "-o", "json"])
    LOG.info("Storage reader pod showed up.")

    util.stubbornly(retries=3, delay_s=1).on(instance).exec(
        [
            "k8s",
            "kubectl",
            "wait",
            "--for=condition=ready",
            "pod",
            "-l",
            "k8s-app=storage-reader-pod",
            "--timeout",
            "180s",
        ]
    )

    util.stubbornly(retries=5, delay_s=10).on(instance).until(
        lambda p: "LOREM IPSUM" in p.stdout.decode()
    ).exec(["k8s", "kubectl", "logs", "storage-reader-pod"])

    LOG.info("Data can be read between pods.")


@pytest.mark.bootstrap_config((config.MANIFESTS_DIR / "bootstrap-all.yaml").read_text())
@pytest.mark.tags(tags.PULL_REQUEST)
def test_storage_pvc_resize(instances: List[harness.Instance]):
    """Verify online 1Gi-to-2Gi PVC expansion grows the filesystem and keeps data."""
    instance = instances[0]
    util.wait_until_k8s_ready(instance, [instance])
    util.wait_for_network(instance)
    util.wait_for_dns(instance)

    _wait_for_storage_pods_ready(instance)

    sc = _get_storage_class(instance)
    assert sc.get("allowVolumeExpansion") is True, (
        f"Expected allowVolumeExpansion=True on csi-rawfile-default, "
        f"got {sc.get('allowVolumeExpansion')}"
    )

    manifest = MANIFESTS_DIR / "storage-setup.yaml"
    instance.exec(
        ["k8s", "kubectl", "apply", "-f", "-"],
        input=Path(manifest).read_bytes(),
    )
    util.wait_for_pods_ready(
        instance,
        namespace="default",
        label_selector="k8s-app=storage-writer-pod",
        retries=36,
        delay_s=5,
    )
    util.stubbornly(retries=12, delay_s=5).on(instance).until(check_pvc_bound).exec(
        ["k8s", "kubectl", "get", "pvc", "-o", "json"]
    )
    util.stubbornly(retries=5, delay_s=10).on(instance).until(
        lambda p: "LOREM IPSUM" in p.stdout.decode()
    ).exec(["k8s", "kubectl", "logs", "storage-writer-pod"])

    instance.exec(
        [
            "k8s",
            "kubectl",
            "exec",
            "storage-writer-pod",
            "--",
            "sh",
            "-c",
            "printf 'resize-persistence-sentinel\\n' > /mnt/sentinel.txt && sync",
        ]
    )

    initial_kb = _get_mount_size_kb(instance, "storage-writer-pod", "/mnt")
    LOG.info("Initial mounted filesystem size: %d KiB", initial_kb)
    assert (
        0 < initial_kb <= 1_048_576
    ), f"Expected initial 1Gi ext4 filesystem <= 1048576 KiB, got {initial_kb} KiB"

    LOG.info("Expanding PVC myclaim from 1Gi to 2Gi...")
    instance.exec(
        [
            "k8s",
            "kubectl",
            "patch",
            "pvc",
            "myclaim",
            "-p",
            '{"spec":{"resources":{"requests":{"storage":"2Gi"}}}}',
        ]
    )

    _wait_for_pvc_resized(instance, "myclaim", "2Gi")
    resized_kb = _wait_for_mount_growth(
        instance, "storage-writer-pod", initial_kb=initial_kb
    )
    LOG.info("Resized mounted filesystem size: %d KiB", resized_kb)

    sentinel = instance.exec(
        [
            "k8s",
            "kubectl",
            "exec",
            "storage-writer-pod",
            "--",
            "cat",
            "/mnt/sentinel.txt",
        ],
        capture_output=True,
        text=True,
    ).stdout.strip()
    assert (
        sentinel == "resize-persistence-sentinel"
    ), f"Pre-existing sentinel data corrupted after resize: {sentinel!r}"

    dates = instance.exec(
        ["k8s", "kubectl", "exec", "storage-writer-pod", "--", "cat", "/mnt/dates"],
        capture_output=True,
        text=True,
    ).stdout
    assert (
        "LOREM IPSUM" in dates
    ), "Pre-existing /mnt/dates content missing after resize"

    post_resize = instance.exec(
        [
            "k8s",
            "kubectl",
            "exec",
            "storage-writer-pod",
            "--",
            "sh",
            "-c",
            (
                "printf 'post-resize-ok\\n' > /mnt/post-resize.txt "
                "&& cat /mnt/post-resize.txt"
            ),
        ],
        capture_output=True,
        text=True,
    ).stdout.strip()
    assert post_resize == "post-resize-ok"


DEFAULT_LOCAL_STORAGE_PATH = "/var/snap/k8s/common/rawfile-storage"
LOCAL_STORAGE_BOOTSTRAP_CONFIG = """
cluster-config:
  network:
    enabled: true
  dns:
    enabled: true
  local-storage:
    enabled: true
"""


def _get_helm_release(
    instance: harness.Instance, release_name: str = "ck-storage"
) -> dict:
    res = instance.exec(
        [
            "/snap/k8s/current/bin/helm",
            "--kubeconfig",
            "/etc/kubernetes/admin.conf",
            "list",
            "-n",
            "kube-system",
            "-o",
            "json",
        ],
        capture_output=True,
        text=True,
    )
    for rel in json.loads(res.stdout):
        if rel["name"] == release_name:
            return rel
    raise AssertionError(f"Helm release {release_name!r} not found in kube-system")


def _wait_for_upgrades_completed(instance: harness.Instance) -> None:
    """Wait until every Upgrade CR in the cluster reaches the Completed phase."""

    def _all_completed(proc: subprocess.CompletedProcess) -> bool:
        items = json.loads(proc.stdout)["items"]
        if not items:
            LOG.info("Waiting for an Upgrade CR to be created")
            return False
        failed = [
            cr["metadata"]["name"]
            for cr in items
            if cr.get("status", {}).get("phase") == "Failed"
        ]
        if failed:
            pytest.fail(f"Upgrade CRs entered Failed phase: {failed}")
        in_progress = [
            f"{cr['metadata']['name']}={cr.get('status', {}).get('phase', '')}"
            for cr in items
            if cr.get("status", {}).get("phase") != "Completed"
        ]
        if in_progress:
            LOG.info("Waiting for upgrades to complete: %s", ", ".join(in_progress))
            return False
        return True

    util.stubbornly(retries=60, delay_s=5).on(instance).until(_all_completed).exec(
        ["k8s", "kubectl", "get", "upgrade", "-o=json"],
        text=True,
    )


def _is_daemonset_rolled_out(ds: dict) -> bool:
    generation = ds.get("metadata", {}).get("generation")
    status = ds.get("status", {})
    desired = status.get("desiredNumberScheduled", 0)
    return (
        desired > 0
        and status.get("observedGeneration") == generation
        and status.get("updatedNumberScheduled") == desired
        and status.get("numberReady") == desired
    )


def _wait_for_storage_workloads_upgraded(instance: harness.Instance) -> None:
    """Wait for rawfile-localpv StatefulSet-to-Deployment and DaemonSet cutover."""
    util.stubbornly(retries=36, delay_s=5).on(instance).until(
        lambda p: "ck-storage-rawfile-csi-controller"
        not in [item["metadata"]["name"] for item in json.loads(p.stdout)["items"]]
    ).exec(
        ["k8s", "kubectl", "get", "statefulset", "-n", "kube-system", "-o", "json"],
        text=True,
    )

    util.stubbornly(retries=36, delay_s=5).on(instance).until(
        lambda p: "ck-storage-rawfile-csi-controller"
        not in [item["metadata"]["name"] for item in json.loads(p.stdout)["items"]]
    ).exec(
        ["k8s", "kubectl", "get", "service", "-n", "kube-system", "-o", "json"],
        text=True,
    )

    util.stubbornly(retries=36, delay_s=5).on(instance).until(
        lambda p: (
            (st := json.loads(p.stdout).get("status", {})).get("readyReplicas") == 1
            and st.get("updatedReplicas") == 1
        )
    ).exec(
        [
            "k8s",
            "kubectl",
            "get",
            "deployment",
            "-n",
            "kube-system",
            "ck-storage-rawfile-csi-controller",
            "-o",
            "json",
        ],
        text=True,
    )

    util.stubbornly(retries=36, delay_s=5).on(instance).until(
        lambda p: _is_daemonset_rolled_out(json.loads(p.stdout))
    ).exec(
        [
            "k8s",
            "kubectl",
            "get",
            "daemonset",
            "-n",
            "kube-system",
            "ck-storage-rawfile-csi-node",
            "-o",
            "json",
        ],
        text=True,
    )

    _wait_for_storage_pods_ready(instance)


def _validate_migrated_disk_meta(
    meta: dict,
    volume_handle: str,
    local_path: str = DEFAULT_LOCAL_STORAGE_PATH,
) -> None:
    """Assert migration set pool, img_file, thin_provision, and ready."""
    schema_version = meta.get("schema_version", 0)
    assert schema_version >= 8, (
        f"Expected migrated schema_version >= 8 for {volume_handle}, "
        f"got {schema_version}"
    )
    expected_img = f"{local_path.rstrip('/')}/{volume_handle}/disk.img"
    assert meta.get("img_file") == expected_img, (
        f"Expected rewritten img_file={expected_img!r} for {volume_handle}, "
        f"got {meta.get('img_file')!r}"
    )
    assert meta.get("storage_pool") == "default", (
        f"Expected storage_pool='default' for {volume_handle}, "
        f"got {meta.get('storage_pool')!r}"
    )
    assert meta.get("thin_provision") is True, (
        f"Expected thin_provision=True for migrated volume {volume_handle}, "
        f"got {meta.get('thin_provision')!r}"
    )
    assert meta.get("ready") is True, (
        f"Expected ready=True for migrated volume {volume_handle}, "
        f"got {meta.get('ready')!r}"
    )


@pytest.mark.no_setup()
@pytest.mark.skipif(
    not config.SNAP,
    reason="Storage upgrade test requires TEST_SNAP to be set",
)
@pytest.mark.tags(tags.NIGHTLY)
def test_storage_upgrade(
    instances: List[harness.Instance],
    tmp_path: Path,
    containerd_cfgdir: str,
    registry: Optional[Registry],
):
    """Verify in-place snap refresh migrates existing local-storage PVCs safely.

    Installs the previous published track, provisions a 1Gi PVC with an active
    pod, refreshes in place to config.SNAP, checks workload and metadata
    migration, confirms live mount survival plus graceful pod restart
    (unpublish/unstage/restage/republish), and expands the migrated PVC.
    """
    instance = instances[0]
    start_branch = util.previous_track(config.SNAP)
    LOG.info("Testing local-storage upgrade from %s to %s", start_branch, config.SNAP)

    cached_snaps = util.download_k8s_snaps(
        [start_branch], tmp_path / "snap_cache", arch=instance.arch
    )
    util.setup_k8s_snap(instance, start_branch, cached_snaps=cached_snaps)
    if config.USE_LOCAL_MIRROR and registry:
        registry.apply_configuration(instance, containerd_cfgdir)

    instance.exec(
        ["k8s", "bootstrap", "--file", "-"],
        input=LOCAL_STORAGE_BOOTSTRAP_CONFIG.encode(),
    )
    util.wait_until_k8s_ready(instance, [instance])
    util.wait_for_network(instance)
    util.wait_for_dns(instance)
    _wait_for_storage_pods_ready(instance)

    initial_release = _get_helm_release(instance, "ck-storage")
    LOG.info("Pre-upgrade ck-storage release: %s", initial_release)

    manifest = MANIFESTS_DIR / "storage-setup.yaml"
    instance.exec(
        ["k8s", "kubectl", "apply", "-f", "-"],
        input=Path(manifest).read_bytes(),
    )
    util.wait_for_pods_ready(
        instance,
        namespace="default",
        label_selector="k8s-app=storage-writer-pod",
        retries=36,
        delay_s=5,
    )
    util.stubbornly(retries=12, delay_s=5).on(instance).until(check_pvc_bound).exec(
        ["k8s", "kubectl", "get", "pvc", "-o", "json"]
    )
    util.stubbornly(retries=5, delay_s=10).on(instance).until(
        lambda p: "LOREM IPSUM" in p.stdout.decode()
    ).exec(["k8s", "kubectl", "logs", "storage-writer-pod"])

    instance.exec(
        [
            "k8s",
            "kubectl",
            "exec",
            "storage-writer-pod",
            "--",
            "sh",
            "-c",
            "printf 'pre-upgrade-sentinel\\n' > /mnt/sentinel.txt && sync",
        ]
    )

    pvc = json.loads(
        instance.exec(
            ["k8s", "kubectl", "get", "pvc", "myclaim", "-o", "json"],
            capture_output=True,
            text=True,
        ).stdout
    )
    pv_name = pvc["spec"]["volumeName"]
    pv = json.loads(
        instance.exec(
            ["k8s", "kubectl", "get", "pv", pv_name, "-o", "json"],
            capture_output=True,
            text=True,
        ).stdout
    )
    volume_handle = pv["spec"]["csi"]["volumeHandle"]
    LOG.info("Provisioned pre-upgrade volumeHandle: %s", volume_handle)

    LOG.info("Refreshing snap in place to %s", config.SNAP)
    if config.SNAP.startswith("/"):
        util.setup_k8s_snap(instance, config.SNAP)
    else:
        util.snap_refresh(instance, config.SNAP, "--amend")

    util.wait_until_k8s_ready(instance, [instance])
    _wait_for_upgrades_completed(instance)

    util.stubbornly(retries=36, delay_s=5).on(instance).until(
        lambda p: any(
            rel["name"] == "ck-storage"
            and rel["status"] == "deployed"
            and rel["chart"].startswith("rawfile-localpv-")
            for rel in json.loads(p.stdout)
        )
    ).exec(
        [
            "/snap/k8s/current/bin/helm",
            "--kubeconfig",
            "/etc/kubernetes/admin.conf",
            "list",
            "-n",
            "kube-system",
            "-o",
            "json",
        ],
        text=True,
    )
    upgraded_release = _get_helm_release(instance, "ck-storage")
    LOG.info("Post-upgrade ck-storage release: %s", upgraded_release)

    _wait_for_storage_workloads_upgraded(instance)

    # Emit node csi-driver logs so migration warnings are visible in test output.
    node_logs = instance.exec(
        [
            "k8s",
            "kubectl",
            "logs",
            "-n",
            "kube-system",
            "-l",
            "app.kubernetes.io/instance=ck-storage,component=node",
            "-c",
            "csi-driver",
        ],
        capture_output=True,
        text=True,
    ).stdout
    LOG.info("Post-upgrade rawfile node csi-driver logs:\n%s", node_logs)

    secret = json.loads(
        instance.exec(
            [
                "k8s",
                "kubectl",
                "get",
                "secret",
                "-n",
                "kube-system",
                "ck-storage-rawfile-csi-secrets",
                "-o",
                "json",
            ],
            capture_output=True,
            text=True,
        ).stdout
    )
    assert secret.get("data", {}).get(
        "internal-signature"
    ), "Expected internal-signature key in ck-storage-rawfile-csi-secrets"

    sc = _get_storage_class(instance)
    assert sc.get("allowVolumeExpansion") is True, (
        "Expected allowVolumeExpansion=True after upgrade, "
        f"got {sc.get('allowVolumeExpansion')}"
    )
    assert (
        sc.get("parameters", {}).get("thinProvision") == "true"
    ), f"Expected thinProvision='true' after upgrade, got {sc.get('parameters')}"

    # Confirm kubelet CSI socket moved to the plugins/rawfile-localpv path.
    util.stubbornly(retries=6, delay_s=5).on(instance).exec(
        ["test", "-S", "/var/lib/kubelet/plugins/rawfile-localpv/csi.sock"]
    )

    # Confirm on-disk metadata moved into metadataDirPath and migrated to schema >= 8.
    migrated_meta_path = f"{DEFAULT_LOCAL_STORAGE_PATH}/meta/{volume_handle}/disk.meta"
    migrated_meta = json.loads(
        instance.exec(
            ["cat", migrated_meta_path], capture_output=True, text=True
        ).stdout
    )
    _validate_migrated_disk_meta(migrated_meta, volume_handle)
    if initial_release["chart"].startswith("rawfile-csi-"):
        legacy_meta_path = f"{DEFAULT_LOCAL_STORAGE_PATH}/{volume_handle}/disk.meta"
        exists = instance.exec(["test", "-e", legacy_meta_path], check=False)
        assert (
            exists.returncode != 0
        ), f"Expected legacy metadata {legacy_meta_path} to be moved into meta/"

    # Confirm the pod that stayed mounted across the upgrade can still read and write.
    live_sentinel = (
        util.stubbornly(retries=6, delay_s=5)
        .on(instance)
        .exec(
            [
                "k8s",
                "kubectl",
                "exec",
                "storage-writer-pod",
                "--",
                "cat",
                "/mnt/sentinel.txt",
            ],
            text=True,
        )
        .stdout.strip()
    )
    assert live_sentinel == "pre-upgrade-sentinel"
    instance.exec(
        [
            "k8s",
            "kubectl",
            "exec",
            "storage-writer-pod",
            "--",
            "sh",
            "-c",
            "printf 'post-upgrade-live\\n' > /mnt/post-upgrade-live.txt && sync",
        ]
    )

    # Graceful delete (no --force) so kubelet runs NodeUnpublish and NodeUnstage.
    LOG.info("Gracefully deleting storage-writer-pod to test unpublish/unstage...")
    instance.exec(
        [
            "k8s",
            "kubectl",
            "delete",
            "pod",
            "storage-writer-pod",
            "--wait=true",
            "--timeout=180s",
        ]
    )

    # Mount the same migrated PVC in a fresh pod (NodeStageVolume + NodePublishVolume).
    manifest = MANIFESTS_DIR / "storage-test.yaml"
    instance.exec(
        ["k8s", "kubectl", "apply", "-f", "-"],
        input=Path(manifest).read_bytes(),
    )
    util.wait_for_pods_ready(
        instance,
        namespace="default",
        label_selector="k8s-app=storage-reader-pod",
        retries=36,
        delay_s=5,
    )
    util.stubbornly(retries=5, delay_s=10).on(instance).until(
        lambda p: "LOREM IPSUM" in p.stdout.decode()
    ).exec(["k8s", "kubectl", "logs", "storage-reader-pod"])

    for path, expected in (
        ("/mnt/sentinel.txt", "pre-upgrade-sentinel"),
        ("/mnt/post-upgrade-live.txt", "post-upgrade-live"),
    ):
        actual = instance.exec(
            ["k8s", "kubectl", "exec", "storage-reader-pod", "--", "cat", path],
            capture_output=True,
            text=True,
        ).stdout.strip()
        assert actual == expected, f"Expected {expected!r} in {path}, got {actual!r}"

    # Expand the pre-upgrade migrated PVC online from 1Gi to 2Gi.
    initial_kb = _get_mount_size_kb(instance, "storage-reader-pod", "/mnt")
    assert (
        0 < initial_kb <= 1_048_576
    ), f"Expected migrated 1Gi filesystem <= 1048576 KiB, got {initial_kb} KiB"
    LOG.info("Expanding migrated PVC myclaim from 1Gi to 2Gi...")
    instance.exec(
        [
            "k8s",
            "kubectl",
            "patch",
            "pvc",
            "myclaim",
            "-p",
            '{"spec":{"resources":{"requests":{"storage":"2Gi"}}}}',
        ]
    )
    _wait_for_pvc_resized(instance, "myclaim", "2Gi")
    resized_kb = _wait_for_mount_growth(
        instance, "storage-reader-pod", initial_kb=initial_kb
    )
    LOG.info("Resized migrated PVC filesystem size: %d KiB", resized_kb)

    post_resize_sentinel = instance.exec(
        [
            "k8s",
            "kubectl",
            "exec",
            "storage-reader-pod",
            "--",
            "cat",
            "/mnt/sentinel.txt",
        ],
        capture_output=True,
        text=True,
    ).stdout.strip()
    assert post_resize_sentinel == "pre-upgrade-sentinel"

    post_resize_write = instance.exec(
        [
            "k8s",
            "kubectl",
            "exec",
            "storage-reader-pod",
            "--",
            "sh",
            "-c",
            (
                "printf 'post-resize-migrated\\n' > /mnt/post-resize.txt "
                "&& cat /mnt/post-resize.txt"
            ),
        ],
        capture_output=True,
        text=True,
    ).stdout.strip()
    assert post_resize_write == "post-resize-migrated"

    util.check_snap_services_ready(instance, retries=10, delay_s=10)
    util.check_service_logs_for_panics(instance)
