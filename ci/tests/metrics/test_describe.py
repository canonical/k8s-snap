#
# Copyright 2026 Canonical, Ltd.
#
"""Plain-language failure description tests, on real excerpt shapes."""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

from metrics.describe import (  # noqa: E402
    class_name,
    describe,
    failed_command,
    headline,
)

FRAME = 'File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/t.py", line 9, in test_x'


class DescribeTest(unittest.TestCase):
    def test_failed_command_in_an_instance_names_the_inner_command(self) -> None:
        excerpt = "\n".join(
            [
                FRAME,
                "subprocess.CalledProcessError: Command '['lxc', 'shell', 'i-1', '--', "
                "'bash', '-c', 'k8s status --wait-ready']' returned non-zero exit status 1.",
                "stderr: Error: Failed to retrieve the cluster status.",
            ]
        )

        self.assertEqual(failed_command(excerpt), ("k8s status --wait-ready", "1"))
        self.assertEqual(
            headline(excerpt),
            "`k8s status --wait-ready` exited 1: Error: Failed to retrieve the "
            "cluster status.",
        )

    def test_exception_messages_and_bare_asserts(self) -> None:
        cases = {
            "AssertionError: Panic/segfault traces found in service logs:": (
                "Panic/segfault traces found in service logs"
            ),
            "test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 "
            "stdout='{\"items\": []}' stderr=''": "Failed to meet condition: rc=0",
            "    assert is_node_ready(control_node, node_name)\nAssertionError": (
                "`assert is_node_ready(control_node, node_name)` failed"
            ),
            "##[error]fatal: unable to access 'https://github.com/x/': TLS": (
                "fatal: unable to access 'https://github.com/x/': TLS"
            ),
            "E: Unable to locate package tox": "E: Unable to locate package tox",
        }
        for excerpt, expected in cases.items():
            with self.subTest(excerpt=excerpt):
                self.assertEqual(headline(FRAME + "\n" + excerpt), expected)

    def test_subject_names_one_test_or_counts_them(self) -> None:
        excerpt = "AssertionError: boom"

        self.assertEqual(
            describe(["tests/t.py::test_a[x,y]"], excerpt), "`test_a[x,y]`: boom"
        )
        self.assertEqual(
            describe(["tests/t.py::a", "tests/t.py::b"], excerpt), "2 tests: boom"
        )
        self.assertEqual(describe([], excerpt), "a CI job: boom")

    def test_class_names_pluralise_for_counts(self) -> None:
        self.assertEqual(class_name("test.bug", 34), "test bugs")
        self.assertEqual(class_name("product.bug", 1), "product bug")
        self.assertEqual(class_name("ci.config", 5), "CI config")
        self.assertEqual(class_name("unknown", 8), "unknown")

    def test_long_headlines_are_clipped(self) -> None:
        text = headline("AssertionError: " + "x" * 300)

        self.assertEqual(len(text), 110)
        self.assertTrue(text.endswith("…"))


if __name__ == "__main__":
    unittest.main()
