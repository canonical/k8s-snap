#
# Copyright 2026 Canonical, Ltd.
#
import subprocess
from unittest.mock import patch

import pytest
from test_util.harness import HarnessError
from test_util.harness.lxd import LXDHarness


@patch("time.sleep")
@patch("subprocess.run")
def test_lxd_launch_timeout_retries_after_force_delete(mock_run, _mock_sleep):
    mock_run.return_value = subprocess.CompletedProcess(
        args=[], returncode=0, stdout=b"", stderr=b""
    )
    harness = LXDHarness()
    mock_run.reset_mock()

    launch_attempts = 0

    def side_effect(cmd, **kwargs):
        nonlocal launch_attempts
        if cmd[:2] == ["lxc", "launch"]:
            launch_attempts += 1
            if launch_attempts == 1:
                raise subprocess.TimeoutExpired(cmd=cmd, timeout=kwargs["timeout"])
        return subprocess.CompletedProcess(
            args=cmd, returncode=0, stdout=b"", stderr=b""
        )

    mock_run.side_effect = side_effect

    instance = harness.new_instance()

    assert instance.id in harness.instances
    calls = mock_run.call_args_list
    launch_calls = [c for c in calls if c.args[0][:2] == ["lxc", "launch"]]
    assert len(launch_calls) == 2
    assert [c.kwargs.get("timeout") for c in launch_calls] == [600, 600]

    lifecycle_cmds = [
        c.args[0][:2]
        for c in calls
        if c.args[0][:2] in (["lxc", "launch"], ["lxc", "rm"])
    ]
    assert lifecycle_cmds == [["lxc", "launch"], ["lxc", "rm"], ["lxc", "launch"]]

    rm_call = next(c for c in calls if c.args[0][:2] == ["lxc", "rm"])
    assert rm_call.args[0] == ["lxc", "rm", instance.id, "--force"]


@patch("time.sleep")
@patch("subprocess.run")
def test_lxd_launch_timeout_ignores_not_found_on_delete(mock_run, _mock_sleep):
    mock_run.return_value = subprocess.CompletedProcess(
        args=[], returncode=0, stdout=b"", stderr=b""
    )
    harness = LXDHarness()
    mock_run.reset_mock()

    launch_attempts = 0
    rm_attempts = 0

    def side_effect(cmd, **kwargs):
        nonlocal launch_attempts, rm_attempts
        if cmd[:2] == ["lxc", "launch"]:
            launch_attempts += 1
            if launch_attempts == 1:
                raise subprocess.TimeoutExpired(cmd=cmd, timeout=600)
        if cmd[:2] == ["lxc", "rm"]:
            rm_attempts += 1
            raise subprocess.CalledProcessError(
                returncode=1,
                cmd=cmd,
                output=b"",
                stderr=b"Error: Instance not found\n",
            )
        return subprocess.CompletedProcess(
            args=cmd, returncode=0, stdout=b"", stderr=b""
        )

    mock_run.side_effect = side_effect

    instance = harness.new_instance()

    assert instance.id in harness.instances
    assert launch_attempts == 2
    assert rm_attempts == 1


@patch("time.sleep")
@patch("subprocess.run")
def test_lxd_launch_all_attempts_timeout_propagates_last_error(mock_run, _mock_sleep):
    mock_run.return_value = subprocess.CompletedProcess(
        args=[], returncode=0, stdout=b"", stderr=b""
    )
    harness = LXDHarness()
    mock_run.reset_mock()

    errors = [
        subprocess.TimeoutExpired(cmd=["lxc", "launch"], timeout=600),
        subprocess.TimeoutExpired(cmd=["lxc", "launch"], timeout=600),
        subprocess.TimeoutExpired(cmd=["lxc", "launch"], timeout=600),
    ]
    launch_attempts = 0

    def side_effect(cmd, **kwargs):
        nonlocal launch_attempts
        if cmd[:2] == ["lxc", "launch"]:
            err = errors[launch_attempts]
            launch_attempts += 1
            raise err
        return subprocess.CompletedProcess(args=cmd, returncode=0, stdout="", stderr="")

    mock_run.side_effect = side_effect

    with pytest.raises(subprocess.TimeoutExpired) as exc_info:
        harness.new_instance()

    assert exc_info.value is errors[-1]
    assert harness.instances == set()

    calls = mock_run.call_args_list
    launch_calls = [c for c in calls if c.args[0][:2] == ["lxc", "launch"]]
    assert len(launch_calls) == 3
    assert [c.kwargs.get("timeout") for c in launch_calls] == [600, 600, 600]

    lifecycle_cmds = [c.args[0][:2] for c in calls]
    assert lifecycle_cmds == [
        ["lxc", "launch"],
        ["lxc", "rm"],
        ["lxc", "launch"],
        ["lxc", "rm"],
        ["lxc", "launch"],
        ["lxc", "rm"],
    ]


@patch("time.sleep")
@patch("subprocess.run")
def test_lxd_launch_delete_unexpected_error_raises_harness_error(mock_run, _mock_sleep):
    mock_run.return_value = subprocess.CompletedProcess(
        args=[], returncode=0, stdout=b"", stderr=b""
    )
    harness = LXDHarness()
    mock_run.reset_mock()

    def side_effect(cmd, **kwargs):
        if cmd[:2] == ["lxc", "launch"]:
            raise subprocess.TimeoutExpired(cmd=cmd, timeout=600)
        if cmd[:2] == ["lxc", "rm"]:
            raise subprocess.CalledProcessError(
                returncode=1,
                cmd=cmd,
                output="",
                stderr="Error: Permission denied\n",
            )
        return subprocess.CompletedProcess(
            args=cmd, returncode=0, stdout=b"", stderr=b""
        )

    mock_run.side_effect = side_effect

    with pytest.raises(HarnessError):
        harness.new_instance()


@patch("time.sleep")
@patch("subprocess.run")
def test_lxd_launch_delete_timeout_aborts_retry(mock_run, _mock_sleep):
    mock_run.return_value = subprocess.CompletedProcess(
        args=[], returncode=0, stdout=b"", stderr=b""
    )
    harness = LXDHarness()
    mock_run.reset_mock()

    rm_timeout = subprocess.TimeoutExpired(cmd=["lxc", "rm"], timeout=300)

    def side_effect(cmd, **kwargs):
        if cmd[:2] == ["lxc", "launch"]:
            raise subprocess.TimeoutExpired(cmd=cmd, timeout=600)
        if cmd[:2] == ["lxc", "rm"]:
            raise rm_timeout
        return subprocess.CompletedProcess(
            args=cmd, returncode=0, stdout=b"", stderr=b""
        )

    mock_run.side_effect = side_effect

    with pytest.raises(subprocess.TimeoutExpired) as exc_info:
        harness.new_instance()

    assert exc_info.value is rm_timeout
    lifecycle_cmds = [c.args[0][:2] for c in mock_run.call_args_list]
    assert lifecycle_cmds == [["lxc", "launch"], ["lxc", "rm"]]
