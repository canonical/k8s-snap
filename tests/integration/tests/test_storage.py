#
# Copyright 2026 Canonical, Ltd.
#
import json
import logging
import subprocess
from pathlib import Path
from typing import List, Mapping, Optional, Sequence

import pytest
from test_util import config, harness, tags, util
from test_util.config import MANIFESTS_DIR
from test_util.registry import Registry

LOG = logging.getLogger(__name__)

DEFAULT_STORAGE_CLASS_ANNOTATION = "storageclass.kubernetes.io/is-default-class"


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


def _pod_exec_sh(
    instance: harness.Instance,
    pod_name: str,
    script: str,
    *,
    capture_output: bool = False,
) -> subprocess.CompletedProcess:
    """Run a shell script inside a pod via `kubectl exec -i ... -- sh`.

    The script travels on stdin, keeping the command list free of spaces,
    quotes, `$`, `>` and `&&` so every harness (LXD, Multipass, Juju) can
    quote it safely, while the pod's `sh` reads the script verbatim.
    """
    kwargs = {"capture_output": True} if capture_output else {}
    return instance.exec(
        ["k8s", "kubectl", "exec", "-i", pod_name, "--", "sh"],
        input=f"{script}\n",
        text=True,
        **kwargs,
    )


def _patch_pvc_size(instance: harness.Instance, pvc_name: str, new_size: str) -> None:
    """Expand a PVC by patching its requested storage size.

    The JSON payload contains neither `>` nor `&&`, so harnesses quote the
    argument themselves (e.g. via shlex.join) and kubectl receives the raw
    JSON patch untouched.
    """
    patch = json.dumps({"spec": {"resources": {"requests": {"storage": new_size}}}})
    instance.exec(["k8s", "kubectl", "patch", "pvc", pvc_name, "-p", patch])


def _read_file_in_pod(instance: harness.Instance, pod_name: str, path: str) -> str:
    """Return the stripped contents of a file inside a pod."""
    return instance.exec(
        ["k8s", "kubectl", "exec", pod_name, "--", "cat", path],
        capture_output=True,
        text=True,
    ).stdout.strip()


def _pvc_manifest(name: str, storage: str = "1Gi") -> dict:
    """Return a rawfile-backed PVC manifest (mirrors storage-setup.yaml)."""
    return {
        "apiVersion": "v1",
        "kind": "PersistentVolumeClaim",
        "metadata": {"name": name},
        "spec": {
            "accessModes": ["ReadWriteOnce"],
            "volumeMode": "Filesystem",
            "resources": {"requests": {"storage": storage}},
        },
    }


def _storage_pod_manifest(
    pod_name: str,
    pvc_name: str,
    command: str,
    node_name: Optional[str] = None,
) -> dict:
    """Return a busybox pod manifest mounting pvc_name at /mnt.

    When node_name is given the pod is pinned via spec.nodeSelector so
    kube-scheduler runs VolumeBinding for WaitForFirstConsumer PVCs.
    """
    spec: dict = {
        "containers": [
            {
                "name": f"{pod_name}-container",
                "image": "ghcr.io/containerd/busybox:1.28",
                "command": ["/bin/sh", "-c", command],
                "volumeMounts": [{"name": "storage-volume", "mountPath": "/mnt"}],
            }
        ],
        "restartPolicy": "Never",
        "volumes": [
            {"name": "storage-volume", "persistentVolumeClaim": {"claimName": pvc_name}}
        ],
    }
    if node_name:
        spec["nodeSelector"] = {"kubernetes.io/hostname": node_name}
    return {
        "apiVersion": "v1",
        "kind": "Pod",
        "metadata": {"name": pod_name, "labels": {"k8s-app": pod_name}},
        "spec": spec,
    }


def _apply_manifests(instance: harness.Instance, *docs: dict) -> None:
    """Apply JSON manifests (valid YAML) through kubectl stdin."""
    payload = "\n---\n".join(json.dumps(doc) for doc in docs).encode()
    instance.exec(["k8s", "kubectl", "apply", "-f", "-"], input=payload)


def _wait_for_pvc_bound(instance: harness.Instance, pvc_name: str) -> None:
    util.stubbornly(retries=36, delay_s=5).on(instance).until(
        lambda p: json.loads(p.stdout)["status"]["phase"] == "Bound"
    ).exec(["k8s", "kubectl", "get", "pvc", pvc_name, "-o", "json"], text=True)


def _get_pvc_json(instance: harness.Instance, pvc_name: str) -> dict:
    return json.loads(
        instance.exec(
            ["k8s", "kubectl", "get", "pvc", pvc_name, "-o", "json"],
            capture_output=True,
            text=True,
        ).stdout
    )


def _get_pvc_pv_name(instance: harness.Instance, pvc_name: str) -> str:
    return _get_pvc_json(instance, pvc_name)["spec"]["volumeName"]


def _get_pvc_volume_handle(instance: harness.Instance, pvc_name: str) -> str:
    pv = json.loads(
        instance.exec(
            [
                "k8s",
                "kubectl",
                "get",
                "pv",
                _get_pvc_pv_name(instance, pvc_name),
                "-o",
                "json",
            ],
            capture_output=True,
            text=True,
        ).stdout
    )
    return pv["spec"]["csi"]["volumeHandle"]


def _get_pod_node_name(
    instance: harness.Instance, pod_name: str, namespace: str = "default"
) -> str:
    pod = json.loads(
        instance.exec(
            ["k8s", "kubectl", "get", "pod", "-n", namespace, pod_name, "-o", "json"],
            capture_output=True,
            text=True,
        ).stdout
    )
    return pod["spec"]["nodeName"]


def _get_controller_node(instance: harness.Instance) -> str:
    """Return the node name hosting the rawfile-localpv controller pod."""
    pods = json.loads(
        instance.exec(
            [
                "k8s",
                "kubectl",
                "get",
                "pod",
                "-n",
                "kube-system",
                "-l",
                "app.kubernetes.io/instance=ck-storage,component=controller",
                "-o",
                "json",
            ],
            capture_output=True,
            text=True,
        ).stdout
    )
    assert pods["items"], "Expected the rawfile-localpv controller pod to exist"
    return pods["items"][0]["spec"]["nodeName"]


def _provision_pvc_with_writer(
    instance: harness.Instance,
    pvc_name: str,
    pod_name: str,
    sentinel: str,
    *,
    sentinel_file: str = "/mnt/sentinel.txt",
    node_name: Optional[str] = None,
) -> str:
    """Provision a PVC with a writer pod that stores a sentinel, return volumeHandle."""
    command = (
        f"printf '{sentinel}\\n' > {sentinel_file} && sync "
        "&& while true; do sleep 30; done"
    )
    _apply_manifests(
        instance,
        _pvc_manifest(pvc_name),
        _storage_pod_manifest(pod_name, pvc_name, command, node_name=node_name),
    )
    util.wait_for_pods_ready(
        instance,
        namespace="default",
        label_selector=f"k8s-app={pod_name}",
        retries=36,
        delay_s=5,
    )
    _wait_for_pvc_bound(instance, pvc_name)
    volume_handle = _get_pvc_volume_handle(instance, pvc_name)
    LOG.info("Provisioned %s with volumeHandle %s", pvc_name, volume_handle)
    return volume_handle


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

    _pod_exec_sh(
        instance,
        "storage-writer-pod",
        "printf 'resize-persistence-sentinel\\n' > /mnt/sentinel.txt && sync",
    )

    initial_kb = _get_mount_size_kb(instance, "storage-writer-pod", "/mnt")
    LOG.info("Initial mounted filesystem size: %d KiB", initial_kb)
    assert (
        0 < initial_kb <= 1_048_576
    ), f"Expected initial 1Gi ext4 filesystem <= 1048576 KiB, got {initial_kb} KiB"

    LOG.info("Expanding PVC myclaim from 1Gi to 2Gi...")
    _patch_pvc_size(instance, "myclaim", "2Gi")

    _wait_for_pvc_resized(instance, "myclaim", "2Gi")
    resized_kb = _wait_for_mount_growth(
        instance, "storage-writer-pod", initial_kb=initial_kb
    )
    LOG.info("Resized mounted filesystem size: %d KiB", resized_kb)

    sentinel = _read_file_in_pod(instance, "storage-writer-pod", "/mnt/sentinel.txt")
    assert (
        sentinel == "resize-persistence-sentinel"
    ), f"Pre-existing sentinel data corrupted after resize: {sentinel!r}"

    dates = _read_file_in_pod(instance, "storage-writer-pod", "/mnt/dates")
    assert (
        "LOREM IPSUM" in dates
    ), "Pre-existing /mnt/dates content missing after resize"

    post_resize = _pod_exec_sh(
        instance,
        "storage-writer-pod",
        "printf 'post-resize-ok\\n' > /mnt/post-resize.txt && cat /mnt/post-resize.txt",
        capture_output=True,
    ).stdout.strip()
    assert post_resize == "post-resize-ok"


DEFAULT_LOCAL_STORAGE_PATH = "/var/snap/k8s/common/rawfile-storage"
CUSTOM_LOCAL_STORAGE_PATH = "/var/snap/k8s/common/custom-rawfile-storage"
LOCAL_STORAGE_BOOTSTRAP_CONFIG = """
cluster-config:
  network:
    enabled: true
  dns:
    enabled: true
  local-storage:
    enabled: true
"""


def _local_storage_bootstrap_config(local_path: str) -> str:
    """Render the local-storage bootstrap config with a custom local-path."""
    return f"""
cluster-config:
  network:
    enabled: true
  dns:
    enabled: true
  local-storage:
    enabled: true
    local-path: {local_path}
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


def _read_disk_meta(
    instance: harness.Instance,
    volume_handle: str,
    local_path: str = DEFAULT_LOCAL_STORAGE_PATH,
) -> dict:
    """Read the migrated disk.meta of a volume from the node hosting it."""
    meta_path = f"{local_path.rstrip('/')}/meta/{volume_handle}/disk.meta"
    return json.loads(
        instance.exec(["cat", meta_path], capture_output=True, text=True).stdout
    )


def _verify_migrated_volume(
    instance: harness.Instance,
    volume_handle: str,
    local_path: str = DEFAULT_LOCAL_STORAGE_PATH,
    expect_legacy_removed: bool = False,
) -> None:
    """Assert a volume's metadata migrated into meta/ at schema >= 8."""
    meta = _read_disk_meta(instance, volume_handle, local_path=local_path)
    _validate_migrated_disk_meta(meta, volume_handle, local_path=local_path)
    if expect_legacy_removed:
        legacy_meta_path = f"{local_path.rstrip('/')}/{volume_handle}/disk.meta"
        exists = instance.exec(["test", "-e", legacy_meta_path], check=False)
        assert (
            exists.returncode != 0
        ), f"Expected legacy metadata {legacy_meta_path} to be moved into meta/"
    LOG.info("Verified migrated disk.meta for %s under %s", volume_handle, local_path)


def _install_previous_track(
    instance: harness.Instance,
    start_branch: str,
    tmp_path: Path,
    containerd_cfgdir: str,
    registry: Optional[Registry],
    bootstrap_config: str = LOCAL_STORAGE_BOOTSTRAP_CONFIG,
) -> None:
    """Install the previous snap track and bootstrap a local-storage cluster."""
    cached_snaps = util.download_k8s_snaps(
        [start_branch], tmp_path / "snap_cache", arch=instance.arch
    )
    util.setup_k8s_snap(instance, start_branch, cached_snaps=cached_snaps)
    if config.USE_LOCAL_MIRROR and registry:
        registry.apply_configuration(instance, containerd_cfgdir)

    instance.exec(
        ["k8s", "bootstrap", "--file", "-"],
        input=bootstrap_config.encode(),
    )
    util.wait_until_k8s_ready(instance, [instance])
    util.wait_for_network(instance)
    util.wait_for_dns(instance)
    _wait_for_storage_pods_ready(instance)


def _refresh_snap_in_place(instance: harness.Instance) -> None:
    """Refresh the snap in place to the snap under test (config.SNAP)."""
    LOG.info("Refreshing snap in place to %s", config.SNAP)
    if config.SNAP.startswith("/"):
        util.setup_k8s_snap(instance, config.SNAP)
    else:
        util.snap_refresh(instance, config.SNAP, "--amend")


def _wait_for_helm_release_upgraded(instance: harness.Instance) -> dict:
    """Wait until the ck-storage release deploys the rawfile-localpv chart."""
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
    return upgraded_release


def _log_post_upgrade_node_driver_logs(instance: harness.Instance) -> None:
    """Emit node csi-driver logs so migration warnings are visible in test output."""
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


def _get_secret_internal_signature(instance: harness.Instance) -> str:
    """Return internal-signature of the rawfile-localpv auth secret."""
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
    return secret.get("data", {}).get("internal-signature", "")


def _is_absent(p: subprocess.CompletedProcess) -> bool:
    """True when a kubectl lookup failed, i.e. the object is gone (NotFound)."""
    return p.returncode != 0


def _wait_for_pv_absent(instance: harness.Instance, pv_name: str) -> None:
    util.stubbornly(retries=36, delay_s=5).on(instance).until(_is_absent).exec(
        ["k8s", "kubectl", "get", "pv", pv_name, "-o", "json"], check=False
    )


def _wait_for_storage_class_present(instance: harness.Instance) -> None:
    util.stubbornly(retries=36, delay_s=5).on(instance).until(
        lambda p: p.returncode == 0
    ).exec(
        ["k8s", "kubectl", "get", "storageclass", "csi-rawfile-default", "-o", "json"],
        check=False,
    )


def _wait_for_storage_class_absent(instance: harness.Instance) -> None:
    util.stubbornly(retries=36, delay_s=5).on(instance).until(_is_absent).exec(
        ["k8s", "kubectl", "get", "storageclass", "csi-rawfile-default", "-o", "json"],
        check=False,
    )


def _is_storage_class_in_state(
    p: subprocess.CompletedProcess, *, is_default: bool
) -> bool:
    """Check csi-rawfile-default's default-class annotation and expandability."""
    sc = json.loads(p.stdout)
    annotations = sc.get("metadata", {}).get("annotations") or {}
    default_now = annotations.get(DEFAULT_STORAGE_CLASS_ANNOTATION) == "true"
    if default_now != is_default:
        LOG.info(
            "Waiting for %s=%r (current: %r)",
            DEFAULT_STORAGE_CLASS_ANNOTATION,
            is_default,
            annotations.get(DEFAULT_STORAGE_CLASS_ANNOTATION),
        )
        return False
    if sc.get("allowVolumeExpansion") is not True:
        LOG.info("Waiting for allowVolumeExpansion=True on csi-rawfile-default")
        return False
    return True


def _wait_for_storage_class_state(
    instance: harness.Instance, *, is_default: bool
) -> None:
    util.stubbornly(retries=60, delay_s=5).on(instance).until(
        lambda p: _is_storage_class_in_state(p, is_default=is_default)
    ).exec(
        ["k8s", "kubectl", "get", "storageclass", "csi-rawfile-default", "-o", "json"],
        text=True,
    )


def _assert_volume_directories_removed(
    instance: harness.Instance,
    volume_handle: str,
    local_path: str = DEFAULT_LOCAL_STORAGE_PATH,
) -> None:
    """Assert a deleted volume left neither its data nor its meta directory."""
    base = local_path.rstrip("/")
    for path in (f"{base}/{volume_handle}", f"{base}/meta/{volume_handle}"):
        exists = instance.exec(["test", "-e", path], check=False)
        assert exists.returncode != 0, f"Expected {path} to be removed with its PVC"


def _assert_no_loop_device_for(
    instance: harness.Instance, *volume_handles: str
) -> None:
    """Assert no loop device remains attached for the given volume handles."""
    loop_devices = instance.exec(
        ["losetup", "-a"], capture_output=True, text=True
    ).stdout
    for volume_handle in volume_handles:
        assert volume_handle not in loop_devices, (
            f"Expected loop device for {volume_handle} to be detached, "
            f"losetup output: {loop_devices}"
        )


def _delete_storage_objects(
    instance: harness.Instance,
    pod_names: Sequence[str],
    pvc_names: Sequence[str],
    volume_hosts: Optional[Mapping[str, harness.Instance]] = None,
    local_path: str = DEFAULT_LOCAL_STORAGE_PATH,
) -> None:
    """Gracefully delete pods and PVCs, then assert volumes are fully cleaned up."""
    volume_hosts = volume_hosts or {}
    pv_names = [_get_pvc_pv_name(instance, pvc_name) for pvc_name in pvc_names]
    volume_handles = [
        (
            _get_pvc_volume_handle(instance, pvc_name),
            volume_hosts.get(pvc_name, instance),
        )
        for pvc_name in pvc_names
    ]
    for pod_name in pod_names:
        LOG.info("Gracefully deleting pod %s", pod_name)
        instance.exec(
            [
                "k8s",
                "kubectl",
                "delete",
                "pod",
                pod_name,
                "--wait=true",
                "--timeout=180s",
            ]
        )
    LOG.info("Deleting PVCs %s", list(pvc_names))
    instance.exec(
        ["k8s", "kubectl", "delete", "pvc", *pvc_names, "--wait=true", "--timeout=300s"]
    )
    for pv_name in pv_names:
        _wait_for_pv_absent(instance, pv_name)
    for volume_handle, host in volume_handles:
        _assert_volume_directories_removed(host, volume_handle, local_path=local_path)
        _assert_no_loop_device_for(host, volume_handle)
    LOG.info("Deleted %s; volumes and loop devices cleaned up", list(pvc_names))


def _provision_myclaim_with_writer(instance: harness.Instance) -> str:
    """Provision the manifest-based myclaim PVC with its writer pod."""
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

    _pod_exec_sh(
        instance,
        "storage-writer-pod",
        "printf 'pre-upgrade-sentinel\\n' > /mnt/sentinel.txt && sync",
    )
    volume_handle = _get_pvc_volume_handle(instance, "myclaim")
    LOG.info("Provisioned pre-upgrade volumeHandle: %s", volume_handle)
    return volume_handle


def _provision_idle_claim(instance: harness.Instance) -> str:
    """Provision idle-claim, store a sentinel, then unmount it before the upgrade."""
    volume_handle = _provision_pvc_with_writer(
        instance,
        pvc_name="idle-claim",
        pod_name="idle-writer-pod",
        sentinel="idle-pre-upgrade-sentinel",
        sentinel_file="/mnt/idle.txt",
    )
    LOG.info(
        "Gracefully deleting idle-writer-pod so idle-claim stays Bound "
        "but unmounted during the upgrade..."
    )
    instance.exec(
        [
            "k8s",
            "kubectl",
            "delete",
            "pod",
            "idle-writer-pod",
            "--wait=true",
            "--timeout=180s",
        ]
    )
    return volume_handle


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
    pod plus a second PVC that stays Bound but unmounted during the refresh,
    refreshes in place to config.SNAP, checks workload and metadata migration,
    confirms live mount survival plus graceful pod restart
    (unpublish/unstage/restage/republish), expands the migrated PVC, verifies
    clean PVC deletion with loop-device cleanup, proves repeated Helm upgrades
    keep the auth secret stable, and exercises local-storage disable/re-enable.
    """
    instance = instances[0]
    start_branch = util.previous_track(config.SNAP)
    LOG.info("Testing local-storage upgrade from %s to %s", start_branch, config.SNAP)

    _install_previous_track(
        instance, start_branch, tmp_path, containerd_cfgdir, registry
    )
    initial_release = _get_helm_release(instance, "ck-storage")
    LOG.info("Pre-upgrade ck-storage release: %s", initial_release)

    volume_handle = _provision_myclaim_with_writer(instance)
    idle_volume_handle = _provision_idle_claim(instance)

    _refresh_snap_in_place(instance)

    util.wait_until_k8s_ready(instance, [instance])
    _wait_for_upgrades_completed(instance)
    _wait_for_helm_release_upgraded(instance)
    _wait_for_storage_workloads_upgraded(instance)

    _log_post_upgrade_node_driver_logs(instance)

    signature = _get_secret_internal_signature(instance)
    assert (
        signature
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
    _verify_migrated_volume(
        instance,
        volume_handle,
        expect_legacy_removed=initial_release["chart"].startswith("rawfile-csi-"),
    )
    # The unmounted idle volume must be migrated just as the live-mounted one.
    _verify_migrated_volume(instance, idle_volume_handle)
    LOG.info(
        "Idle volume %s was migrated while Bound and unmounted", idle_volume_handle
    )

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
    _pod_exec_sh(
        instance,
        "storage-writer-pod",
        "printf 'post-upgrade-live\\n' > /mnt/post-upgrade-live.txt && sync",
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
        actual = _read_file_in_pod(instance, "storage-reader-pod", path)
        assert actual == expected, f"Expected {expected!r} in {path}, got {actual!r}"

    # Remount the unmounted idle PVC and verify its pre-upgrade sentinel survived.
    _apply_manifests(
        instance,
        _storage_pod_manifest(
            "idle-reader-pod",
            "idle-claim",
            "while true; do cat /mnt/idle.txt; sleep 2; done",
        ),
    )
    util.wait_for_pods_ready(
        instance,
        namespace="default",
        label_selector="k8s-app=idle-reader-pod",
        retries=36,
        delay_s=5,
    )
    idle_sentinel = _read_file_in_pod(instance, "idle-reader-pod", "/mnt/idle.txt")
    assert (
        idle_sentinel == "idle-pre-upgrade-sentinel"
    ), f"Expected idle PVC sentinel to survive the upgrade, got {idle_sentinel!r}"
    LOG.info("Idle PVC remounted after upgrade with its pre-upgrade sentinel intact.")

    # Expand the pre-upgrade migrated PVC online from 1Gi to 2Gi.
    initial_kb = _get_mount_size_kb(instance, "storage-reader-pod", "/mnt")
    assert (
        0 < initial_kb <= 1_048_576
    ), f"Expected migrated 1Gi filesystem <= 1048576 KiB, got {initial_kb} KiB"
    LOG.info("Expanding migrated PVC myclaim from 1Gi to 2Gi...")
    _patch_pvc_size(instance, "myclaim", "2Gi")
    _wait_for_pvc_resized(instance, "myclaim", "2Gi")
    resized_kb = _wait_for_mount_growth(
        instance, "storage-reader-pod", initial_kb=initial_kb
    )
    LOG.info("Resized migrated PVC filesystem size: %d KiB", resized_kb)

    assert (
        _read_file_in_pod(instance, "storage-reader-pod", "/mnt/sentinel.txt")
        == "pre-upgrade-sentinel"
    )
    post_resize_write = _pod_exec_sh(
        instance,
        "storage-reader-pod",
        (
            "printf 'post-resize-migrated\\n' > /mnt/post-resize.txt "
            "&& cat /mnt/post-resize.txt"
        ),
        capture_output=True,
    ).stdout.strip()
    assert post_resize_write == "post-resize-migrated"

    # Deleting both migrated PVCs must remove their volumes and loop devices.
    _delete_storage_objects(
        instance,
        pod_names=("storage-reader-pod", "idle-reader-pod"),
        pvc_names=("myclaim", "idle-claim"),
    )

    # Toggling the default StorageClass forces repeated Helm upgrades; the auth
    # secret must survive them (Helm lookup + before-hook-creation hook).
    LOG.info("Toggling local-storage.default to force repeated Helm upgrades...")
    instance.exec(["k8s", "set", "local-storage.default=false"])
    _wait_for_storage_class_state(instance, is_default=False)
    instance.exec(["k8s", "set", "local-storage.default=true"])
    _wait_for_storage_class_state(instance, is_default=True)
    assert _get_secret_internal_signature(instance) == signature, (
        "Expected ck-storage-rawfile-csi-secrets internal-signature to stay "
        "unchanged across repeated Helm upgrades"
    )

    # Disabling local-storage must delete the StorageClass (k8sd cleanup);
    # re-enabling must bring the storage workloads back.
    LOG.info("Disabling and re-enabling local-storage...")
    instance.exec(["k8s", "disable", "local-storage"])
    _wait_for_storage_class_absent(instance)
    instance.exec(["k8s", "enable", "local-storage"])
    _wait_for_storage_pods_ready(instance)
    _wait_for_storage_class_present(instance)
    sc = _get_storage_class(instance)
    assert sc.get("allowVolumeExpansion") is True, (
        "Expected allowVolumeExpansion=True after re-enabling local-storage, "
        f"got {sc.get('allowVolumeExpansion')}"
    )

    util.check_snap_services_ready(instance, retries=10, delay_s=10)
    util.check_service_logs_for_panics(instance)


@pytest.mark.node_count(2)
@pytest.mark.no_setup()
@pytest.mark.skipif(
    not config.SNAP,
    reason="Storage upgrade test requires TEST_SNAP to be set",
)
@pytest.mark.tags(tags.NIGHTLY)
def test_storage_upgrade_multinode(
    instances: List[harness.Instance],
    tmp_path: Path,
    containerd_cfgdir: str,
    registry: Optional[Registry],
):
    """Verify cross-node PVC expansion after an in-place multi-node upgrade.

    Boots a control-plane and a worker node on the previous track with
    local-storage enabled and provisions writer pods pinned to each node.
    After refreshing both nodes in place, whichever node hosts the
    rawfile-localpv controller, the PVC on the other node is guaranteed to be
    resized cross-node, exercising the controller-to-node gRPC traffic
    (node IP mapping, TCP port 4500, and signature authentication).
    """
    cp, worker = instances[0], instances[1]
    start_branch = util.previous_track(config.SNAP)
    LOG.info(
        "Testing multi-node local-storage upgrade from %s to %s",
        start_branch,
        config.SNAP,
    )

    cached_snaps = util.download_k8s_snaps(
        [start_branch], tmp_path / "snap_cache", arch=cp.arch
    )
    for instance in instances:
        util.setup_k8s_snap(instance, start_branch, cached_snaps=cached_snaps)
        if config.USE_LOCAL_MIRROR and registry:
            registry.apply_configuration(instance, containerd_cfgdir)

    cp.exec(
        ["k8s", "bootstrap", "--file", "-"],
        input=LOCAL_STORAGE_BOOTSTRAP_CONFIG.encode(),
    )
    # Avoid racing the bootstrap node's kubelet Node registration.
    util.wait_until_k8s_ready(cp, [cp])
    join_token = util.get_join_token(cp, worker, "--worker")
    util.join_cluster(worker, join_token)
    util.wait_until_k8s_ready(cp, instances)
    _wait_for_storage_pods_ready(cp)

    volume_specs = [
        ("cp-node-claim", "cp-node-writer-pod", cp.id, cp),
        ("worker-node-claim", "worker-node-writer-pod", worker.id, worker),
    ]
    volume_handles = {}
    for pvc_name, pod_name, node_name, _ in volume_specs:
        volume_handles[pvc_name] = _provision_pvc_with_writer(
            cp,
            pvc_name=pvc_name,
            pod_name=pod_name,
            sentinel=f"{pvc_name}-sentinel",
            node_name=node_name,
        )
        assert (
            _get_pod_node_name(cp, pod_name) == node_name
        ), f"Expected {pod_name} to be pinned to node {node_name}"

    for instance in instances:
        LOG.info("Upgrading %s in place to %s", instance.id, config.SNAP)
        _refresh_snap_in_place(instance)
        util.wait_until_k8s_ready(cp, instances)

    _wait_for_upgrades_completed(cp)
    _wait_for_helm_release_upgraded(cp)
    _wait_for_storage_workloads_upgraded(cp)

    controller_node = _get_controller_node(cp)
    LOG.info("Upgraded rawfile-localpv controller runs on node %s", controller_node)

    # Every node hosts one volume, so the volume on the node that does NOT
    # run the controller is guaranteed to be resized cross-node.
    for pvc_name, pod_name, node_name, host in volume_specs:
        volume_handle = volume_handles[pvc_name]
        _verify_migrated_volume(host, volume_handle)
        assert (
            _get_pod_node_name(cp, pod_name) == node_name
        ), f"Expected {pod_name} to stay pinned to node {node_name} after upgrade"
        sentinel = _read_file_in_pod(cp, pod_name, "/mnt/sentinel.txt")
        assert (
            sentinel == f"{pvc_name}-sentinel"
        ), f"Expected migrated {pvc_name} sentinel to survive, got {sentinel!r}"

    cross_node_specs = [s for s in volume_specs if s[2] != controller_node]
    assert len(cross_node_specs) == 1, (
        f"Expected exactly one volume on a node other than the controller node "
        f"{controller_node}, got {[s[2] for s in cross_node_specs]}"
    )
    cross_pvc, cross_pod, cross_node, _ = cross_node_specs[0]
    assert cross_node != controller_node
    assert _get_pod_node_name(cp, cross_pod) != controller_node, (
        f"Expected {cross_pod} to run on a node other than the controller node "
        f"{controller_node}"
    )
    LOG.info(
        "Resizing %s cross-node: volume on %s, controller on %s",
        cross_pvc,
        cross_node,
        controller_node,
    )

    initial_kb = _get_mount_size_kb(cp, cross_pod, "/mnt")
    assert (
        0 < initial_kb <= 1_048_576
    ), f"Expected migrated 1Gi filesystem <= 1048576 KiB, got {initial_kb} KiB"
    LOG.info("Expanding migrated PVC %s from 1Gi to 2Gi cross-node...", cross_pvc)
    _patch_pvc_size(cp, cross_pvc, "2Gi")
    _wait_for_pvc_resized(cp, cross_pvc, "2Gi")
    resized_kb = _wait_for_mount_growth(cp, cross_pod, initial_kb=initial_kb)
    LOG.info("Cross-node resized PVC %s filesystem size: %d KiB", cross_pvc, resized_kb)
    assert (
        _read_file_in_pod(cp, cross_pod, "/mnt/sentinel.txt") == f"{cross_pvc}-sentinel"
    ), "Expected sentinel data to survive the cross-node resize"

    _delete_storage_objects(
        cp,
        pod_names=[pod_name for _, pod_name, _, _ in volume_specs],
        pvc_names=[pvc_name for pvc_name, _, _, _ in volume_specs],
        volume_hosts={pvc_name: host for pvc_name, _, _, host in volume_specs},
    )

    for instance in instances:
        util.check_snap_services_ready(instance, retries=10, delay_s=10)
        util.check_service_logs_for_panics(instance)


@pytest.mark.no_setup()
@pytest.mark.skipif(
    not config.SNAP,
    reason="Storage upgrade test requires TEST_SNAP to be set",
)
@pytest.mark.tags(tags.NIGHTLY)
def test_storage_upgrade_custom_path(
    instances: List[harness.Instance],
    tmp_path: Path,
    containerd_cfgdir: str,
    registry: Optional[Registry],
):
    """Verify in-place snap refresh migrates volumes under a custom local-path.

    Installs the previous published track with local-storage rooted at
    /var/snap/k8s/common/custom-rawfile-storage, provisions a PVC with a
    writer pod, refreshes in place to config.SNAP, checks metadata migration
    and live mount survival, expands the migrated PVC online, and finally
    deletes the pod and PVC cleanly.
    """
    instance = instances[0]
    start_branch = util.previous_track(config.SNAP)
    LOG.info(
        "Testing local-storage upgrade on custom path from %s to %s",
        start_branch,
        config.SNAP,
    )

    _install_previous_track(
        instance,
        start_branch,
        tmp_path,
        containerd_cfgdir,
        registry,
        bootstrap_config=_local_storage_bootstrap_config(CUSTOM_LOCAL_STORAGE_PATH),
    )
    initial_release = _get_helm_release(instance, "ck-storage")
    LOG.info("Pre-upgrade ck-storage release: %s", initial_release)

    volume_handle = _provision_pvc_with_writer(
        instance,
        pvc_name="custom-path-claim",
        pod_name="custom-path-writer-pod",
        sentinel="custom-path-sentinel",
    )

    _refresh_snap_in_place(instance)

    util.wait_until_k8s_ready(instance, [instance])
    _wait_for_upgrades_completed(instance)
    _wait_for_helm_release_upgraded(instance)
    _wait_for_storage_workloads_upgraded(instance)

    # The migrated metadata must live under the custom local-path, with
    # img_file pointing at the custom-path disk.img.
    _verify_migrated_volume(
        instance,
        volume_handle,
        local_path=CUSTOM_LOCAL_STORAGE_PATH,
        expect_legacy_removed=initial_release["chart"].startswith("rawfile-csi-"),
    )

    assert (
        _read_file_in_pod(instance, "custom-path-writer-pod", "/mnt/sentinel.txt")
        == "custom-path-sentinel"
    ), "Expected sentinel data to survive the upgrade under the custom local-path"

    initial_kb = _get_mount_size_kb(instance, "custom-path-writer-pod", "/mnt")
    assert (
        0 < initial_kb <= 1_048_576
    ), f"Expected migrated 1Gi filesystem <= 1048576 KiB, got {initial_kb} KiB"
    LOG.info("Expanding migrated PVC custom-path-claim from 1Gi to 2Gi...")
    _patch_pvc_size(instance, "custom-path-claim", "2Gi")
    _wait_for_pvc_resized(instance, "custom-path-claim", "2Gi")
    _wait_for_mount_growth(instance, "custom-path-writer-pod", initial_kb=initial_kb)
    assert (
        _read_file_in_pod(instance, "custom-path-writer-pod", "/mnt/sentinel.txt")
        == "custom-path-sentinel"
    ), "Expected sentinel data to survive the resize under the custom local-path"

    _delete_storage_objects(
        instance,
        pod_names=("custom-path-writer-pod",),
        pvc_names=("custom-path-claim",),
        local_path=CUSTOM_LOCAL_STORAGE_PATH,
    )

    util.check_snap_services_ready(instance, retries=10, delay_s=10)
    util.check_service_logs_for_panics(instance)
