#
# Copyright 2026 Canonical, Ltd.
#
"""Plain-language descriptions of a failure signature.

Issue titles, issue bodies and the Mattermost digest all describe a failure
in one line ("`k8s status --wait-ready` exited 1: Error: Failed to retrieve
the cluster status."), built from the stored excerpt by the rules below.
"""

from __future__ import annotations

import ast
import re
from typing import Optional, Sequence, Tuple

MAX_HEADLINE_CHARS = 110

CLASS_NAMES = {
    "product.bug": "product bug",
    "test.bug": "test bug",
    "ci.config": "CI config",
    "external.dependency": "external service",
    "infra.runner": "runner problem",
    "infra.provisioning": "provisioning problem",
    "unknown": "unknown",
}
# Where the fix for each class usually belongs, for issue bodies.
FIX_OWNERS = {
    "product.bug": "the product: k8s-snap, k8sd or a bundled component",
    "test.bug": "the test or its harness under `tests/integration`",
}

_CALLED_PROCESS = re.compile(
    r"Command '\[(?P<argv>.*)\]' returned non-zero exit status (?P<rc>-?\d+)"
)
_EXCEPTION = re.compile(
    r"^(?:[A-Za-z_][\w.]*\.)?(?P<name>[A-Za-z_]\w*(?:Error|Exception)|Failed)"
    r"(?::\s*(?P<message>.*))?$"
)
_POLLED_OUTPUT = re.compile(r"\s*\b(?:stdout|stderr)=.*$")


def short_test(nodeid: str) -> str:
    """``tests/test_x.py::test_y[param]`` -> ``test_y[param]``."""

    return nodeid.rsplit("::", 1)[-1] if nodeid else ""


def subject(test_selectors: Sequence[str]) -> str:
    """Name what is failing: one test, or how many tests."""

    tests = sorted({t for t in test_selectors if t})
    if len(tests) == 1:
        return f"`{short_test(tests[0])}`"
    if tests:
        return f"{len(tests)} tests"
    return "a CI job"


def failed_command(excerpt: str) -> Optional[Tuple[str, str]]:
    """Return ``(command, exit status)`` of the last failed subprocess, if any.

    Commands run inside a test instance (``lxc shell ... -- bash -c CMD``) are
    reduced to ``CMD``, which is what a reader recognises.
    """

    matches = list(_CALLED_PROCESS.finditer(excerpt))
    if not matches:
        return None
    match = matches[-1]
    try:
        argv = ast.literal_eval("[" + match.group("argv") + "]")
    except (ValueError, SyntaxError):
        return match.group("argv"), match.group("rc")
    if not isinstance(argv, list) or not all(isinstance(a, str) for a in argv):
        return match.group("argv"), match.group("rc")
    if "-c" in argv and argv.index("-c") + 1 < len(argv):
        command = argv[argv.index("-c") + 1]
    else:
        command = " ".join(argv)
    return command, match.group("rc")


def headline(excerpt: str) -> str:
    """One line saying what went wrong, from a stored excerpt."""

    lines = [line.strip() for line in excerpt.splitlines() if line.strip()]
    if not lines:
        return "no excerpt recorded"
    stderr = next(
        (
            line.removeprefix("stderr: ")
            for line in reversed(lines)
            if line.startswith("stderr: ")
        ),
        None,
    )
    command = failed_command(excerpt)
    if command:
        text = f"`{_clip(command[0], 60)}` exited {command[1]}"
        return _clip(f"{text}: {stderr}" if stderr else text)

    for index in range(len(lines) - 1, -1, -1):
        line = lines[index].removeprefix("##[error]")
        match = _EXCEPTION.match(line)
        if not match:
            continue
        message = _POLLED_OUTPUT.sub("", match.group("message") or "").strip()
        message = message.rstrip(":").strip()
        if message:
            return _clip(message)
        # A bare "AssertionError" says nothing; the assert statement above it does.
        if index and lines[index - 1].startswith("assert "):
            return _clip(f"`{lines[index - 1]}` failed")
        return match.group("name")
    return _clip(lines[-1].removeprefix("##[error]"))


def describe(test_selectors: Sequence[str], excerpt: str) -> str:
    """``subject: headline``, e.g. "`test_x`: `k8s status` exited 1: ..."."""

    return f"{subject(test_selectors)}: {headline(excerpt)}"


def class_name(failure_class: str, count: int = 1) -> str:
    """``product.bug`` -> "product bug", or "product bugs" for a count != 1."""

    name = CLASS_NAMES.get(failure_class, failure_class)
    if count == 1 or name in ("CI config", "unknown"):
        return name
    return name + "s"


def _clip(text: str, limit: int = MAX_HEADLINE_CHARS) -> str:
    text = " ".join(text.split())
    return text if len(text) <= limit else text[: limit - 1].rstrip() + "…"
