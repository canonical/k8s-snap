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
