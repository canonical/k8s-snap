#
# Copyright 2026 Canonical, Ltd.
#
import logging
from typing import List

import pytest
from test_util import harness, tags, util

LOG = logging.getLogger(__name__)

ARGS_FILE = "/var/snap/k8s/common/args/kubelet"
EVICTION_HARD = "memory.available<100Mi,nodefs.available<1Gi,imagefs.available<1Gi"


@pytest.mark.node_count(1)
@pytest.mark.tags(tags.PULL_REQUEST)
def test_kubelet_args_special_characters(instances: List[harness.Instance]):
    """Regression test for GH#3492.

    k8s::common::execute() used to rebuild the service argv by re-parsing
    the whole args file as a bash array literal. An unquoted value
    containing a shell metacharacter (e.g. kubelet's default
    --eviction-hard threshold, which contains '<') made that parsing throw
    a syntax error before the service binary was ever exec'd. A
    shell-quoted value (the format k8sd has also used) must still reach
    argv without the literal quote characters.
    """
    instance = instances[0]

    util.wait_until_k8s_ready(instance, instances)

    instance.exec(
        [
            "bash",
            "-c",
            f"""
            sed -i -E '/^--eviction-hard=/d;/^--protect-kernel-defaults=/d' {ARGS_FILE}
            printf -- '--eviction-hard={EVICTION_HARD}\\n' >> {ARGS_FILE}
            printf -- "--protect-kernel-defaults='true'\\n" >> {ARGS_FILE}
            """,
        ]
    )

    instance.exec(["snap", "restart", "k8s.kubelet"])

    util.stubbornly(retries=10, delay_s=2).on(instance).until(
        lambda p: p.returncode == 0
    ).exec(["systemctl", "is-active", "--quiet", "snap.k8s.kubelet"])

    pid = (
        instance.exec(
            ["systemctl", "show", "snap.k8s.kubelet", "-p", "MainPID", "--value"],
            capture_output=True,
        )
        .stdout.decode()
        .strip()
    )
    assert pid and pid != "0", "kubelet has no main PID; the wrapper likely crashed"

    cmdline = instance.exec(
        ["bash", "-c", f"tr '\\0' '\\n' < /proc/{pid}/cmdline"],
        capture_output=True,
    ).stdout.decode()

    assert f"--eviction-hard={EVICTION_HARD}" in cmdline
    assert "--protect-kernel-defaults=true" in cmdline
    assert "'" not in cmdline, "literal quote characters leaked into kubelet's argv"
