#
# Copyright 2026 Canonical, Ltd.
#
import subprocess
from unittest.mock import MagicMock, patch

import pytest
from test_util import config, util


def test_download_preloaded_snaps_uses_explicit_channel(monkeypatch):
    monkeypatch.setattr(config, "PRELOAD_SNAPS", True)
    monkeypatch.setattr(config, "REQUIRE_FIPS", False)
    monkeypatch.setattr(
        config, "PRELOADED_SNAPS", ["snapd", "core22=fips-updates/stable"]
    )

    with patch("test_util.util.run") as mock_run:
        util.download_preloaded_snaps()

    cmds = [call.args[0] for call in mock_run.call_args_list]
    assert cmds == [
        ["snap", "download", "snapd", "--basename=snapd", "--target-directory=/tmp"],
        [
            "snap",
            "download",
            "core22",
            "--channel",
            "fips-updates/stable",
            "--basename=core22",
            "--target-directory=/tmp",
        ],
    ]


def test_download_preloaded_snaps_defaults_core22_to_fips_when_required(monkeypatch):
    monkeypatch.setattr(config, "PRELOAD_SNAPS", True)
    monkeypatch.setattr(config, "REQUIRE_FIPS", True)
    monkeypatch.setattr(config, "PRELOADED_SNAPS", ["snapd", "core20", "core22"])

    with patch("test_util.util.run") as mock_run:
        util.download_preloaded_snaps()

    cmds = [call.args[0] for call in mock_run.call_args_list]
    assert cmds == [
        ["snap", "download", "snapd", "--basename=snapd", "--target-directory=/tmp"],
        ["snap", "download", "core20", "--basename=core20", "--target-directory=/tmp"],
        [
            "snap",
            "download",
            "core22",
            "--channel",
            "fips-updates/stable",
            "--basename=core22",
            "--target-directory=/tmp",
        ],
    ]


def test_download_preloaded_snaps_explicit_channel_overrides_fips_default(monkeypatch):
    monkeypatch.setattr(config, "PRELOAD_SNAPS", True)
    monkeypatch.setattr(config, "REQUIRE_FIPS", True)
    monkeypatch.setattr(config, "PRELOADED_SNAPS", ["core22=fips-updates/edge"])

    with patch("test_util.util.run") as mock_run:
        util.download_preloaded_snaps()

    cmds = [call.args[0] for call in mock_run.call_args_list]
    assert cmds == [
        [
            "snap",
            "download",
            "core22",
            "--channel",
            "fips-updates/edge",
            "--basename=core22",
            "--target-directory=/tmp",
        ],
    ]


@pytest.mark.parametrize("bad_spec", ["=fips-updates/stable", "core22="])
def test_download_preloaded_snaps_rejects_malformed_spec(monkeypatch, bad_spec):
    monkeypatch.setattr(config, "PRELOAD_SNAPS", True)
    monkeypatch.setattr(config, "REQUIRE_FIPS", False)
    monkeypatch.setattr(config, "PRELOADED_SNAPS", [bad_spec])

    with pytest.raises(ValueError, match="Invalid preloaded snap spec"):
        util.download_preloaded_snaps()


def test_preload_snaps_strips_channel_for_file_paths(monkeypatch):
    monkeypatch.setattr(config, "PRELOAD_SNAPS", True)
    monkeypatch.setattr(config, "PRELOADED_SNAPS", ["core22=fips-updates/stable"])

    instance = MagicMock()
    instance.exec.return_value = subprocess.CompletedProcess(args=[], returncode=0)

    util.preload_snaps(instance)

    assert [c.kwargs for c in instance.send_file.call_args_list] == [
        {"source": "/tmp/core22.assert", "destination": "/tmp/core22.assert"},
        {"source": "/tmp/core22.snap", "destination": "/tmp/core22.snap"},
    ]
    assert [c.args[0] for c in instance.exec.call_args_list] == [
        ["snap", "ack", "/tmp/core22.assert"],
        ["snap", "install", "/tmp/core22.snap"],
    ]


def test_verify_fips_enabled_passes_on_fips_kernel_and_core22():
    instance = MagicMock()
    instance.id = "k8s-fips-1"

    def fake_exec(cmd, **kwargs):
        if cmd == ["cat", "/proc/sys/crypto/fips_enabled"]:
            return subprocess.CompletedProcess(args=cmd, returncode=0, stdout="1\n")
        if cmd == ["snap", "list", "core22"]:
            return subprocess.CompletedProcess(
                args=cmd,
                returncode=0,
                stdout=(
                    "Name    Version        Rev   Tracking  Publisher   Notes\n"
                    "core22  20260125+fips  2383  -         canonical*  base\n"
                ),
            )
        raise AssertionError(f"Unexpected command: {cmd}")

    instance.exec.side_effect = fake_exec

    util.verify_fips_enabled(instance)


def test_verify_fips_enabled_fails_when_kernel_fips_disabled():
    instance = MagicMock()
    instance.id = "k8s-nonfips-1"
    instance.exec.return_value = subprocess.CompletedProcess(
        args=["cat", "/proc/sys/crypto/fips_enabled"], returncode=0, stdout="0\n"
    )

    with pytest.raises(AssertionError, match="kernel FIPS"):
        util.verify_fips_enabled(instance)


def test_verify_fips_enabled_fails_when_core22_is_not_fips():
    instance = MagicMock()
    instance.id = "k8s-fips-bad-core22"

    def fake_exec(cmd, **kwargs):
        if cmd == ["cat", "/proc/sys/crypto/fips_enabled"]:
            return subprocess.CompletedProcess(args=cmd, returncode=0, stdout="1\n")
        if cmd == ["snap", "list", "core22"]:
            return subprocess.CompletedProcess(
                args=cmd,
                returncode=0,
                stdout=(
                    "Name    Version   Rev   Tracking       Publisher   Notes\n"
                    "core22  20261106  3177  latest/stable  canonical*  base\n"
                ),
            )
        raise AssertionError(f"Unexpected command: {cmd}")

    instance.exec.side_effect = fake_exec

    with pytest.raises(AssertionError, match="FIPS core22"):
        util.verify_fips_enabled(instance)


def test_verify_fips_enabled_fails_when_core22_missing():
    instance = MagicMock()
    instance.id = "k8s-fips-missing-core22"

    def fake_exec(cmd, **kwargs):
        if cmd == ["cat", "/proc/sys/crypto/fips_enabled"]:
            return subprocess.CompletedProcess(args=cmd, returncode=0, stdout="1\n")
        if cmd == ["snap", "list", "core22"]:
            return subprocess.CompletedProcess(
                args=cmd,
                returncode=1,
                stdout="",
                stderr="error: no matching snaps installed\n",
            )
        raise AssertionError(f"Unexpected command: {cmd}")

    instance.exec.side_effect = fake_exec

    with pytest.raises(AssertionError, match="FIPS core22"):
        util.verify_fips_enabled(instance)


def test_configure_lxd_fips_openssl_copies_core22_fips_libs():
    instance = MagicMock()
    instance.id = "k8s-fips-lxd"

    util.configure_lxd_fips_openssl(instance)

    instance.exec.assert_called_once()
    cmd = instance.exec.call_args.args[0]
    assert cmd[:2] == ["sh", "-ec"]
    assert "/snap/core22/current/usr/lib/*/ossl-modules-3/fips.so" in cmd[2]
    assert "libcrypto.so.3" in cmd[2]
    assert "libssl.so.3" in cmd[2]


def test_ensure_fips_instance_noop_when_disabled(monkeypatch):
    monkeypatch.setattr(config, "REQUIRE_FIPS", False)
    instance = MagicMock()

    with (
        patch("test_util.util.verify_fips_enabled") as mock_verify,
        patch("test_util.util.configure_lxd_fips_openssl") as mock_configure,
    ):
        util.ensure_fips_instance(instance)

    mock_verify.assert_not_called()
    mock_configure.assert_not_called()


def test_ensure_fips_instance_configures_lxd_openssl_after_verify(monkeypatch):
    monkeypatch.setattr(config, "REQUIRE_FIPS", True)
    monkeypatch.setattr(config, "SUBSTRATE", "lxd")
    instance = MagicMock()
    events = []

    with (
        patch(
            "test_util.util.verify_fips_enabled",
            side_effect=lambda inst: events.append(("verify", inst)),
        ),
        patch(
            "test_util.util.configure_lxd_fips_openssl",
            side_effect=lambda inst: events.append(("configure", inst)),
        ),
    ):
        util.ensure_fips_instance(instance)

    assert events == [("verify", instance), ("configure", instance)]


def test_ensure_fips_instance_skips_lxd_openssl_on_multipass(monkeypatch):
    monkeypatch.setattr(config, "REQUIRE_FIPS", True)
    monkeypatch.setattr(config, "SUBSTRATE", "multipass")
    instance = MagicMock()

    with (
        patch("test_util.util.verify_fips_enabled") as mock_verify,
        patch("test_util.util.configure_lxd_fips_openssl") as mock_configure,
    ):
        util.ensure_fips_instance(instance)

    mock_verify.assert_called_once_with(instance)
    mock_configure.assert_not_called()


def test_registry_init_ensures_fips_between_preload_and_k8s_setup(monkeypatch):
    from test_util.registry import Registry

    monkeypatch.setattr(config, "MIRROR_LIST", [])
    monkeypatch.setattr(config, "SNAP", "latest/edge/classic")

    instance = MagicMock()
    instance.arch = "amd64"
    harness = MagicMock()
    harness.new_instance.return_value = instance

    events = []
    with (
        patch("test_util.util.stubbornly"),
        patch("test_util.util.get_default_ip", return_value="10.0.0.10"),
        patch(
            "test_util.util.preload_snaps",
            side_effect=lambda inst: events.append(("preload", inst)),
        ),
        patch(
            "test_util.util.ensure_fips_instance",
            side_effect=lambda inst: events.append(("fips", inst)),
        ),
        patch(
            "test_util.util.setup_k8s_snap",
            side_effect=lambda inst, snap: events.append(("setup_k8s", inst, snap)),
        ),
    ):
        Registry(harness)

    assert events == [
        ("preload", instance),
        ("fips", instance),
        ("setup_k8s", instance, "latest/edge/classic"),
    ]
