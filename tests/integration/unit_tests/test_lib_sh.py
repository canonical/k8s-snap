#
# Copyright 2027 Canonical, Ltd.
#
import os
import subprocess
from pathlib import Path

import pytest

LIB_SH = Path(__file__).parents[3] / "k8s" / "lib.sh"


@pytest.fixture
def run_service(tmp_path):
    """Run k8s::common::execute for a service that prints its environment."""
    service = tmp_path / "snap" / "bin" / "service"
    service.parent.mkdir(parents=True)
    service.write_text("#!/bin/bash\nexec env -0\n")
    service.chmod(0o755)
    args = tmp_path / "common" / "args"
    args.mkdir(parents=True)

    def run(**env_files: str) -> dict[str, str]:
        for name, content in env_files.items():
            (args / f"{name}-env").write_text(content)
        result = subprocess.run(
            ["bash", "-c", 'source "$1"; k8s::common::execute service', "-", LIB_SH],
            env={
                "PATH": os.environ["PATH"],
                "SNAP": str(tmp_path / "snap"),
                "SNAP_COMMON": str(tmp_path / "common"),
            },
            capture_output=True,
            text=True,
        )
        assert result.returncode == 0, result.stderr
        return dict(
            line.split("=", 1) for line in result.stdout.split("\0") if "=" in line
        )

    return run


@pytest.mark.parametrize("before, after", [("", "B=1\n"), ("B=1\n", "")])
@pytest.mark.parametrize(
    "line, value",
    [
        ("A=1", "1"),
        ("A=", ""),
        ("A=10.0.0.0/8, 192.168.0.0/16", "10.0.0.0/8, 192.168.0.0/16"),
        ('A="10.0.0.0/8, 192.168.0.0/16"', "10.0.0.0/8, 192.168.0.0/16"),
        ("A='x y'", "x y"),
        ('A=say "hi"', 'say "hi"'),
        ("A=x=y", "x=y"),
        ("A=$HOME", "$HOME"),
        (r"A=a\qb", r"a\qb"),
    ],
)
def test_execute_env_value_does_not_depend_on_line(
    run_service, before, after, line, value
):
    env = run_service(service=f"{before}{line}\n{after}")

    assert env["A"] == value
    assert env["B"] == "1"


def test_execute_skips_comments_and_blank_lines(run_service):
    env = run_service(service="# A=comment\n\n  # A=comment\nA=1\n")

    assert env["A"] == "1"


def test_execute_service_env_overrides_snap_env(run_service):
    env = run_service(snap="A=snap\nB=snap\n", service="A=service\n")

    assert env["A"] == "service"
    assert env["B"] == "snap"
