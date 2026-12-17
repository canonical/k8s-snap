#
# Copyright 2026 Canonical, Ltd.
#

import argparse
import io
import json
import os
import tempfile
import unittest
from email.message import Message
from unittest import mock
from urllib.error import HTTPError
from urllib.request import Request

from cmds import nightly


def _http_error(code: int, headers: dict = None) -> HTTPError:
    hdrs = Message()
    for key, value in (headers or {}).items():
        hdrs[key] = value
    return HTTPError("https://api.github.com", code, "err", hdrs, None)


def _job(
    name: str,
    status: str = "completed",
    conclusion: str = "success",
    run_attempt: int = 1,
    job_id: int = 1,
    runner_name: str = "runner-1",
    head_sha: str = "abc",
    html_url: str = "https://github.com/canonical/k8s-snap/actions/runs/1/job/1",
) -> dict:
    return {
        "id": job_id,
        "name": name,
        "status": status,
        "conclusion": conclusion,
        "run_attempt": run_attempt,
        "runner_name": runner_name,
        "head_sha": head_sha,
        "html_url": html_url,
    }


class RetryAndRedirectTests(unittest.TestCase):
    @mock.patch("cmds.nightly.time.sleep")
    def test_retries_transient_http_errors_and_honors_retry_after(self, sleep):
        calls = {"n": 0}

        def flaky():
            calls["n"] += 1
            if calls["n"] == 1:
                raise _http_error(502)
            if calls["n"] == 2:
                raise _http_error(429, {"Retry-After": "12"})
            if calls["n"] == 3:
                raise _http_error(403, {"Retry-After": "15"})
            return "ok"

        self.assertEqual(nightly._with_retries(flaky, "op", attempts=4), "ok")
        self.assertEqual(calls["n"], 4)
        self.assertEqual(
            [c.args[0] for c in sleep.call_args_list],
            [2, 12, 15],
        )

    @mock.patch("cmds.nightly.time.sleep")
    def test_caps_large_retry_after(self, sleep):
        calls = {"n": 0}

        def flaky():
            calls["n"] += 1
            if calls["n"] == 1:
                raise _http_error(429, {"Retry-After": "999"})
            return "ok"

        self.assertEqual(nightly._with_retries(flaky, "op", attempts=2), "ok")
        sleep.assert_called_once_with(nightly._MAX_RETRY_AFTER_SECONDS)

    @mock.patch("cmds.nightly.time.sleep")
    def test_fails_fast_on_403_without_retry_after(self, sleep):
        def forbidden():
            raise _http_error(403)

        with self.assertRaises(RuntimeError):
            nightly._with_retries(forbidden, "op", attempts=3)
        sleep.assert_not_called()

    def test_redirect_handler_blocks_cross_origin_and_downgrade(self):
        handler = nightly._GithubRedirectHandler()
        req = Request("https://api.github.com/repos/canonical/k8s-snap/actions/runs/1")

        with self.assertRaises(RuntimeError):
            handler.redirect_request(
                req, None, 302, "Found", {}, "https://evil.example/steal"
            )
        with self.assertRaises(RuntimeError):
            handler.redirect_request(
                req, None, 302, "Found", {}, "http://api.github.com/downgrade"
            )

        redirected = handler.redirect_request(
            req,
            None,
            302,
            "Found",
            {},
            "https://api.github.com/repos/canonical/k8s-snap/actions/runs/2",
        )
        self.assertEqual(
            redirected.full_url,
            "https://api.github.com/repos/canonical/k8s-snap/actions/runs/2",
        )


class ListRunJobsTests(unittest.TestCase):
    def test_paginates_with_latest_filter_and_deduplicates_across_pages(self):
        pages = [
            {
                "total_count": 3,
                "jobs": [
                    _job(
                        "Integration (ubuntu:24.04, amd64, latest/edge) / a", job_id=1
                    ),
                    _job(
                        "Integration (ubuntu:24.04, amd64, latest/edge) / b", job_id=2
                    ),
                ],
            },
            {
                "total_count": 3,
                "jobs": [
                    _job(
                        "Integration (ubuntu:24.04, amd64, latest/edge) / b", job_id=2
                    ),
                    _job(
                        "Integration (ubuntu:24.04, amd64, latest/edge) / c", job_id=3
                    ),
                ],
            },
        ]
        seen_urls = []

        def fake_get_json(url, headers):
            seen_urls.append(url)
            return pages[len(seen_urls) - 1]

        with mock.patch("cmds.nightly._get_json", side_effect=fake_get_json):
            jobs = nightly.list_run_jobs(
                "https://api.github.com", "canonical/k8s-snap", "42", "tok"
            )

        self.assertEqual([j["id"] for j in jobs], [1, 2, 3])
        self.assertIn("filter=latest", seen_urls[0])
        self.assertIn("page=1", seen_urls[0])
        self.assertIn("page=2", seen_urls[1])

    def test_rejects_non_https_api_url(self):
        with self.assertRaises(RuntimeError):
            nightly.list_run_jobs(
                "http://api.github.com", "canonical/k8s-snap", "42", "tok"
            )

    def test_aborts_when_pagination_exceeds_max_pages(self):
        counter = {"id": 0}

        def endless_page(_url, _headers):
            counter["id"] += 1
            return {
                "total_count": 999999,
                "jobs": [_job("other", job_id=counter["id"])],
            }

        with mock.patch("cmds.nightly._get_json", side_effect=endless_page):
            with self.assertRaisesRegex(RuntimeError, "Exceeded 100 job pages"):
                nightly.list_run_jobs(
                    "https://api.github.com", "canonical/k8s-snap", "42", "tok"
                )


class CollectJobResultsTests(unittest.TestCase):
    def test_parses_standard_parameterized_and_ignores_placeholders(self):
        jobs = [
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge)"
                " / tests/test_smoke.py::test_smoke",
                job_id=1,
                conclusion="success",
            ),
            _job(
                "Integration (ubuntu:24.04, arm64, latest/edge)"
                " / tests/test_az.py::test_az[k8s-dqlite-True]",
                job_id=2,
                conclusion="failure",
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge)"
                " / Prepare Environment",
                job_id=3,
                conclusion="success",
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / run-tests",
                job_id=4,
                conclusion="failure",
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / matrix.test",
                job_id=5,
                conclusion="failure",
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge)"
                " / ${{ matrix.test }}",
                job_id=6,
                conclusion="failure",
            ),
            _job("Collect integration test results", job_id=7, conclusion="success"),
            _job(
                "Go candidate smoke test / tests/test_smoke.py::test_smoke",
                job_id=8,
                conclusion="failure",
            ),
            _job(
                "Docs linkcheck (release-1.37) / Run linkchecker",
                job_id=11,
                conclusion="failure",
            ),
            _job(
                "GPU Operator (Testflinger) - amd64 / Test amd64",
                job_id=12,
                conclusion="failure",
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, latest/edge) / test_pending",
                job_id=9,
                status="in_progress",
                conclusion=None,
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, latest/edge) / test_skipped",
                job_id=10,
                conclusion="skipped",
            ),
        ]

        out = nightly.collect_job_results(
            jobs,
            run_url="https://github.com/canonical/k8s-snap/actions/runs/99/attempts/1",
        )
        self.assertEqual(len(out), 2)
        self.assertEqual(
            {(r["os"], r["arch"], r["channel"], r["test"], r["status"]) for r in out},
            {
                (
                    "ubuntu:24.04",
                    "amd64",
                    "1.37-classic/edge",
                    "tests/test_smoke.py::test_smoke",
                    "success",
                ),
                (
                    "ubuntu:24.04",
                    "arm64",
                    "latest/edge",
                    "tests/test_az.py::test_az[k8s-dqlite-True]",
                    "failure",
                ),
            },
        )
        self.assertTrue(
            all(
                r["run_url"]
                == "https://github.com/canonical/k8s-snap/actions/runs/99/attempts/1"
                for r in out
            )
        )

    def test_parses_weekly_job_names(self):
        jobs = [
            _job(
                "Weekly LXD integration tests (ubuntu:24.04, amd64, latest/edge)"
                " / tests/test_custom_cluster.py::test_custom_cluster",
                job_id=1,
                conclusion="failure",
            ),
            _job(
                "Integration tests on DISA-STIG machine (jammy, amd64, latest/edge)"
                " / tests/test_smoke.py::test_smoke",
                job_id=2,
                conclusion="success",
            ),
            _job(
                "CNCF conformance test (ubuntu:26.04, amd64, 1.36-classic/stable)"
                " / tests/test_cncf_conformance.py::test_conformance",
                job_id=3,
                conclusion="success",
            ),
            _job(
                "Integration tests on FIPS machine (ubuntu:22.04, amd64, latest/edge)"
                " / tests/test_fips.py::test_fips_enabled",
                job_id=4,
                conclusion="success",
            ),
        ]

        out = nightly.collect_job_results(jobs)
        self.assertEqual(
            {(r["os"], r["arch"], r["channel"], r["test"], r["status"]) for r in out},
            {
                (
                    "ubuntu:24.04",
                    "amd64",
                    "latest/edge",
                    "tests/test_custom_cluster.py::test_custom_cluster",
                    "failure",
                ),
                (
                    "jammy",
                    "amd64",
                    "latest/edge",
                    "tests/test_smoke.py::test_smoke",
                    "success",
                ),
                (
                    "ubuntu:26.04",
                    "amd64",
                    "1.36-classic/stable",
                    "tests/test_cncf_conformance.py::test_conformance",
                    "success",
                ),
                (
                    "ubuntu:22.04",
                    "amd64",
                    "latest/edge",
                    "tests/test_fips.py::test_fips_enabled",
                    "success",
                ),
            },
        )

    def test_tolerates_clipped_matrix_labels(self):
        # GitHub clips auto-generated matrix labels and drops the closing paren.
        out = nightly.collect_job_results(
            [
                _job(
                    "Integration tests on FIPS machine (ubuntu:22.04, amd64,"
                    " latest/edge, self-hosted-linux-amd64-jammy-med..."
                    " / tests/test_fips.py::test_fips_enabled"
                )
            ]
        )
        self.assertEqual(len(out), 1)
        self.assertEqual(
            (out[0]["os"], out[0]["arch"], out[0]["channel"], out[0]["test"]),
            (
                "ubuntu:22.04",
                "amd64",
                "latest/edge",
                "tests/test_fips.py::test_fips_enabled",
            ),
        )

    def test_keeps_both_callers_results_on_a_shared_cell(self):
        jobs = [
            _job(
                "Integration tests on FIPS machine (ubuntu:22.04, amd64, latest/edge)"
                " / tests/test_dns.py::test_dns",
                job_id=1,
                conclusion="failure",
                html_url="https://github.com/canonical/k8s-snap/actions/runs/1/job/10",
            ),
            _job(
                "Weekly LXD integration tests (ubuntu:22.04, amd64, latest/edge)"
                " / tests/test_dns.py::test_dns",
                job_id=2,
                conclusion="success",
                html_url="https://github.com/canonical/k8s-snap/actions/runs/1/job/11",
            ),
        ]

        out = nightly.collect_job_results(jobs)
        self.assertEqual(
            {(r["status"], r["run_url"]) for r in out},
            {
                (
                    "failure",
                    "https://github.com/canonical/k8s-snap/actions/runs/1/job/10",
                ),
                (
                    "success",
                    "https://github.com/canonical/k8s-snap/actions/runs/1/job/11",
                ),
            },
        )

    def test_failed_prepare_of_one_caller_does_not_hide_the_other(self):
        jobs = [
            _job(
                "Integration tests on FIPS machine (ubuntu:22.04, amd64, latest/edge)"
                " / Prepare Environment",
                job_id=1,
                conclusion="failure",
            ),
            _job(
                "Weekly LXD integration tests (ubuntu:22.04, amd64, latest/edge)"
                " / Prepare Environment",
                job_id=2,
                conclusion="success",
            ),
            _job(
                "Weekly LXD integration tests (ubuntu:22.04, amd64, latest/edge)"
                " / tests/test_dns.py::test_dns",
                job_id=3,
                conclusion="success",
            ),
        ]

        out = nightly.collect_job_results(jobs)
        self.assertEqual(
            {r["test"]: r["status"] for r in out},
            {
                "tests/test_dns.py::test_dns": "success",
                "Prepare Environment": "failure",
            },
        )

    def test_falls_back_to_job_html_url_when_run_url_omitted(self):
        job_url = "https://github.com/canonical/k8s-snap/actions/runs/99/job/55"
        out = nightly.collect_job_results(
            [
                _job(
                    "Integration (ubuntu:24.04, amd64, latest/edge) / test_a",
                    html_url=job_url,
                )
            ]
        )
        self.assertEqual(out[0]["run_url"], job_url)

    def test_deduplicates_by_highest_attempt_and_id(self):
        jobs = [
            _job(
                "Integration (ubuntu:24.04, amd64, latest/edge) / test_a",
                conclusion="failure",
                run_attempt=1,
                job_id=10,
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, latest/edge) / test_a",
                conclusion="success",
                run_attempt=2,
                job_id=20,
            ),
        ]
        out = nightly.collect_job_results(jobs)
        self.assertEqual(len(out), 1)
        self.assertEqual(out[0]["status"], "success")
        self.assertEqual(out[0]["attempt"], "2")

    def test_preserves_special_test_conclusions_and_defaults_none_to_failure(self):
        jobs = [
            _job(
                "Integration (ubuntu:24.04, amd64, latest/edge) / test_none",
                job_id=1,
                conclusion=None,
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, latest/edge) / test_empty",
                job_id=2,
                conclusion="",
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, latest/edge) / test_action",
                job_id=3,
                conclusion="action_required",
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, latest/edge) / test_stale",
                job_id=4,
                conclusion="stale",
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, latest/edge) / Prepare Environment",
                job_id=5,
                conclusion="neutral",
            ),
        ]
        out = nightly.collect_job_results(jobs)
        statuses = {r["test"]: r["status"] for r in out}
        self.assertEqual(
            statuses,
            {
                "test_none": "failure",
                "test_empty": "failure",
                "test_action": "action_required",
                "test_stale": "stale",
            },
        )

    def test_surfaces_failed_or_non_standard_prepare_when_cell_has_no_tests(self):
        jobs = [
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge)"
                " / Prepare Environment",
                conclusion="timed_out",
                job_id=1,
            ),
            _job(
                "Integration (ubuntu:24.04, arm64, latest/edge)"
                " / Prepare Environment",
                conclusion="startup_failure",
                job_id=2,
            ),
            _job(
                "Integration (ubuntu:24.04, arm64, 1.36-classic/edge)"
                " / Prepare Environment",
                conclusion=None,
                job_id=3,
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / e2e-tests",
                conclusion="skipped",
                job_id=4,
            ),
        ]

        out = nightly.collect_job_results(jobs)
        by_channel = {r["channel"]: r for r in out}
        self.assertEqual(by_channel["1.37-classic/edge"]["test"], "Prepare Environment")
        self.assertEqual(by_channel["1.37-classic/edge"]["status"], "timed_out")
        self.assertEqual(by_channel["latest/edge"]["status"], "startup_failure")
        self.assertEqual(by_channel["1.36-classic/edge"]["status"], "failure")

    def test_replaces_stale_cell_results_when_later_prepare_fails(self):
        jobs = [
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / test_dns",
                conclusion="success",
                run_attempt=1,
                job_id=10,
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge)"
                " / Prepare Environment",
                conclusion="failure",
                run_attempt=2,
                job_id=20,
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / e2e-tests",
                conclusion="skipped",
                run_attempt=2,
                job_id=21,
            ),
        ]

        out = nightly.collect_job_results(jobs)
        self.assertEqual(len(out), 1)
        self.assertEqual(out[0]["test"], "Prepare Environment")
        self.assertEqual(out[0]["status"], "failure")
        self.assertEqual(out[0]["attempt"], "2")

    def test_keeps_tests_when_tests_ran_on_same_or_newer_attempt_than_failed_prepare(
        self,
    ):
        jobs = [
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge)"
                " / Prepare Environment",
                conclusion="failure",
                run_attempt=1,
                job_id=10,
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge)"
                " / Prepare Environment",
                conclusion="success",
                run_attempt=2,
                job_id=20,
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / test_dns",
                conclusion="success",
                run_attempt=2,
                job_id=21,
            ),
        ]

        out = nightly.collect_job_results(jobs)
        self.assertEqual(len(out), 1)
        self.assertEqual(out[0]["test"], "test_dns")
        self.assertEqual(out[0]["status"], "success")

    def test_newer_successful_prepare_clears_older_prepare_failure(self):
        jobs = [
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge)"
                " / Prepare Environment",
                conclusion="failure",
                run_attempt=1,
                job_id=10,
            ),
            _job(
                "Integration (ubuntu:24.04, amd64, 1.37-classic/edge)"
                " / Prepare Environment",
                conclusion="success",
                run_attempt=2,
                job_id=20,
            ),
        ]

        self.assertEqual(nightly.collect_job_results(jobs), [])


class CmdCollectResultsTests(unittest.TestCase):
    def test_writes_aggregated_json_with_run_attempt_url(self):
        jobs = [
            _job(
                "Integration (ubuntu:24.04, amd64, latest/edge) / test_smoke",
                conclusion="success",
                run_attempt=2,
                job_id=101,
            ),
            _job(
                "Integration (ubuntu:24.04, arm64, latest/edge) / test_network",
                conclusion="cancelled",
                run_attempt=2,
                job_id=102,
            ),
        ]
        env = {
            "GITHUB_REPOSITORY": "canonical/k8s-snap",
            "GITHUB_RUN_ID": "98765",
            "GITHUB_RUN_ATTEMPT": "2",
            "GITHUB_TOKEN": "tok",
            "GITHUB_API_URL": "",
            "GITHUB_SERVER_URL": "",
        }
        with tempfile.TemporaryDirectory() as tmp:
            out_path = os.path.join(tmp, "sub", "aggregated-results.json")
            args = argparse.Namespace(output=out_path)
            with mock.patch.dict(os.environ, env, clear=True):
                with mock.patch("cmds.nightly.list_run_jobs", return_value=jobs):
                    rc = nightly.cmd_collect_results(args)

            self.assertEqual(rc, 0)
            with open(out_path, encoding="utf-8") as f:
                data = json.load(f)

        self.assertEqual(len(data), 2)
        self.assertEqual(
            data[0]["run_url"],
            "https://github.com/canonical/k8s-snap/actions/runs/98765/attempts/2",
        )
        self.assertEqual({r["status"] for r in data}, {"success", "cancelled"})

    def test_warns_on_stderr_and_writes_empty_array_when_no_jobs(self):
        env = {
            "GITHUB_REPOSITORY": "canonical/k8s-snap",
            "GITHUB_RUN_ID": "98765",
            "GITHUB_TOKEN": "tok",
        }
        stderr = io.StringIO()
        with tempfile.TemporaryDirectory() as tmp:
            out_path = os.path.join(tmp, "aggregated-results.json")
            args = argparse.Namespace(output=out_path)
            with mock.patch.dict(os.environ, env, clear=True):
                with mock.patch("cmds.nightly.list_run_jobs", return_value=[]):
                    with mock.patch("sys.stderr", stderr):
                        rc = nightly.cmd_collect_results(args)
            with open(out_path, encoding="utf-8") as f:
                data = json.load(f)

        self.assertEqual(rc, 0)
        self.assertEqual(data, [])
        self.assertIn("::warning::", stderr.getvalue())

    def test_returns_error_code_on_api_or_malformed_response_failure(self):
        env = {
            "GITHUB_REPOSITORY": "canonical/k8s-snap",
            "GITHUB_RUN_ID": "98765",
            "GITHUB_TOKEN": "tok",
        }
        for exc in (RuntimeError("boom"), KeyError("jobs")):
            stderr = io.StringIO()
            with tempfile.TemporaryDirectory() as tmp:
                args = argparse.Namespace(output=os.path.join(tmp, "out.json"))
                with mock.patch.dict(os.environ, env, clear=True):
                    with mock.patch("cmds.nightly.list_run_jobs", side_effect=exc):
                        with mock.patch("sys.stderr", stderr):
                            rc = nightly.cmd_collect_results(args)
            self.assertEqual(rc, 1)
            self.assertIn("::error::", stderr.getvalue())


if __name__ == "__main__":
    unittest.main()
