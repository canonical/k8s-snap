#
# Copyright 2026 Canonical, Ltd.
#
import logging
import subprocess
from unittest.mock import MagicMock, patch

import pytest
from test_util.harness import HarnessError
from test_util.harness.multipass import MultipassHarness


def test_multipass_harness_cloud_init_secrets_redacted(monkeypatch, caplog):
    caplog.set_level(logging.DEBUG, logger="test_util.harness.multipass")
    monkeypatch.setenv("TEST_SECRET_TOKEN", "super-secret-token-12345")
    monkeypatch.setenv("SECOND_SECRET", "second-secret-value-67890")

    template_content = (
        "token: ${TEST_SECRET_TOKEN}\nsecond: $SECOND_SECRET\nplain: unchanged\n"
    )

    harness = MultipassHarness()
    harness.cloud_init = "custom_cloud_init.yaml"

    with (
        patch(
            "test_util.harness.multipass.Path.read_text",
            return_value=template_content,
        ),
        patch("test_util.harness.multipass.run") as mock_run,
        patch("test_util.harness.multipass.stubbornly"),
    ):
        instance = harness.new_instance()

    assert instance is not None
    mock_run.assert_called_once()
    _, kwargs = mock_run.call_args
    assert kwargs.get("sensitive_kwargs") is True
    assert kwargs.get("input") == (
        b"token: super-secret-token-12345\nsecond: second-secret-value-67890\nplain: unchanged\n"
    )

    assert "super-secret-token-12345" not in caplog.text
    assert "second-secret-value-67890" not in caplog.text
    assert "environ({" not in caplog.text
    assert harness.cloud_init in caplog.text


@pytest.mark.parametrize(
    "network_type,expects_ipv6",
    [
        ("IPv4", False),
        ("ipv4", False),
        ("IPv6", True),
        ("ipv6", True),
        ("dualstack", True),
        ("Dualstack", True),
    ],
)
def test_multipass_harness_accepts_case_insensitive_network_types(
    network_type, expects_ipv6
):
    harness = MultipassHarness()
    harness.cloud_init = None
    harness.exec = MagicMock()

    with (
        patch("test_util.harness.multipass.run"),
        patch("test_util.harness.multipass.stubbornly"),
    ):
        instance = harness.new_instance(network_type=network_type)

    assert instance is not None
    if expects_ipv6:
        assert harness.exec.call_count == 4
        harness.exec.assert_any_call(
            instance.id, ["sysctl", "-w", "net.ipv6.conf.all.disable_ipv6=0"]
        )
    else:
        assert not harness.exec.called


def test_multipass_harness_rejects_unsupported_network_type():
    harness = MultipassHarness()
    with pytest.raises(
        HarnessError,
        match=r"^Unknown network type: unsupported; supported types: IPv4, IPv6, dualstack$",
    ):
        harness.new_instance(network_type="unsupported")


def test_multipass_harness_send_file_streams_via_stdin(tmp_path):
    harness = MultipassHarness()
    harness.instances.add("vm-1")
    harness.exec = MagicMock()

    src_file = tmp_path / "snapd.assert"
    src_file.write_bytes(b"assert-bytes")

    captured_payload = []

    def fake_run(cmd, **kwargs):
        assert cmd == ["multipass", "transfer", "-", "vm-1:/tmp/snapd.assert"]
        captured_payload.append(kwargs["stdin"].read())
        return subprocess.CompletedProcess(cmd, 0)

    with patch("test_util.harness.multipass.run", side_effect=fake_run):
        harness.send_file("vm-1", src_file.as_posix(), "/tmp/snapd.assert")

    assert captured_payload == [b"assert-bytes"]
    harness.exec.assert_called_once_with("vm-1", ["mkdir", "-m=0777", "-p", "/tmp"])


def test_multipass_harness_send_file_missing_source_raises_harness_error(tmp_path):
    harness = MultipassHarness()
    harness.instances.add("vm-1")
    harness.exec = MagicMock()

    with pytest.raises(HarnessError, match="multipass file push command failed"):
        harness.send_file("vm-1", (tmp_path / "missing").as_posix(), "/tmp/missing")


def test_multipass_harness_pull_file_streams_via_stdout(tmp_path):
    harness = MultipassHarness()
    harness.instances.add("vm-1")
    dest_file = tmp_path / "inspection_report.tar.gz"

    def fake_run(cmd, **kwargs):
        assert cmd == ["multipass", "transfer", "vm-1:/inspection-report.tar.gz", "-"]
        kwargs["stdout"].write(b"tarball-bytes")
        return subprocess.CompletedProcess(cmd, 0)

    with patch("test_util.harness.multipass.run", side_effect=fake_run):
        harness.pull_file("vm-1", "/inspection-report.tar.gz", dest_file.as_posix())

    assert dest_file.read_bytes() == b"tarball-bytes"


@pytest.mark.parametrize(
    "exc",
    [
        subprocess.CalledProcessError(returncode=2, cmd=["multipass"]),
        OSError("multipass binary missing"),
    ],
)
def test_multipass_harness_pull_file_cleans_up_on_transfer_failure(tmp_path, exc):
    harness = MultipassHarness()
    harness.instances.add("vm-1")
    dest_file = tmp_path / "inspection_report.tar.gz"

    with (
        patch("test_util.harness.multipass.run", side_effect=exc),
        pytest.raises(HarnessError, match="multipass file pull command failed"),
    ):
        harness.pull_file("vm-1", "/inspection-report.tar.gz", dest_file.as_posix())

    assert list(tmp_path.iterdir()) == []


def test_multipass_harness_pull_file_preserves_existing_file_on_transfer_failure(
    tmp_path,
):
    harness = MultipassHarness()
    harness.instances.add("vm-1")
    dest_file = tmp_path / "existing.tar.gz"
    dest_file.write_bytes(b"keep-me")

    with (
        patch(
            "test_util.harness.multipass.run",
            side_effect=subprocess.CalledProcessError(returncode=2, cmd=["multipass"]),
        ),
        pytest.raises(HarnessError, match="multipass file pull command failed"),
    ):
        harness.pull_file("vm-1", "/inspection-report.tar.gz", dest_file.as_posix())

    assert dest_file.read_bytes() == b"keep-me"
    assert list(tmp_path.iterdir()) == [dest_file]


def test_multipass_harness_cloud_init_fails_fast_when_daemon_socket_dead():
    harness = MultipassHarness()
    harness.cloud_init = "custom_cloud_init.yaml"

    exec_calls = []

    def fake_util_run(cmd, **kwargs):
        exec_calls.append(cmd)
        return subprocess.CompletedProcess(
            cmd,
            returncode=2,
            stdout="",
            stderr="exec failed: cannot connect to the multipass socket\n",
        )

    with (
        patch(
            "test_util.harness.multipass.Path.read_text",
            return_value="runcmd: []\n",
        ),
        patch("test_util.harness.multipass.run"),
        patch("test_util.util.run", side_effect=fake_util_run),
        patch("tenacity.nap.time.sleep"),
        pytest.raises(HarnessError, match="multipass daemon unreachable"),
    ):
        harness.new_instance()

    assert len(exec_calls) == 6


def test_multipass_harness_cloud_init_recovers_after_transient_socket_errors():
    harness = MultipassHarness()
    harness.cloud_init = "custom_cloud_init.yaml"

    responses = iter(
        [
            subprocess.CompletedProcess(
                [],
                returncode=2,
                stdout="",
                stderr="exec failed: cannot connect to the multipass socket\n",
            ),
            subprocess.CompletedProcess(
                [],
                returncode=2,
                stdout="",
                stderr="exec failed: ssh connection failed\n",
            ),
            subprocess.CompletedProcess(
                [],
                returncode=0,
                stdout='{"status": "running"}\n',
                stderr="",
            ),
            subprocess.CompletedProcess(
                [],
                returncode=0,
                stdout='{"status": "done"}\n',
                stderr="",
            ),
        ]
    )

    with (
        patch(
            "test_util.harness.multipass.Path.read_text",
            return_value="runcmd: []\n",
        ),
        patch("test_util.harness.multipass.run"),
        patch("test_util.util.run", side_effect=lambda *a, **kw: next(responses)),
        patch("tenacity.nap.time.sleep"),
    ):
        instance = harness.new_instance()

    assert instance.id in harness.instances
    assert next(responses, None) is None


def test_multipass_harness_reboots_after_cloud_init_when_enabled():
    harness = MultipassHarness()
    harness.cloud_init = "custom_cloud_init.yaml"
    harness.reboot_after_cloud_init = True

    events = []

    def fake_restart(instance_id):
        assert instance_id in harness.instances
        events.append(("restart", instance_id))

    def fake_util_run(cmd, **kwargs):
        events.append(("cloud-init", cmd))
        return subprocess.CompletedProcess(
            cmd, returncode=0, stdout='{"status": "done"}\n', stderr=""
        )

    def fake_multipass_run(cmd, **kwargs):
        events.append(("multipass", cmd))
        return subprocess.CompletedProcess(cmd, returncode=0, stdout="", stderr="")

    harness.restart_instance = MagicMock(side_effect=fake_restart)

    with (
        patch(
            "test_util.harness.multipass.Path.read_text",
            return_value="runcmd: []\n",
        ),
        patch("test_util.harness.multipass.run", side_effect=fake_multipass_run),
        patch("test_util.util.run", side_effect=fake_util_run),
        patch("tenacity.nap.time.sleep"),
    ):
        instance = harness.new_instance()

    harness.restart_instance.assert_called_once_with(instance.id)
    assert [e[0] for e in events] == ["multipass", "cloud-init", "restart", "multipass"]
    assert "snap wait system seed.loaded" in events[3][1][-1]


@pytest.mark.parametrize(
    "cloud_init,reboot_enabled",
    [
        ("custom_cloud_init.yaml", False),
        ("", True),
    ],
)
def test_multipass_harness_skips_post_cloud_init_reboot_unless_configured(
    cloud_init, reboot_enabled
):
    harness = MultipassHarness()
    harness.cloud_init = cloud_init
    harness.reboot_after_cloud_init = reboot_enabled
    harness.restart_instance = MagicMock()

    with (
        patch(
            "test_util.harness.multipass.Path.read_text",
            return_value="runcmd: []\n",
        ),
        patch("test_util.harness.multipass.run"),
        patch("test_util.harness.multipass.stubbornly"),
    ):
        harness.new_instance()

    harness.restart_instance.assert_not_called()


def test_multipass_harness_restart_stops_then_starts_instance():
    harness = MultipassHarness()
    harness.instances.add("vm-1")
    cmds = []

    def fake_util_run(cmd, **kwargs):
        cmds.append((cmd, kwargs.get("timeout")))
        return subprocess.CompletedProcess(cmd, returncode=0, stdout="", stderr="")

    with patch("test_util.util.run", side_effect=fake_util_run):
        harness.restart_instance("vm-1")

    assert cmds == [
        (["multipass", "stop", "vm-1"], 300),
        (["multipass", "start", "vm-1"], 300),
    ]


def test_multipass_harness_restart_raises_harness_error_when_stop_fails():
    harness = MultipassHarness()
    harness.instances.add("vm-1")

    with (
        patch(
            "test_util.util.run",
            side_effect=subprocess.CalledProcessError(
                returncode=2, cmd=["multipass", "stop", "vm-1"]
            ),
        ),
        patch("tenacity.nap.time.sleep"),
        pytest.raises(HarnessError, match="failed to restart instance vm-1"),
    ):
        harness.restart_instance("vm-1")
