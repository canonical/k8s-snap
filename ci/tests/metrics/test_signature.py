#
# Copyright 2026 Canonical, Ltd.
#
"""Signature extraction and normalisation tests."""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

from metrics.signature import error_lines, extract, fingerprint, normalise  # noqa: E402


class SignatureTest(unittest.TestCase):
    def test_failures_block_extracts_innermost_exception(self) -> None:
        log = """
=== FAILURES ===
Traceback (most recent call last):
  File "/home/runner/work/k8s-snap/k8s-snap/tests/test_service.py", line 40, in wait
    assert_service()
  File "/home/runner/work/k8s-snap/k8s-snap/tests/test_service.py", line 41, in assert_service
    assert False
AssertionError: Service kube-proxy should be active, but it is inactive

The above exception was the direct cause of the following exception:

Traceback (most recent call last):
  File "/home/runner/work/k8s-snap/k8s-snap/tests/test_service.py", line 50, in test_service
    retryer(fn)
tenacity.RetryError: RetryError[<Future at 0xabc state=finished raised AssertionError>]
=== short test summary info ===
FAILED tests/test_service.py::test_service - tenacity.RetryError
"""

        excerpt = extract(log)

        self.assertEqual(excerpt.source, "failures-block")
        self.assertIn(
            "AssertionError: Service kube-proxy should be active", excerpt.text
        )
        self.assertNotIn("tenacity.RetryError", excerpt.text)
        # Two root-cause frames plus the test frame that reached the helper.
        self.assertEqual(excerpt.text.count('File "'), 3)
        self.assertTrue(excerpt.text.splitlines()[0].endswith("in test_service"))

    def test_helper_root_cause_is_anchored_to_the_calling_test(self) -> None:
        def log(test: str) -> str:
            return """
=== FAILURES ===
____ TEST ____
Traceback (most recent call last):
  File "/home/runner/work/k8s-snap/k8s-snap/tests/test_util/util.py", line 133, in _exec
    assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition

The above exception was the direct cause of the following exception:

Traceback (most recent call last):
  File "/home/runner/work/k8s-snap/k8s-snap/tests/test_upgrade.py", line 454, in TEST
    ).exec(
tenacity.RetryError: RetryError[<Future at 0xff6c4b66c830 state=finished>]
____ test_other ____
Traceback (most recent call last):
  File "/home/runner/work/k8s-snap/k8s-snap/tests/test_other.py", line 9, in test_other
    boom()
ValueError: unrelated
""".replace("TEST", test)

        first = fingerprint(log("test_upgrade_inplace"))
        second = fingerprint(log("test_downgrade_rollback"))

        self.assertIn("in test_upgrade_inplace", first.excerpt)
        self.assertNotIn("test_other", first.excerpt)
        self.assertNotEqual(first.signature_id, second.signature_id)

    def test_post_failure_steps_do_not_supply_the_excerpt(self) -> None:
        log = """
##[group]Run make linkcheck
make: *** [Makefile:106: linkcheck] Error 1
Command 'make -f Makefile linkcheck' returned non-zero exit status 2.
##[error]Process completed with exit code 1.
##[group]Run actions/upload-artifact@v4
##[error]No files were found with the provided path
Post job cleanup.
[command]/usr/bin/git version
git version 2.55.0
"""

        excerpt = extract(log)

        self.assertEqual(excerpt.source, "diagnostic-line")
        self.assertEqual(
            excerpt.text,
            "Command 'make -f Makefile linkcheck' returned non-zero exit status 2.",
        )

    def test_retry_wrapper_verdict_falls_through_to_the_tool_error(self) -> None:
        log = """
##[group]Run for attempt in $(seq 1 "${RETRY_MAX_ATTEMPTS}"); do
Reading package lists...
E: Unable to locate package tox
Attempt 1/5 failed, retrying in 5s...
E: Unable to locate package tox
##[error]Failed after 5 attempts
##[error]Process completed with exit code 1.
"""

        excerpt = extract(log)

        self.assertEqual(excerpt.source, "diagnostic-line")
        self.assertEqual(excerpt.text, "E: Unable to locate package tox")

    def test_error_lines_lists_error_shaped_lines_of_a_whole_log(self) -> None:
        log = """
2026-10-15T15:14:45.1Z Attempt 1/40 failed. Error: Failed to meet condition
2026-10-15T15:14:46.1Z AssertionError: Failed to meet condition
2026-10-15T15:14:47.1Z ##[error]Process completed with exit code 1.
2026-10-15T15:14:48.1Z Error: node not ready
"""

        lines = error_lines(log)

        self.assertIn("AssertionError: Failed to meet condition", lines)
        self.assertIn("Error: node not ready", lines)
        self.assertIn("Attempt 1/40 failed. Error: Failed to meet condition", lines)
        self.assertNotIn("##[error]Process completed with exit code 1.", lines)

    def test_ansi_colour_does_not_hide_section_boundaries(self) -> None:
        log = (
            "=== FAILURES ===\n"
            "\x1b[31m\x1b[1m____ test_a ____\x1b[0m\n"
            '  File "/home/runner/work/k8s-snap/k8s-snap/tests/test_a.py", '
            "line 3, in test_a\n"
            "AssertionError: first\n"
            "\x1b[31m\x1b[1m____ test_b ____\x1b[0m\n"
            "AssertionError: second\n"
            "\x1b[36m\x1b[1m=== short test summary info ===\x1b[0m\n"
            "FAILED tests/test_a.py::test_a\n"
        )

        excerpt = extract(log)

        self.assertEqual(excerpt.source, "failures-block")
        self.assertIn("AssertionError: first", excerpt.text)
        self.assertNotIn("\x1b", excerpt.text)

    def test_failed_command_excerpt_carries_the_command_stderr(self) -> None:
        def log(captured: str, header: str = "test_upgrade") -> str:
            block = "ERRORS" if "ERROR at" in header else "FAILURES"
            return (
                """
=== BLOCK ===
____ HEADER ____
Traceback (most recent call last):
  File "/home/runner/work/k8s-snap/k8s-snap/tests/test_upgrade.py", line 9, in test_upgrade
    util.run(cmd)
subprocess.CalledProcessError: Command '['snap', 'refresh', 'k8s']' returned non-zero exit status 1.
""".replace("BLOCK", block).replace("HEADER", header)
                + captured
                + "\n=== short test summary info ===\n"
            )

        def attempt(stderr: str, when: str = "02:41:01") -> str:
            return (
                (
                    "2026-10-13 WHEN DEBUG Execute command snap refresh k8s\n"
                    "2026-10-13 WHEN \x1b[33mWARNING\x1b[0m   rc=1\n"
                    "2026-10-13 WHEN [ WARNING]   stdout=\n"
                    "2026-10-13 WHEN [ WARNING]   stderr=STDERR\n"
                )
                .replace("WHEN", when)
                .replace("STDERR", stderr)
            )

        store = "error: unable to contact snap store"
        harness = log(
            "------ Captured stderr call ------\n"
            "error: stale stderr from an earlier command\n"
            "------ Captured log call ------\n"
            + attempt("WARNING: noise\nmore noise", "02:40:01")
            + "2026-10-13 02:40:30 INFO Attempt 2/3 failed.\n"
            + attempt(f"WARNING: noise\n{store}")
        )
        bare_stderr = log(
            "------ Captured stderr call ------\n"
            "WARNING: There is 1 new warning. See 'snap warnings'.\n"
            f"{store}\n"
            "------ Captured log call ------\n"
            "2026-10-13 02:41:02 INFO nothing logged about stderr"
        )
        hook_failure = log(
            "------ Captured stderr call ------\n"
            'error: cannot perform the following tasks: Run hook "configure"'
        )
        setup_failure = log(
            "------ Captured log setup ------\n" + attempt(store),
            header="ERROR at setup of test_upgrade",
        )

        self.assertTrue(extract(harness).text.endswith(f"\nstderr: {store}"))
        self.assertEqual(
            fingerprint(harness).signature_id, fingerprint(bare_stderr).signature_id
        )
        self.assertEqual(
            fingerprint(harness).signature_id, fingerprint(setup_failure).signature_id
        )
        self.assertNotEqual(
            fingerprint(harness).signature_id, fingerprint(hook_failure).signature_id
        )
        self.assertNotIn("stderr:", extract(log("")).text)

    def test_only_the_last_command_supplies_the_stderr(self) -> None:
        def log(captured: str) -> str:
            return """
=== FAILURES ===
____ test_upgrade ____
  File "/home/runner/work/k8s-snap/k8s-snap/tests/test_upgrade.py", line 9, in test_upgrade
subprocess.CalledProcessError: Command '['snap', 'refresh', 'k8s']' returned non-zero exit status 1.
------ Captured log call ------
2026-10-13 02:40:01 DEBUG Execute command snap refresh k8s
2026-10-13 02:40:01 WARNING   stderr=error: unable to contact snap store
2026-10-13 02:40:30 INFO Attempt 1/3 failed.
2026-10-13 02:41:01 DEBUG Execute command snap refresh k8s
""" + captured + "=== short test summary info ===\n"

        not_diagnostic = log(
            "2026-10-13 02:41:01 WARNING   rc=1\n"
            "2026-10-13 02:41:01 WARNING   stderr=Job for snap.k8s.kubelite.service failed\n"
        )
        not_retried = log("")

        self.assertNotIn("snap store", extract(not_diagnostic).text)
        self.assertNotIn("stderr:", extract(not_diagnostic).text)
        self.assertNotIn("snap store", extract(not_retried).text)

    def test_assertion_failures_do_not_borrow_polled_command_stderr(self) -> None:
        log = """
=== FAILURES ===
____ test_upgrade ____
  File "/home/runner/work/k8s-snap/k8s-snap/tests/test_util/util.py", line 133, in _exec
AssertionError: Failed to meet condition
------ Captured log call ------
2026-10-13 02:40:01 WARNING   stderr=error: the server doesn't have a resource type "upgrade"
=== short test summary info ===
"""

        self.assertNotIn("stderr:", extract(log).text)

    def test_errors_block_precedes_summary_for_fixture_failures(self) -> None:
        log = """
=== ERRORS ===
ERROR at setup of test_smoke
Traceback (most recent call last):
  File "/home/runner/work/k8s-snap/k8s-snap/tests/conftest.py", line 30, in cluster
    bootstrap()
AssertionError: fixture bootstrap failed
=== short test summary info ===
ERROR tests/test_a.py::test_smoke - tenacity.RetryError
ERROR tests/test_b.py::test_smoke - tenacity.RetryError
"""

        excerpt = extract(log)

        self.assertEqual(excerpt.source, "errors-block")
        self.assertIn("AssertionError: fixture bootstrap failed", excerpt.text)
        self.assertNotIn("tests/test_a.py", excerpt.text)

    def test_summary_precedes_informative_error_marker(self) -> None:
        log = """
=== short test summary info ===
FAILED tests/test_smoke.py::test_smoke - AssertionError: bad
##[error]real error
"""

        excerpt = extract(log)

        self.assertEqual(excerpt.source, "summary-line")
        self.assertIn("FAILED tests/test_smoke.py::test_smoke", excerpt.text)

    def test_useless_exit_code_error_marker_falls_through_to_tail(self) -> None:
        log = "context line\n##[error]Process completed with exit code 1."

        excerpt = extract(log)

        self.assertEqual(excerpt.source, "log-tail")
        self.assertIn("context line", excerpt.text)

    def test_normalise_collapses_only_named_variation_and_preserves_exit_code_digits(
        self,
    ) -> None:
        first = normalise(
            "k8s-integration-4711-a3f9 failed from 10.1.2.3 at "
            "2026-09-30T12:08:26Z in /home/runner/work/k8s-snap/k8s-snap/file.py "
            "line 412 after 3 restarts with exit code 1"
        )
        second = normalise(
            "k8s-integration-9999-deadbeef failed from 10.9.8.7 at "
            "2026-10-01T12:08:26Z in /home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/file.py "
            "line 900 after 10 restarts with exit code 2"
        )

        self.assertIn("exit code 1", first)
        self.assertIn("exit code 2", second)
        self.assertNotEqual(first, second)
        self.assertEqual(
            first.replace("exit code 1", "exit code <x>"),
            second.replace("exit code 2", "exit code <x>"),
        )

    def test_causes_behind_generic_tool_verdicts_reach_the_excerpt(self) -> None:
        git = """##[group]Run actions/checkout@v4
##[error]fatal: unable to access 'URL': gnutls_handshake() failed: TLS
##[error]The process '/usr/bin/git' failed with exit code 128
""".replace("URL", "https://github.com/canonical/k8s-snap/")
        pip = """##[group]Run tox -e integration
WARNING: Retrying (Retry(total=0)) after connection broken by 'SSLError(...)': /simple/coverage/
ERROR: Could not find a version that satisfies the requirement coverage==7.2.5 (from versions: none)
ERROR: No matching distribution found for coverage==7.2.5
Could not fetch URL https://pypi.org/simple/coverage/: There was a problem confirming the ssl certificate
##[error]Process completed with exit code 1.
"""

        self.assertIn("gnutls_handshake() failed", extract(git).text)
        self.assertEqual(extract(git).source, "error-marker")
        self.assertTrue(
            extract(pip).text.startswith("Could not fetch URL https://pypi.org/")
        )

    def test_lxd_harness_stderr_repr_supplies_the_cause(self) -> None:
        log = """
=== ERRORS ===
____ ERROR at setup of test_version_upgrades ____
Traceback (most recent call last):
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/conftest.py", line 9, in instances
    h.send_file(instance, src, dst)
subprocess.CalledProcessError: Command '['lxc', 'file', 'push', '/tmp/a', 'i/tmp/a']' returned non-zero exit status 1.
------ Captured log setup ------
2026-10-19 01:08:50 DEBUG Execute command lxc file push /tmp/a i/tmp/a (kwargs={})
2026-10-19 01:08:51 ERROR command {e.cmd} failed
2026-10-19 01:08:51 ERROR   e.returncode=1
2026-10-19 01:08:51 ERROR   e.stdout.decode()='\\rPushing /tmp/a: 100%'
2026-10-19 01:08:51 ERROR   e.stderr.decode()='Error: read unix SOCK: read: connection reset by peer\\n'
=== short test summary info ===
""".replace("SOCK", "@->/proc/self/fd/23/forkfile.sock")
        other_fd = log.replace("/fd/23/", "/fd/31/")

        excerpt = extract(log).text

        self.assertTrue(
            excerpt.endswith(
                "\nstderr: Error: read unix @->/proc/self/fd/23/forkfile.sock: "
                "read: connection reset by peer"
            )
        )
        self.assertEqual(
            fingerprint(log).signature_id, fingerprint(other_fd).signature_id
        )

    def test_normalise_folds_polled_command_output(self) -> None:
        def poll(output: str) -> str:
            return (
                "test_util.util._ConditionNotMetError: Failed to meet condition: "
                f"rc=0 stdout='{output}' stderr=''"
            )

        first = poll('{\\n  "status":"Down",\\n  "downtime":306\\n}\\n')
        second = poll('[{"peer":"10.203.12.54","status":"down","id":1409148232}]\\n')
        unterminated = 'Failed to meet condition: rc=1 stdout=\'{\\n  "items": ['

        self.assertEqual(normalise(first), normalise(second))
        self.assertEqual(
            normalise(first),
            "test_util.util._ConditionNotMetError: Failed to meet condition: "
            "rc=0 stdout=<output> stderr=<output>",
        )
        self.assertNotEqual(normalise(first), normalise(first.replace("rc=0", "rc=1")))
        self.assertEqual(
            normalise(unterminated), "Failed to meet condition: rc=1 stdout=<output>"
        )
        self.assertEqual(
            normalise("stderr: error: unable to contact snap store"),
            "stderr: error: unable to contact snap store",
        )

    def test_normalise_folds_generated_pod_names(self) -> None:
        first = "stderr: error: timed out waiting for the condition on pods/nginx-5d8f7c9b4-q2x7z"
        second = "stderr: error: timed out waiting for the condition on pods/nginx-6c7f8b5d9-k8m2p"
        daemonset = "pod/cilium-x7k2q and pod/cilium-bm4vt"

        self.assertEqual(normalise(first), normalise(second))
        self.assertIn("pods/nginx-<pod>", normalise(first))
        self.assertEqual(normalise(daemonset), "pod/cilium-<pod> and pod/cilium-<pod>")
        self.assertEqual(normalise("k8s-ready-check"), "k8s-ready-check")

    def test_normalise_keeps_the_repo_relative_file_name(self) -> None:
        hosted = normalise(
            '  File "/home/runner/work/k8s-snap/k8s-snap/tests/.tox/lib/python3.12/'
            'site-packages/tenacity/__init__.py", line 382, in __call__'
        )
        self_hosted = normalise(
            '  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/.tox/'
            'lib/python3.10/site-packages/tenacity/__init__.py", line 9, in __call__'
        )

        self.assertEqual(hosted, self_hosted)
        self.assertEqual(
            hosted,
            'File "<workspace>/tests/.tox/lib/python3.<n>/site-packages/tenacity/'
            '__init__.py", line <n>, in __call__',
        )

    def test_fingerprint_scrubs_before_hash_and_store(self) -> None:
        token = "abcdef.0123456789abcdef"
        result = fingerprint(
            "=== short test summary info ===\n"
            f"FAILED tests/test_join.py::test_join - sudo k8s join {token} failed"
        )

        self.assertNotIn(token, result.excerpt)
        self.assertNotIn(token, result.normalised)
        self.assertEqual(result.source, "summary-line")


if __name__ == "__main__":
    unittest.main()
