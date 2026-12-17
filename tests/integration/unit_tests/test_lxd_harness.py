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


@patch("time.sleep")
@patch("subprocess.run")
def test_lxd_init_preloads_remote_image_into_local_store(mock_run, _mock_sleep):
    def side_effect(cmd, **kwargs):
        if cmd[:3] == ["lxc", "image", "show"]:
            raise subprocess.CalledProcessError(
                returncode=1,
                cmd=cmd,
                output=b"",
                stderr=b'Error: Failed fetching fingerprint "ubuntu-22.04": not found\n',
            )
        return subprocess.CompletedProcess(
            args=cmd, returncode=0, stdout=b"", stderr=b""
        )

    mock_run.side_effect = side_effect

    with patch("test_util.config.LXD_IMAGE", "ubuntu:22.04"):
        harness = LXDHarness()

    show_calls = [
        c for c in mock_run.call_args_list if c.args[0][:3] == ["lxc", "image", "show"]
    ]
    assert show_calls[0].args[0] == ["lxc", "image", "show", "ubuntu-22.04"]
    copy_calls = [
        c for c in mock_run.call_args_list if c.args[0][:3] == ["lxc", "image", "copy"]
    ]
    assert len(copy_calls) == 1
    assert copy_calls[0].args[0] == [
        "lxc",
        "image",
        "copy",
        "ubuntu:22.04",
        "local:",
        "--alias",
        "ubuntu-22.04",
    ]
    assert copy_calls[0].kwargs.get("timeout") == 600
    assert harness.image == "local:ubuntu-22.04"

    instance = harness.new_instance()

    launch_calls = [
        c for c in mock_run.call_args_list if c.args[0][:2] == ["lxc", "launch"]
    ]
    assert launch_calls[-1].args[0][2] == "local:ubuntu-22.04"
    assert instance.id in harness.instances


@patch("time.sleep")
@patch("subprocess.run")
def test_lxd_init_reuses_local_image_alias_without_copying(mock_run, _mock_sleep):
    mock_run.return_value = subprocess.CompletedProcess(
        args=[], returncode=0, stdout=b"", stderr=b""
    )

    with patch("test_util.config.LXD_IMAGE", "ubuntu:22.04"):
        harness = LXDHarness()

    assert harness.image == "local:ubuntu-22.04"
    show_calls = [
        c for c in mock_run.call_args_list if c.args[0][:3] == ["lxc", "image", "show"]
    ]
    assert show_calls[0].args[0] == ["lxc", "image", "show", "ubuntu-22.04"]
    assert show_calls[0].kwargs.get("timeout") == 60
    assert not any(
        c.args[0][:3] == ["lxc", "image", "copy"] for c in mock_run.call_args_list
    )


@patch("time.sleep")
@patch("subprocess.run")
def test_lxd_init_retries_image_copy_on_transient_failure(mock_run, _mock_sleep):
    copy_attempts = 0

    def side_effect(cmd, **kwargs):
        nonlocal copy_attempts
        if cmd[:3] == ["lxc", "image", "show"]:
            raise subprocess.CalledProcessError(
                returncode=1,
                cmd=cmd,
                output=b"",
                stderr=b'Error: Failed fetching fingerprint "ubuntu-22.04": not found\n',
            )
        if cmd[:3] == ["lxc", "image", "copy"]:
            copy_attempts += 1
            if copy_attempts == 1:
                raise subprocess.CalledProcessError(
                    returncode=1, cmd=cmd, output=b"", stderr=b"dns i/o timeout"
                )
        return subprocess.CompletedProcess(
            args=cmd, returncode=0, stdout=b"", stderr=b""
        )

    mock_run.side_effect = side_effect

    with patch("test_util.config.LXD_IMAGE", "ubuntu:22.04"):
        harness = LXDHarness()

    assert copy_attempts == 2
    assert harness.image == "local:ubuntu-22.04"


@patch("time.sleep")
@patch("subprocess.run")
def test_lxd_init_propagates_probe_errors_other_than_not_found(mock_run, _mock_sleep):
    def side_effect(cmd, **kwargs):
        if cmd[:3] == ["lxc", "image", "show"]:
            raise subprocess.CalledProcessError(
                returncode=1, cmd=cmd, output=b"", stderr=b"Error: Permission denied\n"
            )
        return subprocess.CompletedProcess(
            args=cmd, returncode=0, stdout=b"", stderr=b""
        )

    mock_run.side_effect = side_effect

    with patch("test_util.config.LXD_IMAGE", "ubuntu:22.04"):
        with pytest.raises(subprocess.CalledProcessError) as exc_info:
            LXDHarness()

    assert b"Permission denied" in exc_info.value.stderr
    assert not any(
        c.args[0][:3] == ["lxc", "image", "copy"] for c in mock_run.call_args_list
    )


@pytest.mark.parametrize("image", ["22.04", "local:22.04"])
@patch("time.sleep")
@patch("subprocess.run")
def test_lxd_init_keeps_local_image_reference_as_is(mock_run, _mock_sleep, image):
    mock_run.return_value = subprocess.CompletedProcess(
        args=[], returncode=0, stdout=b"", stderr=b""
    )

    with patch("test_util.config.LXD_IMAGE", image):
        harness = LXDHarness()

    assert harness.image == image
    assert not any(
        c.args[0][:3] in (["lxc", "image", "copy"], ["lxc", "image", "show"])
        for c in mock_run.call_args_list
    )

    harness.new_instance()
    launch_calls = [
        c for c in mock_run.call_args_list if c.args[0][:2] == ["lxc", "launch"]
    ]
    assert launch_calls[0].args[0][2] == image
