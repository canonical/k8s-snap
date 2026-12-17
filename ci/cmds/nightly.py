#
# Copyright 2026 Canonical, Ltd.
#

"""Collect integration test results for scheduled workflows (nightly, weekly) from the GitHub Actions Jobs API."""

import argparse
import json
import os
import re
import sys
import time
from http.client import HTTPException
from typing import Any, Callable, Dict, Iterable, List, Optional, Tuple
from urllib.error import HTTPError
from urllib.parse import urlsplit
from urllib.request import HTTPRedirectHandler, Request, build_opener

# e2e-tests.yaml jobs render as "<caller> (<os>, <arch>, <channel>) / <job>".
# GitHub clips auto-generated matrix labels, so callers with extra matrix keys
# embed the trio in the job name instead.
_MATRIX_LABEL_RE = re.compile(r"^(.+?) \(([^,]+),\s*([^,]+),\s*([^,)]+)")
_PREPARE_ENV_JOB = "Prepare Environment"
_IGNORED_TEST_NAMES = {_PREPARE_ENV_JOB, "run-tests", "matrix.test"}
# Conclusions that do not indicate a failed Prepare Environment job.
_PREPARE_NON_FAILURE_CONCLUSIONS = {"success", "skipped", "neutral"}

_RETRY_STATUSES = {429, 500, 502, 503, 504}
_MAX_RETRY_AFTER_SECONDS = 120
_MAX_PAGES = 100
_JOBS_PER_PAGE = 100


class _GithubRedirectHandler(HTTPRedirectHandler):
    """Refuse non-HTTPS or cross-origin redirects so Bearer tokens never leak."""

    def redirect_request(self, req, fp, code, msg, headers, newurl):
        old, new = urlsplit(req.full_url), urlsplit(newurl)
        if new.scheme != "https" or new.netloc != old.netloc:
            raise RuntimeError(f"Refusing cross-origin GitHub API redirect: {newurl}")
        return super().redirect_request(req, fp, code, msg, headers, newurl)


_OPENER = build_opener(_GithubRedirectHandler)


def _retry_after_seconds(err: HTTPError) -> Optional[int]:
    """Return a non-negative Retry-After delay in seconds, if present and numeric."""
    if not err.headers:
        return None
    raw = err.headers.get("Retry-After")
    if not raw:
        return None
    try:
        delay = int(raw.strip())
    except ValueError:
        return None
    return max(0, min(delay, _MAX_RETRY_AFTER_SECONDS))


def _is_retryable(exc: Exception) -> Tuple[bool, Optional[int]]:
    """Return (should_retry, optional_retry_after_seconds) for a request error."""
    if isinstance(exc, HTTPError):
        retry_after = _retry_after_seconds(exc)
        if exc.code in _RETRY_STATUSES:
            return True, retry_after
        if exc.code == 403 and retry_after is not None:
            return True, retry_after
        return False, None
    return isinstance(exc, (OSError, HTTPException, ValueError)), None


def _with_retries(fn: Callable[[], Any], label: str, attempts: int = 5) -> Any:
    """Call fn with exponential backoff and Retry-After support on transient failures."""
    for attempt in range(1, attempts + 1):
        try:
            return fn()
        except Exception as e:
            retryable, retry_after = _is_retryable(e)
            if isinstance(e, HTTPError):
                e.close()
            if not retryable or attempt == attempts:
                raise RuntimeError(f"{label} failed: {e}") from e
            wait = 2**attempt
            if retry_after is not None:
                wait = max(wait, retry_after)
            print(
                f"::warning::{label} attempt {attempt}/{attempts} failed ({e});"
                f" retrying in {wait}s",
                file=sys.stderr,
            )
            time.sleep(wait)
    raise AssertionError("unreachable")


def _validate_https_url(url: str, label: str = "GitHub API URL") -> str:
    """Validate that a configured GitHub URL uses HTTPS."""
    parsed = urlsplit(url)
    if parsed.scheme != "https" or not parsed.netloc:
        raise RuntimeError(f"Refusing non-HTTPS {label}: {url!r}")
    return url.rstrip("/")


def _get_json(url: str, headers: Dict[str, str]) -> Any:
    """GET a JSON endpoint with a 30s timeout and redirect origin enforcement."""
    req = Request(url, headers=headers)
    with _OPENER.open(req, timeout=30) as resp:  # nosec B310
        return json.load(resp)


def list_run_jobs(api_url: str, repo: str, run_id: str, token: str) -> List[dict]:
    """List latest-attempt jobs for a workflow run via the GitHub REST API."""
    base_url = _validate_https_url(api_url)
    headers = {
        "Accept": "application/vnd.github+json",
        "Authorization": f"Bearer {token}",
        "X-GitHub-Api-Version": "2022-11-28",
    }
    jobs: List[dict] = []
    seen_ids: set = set()
    page = 1
    while True:
        if page > _MAX_PAGES:
            raise RuntimeError(f"Exceeded {_MAX_PAGES} job pages for run {run_id}")
        url = (
            f"{base_url}/repos/{repo}/actions/runs/{run_id}/jobs"
            f"?filter=latest&per_page={_JOBS_PER_PAGE}&page={page}"
        )
        body = _with_retries(
            lambda u=url: _get_json(u, headers), f"list jobs page {page}"
        )
        page_jobs = body["jobs"]
        for job in page_jobs:
            job_id = job["id"]
            if job_id not in seen_ids:
                seen_ids.add(job_id)
                jobs.append(job)
        if not page_jobs or len(jobs) >= body["total_count"]:
            break
        page += 1
    return jobs


def _parse_integration_job(name: str) -> Optional[Tuple[str, str, str, str, str]]:
    """Parse an integration workflow job name into (caller, os, arch, channel, job_name)."""
    label, sep, job_name = name.partition(" / ")
    if not sep:
        return None
    m = _MATRIX_LABEL_RE.match(label)
    if not m:
        return None
    caller, os_name, arch, channel = (part.strip() for part in m.groups())
    return caller, os_name, arch, channel, job_name


def _job_attempt(job: dict) -> int:
    """Return a positive integer run_attempt for ordering, defaulting to 1."""
    try:
        return int(job.get("run_attempt") or 1)
    except (TypeError, ValueError):
        return 1


def _build_job_record(
    os_name: str,
    arch: str,
    channel: str,
    test: str,
    job: dict,
    run_url: Optional[str] = None,
) -> dict:
    """Build an aggregated-results entry from a GitHub Actions job object."""
    status = job.get("conclusion") or "failure"
    return {
        "os": os_name,
        "arch": arch,
        "channel": channel,
        "revision": "",
        "artifact": "",
        "substrate": "lxd",
        "flavor": "classic",
        "runner": job.get("runner_name") or "",
        "attempt": str(_job_attempt(job)),
        "sha": job.get("head_sha") or "",
        "source": "",
        "run_url": run_url if run_url is not None else (job.get("html_url") or ""),
        "test": test,
        "status": status,
    }


def _job_order(job: dict) -> Tuple[int, int]:
    """Order duplicate job records by (run_attempt, id)."""
    return _job_attempt(job), int(job.get("id") or 0)


def collect_job_results(
    jobs: Iterable[dict], run_url: Optional[str] = None
) -> List[dict]:
    """Build aggregated nightly test results from GitHub Actions job objects.

    Collects completed, non-skipped integration test jobs and surfaces failed
    Prepare Environment jobs when a cell has no test results from the same or
    later run attempt. Cells are keyed by the calling job, so two e2e callers
    covering the same (os, arch, channel) keep separate results.
    """
    test_jobs: Dict[Tuple[str, str, str, str, str], dict] = {}
    prepare_jobs: Dict[Tuple[str, str, str, str], dict] = {}

    for job in jobs:
        if job.get("status") != "completed":
            continue
        parsed = _parse_integration_job(job.get("name", ""))
        if not parsed:
            continue
        caller, os_name, arch, channel, job_name = parsed
        conclusion = job.get("conclusion")

        if job_name == _PREPARE_ENV_JOB:
            cell = (caller, os_name, arch, channel)
            if cell not in prepare_jobs or _job_order(job) > _job_order(
                prepare_jobs[cell]
            ):
                prepare_jobs[cell] = job
            continue

        if conclusion == "skipped":
            continue
        if job_name in _IGNORED_TEST_NAMES or "${{" in job_name:
            continue

        key = (caller, os_name, arch, channel, job_name)
        if key not in test_jobs or _job_order(job) > _job_order(test_jobs[key]):
            test_jobs[key] = job

    records: List[dict] = []
    # Track cells whose latest Prepare Environment failed and supersedes older tests.
    failed_prepare_cells: Dict[Tuple[str, str, str, str], dict] = {}
    for cell, prep_job in prepare_jobs.items():
        if prep_job.get("conclusion") in _PREPARE_NON_FAILURE_CONCLUSIONS:
            continue
        prep_attempt = _job_attempt(prep_job)
        cell_test_jobs = [job for key, job in test_jobs.items() if key[:4] == cell]
        if not cell_test_jobs or all(
            _job_attempt(job) < prep_attempt for job in cell_test_jobs
        ):
            failed_prepare_cells[cell] = prep_job

    for key, job in test_jobs.items():
        if key[:4] in failed_prepare_cells:
            continue
        os_name, arch, channel, test = key[1:]
        records.append(_build_job_record(os_name, arch, channel, test, job, run_url))

    for cell, prep_job in failed_prepare_cells.items():
        records.append(
            _build_job_record(
                cell[1], cell[2], cell[3], _PREPARE_ENV_JOB, prep_job, run_url
            )
        )

    return records


def _require_env(name: str) -> str:
    value = os.environ.get(name)
    if not value:
        print(f"Error: {name} is not set", file=sys.stderr)
        sys.exit(2)
    return value


def cmd_collect_results(args: argparse.Namespace) -> int:
    api_url = os.environ.get("GITHUB_API_URL") or "https://api.github.com"
    raw_server_url = os.environ.get("GITHUB_SERVER_URL") or "https://github.com"
    repo = _require_env("GITHUB_REPOSITORY")
    run_id = _require_env("GITHUB_RUN_ID")
    token = _require_env("GITHUB_TOKEN")
    run_attempt = os.environ.get("GITHUB_RUN_ATTEMPT")

    try:
        server_url = _validate_https_url(raw_server_url, label="GitHub server URL")
        run_url = f"{server_url}/{repo}/actions/runs/{run_id}"
        if run_attempt:
            run_url = f"{run_url}/attempts/{run_attempt}"
        jobs = list_run_jobs(api_url, repo, run_id, token)
    except (RuntimeError, KeyError) as e:
        print(f"::error::Failed to list workflow run jobs: {e}", file=sys.stderr)
        return 1

    records = collect_job_results(jobs, run_url=run_url)
    if not records:
        print(
            "::warning::No completed integration jobs found for this run",
            file=sys.stderr,
        )

    out_dir = os.path.dirname(args.output)
    if out_dir:
        os.makedirs(out_dir, exist_ok=True)
    with open(args.output, "w", encoding="utf-8") as f:
        json.dump(records, f, indent=2)

    print(f"Collected {len(records)} result(s) from {len(jobs)} job(s)")
    return 0


def add_nightly_cmds(subparsers: argparse._SubParsersAction) -> None:
    nightly = subparsers.add_parser("nightly", help="Nightly CI utilities")
    nightly_sub = nightly.add_subparsers(dest="nightly_cmd", required=True)

    collect = nightly_sub.add_parser(
        "collect-results",
        help="Collect integration test results for a workflow run from the Jobs API",
    )
    collect.add_argument(
        "--output",
        required=True,
        help="Path to write the aggregated results JSON array",
    )
    collect.set_defaults(func=cmd_collect_results)
