#
# Copyright 2026 Canonical, Ltd.
#
import logging
import subprocess

import pytest
from tenacity import RetryError
from test_util import util

FAIL = ["sh", "-c", "echo out-line; echo err-line >&2; exit 3"]


def _records(caplog, prefix):
    return [r.getMessage() for r in caplog.records if r.getMessage().startswith(prefix)]


def test_run_logs_captured_output_of_a_failed_command(caplog):
    with caplog.at_level(logging.WARNING), pytest.raises(subprocess.CalledProcessError):
        util.run(FAIL, capture_output=True, text=True)

    assert _records(caplog, "  rc=") == ["  rc=3"]
    assert _records(caplog, "  stdout=") == ["  stdout=out-line\n"]
    assert _records(caplog, "  stderr=") == ["  stderr=err-line\n"]


def test_run_logs_only_the_exit_code_when_output_was_not_captured(caplog):
    with caplog.at_level(logging.WARNING), pytest.raises(subprocess.CalledProcessError):
        util.run(FAIL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    assert _records(caplog, "  rc=") == ["  rc=3"]
    assert not _records(caplog, "  stdout=")
    assert not _records(caplog, "  stderr=")


def test_run_hides_output_of_sensitive_commands(caplog):
    for flag in ("sensitive_command", "sensitive_kwargs"):
        caplog.clear()
        with caplog.at_level(logging.WARNING), pytest.raises(
            subprocess.CalledProcessError
        ):
            util.run(FAIL, capture_output=True, text=True, **{flag: True})

        assert "out-line" not in caplog.text, flag
        assert "err-line" not in caplog.text, flag
        assert _records(caplog, "  output hidden") == [
            "  output hidden: sensitive command"
        ]


def test_run_does_not_log_successful_commands(caplog):
    with caplog.at_level(logging.WARNING):
        util.run(["sh", "-c", "echo fine"], capture_output=True)

    assert not caplog.records


def test_retried_command_output_is_logged_once_per_attempt(caplog):
    with caplog.at_level(logging.WARNING), pytest.raises(RetryError):
        util.stubbornly(retries=2, delay_s=0).exec(FAIL)

    assert len(_records(caplog, "  stderr=")) == 2
    assert len(_records(caplog, "  rc=")) == 2


def test_retried_sensitive_command_output_stays_hidden(caplog):
    with caplog.at_level(logging.WARNING), pytest.raises(RetryError):
        util.stubbornly(retries=1, delay_s=0).exec(FAIL, sensitive_command=True)

    assert "err-line" not in caplog.text
    assert len(_records(caplog, "  output hidden")) == 1
