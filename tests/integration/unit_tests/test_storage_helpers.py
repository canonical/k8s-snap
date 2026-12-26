#
# Copyright 2026 Canonical, Ltd.
#
import json
import subprocess
from unittest.mock import MagicMock, patch

import pytest
import test_storage


def test_parse_df_k_size_kb_single_line():
    output = (
        "Filesystem           1K-blocks      Used Available Use% Mounted on\n"
        "/dev/loop0              996780        24    927944   0% /mnt\n"
    )
    assert test_storage._parse_df_k_size_kb(output, "/mnt") == 996780


def test_parse_df_k_size_kb_wrapped_device_line():
    output = (
        "Filesystem           1K-blocks      Used Available Use% Mounted on\n"
        "/dev/disk/by-id/very-long-loop-device-path\n"
        "                       2015120        24   1892344   1% /mnt\n"
    )
    assert test_storage._parse_df_k_size_kb(output, "/mnt") == 2015120


def test_parse_df_k_size_kb_rejects_mismatched_mount():
    output = (
        "Filesystem           1K-blocks      Used Available Use% Mounted on\n"
        "/dev/loop0              996780        24    927944   0% /other\n"
    )
    with pytest.raises(AssertionError, match="Unexpected df tokens"):
        test_storage._parse_df_k_size_kb(output, "/mnt")


def test_is_pvc_resized_waits_for_capacity_and_filesystem_condition():
    def _proc(capacity: str, conditions: list) -> subprocess.CompletedProcess:
        pvc = {
            "status": {
                "capacity": {"storage": capacity},
                "conditions": conditions,
            }
        }
        return subprocess.CompletedProcess(
            args=["k8s", "kubectl", "get", "pvc", "myclaim", "-o", "json"],
            returncode=0,
            stdout=json.dumps(pvc),
            stderr="",
        )

    assert not test_storage._is_pvc_resized(_proc("1Gi", []), "2Gi")
    assert not test_storage._is_pvc_resized(
        _proc(
            "2Gi",
            [{"type": "FileSystemResizePending", "status": "True"}],
        ),
        "2Gi",
    )
    assert test_storage._is_pvc_resized(
        _proc(
            "2Gi",
            [{"type": "FileSystemResizePending", "status": "False"}],
        ),
        "2Gi",
    )
    assert test_storage._is_pvc_resized(_proc("2Gi", []), "2Gi")


def test_wait_for_storage_pods_ready_waits_for_controller_and_node():
    instance = MagicMock()
    with patch.object(test_storage.util, "wait_for_pods_ready") as mock_wait:
        test_storage._wait_for_storage_pods_ready(instance)

    selectors = [call.kwargs["label_selector"] for call in mock_wait.call_args_list]
    assert selectors == [
        "app.kubernetes.io/instance=ck-storage,component=controller",
        "app.kubernetes.io/instance=ck-storage,component=node",
    ]
    assert all(
        call.kwargs["namespace"] == "kube-system" for call in mock_wait.call_args_list
    )


def test_is_daemonset_rolled_out():
    assert not test_storage._is_daemonset_rolled_out(
        {
            "metadata": {"generation": 2},
            "status": {
                "observedGeneration": 1,
                "desiredNumberScheduled": 1,
                "updatedNumberScheduled": 1,
                "numberReady": 1,
            },
        }
    )
    assert not test_storage._is_daemonset_rolled_out(
        {
            "metadata": {"generation": 2},
            "status": {
                "observedGeneration": 2,
                "desiredNumberScheduled": 1,
                "updatedNumberScheduled": 0,
                "numberReady": 1,
            },
        }
    )
    assert not test_storage._is_daemonset_rolled_out(
        {
            "metadata": {"generation": 2},
            "status": {
                "observedGeneration": 2,
                "desiredNumberScheduled": 0,
                "updatedNumberScheduled": 0,
                "numberReady": 0,
            },
        }
    )
    assert test_storage._is_daemonset_rolled_out(
        {
            "metadata": {"generation": 2},
            "status": {
                "observedGeneration": 2,
                "desiredNumberScheduled": 1,
                "updatedNumberScheduled": 1,
                "numberReady": 1,
            },
        }
    )


def test_validate_migrated_disk_meta_accepts_v8_and_rejects_legacy_paths():
    vol = "pvc-1234-5678"
    valid_meta = {
        "schema_version": 8,
        "img_file": f"/var/snap/k8s/common/rawfile-storage/{vol}/disk.img",
        "storage_pool": "default",
        "thin_provision": True,
        "ready": True,
    }
    test_storage._validate_migrated_disk_meta(valid_meta, vol)

    with pytest.raises(AssertionError, match="schema_version"):
        test_storage._validate_migrated_disk_meta(
            {**valid_meta, "schema_version": 3}, vol
        )

    with pytest.raises(AssertionError, match="img_file"):
        test_storage._validate_migrated_disk_meta(
            {**valid_meta, "img_file": f"/data/{vol}/disk.img"}, vol
        )

    with pytest.raises(AssertionError, match="thin_provision"):
        test_storage._validate_migrated_disk_meta(
            {**valid_meta, "thin_provision": False}, vol
        )


def test_pod_exec_sh_passes_script_over_stdin_without_shell_metachars():
    instance = MagicMock()
    script = "printf 'pre-upgrade-sentinel\\n' > /mnt/sentinel.txt && sync"
    test_storage._pod_exec_sh(instance, "storage-writer-pod", script)

    cmd = instance.exec.call_args.args[0]
    assert cmd == ["k8s", "kubectl", "exec", "-i", "storage-writer-pod", "--", "sh"]
    # No `>` or `&&` in the command, so no harness takes its plain
    # " ".join path and the script never touches a shell on the way out.
    joined = " ".join(cmd)
    assert ">" not in joined and "&&" not in joined
    kwargs = instance.exec.call_args.kwargs
    assert kwargs["input"] == f"{script}\n"
    assert kwargs["text"] is True
    assert "capture_output" not in kwargs


def test_pod_exec_sh_capture_output_returns_text_stdout():
    instance = MagicMock()
    instance.exec.return_value = subprocess.CompletedProcess(
        args=[], returncode=0, stdout="post-resize-ok\n", stderr=""
    )
    res = test_storage._pod_exec_sh(
        instance, "storage-reader-pod", "cat /mnt/post-resize.txt", capture_output=True
    )
    assert res.stdout == "post-resize-ok\n"
    assert instance.exec.call_args.kwargs == {
        "input": "cat /mnt/post-resize.txt\n",
        "text": True,
        "capture_output": True,
    }


def test_patch_pvc_size_passes_raw_json_patch_unquoted():
    instance = MagicMock()
    test_storage._patch_pvc_size(instance, "myclaim", "2Gi")

    cmd = instance.exec.call_args.args[0]
    assert cmd[:6] == ["k8s", "kubectl", "patch", "pvc", "myclaim", "-p"]
    patch = json.dumps({"spec": {"resources": {"requests": {"storage": "2Gi"}}}})
    # The raw JSON payload contains no `>` or `&&`, so the harness quotes it
    # itself (shlex.join) and kubectl's -p flag receives it untouched.
    assert cmd[-1] == patch
    assert json.loads(cmd[-1]) == {
        "spec": {"resources": {"requests": {"storage": "2Gi"}}}
    }
    joined = " ".join(cmd)
    assert ">" not in joined and "&&" not in joined
    assert not cmd[-1].startswith(("'", '"'))


def test_pvc_manifest_requests_storage():
    manifest = test_storage._pvc_manifest("idle-claim", "1Gi")
    assert manifest["metadata"]["name"] == "idle-claim"
    assert manifest["spec"]["resources"]["requests"]["storage"] == "1Gi"
    assert manifest["spec"]["accessModes"] == ["ReadWriteOnce"]
    assert manifest["spec"]["volumeMode"] == "Filesystem"


def test_storage_pod_manifest_pins_node_when_given():
    plain = test_storage._storage_pod_manifest(
        "idle-reader-pod", "idle-claim", "while true; do sleep 2; done"
    )
    assert "nodeSelector" not in plain["spec"]
    assert plain["spec"]["volumes"][0]["persistentVolumeClaim"]["claimName"] == (
        "idle-claim"
    )

    pinned = test_storage._storage_pod_manifest(
        "worker-node-writer-pod", "worker-node-claim", "sleep 30", node_name="worker-1"
    )
    assert pinned["spec"]["nodeSelector"] == {"kubernetes.io/hostname": "worker-1"}
    assert pinned["metadata"]["labels"] == {"k8s-app": "worker-node-writer-pod"}


def test_apply_manifests_joins_docs_into_stdin_payload():
    instance = MagicMock()
    docs = [
        {"kind": "PersistentVolumeClaim", "metadata": {"name": "idle-claim"}},
        {"kind": "Pod", "metadata": {"name": "idle-writer-pod"}},
    ]
    test_storage._apply_manifests(instance, *docs)

    cmd = instance.exec.call_args.args[0]
    assert cmd == ["k8s", "kubectl", "apply", "-f", "-"]
    payload = instance.exec.call_args.kwargs["input"].decode()
    first, second = payload.split("---")
    assert json.loads(first) == docs[0]
    assert json.loads(second) == docs[1]


def test_is_absent_treats_nonzero_returncode_as_gone():
    assert test_storage._is_absent(subprocess.CompletedProcess(args=[], returncode=1))
    assert not test_storage._is_absent(
        subprocess.CompletedProcess(args=[], returncode=0)
    )


def test_is_storage_class_in_state_waits_for_default_annotation_and_expansion():
    def _sc_proc(
        annotations: dict, allow_expansion: bool
    ) -> subprocess.CompletedProcess:
        sc = {
            "metadata": {"annotations": annotations},
            "allowVolumeExpansion": allow_expansion,
        }
        return subprocess.CompletedProcess(
            args=[], returncode=0, stdout=json.dumps(sc), stderr=""
        )

    default_true = _sc_proc(
        {"storageclass.kubernetes.io/is-default-class": "true"}, True
    )
    assert test_storage._is_storage_class_in_state(default_true, is_default=True)
    assert not test_storage._is_storage_class_in_state(default_true, is_default=False)

    default_false = _sc_proc({}, True)
    assert test_storage._is_storage_class_in_state(default_false, is_default=False)
    # The StorageClass must also keep allowVolumeExpansion to be in state.
    assert not test_storage._is_storage_class_in_state(
        _sc_proc({}, False), is_default=False
    )


def test_get_pvc_volume_handle_chains_pvc_and_pv_lookups():
    instance = MagicMock()
    pvc = {"spec": {"volumeName": "pv-myclaim"}}
    pv = {"spec": {"csi": {"volumeHandle": "pvc-abc123"}}}
    instance.exec.side_effect = [
        subprocess.CompletedProcess(
            args=[], returncode=0, stdout=json.dumps(pvc), stderr=""
        ),
        subprocess.CompletedProcess(
            args=[], returncode=0, stdout=json.dumps(pv), stderr=""
        ),
    ]
    assert test_storage._get_pvc_volume_handle(instance, "myclaim") == "pvc-abc123"
    assert instance.exec.call_args_list[1].args[0] == [
        "k8s",
        "kubectl",
        "get",
        "pv",
        "pv-myclaim",
        "-o",
        "json",
    ]


def test_read_disk_meta_reads_migrated_meta_path():
    instance = MagicMock()
    meta = {
        "schema_version": 8,
        "img_file": "/var/snap/k8s/common/rawfile-storage/pvc-1/disk.img",
        "storage_pool": "default",
        "thin_provision": True,
        "ready": True,
    }
    instance.exec.return_value = subprocess.CompletedProcess(
        args=[], returncode=0, stdout=json.dumps(meta), stderr=""
    )
    assert test_storage._read_disk_meta(instance, "pvc-1") == meta
    assert instance.exec.call_args.args[0] == [
        "cat",
        "/var/snap/k8s/common/rawfile-storage/meta/pvc-1/disk.meta",
    ]


def test_verify_migrated_volume_requires_legacy_meta_removal():
    instance = MagicMock()
    vol = "pvc-1234-5678"
    valid_meta = {
        "schema_version": 8,
        "img_file": f"/var/snap/k8s/common/rawfile-storage/{vol}/disk.img",
        "storage_pool": "default",
        "thin_provision": True,
        "ready": True,
    }
    instance.exec.side_effect = [
        subprocess.CompletedProcess(
            args=[], returncode=0, stdout=json.dumps(valid_meta), stderr=""
        ),
        subprocess.CompletedProcess(args=[], returncode=1),
    ]
    test_storage._verify_migrated_volume(instance, vol, expect_legacy_removed=True)
    legacy_check = instance.exec.call_args_list[1]
    assert legacy_check.args[0] == [
        "test",
        "-e",
        f"/var/snap/k8s/common/rawfile-storage/{vol}/disk.meta",
    ]
    assert legacy_check.kwargs == {"check": False}


def test_get_controller_node_returns_controller_pod_node():
    instance = MagicMock()
    pods = {"items": [{"spec": {"nodeName": "node-a"}}]}
    instance.exec.return_value = subprocess.CompletedProcess(
        args=[], returncode=0, stdout=json.dumps(pods), stderr=""
    )
    assert test_storage._get_controller_node(instance) == "node-a"

    instance.exec.return_value = subprocess.CompletedProcess(
        args=[], returncode=0, stdout=json.dumps({"items": []}), stderr=""
    )
    with pytest.raises(AssertionError, match="controller pod to exist"):
        test_storage._get_controller_node(instance)
