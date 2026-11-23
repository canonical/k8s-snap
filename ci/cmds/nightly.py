#!/usr/bin/env python3
#
# Copyright 2026 Canonical, Ltd.
#
"""
nightly-test.yaml subcommands for `k8s-ci`.

Collects the result-* artifacts every nightly e2e job uploads and folds them
into the single results file the Mattermost report is built from.
"""

import argparse
import base64
import hashlib
import io
import json
import os
import re
import sys
import time
import zipfile
from concurrent.futures import ThreadPoolExecutor
from http.client import HTTPException
from typing import Any, Dict, Iterable, List, Optional, Tuple
from urllib.error import HTTPError
from urllib.parse import urlsplit
from urllib.request import Request, urlopen

from cmds.e2e import build_result

_ARTIFACT_SERVICE = "twirp/github.actions.results.api.v1.ArtifactService"
# e2e-tests.yaml appends a random -<uuid> to each result artifact name.
_UUID_SUFFIX = re.compile(
    r"-[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", re.IGNORECASE
)
_INTEGRATION_JOB_RE = re.compile(
    r"^Integration \(([^,]+),\s*([^,]+),\s*([^)]+)\)\s*/\s*(.+)$"
)
_PREPARE_ENV_JOB = "Prepare Environment"
_IGNORED_TEST_NAMES = {_PREPARE_ENV_JOB, "run-tests", "matrix.test"}
_PREPARE_FAILING_CONCLUSIONS = {"failure", "cancelled", "timed_out"}
_RESULT_KEY_FIELDS = (
    "os",
    "arch",
    "channel",
    "artifact",
    "variant",
    "substrate",
    "test",
)
_CONCURRENCY = 10
_ATTEMPTS = 5
_RETRYABLE = (OSError, HTTPException, ValueError, zipfile.BadZipFile)
_RETRY_STATUSES = {429, 500, 502, 503, 504}


def add_nightly_cmds(parser: argparse.ArgumentParser) -> None:
    """
    Register nightly-test.yaml-related subcommands to the given CLI parser.

    Args:
        parser: The parent argparse.ArgumentParser to which subcommands will be added.
    """
    nightly_parser = parser.add_parser("nightly", help="nightly-test.yaml CI helpers.")
    nightly_sub = nightly_parser.add_subparsers(
        dest="nightly_command", required=True, title="nightly commands"
    )

    p = nightly_sub.add_parser(
        "collect-results",
        help="Download every result-* artifact of the current run and aggregate them.",
    )
    p.add_argument(
        "--output",
        "-o",
        default="aggregated-results.json",
        help="Output file path.",
    )
    p.set_defaults(func=cmd_collect_results)


def _require_env(name: str) -> str:
    value = os.environ.get(name)
    if not value:
        sys.exit(f"{name} is not set")
    return value


def _with_retries(what: str, fn, *args):
    """Call fn, retrying transient failures with exponential backoff."""
    for attempt in range(1, _ATTEMPTS + 1):
        try:
            return fn(*args)
        except _RETRYABLE as e:
            transient = not isinstance(e, HTTPError) or e.code in _RETRY_STATUSES
            if not transient or attempt == _ATTEMPTS:
                raise RuntimeError(
                    f"Failed to {what} on attempt {attempt}/{_ATTEMPTS}: {e}"
                ) from e
            print(
                f"::warning::Failed to {what} on attempt {attempt}/{_ATTEMPTS}: {e}",
                flush=True,
            )
            time.sleep(2**attempt)


def _get_json(url: str, headers: Dict[str, str]) -> Any:
    with urlopen(Request(url, headers=headers), timeout=30) as resp:  # nosec B310
        return json.load(resp)


def _github_headers(token: str) -> Dict[str, str]:
    return {
        "Accept": "application/vnd.github+json",
        "Authorization": f"Bearer {token}",
        "X-GitHub-Api-Version": "2022-11-28",
    }


def list_run_artifacts(api_url: str, repo: str, run_id: str, token: str) -> List[dict]:
    """
    List every artifact of a workflow run through the paginated REST API.

    actions/download-artifact stops listing at 1,000 artifacts, which silently
    drops results from a nightly run.
    """
    headers = _github_headers(token)
    artifacts: List[dict] = []
    page = 1
    while True:
        url = f"{api_url}/repos/{repo}/actions/runs/{run_id}/artifacts?per_page=100&page={page}"
        body = _with_retries(f"list artifacts page {page}", _get_json, url, headers)
        artifacts.extend(body["artifacts"])
        if not body["artifacts"] or len(artifacts) >= body["total_count"]:
            return artifacts
        page += 1


def list_run_jobs(api_url: str, repo: str, run_id: str, token: str) -> List[dict]:
    """List the latest attempt of every job in a workflow run."""
    headers = _github_headers(token)
    jobs: List[dict] = []
    page = 1
    while True:
        url = (
            f"{api_url}/repos/{repo}/actions/runs/{run_id}/jobs"
            f"?filter=latest&per_page=100&page={page}"
        )
        body = _with_retries(f"list jobs page {page}", _get_json, url, headers)
        jobs.extend(body["jobs"])
        if not body["jobs"] or len(jobs) >= body["total_count"]:
            return jobs
        page += 1


def latest_result_artifacts(artifacts: Iterable[dict]) -> List[dict]:
    """Keep the newest non-expired result-* artifact per test cell across reruns."""
    latest: Dict[str, dict] = {}
    for artifact in artifacts:
        if artifact.get("expired") or not artifact["name"].startswith("result-"):
            continue
        cell = _UUID_SUFFIX.sub("", artifact["name"])
        prev = latest.get(cell)
        if prev is None or artifact["id"] > prev["id"]:
            latest[cell] = artifact
    return list(latest.values())


def _attempt(record: dict) -> int:
    try:
        return int(record.get("attempt") or 0)
    except (TypeError, ValueError):
        return 0


def aggregate_results(entries: Iterable[Tuple[int, dict]]) -> List[dict]:
    """
    Keep one result per test, preferring the highest run attempt, then the newest artifact.

    Args:
        entries: (artifact ID, result.json record) pairs.
    """
    best: Dict[tuple, Tuple[Tuple[int, int], dict]] = {}
    for artifact_id, record in entries:
        key = tuple(record.get(field) for field in _RESULT_KEY_FIELDS)
        rank = (_attempt(record), artifact_id)
        if key not in best or rank > best[key][0]:
            best[key] = (rank, record)
    return [record for _, record in best.values()]


def _parse_integration_job(name: str) -> Optional[Tuple[str, str, str, str]]:
    match = _INTEGRATION_JOB_RE.match(name)
    if not match:
        return None
    os_name, arch, channel, job_label = (part.strip() for part in match.groups())
    if not job_label:
        return None
    return os_name, arch, channel, job_label


def parse_integration_job_name(name: str) -> Optional[Tuple[str, str, str, str]]:
    """Extract (os, arch, channel, test) from an Integration run-tests job name."""
    parsed = _parse_integration_job(name)
    if parsed is None:
        return None
    _, _, _, test = parsed
    if test in _IGNORED_TEST_NAMES or test.startswith("${{"):
        return None
    return parsed


def _build_job_record(
    os_name: str, arch: str, channel: str, test: str, job: dict
) -> dict:
    ctx = {
        "os": os_name,
        "arch": arch,
        "channel": channel,
        "revision": "",
        "artifact": "",
        "substrate": "lxd",
        "variant": "classic",
        "runner": str(job.get("runner_name") or ""),
        "attempt": str(job.get("run_attempt") or ""),
        "sha": str(job.get("head_sha") or ""),
        "source": "",
        "run_url": str(job.get("html_url") or ""),
        "test": test,
    }
    status = str(job.get("conclusion") or "failure")
    return build_result(ctx, status)


def _job_attempt(job: dict) -> int:
    try:
        return int(job.get("run_attempt") or 0)
    except (TypeError, ValueError):
        return 0


def _reconcile_test_jobs(reconciled: List[dict], completed_jobs: List[dict]) -> None:
    index_by_key: Dict[Tuple[Any, Any, Any, Any], int] = {}
    for idx, r in enumerate(reconciled):
        key = (r.get("os"), r.get("arch"), r.get("channel"), r.get("test"))
        prev = index_by_key.get(key)
        if prev is None or _attempt(r) >= _attempt(reconciled[prev]):
            index_by_key[key] = idx

    for job in completed_jobs:
        if job.get("conclusion") == "skipped":
            continue
        parsed = parse_integration_job_name(str(job.get("name") or ""))
        if parsed is None:
            continue
        job_attempt = _job_attempt(job)
        existing_idx = index_by_key.get(parsed)
        if existing_idx is not None:
            if (_attempt(reconciled[existing_idx]) or 1) >= job_attempt:
                continue
            reconciled[existing_idx] = _build_job_record(*parsed, job)
            continue
        index_by_key[parsed] = len(reconciled)
        reconciled.append(_build_job_record(*parsed, job))


def _reconcile_prepare_jobs(
    reconciled: List[dict], completed_jobs: List[dict]
) -> List[dict]:
    cell_attempts: Dict[Tuple[Any, Any, Any], int] = {}
    for r in reconciled:
        cell = (r.get("os"), r.get("arch"), r.get("channel"))
        cell_attempts[cell] = max(cell_attempts.get(cell, 0), _attempt(r) or 1)

    stale_cells: Dict[Tuple[Any, Any, Any], int] = {}
    added: List[dict] = []
    for job in completed_jobs:
        parsed = _parse_integration_job(str(job.get("name") or ""))
        if parsed is None:
            continue
        os_name, arch, channel, job_label = parsed
        conclusion = str(job.get("conclusion") or "")
        job_attempt = max(_job_attempt(job), 1)
        cell = (os_name, arch, channel)
        if (
            job_label != _PREPARE_ENV_JOB
            or conclusion not in _PREPARE_FAILING_CONCLUSIONS
            or cell_attempts.get(cell, 0) >= job_attempt
        ):
            continue
        if cell in cell_attempts:
            stale_cells[cell] = job_attempt
        cell_attempts[cell] = job_attempt
        added.append(_build_job_record(os_name, arch, channel, _PREPARE_ENV_JOB, job))

    if stale_cells:
        reconciled = [
            r
            for r in reconciled
            if (_attempt(r) or 1)
            >= stale_cells.get((r.get("os"), r.get("arch"), r.get("channel")), 0)
        ]
    reconciled.extend(added)
    return reconciled


def reconcile_job_results(records: Iterable[dict], jobs: Iterable[dict]) -> List[dict]:
    """Synthesize result records for completed Integration jobs missing an artifact."""
    reconciled = list(records)
    completed_jobs = [job for job in jobs if job.get("status") == "completed"]
    _reconcile_test_jobs(reconciled, completed_jobs)
    return _reconcile_prepare_jobs(reconciled, completed_jobs)


def backend_ids(runtime_token: str) -> Tuple[str, str]:
    """Return the workflow run and job backend IDs from the runtime token's scopes."""
    payload = runtime_token.split(".")[1]
    claims = json.loads(base64.urlsafe_b64decode(payload + "=" * (-len(payload) % 4)))
    for scope in claims.get("scp", "").split():
        parts = scope.split(":")
        if parts[0] == "Actions.Results" and len(parts) == 3:
            return parts[1], parts[2]
    raise ValueError("ACTIONS_RUNTIME_TOKEN has no Actions.Results scope")


def _proto_field(message: dict, name: str) -> Any:
    """Read a protobuf JSON field, sent either by its proto name or in lowerCamelCase."""
    if name in message:
        return message[name]
    first, *rest = name.split("_")
    return message[first + "".join(part.capitalize() for part in rest)]


class ResultsServiceClient:
    """
    Downloads artifacts through the Actions results service, as @actions/artifact does.

    It authenticates with the job's runtime token instead of GITHUB_TOKEN, so
    thousands of downloads don't eat into the REST API rate limit.
    """

    def __init__(self, results_url: str, runtime_token: str):
        parts = urlsplit(results_url)
        self._base_url = f"{parts.scheme}://{parts.netloc}"
        self._token = runtime_token
        self._run_backend_id, self._job_backend_id = backend_ids(runtime_token)

    def _call(self, method: str, body: dict) -> dict:
        req = Request(
            f"{self._base_url}/{_ARTIFACT_SERVICE}/{method}",
            data=json.dumps(body).encode("utf-8"),
            headers={
                "Authorization": f"Bearer {self._token}",
                "Content-Type": "application/json",
            },
            method="POST",
        )
        with urlopen(req, timeout=30) as resp:  # nosec B310
            return json.load(resp)

    def download(self, artifact_id: int) -> bytes:
        """Return the zip archive of an artifact of the current run."""
        listed = self._call(
            "ListArtifacts",
            {
                "workflow_run_backend_id": self._run_backend_id,
                "workflow_job_run_backend_id": self._job_backend_id,
                "id_filter": str(artifact_id),
            },
        ).get("artifacts")
        if not listed:
            raise ValueError("artifact not found in the results service")
        artifact = listed[0]
        signed = self._call(
            "GetSignedArtifactURL",
            {
                "workflow_run_backend_id": _proto_field(
                    artifact, "workflow_run_backend_id"
                ),
                "workflow_job_run_backend_id": _proto_field(
                    artifact, "workflow_job_run_backend_id"
                ),
                "name": artifact["name"],
            },
        )
        signed_url = _proto_field(signed, "signed_url")
        with urlopen(signed_url, timeout=60) as resp:  # nosec B310
            return resp.read()


def fetch_result(client: ResultsServiceClient, artifact: dict) -> dict:
    """Download a result-* artifact and return its parsed result.json."""
    data = client.download(artifact["id"])
    digest = artifact.get("digest")
    if digest and digest != f"sha256:{hashlib.sha256(data).hexdigest()}":
        raise ValueError("digest validation failed")
    with zipfile.ZipFile(io.BytesIO(data)) as archive:
        if "result.json" not in archive.namelist():
            raise ValueError("missing result.json")
        return json.loads(archive.read("result.json"))


def cmd_collect_results(args: argparse.Namespace) -> int:
    """Aggregate the result.json of every result-* artifact of the current run."""
    api_url = os.environ.get("GITHUB_API_URL", "https://api.github.com")
    repo = _require_env("GITHUB_REPOSITORY")
    run_id = _require_env("GITHUB_RUN_ID")
    token = _require_env("GITHUB_TOKEN")
    client = ResultsServiceClient(
        _require_env("ACTIONS_RESULTS_URL"), _require_env("ACTIONS_RUNTIME_TOKEN")
    )

    try:
        artifacts = list_run_artifacts(api_url, repo, run_id, token)
        targets = latest_result_artifacts(artifacts)
        print(
            f"Found {len(targets)} deduplicated result-* artifacts "
            f"(from {len(artifacts)} total run artifacts)",
            flush=True,
        )

        def fetch(artifact: dict) -> Tuple[int, dict]:
            what = f"download artifact {artifact['name']} (ID {artifact['id']})"
            return artifact["id"], _with_retries(what, fetch_result, client, artifact)

        with ThreadPoolExecutor(max_workers=_CONCURRENCY) as pool:
            try:
                entries = list(pool.map(fetch, targets))
            except Exception:
                pool.shutdown(cancel_futures=True)
                raise
        jobs = list_run_jobs(api_url, repo, run_id, token)
    except RuntimeError as e:
        print(f"::error::{e}", file=sys.stderr)
        return 1

    aggregated = aggregate_results(entries)
    existing_ids = {id(r) for r in aggregated}
    reconciled = reconcile_job_results(aggregated, jobs)
    synthesized = sum(1 for r in reconciled if id(r) not in existing_ids)
    if synthesized:
        print(
            f"::warning::Synthesized {synthesized} result record(s) for jobs without result artifacts",
            flush=True,
        )
    with open(args.output, "w", encoding="utf-8") as fh:
        json.dump(reconciled, fh)
    print(f"Wrote {len(reconciled)} results to {args.output}")
    return 0
