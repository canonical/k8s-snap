#
# Copyright 2026 Canonical, Ltd.
#
import inspect
import logging
import subprocess
from types import SimpleNamespace
from unittest.mock import MagicMock, patch

import conftest
import pytest
from _pytest.outcomes import Failed
from tenacity import RetryError
from test_util import config, util


def _proc(args, returncode=0, stdout="", stderr=""):
    return subprocess.CompletedProcess(
        args=args, returncode=returncode, stdout=stdout, stderr=stderr
    )


def test_is_k8s_snap_installed_true_and_false():
    instance = MagicMock()
    instance.exec.side_effect = [
        _proc(
            ["snap", "list", config.SNAP_NAME],
            returncode=0,
            stdout=b"Name  Version\n",
        ),
        _proc(
            ["snap", "list", config.SNAP_NAME],
            returncode=1,
            stdout=None,
            stderr=b"error: no matching snaps installed\n",
        ),
    ]

    assert util.is_k8s_snap_installed(instance) is True
    assert util.is_k8s_snap_installed(instance) is False
    assert all("text" not in c.kwargs for c in instance.exec.call_args_list)


def test_is_k8s_snap_installed_raises_on_snapd_error():
    instance = MagicMock()
    instance.exec.return_value = _proc(
        ["snap", "list", config.SNAP_NAME],
        returncode=1,
        stderr="error: cannot communicate with server\n",
    )

    with pytest.raises(subprocess.CalledProcessError):
        util.is_k8s_snap_installed(instance)


def test_check_no_core_dumps_passes_when_empty_none_or_missing_dir():
    instance = MagicMock(id="node-0")
    instance.exec.side_effect = [
        _proc(["find"], returncode=0, stdout=None),
        _proc(["find"], returncode=0, stdout=b"\n"),
        _proc(
            ["find"],
            returncode=1,
            stderr=b"find: '/var/crash': No such file or directory\n",
        ),
    ]

    util.check_no_core_dumps(instance)
    util.check_no_core_dumps(instance)
    util.check_no_core_dumps(instance)
    assert all("text" not in c.kwargs for c in instance.exec.call_args_list)


def test_check_no_core_dumps_ignores_baseline_and_raises_on_new_files():
    instance = MagicMock(id="node-0")
    instance.exec.side_effect = [
        _proc(["find"], returncode=0, stdout=b"/var/crash/preexisting.crash\n"),
        _proc(
            ["find"],
            returncode=0,
            stdout=b"/var/crash/preexisting.crash\n/var/crash/core.kubelet.1234\n",
        ),
    ]

    util.check_no_core_dumps(instance, ignore=["/var/crash/preexisting.crash"])
    with pytest.raises(AssertionError, match="node-0.*core.kubelet.1234"):
        util.check_no_core_dumps(instance, ignore=["/var/crash/preexisting.crash"])


@patch("test_util.util.time.sleep")
def test_check_no_service_restarts_after_stabilization_stable(mock_sleep):
    events = []
    counts = iter([0, 0])
    instance = MagicMock()

    def _exec(cmd, **_kwargs):
        events.append("sample")
        return _proc(cmd, stdout=f"NRestarts={next(counts)}\n")

    mock_sleep.side_effect = lambda s: events.append(("sleep", s))
    instance.exec.side_effect = _exec

    util.check_no_service_restarts_after_stabilization(
        instance, services=["kubelet"], retries=3, delay_s=2
    )

    assert events == ["sample", ("sleep", 2), "sample"]


@patch("test_util.util.time.sleep")
def test_check_no_service_restarts_after_stabilization_single_transient_restart(
    mock_sleep,
):
    instance = MagicMock()
    instance.exec.side_effect = [
        _proc(["systemctl"], stdout="NRestarts=1\n"),
        _proc(["systemctl"], stdout="NRestarts=2\n"),
        _proc(["systemctl"], stdout="NRestarts=2\n"),
    ]

    util.check_no_service_restarts_after_stabilization(
        instance, services=["kubelet"], retries=3, delay_s=2
    )

    assert instance.exec.call_count == 3
    assert [c.args[0] for c in mock_sleep.call_args_list if c.args[0] > 0] == [2, 2]


@patch("test_util.util.time.sleep")
def test_check_no_service_restarts_after_stabilization_continuous_crash_loop(
    mock_sleep,
):
    instance = MagicMock()
    instance.exec.side_effect = [
        _proc(["systemctl"], stdout="NRestarts=0\n"),
        _proc(["systemctl"], stdout="NRestarts=1\n"),
        _proc(["systemctl"], stdout="NRestarts=2\n"),
        _proc(["systemctl"], stdout="NRestarts=3\n"),
    ]

    with pytest.raises(
        AssertionError, match=r"crash-loop suspected.*kubelet \(2 -> 3\)"
    ):
        util.check_no_service_restarts_after_stabilization(
            instance, services=["kubelet"], retries=3, delay_s=2
        )

    assert [c.args[0] for c in mock_sleep.call_args_list if c.args[0] > 0] == [2, 2, 2]


@patch("test_util.util.time.sleep")
def test_remove_k8s_snap_checks_cni_netns_on_classic(mock_sleep, monkeypatch):
    monkeypatch.setattr(config, "FLAVOR", "classic")
    instance = MagicMock(id="node-classic")
    instance.exec.side_effect = [
        _proc(["snap", "remove", config.SNAP_NAME, "--purge"], stdout=b""),
        _proc(["ps", "-fea"], stdout=b"UID PID PPID CMD\n"),
        _proc(["mount"], stdout=b"/dev/sda1 on / type ext4\n"),
        _proc(["ip", "netns", "list"], stdout=b"cni-12345 (id: 0)\n"),
        _proc(["ip", "netns", "list"], stdout=b""),
    ]

    util.remove_k8s_snap(instance, retries=2)

    cmds = [call.args[0] for call in instance.exec.call_args_list]
    assert cmds.count(["ip", "netns", "list"]) == 2


@patch("test_util.util.time.sleep")
def test_remove_k8s_snap_fails_when_classic_cni_netns_lingers(mock_sleep, monkeypatch):
    monkeypatch.setattr(config, "FLAVOR", "classic")
    instance = MagicMock(id="node-classic")

    def _exec(cmd, **_kwargs):
        if cmd == ["ip", "netns", "list"]:
            return _proc(cmd, stdout=b"cni-leaked\n")
        return _proc(cmd, stdout=b"")

    instance.exec.side_effect = _exec

    with pytest.raises(RetryError):
        util.remove_k8s_snap(instance, retries=2)


def test_remove_k8s_snap_skips_cni_netns_on_strict(monkeypatch):
    monkeypatch.setattr(config, "FLAVOR", "strict")
    instance = MagicMock(id="node-strict")
    instance.exec.side_effect = [
        _proc(["snap", "remove", config.SNAP_NAME, "--purge"], stdout=b""),
        _proc(["ps", "-fea"], stdout=b"UID PID PPID CMD\n"),
        _proc(["mount"], stdout=b"/dev/sda1 on / type ext4\n"),
    ]

    util.remove_k8s_snap(instance, retries=2)

    cmds = [call.args[0] for call in instance.exec.call_args_list]
    assert ["ip", "netns", "list"] not in cmds


def test_registry_fixture_skips_bare_metal_with_distinct_log(monkeypatch, caplog):
    monkeypatch.setattr(config, "USE_LOCAL_MIRROR", True)
    monkeypatch.setattr(config, "SUBSTRATE", "bare_metal")
    caplog.set_level(logging.INFO, logger=conftest.__name__)

    with patch.object(conftest, "Registry") as mock_registry_cls:
        gen = inspect.unwrap(conftest.registry)(MagicMock())
        assert next(gen) is None
        mock_registry_cls.assert_not_called()

    assert "Local registry mirror skipped on bare metal substrate" in caplog.text


def test_registry_fixture_logs_disabled_when_mirror_off(monkeypatch, caplog):
    monkeypatch.setattr(config, "USE_LOCAL_MIRROR", False)
    monkeypatch.setattr(config, "SUBSTRATE", "bare_metal")
    caplog.set_level(logging.INFO, logger=conftest.__name__)

    gen = inspect.unwrap(conftest.registry)(MagicMock())
    assert next(gen) is None

    assert "Local registry mirror disabled!" in caplog.text


def test_instances_teardown_cleans_up_before_failing_on_invariant(monkeypatch):
    monkeypatch.setattr(config, "SKIP_CLEANUP", False)
    monkeypatch.setattr(config, "INSPECTION_REPORTS_DIR", None)
    monkeypatch.setattr(config, "USE_LOCAL_MIRROR", False)

    inst = MagicMock(id="node-0")
    h = MagicMock()
    h.new_instance.return_value = inst
    h.instances = {"node-0": inst}

    request = SimpleNamespace(
        node=SimpleNamespace(
            rep_call=SimpleNamespace(passed=True),
            get_closest_marker=lambda _name: None,
        )
    )

    with (
        patch.object(util, "preload_snaps"),
        patch.object(util, "is_k8s_snap_installed", return_value=True),
        patch.object(
            util,
            "check_service_logs_for_panics",
            side_effect=AssertionError("panic in k8sd"),
        ),
        patch.object(util, "remove_k8s_snap") as mock_remove,
    ):
        gen = inspect.unwrap(conftest.instances)(
            h=h,
            registry=None,
            node_count=1,
            disable_k8s_bootstrapping=True,
            required_ports=[],
            no_setup=True,
            containerd_cfgdir="/etc/containerd",
            bootstrap_config=None,
            request=request,
            network_type="IPv4",
        )
        assert next(gen) == [inst]
        with pytest.raises(Failed, match="panic in k8sd"):
            next(gen)

    mock_remove.assert_called_once_with(inst, retries=10)
    inst.delete.assert_called_once()


def test_instances_teardown_cleans_up_when_snap_probe_raises(monkeypatch):
    monkeypatch.setattr(config, "SKIP_CLEANUP", False)
    monkeypatch.setattr(config, "INSPECTION_REPORTS_DIR", None)
    monkeypatch.setattr(config, "USE_LOCAL_MIRROR", False)

    inst = MagicMock(id="node-0")
    h = MagicMock()
    h.new_instance.return_value = inst
    h.instances = {"node-0": inst}

    request = SimpleNamespace(
        node=SimpleNamespace(
            rep_call=SimpleNamespace(passed=True),
            get_closest_marker=lambda _name: None,
        )
    )

    with (
        patch.object(util, "preload_snaps"),
        patch.object(
            util,
            "is_k8s_snap_installed",
            side_effect=RuntimeError("ssh transport failed"),
        ),
        patch.object(util, "remove_k8s_snap"),
    ):
        gen = inspect.unwrap(conftest.instances)(
            h=h,
            registry=None,
            node_count=1,
            disable_k8s_bootstrapping=True,
            required_ports=[],
            no_setup=True,
            containerd_cfgdir="/etc/containerd",
            bootstrap_config=None,
            request=request,
            network_type="IPv4",
        )
        assert next(gen) == [inst]
        with pytest.raises(Failed, match="ssh transport failed"):
            next(gen)

    inst.delete.assert_called_once()


def test_instances_teardown_enforces_invariants_when_skip_cleanup_enabled(monkeypatch):
    monkeypatch.setattr(config, "SKIP_CLEANUP", True)
    monkeypatch.setattr(config, "INSPECTION_REPORTS_DIR", None)
    monkeypatch.setattr(config, "USE_LOCAL_MIRROR", False)

    inst = MagicMock(id="node-0")
    h = MagicMock()
    h.new_instance.return_value = inst
    h.instances = {"node-0": inst}

    request = SimpleNamespace(
        node=SimpleNamespace(
            rep_call=SimpleNamespace(passed=True),
            get_closest_marker=lambda _name: None,
        )
    )

    with (
        patch.object(util, "preload_snaps"),
        patch.object(util, "is_k8s_snap_installed", return_value=True),
        patch.object(
            util,
            "check_no_core_dumps",
            side_effect=AssertionError("core dump found"),
        ),
        patch.object(util, "check_service_logs_for_panics"),
    ):
        gen = inspect.unwrap(conftest.instances)(
            h=h,
            registry=None,
            node_count=1,
            disable_k8s_bootstrapping=True,
            required_ports=[],
            no_setup=True,
            containerd_cfgdir="/etc/containerd",
            bootstrap_config=None,
            request=request,
            network_type="IPv4",
        )
        assert next(gen) == [inst]
        with pytest.raises(Failed, match="core dump found"):
            next(gen)

    inst.delete.assert_not_called()


def test_check_service_logs_for_panics_uses_snap_name_and_since(monkeypatch):
    monkeypatch.setattr(config, "SNAP_NAME", "k8s-custom")
    instance = MagicMock()
    instance.exec.side_effect = [
        _proc(
            ["snap", "services", "k8s-custom"],
            stdout=b"Service             Startup  Current  Notes\nk8s-custom.kubelet  enabled  active   -\n",
        ),
        _proc(["journalctl"], stdout=b"-- No entries --\n"),
    ]

    util.check_service_logs_for_panics(instance, since="2026-12-02 19:00:00.000000 UTC")

    journal_cmd = instance.exec.call_args_list[1].args[0]
    assert "snap.k8s-custom.kubelet" in journal_cmd
    assert journal_cmd[-2:] == ["--since", "2026-12-02 19:00:00.000000 UTC"]


def test_instances_bare_metal_passes_baseline_to_invariants(monkeypatch):
    monkeypatch.setattr(config, "SUBSTRATE", "bare_metal")
    monkeypatch.setattr(config, "SKIP_CLEANUP", False)
    monkeypatch.setattr(config, "INSPECTION_REPORTS_DIR", None)
    monkeypatch.setattr(config, "USE_LOCAL_MIRROR", False)

    inst = MagicMock(id="bare-metal-localhost")
    h = MagicMock()
    h.new_instance.return_value = inst
    h.instances = {"bare-metal-localhost": inst}

    request = SimpleNamespace(
        node=SimpleNamespace(
            rep_call=SimpleNamespace(passed=True),
            get_closest_marker=lambda _name: None,
        )
    )

    with (
        patch.object(util, "preload_snaps"),
        patch.object(
            util,
            "get_instance_utc_timestamp",
            return_value="2026-12-02 19:00:00.000000 UTC",
        ),
        patch.object(util, "list_core_dumps", return_value=["/var/crash/old.crash"]),
        patch.object(util, "is_k8s_snap_installed", return_value=True),
        patch.object(util, "check_service_logs_for_panics") as mock_panics,
        patch.object(util, "check_no_core_dumps") as mock_dumps,
        patch.object(util, "check_no_service_restarts_after_stabilization"),
        patch.object(util, "remove_k8s_snap"),
    ):
        gen = inspect.unwrap(conftest.instances)(
            h=h,
            registry=None,
            node_count=1,
            disable_k8s_bootstrapping=True,
            required_ports=[],
            no_setup=True,
            containerd_cfgdir="/etc/containerd",
            bootstrap_config=None,
            request=request,
            network_type="IPv4",
        )
        assert next(gen) == [inst]
        with pytest.raises(StopIteration):
            next(gen)

    mock_panics.assert_called_once_with(inst, since="2026-12-02 19:00:00.000000 UTC")
    mock_dumps.assert_called_once_with(inst, ignore=["/var/crash/old.crash"])
