#
# Copyright 2026 Canonical, Ltd.
#
"""Bridge classified CI signatures to GitHub issues."""

from __future__ import annotations

import dataclasses
import json
import os
import re
import sqlite3
import subprocess
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import (
    TYPE_CHECKING,
    Any,
    Dict,
    Iterable,
    List,
    Optional,
    Protocol,
    Sequence,
    Tuple,
)

from . import describe
from .gh import DEFAULT_API_ROOT, DEFAULT_REPO
from .ingest import parse_job_name
from .scrub import find_secrets, scrub

if TYPE_CHECKING:
    import requests

MARKER_SUBSTRATE_RE = re.compile(r"[A-Za-z0-9_.-]+|\*")
ISSUE_MARKER_RE = re.compile(
    r"<!-- ci-signature: (?P<signature>[0-9a-f]{16}) "
    rf"ctx=(?P<substrate>{MARKER_SUBSTRATE_RE.pattern}) "
    r"key=(?P<key>[^ ]+) -->"
)
SHA_RE = re.compile(r"^[0-9a-f]{7,40}$", re.IGNORECASE)

ISSUES_PER_PAGE = 100
CLOSER_QUERY = """
query($owner: String!, $name: String!, $number: Int!) {
  repository(owner: $owner, name: $name) {
    issue(number: $number) {
      timelineItems(itemTypes: [CLOSED_EVENT], last: 1) {
        nodes {
          ... on ClosedEvent {
            closer {
              ... on PullRequest {
                merged mergeCommit { oid } repository { nameWithOwner }
              }
              ... on Commit { oid repository { nameWithOwner } }
            }
          }
        }
      }
    }
  }
}
"""

PINNED_QUERY = """
query($owner: String!, $name: String!, $number: Int!) {
  repository(owner: $owner, name: $name) {
    issue(number: $number) { id isPinned }
  }
}
"""
PIN_MUTATION = """
mutation($id: ID!) {
  pinIssue(input: {issueId: $id}) { issue { isPinned } }
}
"""

ELIGIBLE_CLASSES = ("product.bug", "test.bug")
DEFAULT_MIN_OCCURRENCES = 3
DEFAULT_MIN_RUNS = 2
DEFAULT_DAILY_BUDGET = 3
DEFAULT_REOPEN_COMMENT_WINDOW_DAYS = 7
DEFAULT_RESOLVED_COOLDOWN_DAYS = 14
DEFAULT_QUIET_CLOSE_DAYS = 14
DEFAULT_QUIET_CLOSE_MIN_RUNS = 3
# Local-only closed_reason for an issue the bridge closed because its failure
# stopped recurring. GitHub records it as "completed"; this marker is what
# lets a recurrence reopen it without the freshness proof a human fix needs.
QUIET_CLOSE_REASON = "quiet"


class IssueBridgeError(RuntimeError):
    """Raised when issue bridge safety or API checks fail."""


@dataclasses.dataclass(frozen=True)
class IssueMarker:
    signature_id: str
    substrate: str
    idempotency_key: str


@dataclasses.dataclass(frozen=True)
class Candidate:
    signature_id: str
    substrate: str
    failure_class: str
    rule_id: str
    confidence: float
    occurrences: int
    runs_seen: int
    tests_affected: int
    configs_affected: int
    first_seen: str
    last_seen: str
    exemplar_excerpt: str
    rule_notes: str
    flaky: bool
    run_urls: Tuple[str, ...]
    matrix_cells: Tuple[str, ...]
    test_selectors: Tuple[str, ...]
    source_paths: Tuple[str, ...]
    # (started_at, job_name, job_url) for each failed job, newest first.
    failures: Tuple[Tuple[str, str, str], ...] = ()

    @property
    def idempotency_key(self) -> str:
        return idempotency_key(self.signature_id, self.substrate)

    @property
    def signature_label(self) -> str:
        return f"signature/{self.signature_id}"

    @property
    def substrate_label(self) -> str:
        return f"substrate/{self.substrate}"


@dataclasses.dataclass(frozen=True)
class BridgeResult:
    created: Tuple[int, ...] = ()
    adopted: Tuple[int, ...] = ()
    reopened: Tuple[int, ...] = ()
    commented: Tuple[int, ...] = ()
    closed_upstream: Tuple[int, ...] = ()
    reopened_upstream: Tuple[int, ...] = ()
    closed_quiet: Tuple[int, ...] = ()
    updated: Tuple[int, ...] = ()
    skipped: Tuple[str, ...] = ()
    dry_run: Tuple[str, ...] = ()

    def as_dict(self) -> Dict[str, Any]:
        return dataclasses.asdict(self)


@dataclasses.dataclass(frozen=True)
class SyncResult:
    closed: Tuple[int, ...] = ()
    reopened: Tuple[int, ...] = ()
    skipped: Tuple[str, ...] = ()


class IssueClient(Protocol):
    """Minimal GitHub Issues client used by the bridge and faked in tests."""

    def current_user(self) -> str:
        raise NotImplementedError

    def list_issues(
        self,
        labels: Sequence[str],
        state: str = "open",
        creator: Optional[str] = None,
    ) -> List[Dict[str, Any]]:
        raise NotImplementedError

    def create_issue(
        self, title: str, body: str, labels: Sequence[str]
    ) -> Dict[str, Any]:
        raise NotImplementedError

    def get_issue(self, number: int) -> Dict[str, Any]:
        raise NotImplementedError

    def edit_issue(self, number: int, **fields: Any) -> Dict[str, Any]:
        raise NotImplementedError

    def add_comment(self, number: int, body: str) -> Dict[str, Any]:
        raise NotImplementedError

    def closing_commit(self, number: int) -> Optional[str]:
        raise NotImplementedError


class GitHubIssueClient:
    """Small write-capable Issues API client."""

    def __init__(
        self,
        repo: str = DEFAULT_REPO,
        token: Optional[str] = None,
        api_root: str = DEFAULT_API_ROOT,
        session: Optional[requests.Session] = None,
    ) -> None:
        self.repo = repo
        self.api_root = api_root.rstrip("/")
        self.token = (
            token
            or os.environ.get("GH_TOKEN")
            or os.environ.get("BOT_TOKEN")
            or os.environ.get("GITHUB_TOKEN")
        )
        if not self.token:
            raise IssueBridgeError(
                "metrics open-issues requires GH_TOKEN, BOT_TOKEN, or --token"
            )
        import requests  # lazy, see GitHubClient.__init__

        self.session = session or requests.Session()

    def _headers(self) -> Dict[str, str]:
        return {
            "Accept": "application/vnd.github+json",
            "Authorization": f"Bearer {self.token}",
            "X-GitHub-Api-Version": "2022-11-28",
            "User-Agent": "k8s-ci-metrics-issue-bridge",
        }

    def _request(
        self,
        method: str,
        path: str,
        *,
        params: Optional[Dict[str, Any]] = None,
        json: Optional[Dict[str, Any]] = None,
    ) -> Any:
        url = f"{self.api_root}/{path.lstrip('/')}"
        response = self.session.request(
            method,
            url,
            headers=self._headers(),
            params=params,
            json=json,
            timeout=60,
        )
        if response.status_code >= 400:
            raise IssueBridgeError(
                f"GitHub {method} {path} failed with HTTP {response.status_code}: "
                f"{response.text[:400]}"
            )
        return response.json() if response.content else None

    def current_user(self) -> str:
        payload = self._request("GET", "user")
        return str(payload["login"])

    def list_issues(
        self,
        labels: Sequence[str],
        state: str = "open",
        creator: Optional[str] = None,
    ) -> List[Dict[str, Any]]:
        """Return every matching issue (pull requests excluded), across all pages."""

        params: Dict[str, Any] = {"state": state, "per_page": ISSUES_PER_PAGE}
        if labels:
            params["labels"] = ",".join(labels)
        if creator:
            params["creator"] = creator
        issues: List[Dict[str, Any]] = []
        page = 1
        while True:
            payload = list(
                self._request(
                    "GET", f"repos/{self.repo}/issues", params={**params, "page": page}
                )
                or []
            )
            issues.extend(item for item in payload if "pull_request" not in item)
            if len(payload) < ISSUES_PER_PAGE:
                return issues
            page += 1

    def create_issue(
        self, title: str, body: str, labels: Sequence[str]
    ) -> Dict[str, Any]:
        return dict(
            self._request(
                "POST",
                f"repos/{self.repo}/issues",
                json={"title": title, "body": body, "labels": list(labels)},
            )
        )

    def get_issue(self, number: int) -> Dict[str, Any]:
        return dict(self._request("GET", f"repos/{self.repo}/issues/{number}"))

    def edit_issue(self, number: int, **fields: Any) -> Dict[str, Any]:
        return dict(
            self._request("PATCH", f"repos/{self.repo}/issues/{number}", json=fields)
        )

    def add_comment(self, number: int, body: str) -> Dict[str, Any]:
        return dict(
            self._request(
                "POST",
                f"repos/{self.repo}/issues/{number}/comments",
                json={"body": _safe_body(body)},
            )
        )

    def closing_commit(self, number: int) -> Optional[str]:
        """Return the commit (or merged PR's merge commit) that closed ``number``."""

        owner, name = self.repo.split("/", 1)
        payload = self._request(
            "POST",
            "graphql",
            json={
                "query": CLOSER_QUERY,
                "variables": {"owner": owner, "name": name, "number": number},
            },
        )
        return _closer_sha(payload, self.repo)

    def pin_issue(self, number: int) -> bool:
        """Pin ``number`` to the repository; False if GitHub refuses (e.g. 3 pinned)."""

        owner, name = self.repo.split("/", 1)
        payload = self._request(
            "POST",
            "graphql",
            json={
                "query": PINNED_QUERY,
                "variables": {"owner": owner, "name": name, "number": number},
            },
        )
        issue = (((payload or {}).get("data") or {}).get("repository") or {}).get(
            "issue"
        ) or {}
        if issue.get("isPinned"):
            return True
        if not issue.get("id"):
            return False
        payload = self._request(
            "POST",
            "graphql",
            json={"query": PIN_MUTATION, "variables": {"id": issue["id"]}},
        )
        if (payload or {}).get("errors"):
            print(
                f"could not pin issue #{number}: {payload['errors'][0].get('message')}",
                file=sys.stderr,
            )
            return False
        return True


def _closer_sha(payload: Any, repo: str) -> Optional[str]:
    """Extract the closing commit, only if it lives in ``repo``.

    A cross-repo closer's SHA is not in this checkout, so the freshness rail
    could not test ancestry against it.
    """

    issue = ((payload or {}).get("data") or {}).get("repository") or {}
    nodes = (((issue.get("issue") or {}).get("timelineItems")) or {}).get("nodes")
    closer = ((nodes or [{}])[-1] or {}).get("closer") or {}
    if (closer.get("repository") or {}).get("nameWithOwner", "").lower() != (
        repo.lower()
    ):
        return None
    if "merged" in closer:
        if not closer.get("merged"):
            return None
        sha = (closer.get("mergeCommit") or {}).get("oid")
    else:
        sha = closer.get("oid")
    return str(sha) if sha and SHA_RE.match(str(sha)) else None


def idempotency_key(signature_id: str, substrate: str) -> str:
    return f"{signature_id}:{substrate}"


def issue_marker(signature_id: str, substrate: str) -> str:
    if not MARKER_SUBSTRATE_RE.fullmatch(substrate):
        raise IssueBridgeError(f"substrate {substrate!r} cannot be carried in a marker")
    key = idempotency_key(signature_id, substrate)
    return f"<!-- ci-signature: {signature_id} ctx={substrate} key={key} -->"


def parse_marker(body: str) -> Optional[IssueMarker]:
    match = ISSUE_MARKER_RE.search(body or "")
    if match is None:
        return None
    return IssueMarker(
        signature_id=match.group("signature"),
        substrate=match.group("substrate"),
        idempotency_key=match.group("key"),
    )


def _safe_body(body: str) -> str:
    cleaned = scrub(body)
    findings = find_secrets(cleaned)
    if findings:
        first = findings[0]
        raise IssueBridgeError(
            f"refusing to post issue body with secret-like value at line "
            f"{first.line_number} ({first.rule_name})"
        )
    return cleaned


def _utc_now() -> datetime:
    return datetime.now(timezone.utc)


def _issue_labels(candidate: Candidate) -> Tuple[str, ...]:
    return (
        "ci-failure",
        candidate.signature_label,
        candidate.substrate_label,
        candidate.failure_class.replace(".", "-"),
        "kind/bug",
        "flaky" if candidate.flaky else "systemic",
    )


def _issue_title(candidate: Candidate) -> str:
    kind = describe.class_name(candidate.failure_class)
    return f"CI {kind}: " + describe.describe(
        candidate.test_selectors, candidate.exemplar_excerpt
    )


def _bullet_list(values: Sequence[str], limit: int = 8) -> str:
    if not values:
        return "- n/a"
    shown = list(values[:limit])
    extra = len(values) - len(shown)
    lines = [f"- {value}" for value in shown]
    if extra:
        lines.append(f"- ... and {extra} more")
    return "\n".join(lines)


def _date(value: str) -> str:
    return value[:10] if value else "?"


def _cell(job_name: str) -> str:
    parsed = parse_job_name(job_name)
    parts = [parsed.os, parsed.arch, parsed.channel]
    return " / ".join(part for part in parts if part) or job_name


def _run_url(job_url: str) -> str:
    return job_url.split("/job/", 1)[0]


def _reproduction(candidate: Candidate) -> List[str]:
    """Steps to run the newest failing matrix cell from a checkout."""

    newest = candidate.failures[0] if candidate.failures else None
    parsed = parse_job_name(newest[1]) if newest else None
    lines: List[str] = []
    if parsed and parsed.test_nodeid:
        where = ", ".join(
            f"{label} `{value}`"
            for label, value in (
                ("OS", parsed.os),
                ("arch", parsed.arch),
                ("channel", parsed.channel),
                ("substrate", candidate.substrate),
            )
            if value
        )
        env = [f"TEST_SUBSTRATE={candidate.substrate or 'lxd'}"]
        if parsed.os:
            env.append(f"TEST_LXD_IMAGE={parsed.os}")
        env.append('TEST_SNAP="$PWD/../../k8s.snap"')
        lines += [
            f"The newest failure ran `{parsed.test_nodeid}` with {where}. "
            "To run the same test from a checkout of this repository"
            + (f" on an {parsed.arch} machine:" if parsed.arch else ":"),
            "",
            "```bash",
            f"snap download k8s --channel={parsed.channel or 'latest/edge'} "
            "--basename=k8s",
            "cd tests/integration",
            " ".join(env) + " \\",
            f"  tox -e integration -- '{parsed.test_nodeid}'",
            "```",
            "",
        ]
    else:
        lines += ["Re-run one of the failed jobs below.", ""]
    if candidate.failures:
        lines += [
            "Newest failures. Each job uploaded an inspection report: open "
            "the run's **Artifacts** and download `inspection-reports-…`.",
            "",
            "| Date | Matrix cell | Job log | Inspection report |",
            "|---|---|---|---|",
        ]
        for started_at, job_name, url in candidate.failures[:5]:
            lines.append(
                f"| {_date(started_at)} | {_cell(job_name)} | [log]({url}) | "
                f"[artifacts]({_run_url(url)}#artifacts) |"
            )
        if len(candidate.failures) > 5:
            lines.append(f"\n…and {len(candidate.failures) - 5} more failed jobs.")
    return lines


def _context_json(candidate: Candidate) -> str:
    payload = {
        "signature": candidate.signature_id,
        "substrate": candidate.substrate,
        "failure_class": candidate.failure_class,
        "rule": candidate.rule_id,
        "confidence": round(candidate.confidence, 2),
        "occurrences": candidate.occurrences,
        "runs": candidate.runs_seen,
        "first_seen": candidate.first_seen,
        "last_seen": candidate.last_seen,
        "retry_outcome": "flaky" if candidate.flaky else "systemic",
        "tests": list(candidate.test_selectors),
        "source_paths": list(candidate.source_paths),
        "failures": [
            {"started_at": s, "job": j, "url": u} for s, j, u in candidate.failures[:20]
        ],
    }
    return json.dumps(payload, indent=2)


def _issue_body(candidate: Candidate) -> str:
    """Render an issue in the bug-report form's sections.

    The headings match .github/ISSUE_TEMPLATE/bug_report.yaml, which is also
    what the triage bot parses, so it finds the reproduction steps and the
    failing evidence instead of asking the reporter for them.
    """

    kind = describe.class_name(candidate.failure_class)
    retry = (
        "Re-running the job sometimes made it pass, so it may be flaky."
        if candidate.flaky
        else "Re-running the job did not make it pass."
    )
    tests = ", ".join(f"`{t}`" for t in candidate.test_selectors[:3]) or "the job"
    if len(candidate.test_selectors) > 3:
        tests += f" and {len(candidate.test_selectors) - 3} more"
    owner = describe.FIX_OWNERS.get(candidate.failure_class, "unknown")
    lines = [
        issue_marker(candidate.signature_id, candidate.substrate),
        "",
        "### Summary",
        "",
        f"**{describe.describe(candidate.test_selectors, candidate.exemplar_excerpt)}**",
        "",
        f"This failed **{candidate.occurrences} times in {candidate.runs_seen} CI "
        f"runs** between {_date(candidate.first_seen)} and "
        f"{_date(candidate.last_seen)}, across {candidate.configs_affected} matrix "
        f"cells on `{candidate.substrate}`. {retry} CI classifies it as a "
        f"**{kind}**.",
        "",
        "What the failing job logged:",
        "",
        "```text",
        candidate.exemplar_excerpt,
        "```",
        "",
        "### What Should Happen Instead?",
        "",
        f"{tests} should pass on every matrix cell.",
        "",
        "### Reproduction Steps",
        "",
        *_reproduction(candidate),
        "",
        "### System information",
        "",
        f"- Substrate: `{candidate.substrate}`",
        f"- Failing matrix cells (OS / arch / channel), {len(candidate.matrix_cells)}:",
        *[f"  - {cell}" for cell in sorted(map(_cell, candidate.matrix_cells))[:10]],
        *(
            [f"  - …and {len(candidate.matrix_cells) - 10} more"]
            if len(candidate.matrix_cells) > 10
            else []
        ),
        f"- Tests: {tests}",
        "",
        "### Can you suggest a fix?",
        "",
        f"The fix most likely belongs in {owner}. Classification rule "
        f"`{candidate.rule_id}` (confidence {candidate.confidence:.1f}): "
        f"{candidate.rule_notes or 'no notes.'}",
        "",
        "### CI metrics context",
        "",
        "<details>",
        "<summary>Machine-readable context</summary>",
        "",
        "```json",
        _context_json(candidate),
        "```",
        "",
        "</details>",
        "",
        "---",
        "_Filed by the CI metrics pipeline (`ci/metrics`). The counts above are "
        "refreshed when the failure recurs. Opening this issue runs only the "
        "triage bot's classifier; a maintainer comment `/triage` or `/reproduce` "
        "starts its reproduction pipeline._",
    ]
    return _safe_body("\n".join(lines))


def _comment_body(candidate: Candidate, reason: str) -> str:
    lines = [
        f"**Seen again** ({reason}): now {candidate.occurrences} failures in "
        f"{candidate.runs_seen} runs, most recently on {_date(candidate.last_seen)}.",
        "",
        "| Date | Matrix cell | Job log |",
        "|---|---|---|",
        *[
            f"| {_date(s)} | {_cell(j)} | [log]({u}) |"
            for s, j, u in candidate.failures[:3]
        ],
    ]
    return _safe_body("\n".join(lines))


def _label_names(issue: Dict[str, Any]) -> Tuple[str, ...]:
    names = []
    for label in issue.get("labels", []):
        if isinstance(label, dict):
            names.append(str(label.get("name", "")))
        else:
            names.append(str(label))
    return tuple(name for name in names if name)


def _author(issue: Dict[str, Any]) -> str:
    user = issue.get("user") or {}
    return str(user.get("login", ""))


def _state_reason(issue: Dict[str, Any]) -> Optional[str]:
    value = issue.get("state_reason")
    return str(value) if value else None


def _parse_dt(value: Optional[str]) -> Optional[datetime]:
    if not value:
        return None
    normalised = value.replace("Z", "+00:00")
    return datetime.fromisoformat(normalised)


def _row_exists(conn: sqlite3.Connection, issue_number: int) -> bool:
    row = conn.execute(
        "SELECT 1 FROM issues WHERE issue_number = ?", (issue_number,)
    ).fetchone()
    return row is not None


def _recorded_issue(
    conn: sqlite3.Connection, signature_id: str, substrate: str
) -> Optional[sqlite3.Row]:
    conn.row_factory = sqlite3.Row
    return conn.execute(
        """
        SELECT * FROM issues
        WHERE signature_id = ? AND substrate = ?
        ORDER BY (issue_state IN ('claiming', 'open')) DESC, claimed_at DESC
        LIMIT 1
        """,
        (signature_id, substrate),
    ).fetchone()


def _claim_issue(conn: sqlite3.Connection, candidate: Candidate, now: datetime) -> bool:
    try:
        conn.execute(
            """
            INSERT INTO issues (
                signature_id, substrate, idempotency_key, issue_state, claimed_at,
                opened_by_ruleset_version
            ) VALUES (?, ?, ?, 'claiming', ?, (
                SELECT MAX(ruleset_version) FROM signature_classifications
                WHERE signature_id = ? AND substrate IN ('*', ?)
            ))
            """,
            (
                candidate.signature_id,
                candidate.substrate,
                candidate.idempotency_key,
                now.isoformat(),
                candidate.signature_id,
                candidate.substrate,
            ),
        )
        return True
    except sqlite3.IntegrityError:
        return False


def _adopt_issue(
    conn: sqlite3.Connection,
    issue: Dict[str, Any],
    marker: IssueMarker,
    *,
    opened_at: Optional[str] = None,
) -> None:
    state = str(issue.get("state", "open"))
    if state not in ("open", "closed"):
        state = "open"
    issue_state = "open" if state == "open" else "closed"
    closed_at = issue.get("closed_at") if issue_state == "closed" else None
    closed_reason = _state_reason(issue) if issue_state == "closed" else None
    timestamp = _utc_now().isoformat()
    existing = _recorded_issue(conn, marker.signature_id, marker.substrate)
    if existing is not None and existing["issue_state"] == "claiming":
        conn.execute(
            """
            UPDATE issues
            SET issue_number = ?, issue_state = ?, opened_at = ?, closed_at = ?,
                closed_reason = ?
            WHERE claim_id = ?
            """,
            (
                int(issue["number"]),
                issue_state,
                opened_at or issue.get("created_at") or timestamp,
                closed_at,
                closed_reason,
                existing["claim_id"],
            ),
        )
        return
    conn.execute(
        """
        INSERT OR IGNORE INTO issues (
            signature_id, substrate, idempotency_key, issue_number, issue_state,
            claimed_at, opened_at, closed_at, closed_reason
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        (
            marker.signature_id,
            marker.substrate,
            marker.idempotency_key,
            int(issue["number"]),
            issue_state,
            timestamp,
            opened_at or issue.get("created_at") or timestamp,
            closed_at,
            closed_reason,
        ),
    )


def _verified_marker(issue: Dict[str, Any]) -> Optional[IssueMarker]:
    marker = parse_marker(str(issue.get("body") or ""))
    if marker is None:
        return None
    if marker.idempotency_key != idempotency_key(marker.signature_id, marker.substrate):
        return None
    return marker


def _verify_adoptable(
    issue: Dict[str, Any], expected_author: str, substrate: Optional[str] = None
) -> Optional[IssueMarker]:
    marker = _verified_marker(issue)
    if marker is None:
        return None
    if expected_author and _author(issue) != expected_author:
        return None
    if substrate is not None and marker.substrate != substrate:
        return None
    return marker


def _dedupe_issues(*batches: Iterable[Dict[str, Any]]) -> List[Dict[str, Any]]:
    seen = set()
    out = []
    for batch in batches:
        for issue in batch:
            number = int(issue["number"])
            if number not in seen:
                seen.add(number)
                out.append(issue)
    return out


def reconcile_live_issues(
    conn: sqlite3.Connection,
    client: IssueClient,
    issue_author: str,
) -> Tuple[int, ...]:
    """Adopt live CI issues with markers that are missing from local storage.

    Issues are found by label and, when the bot author is known, by author too:
    a ``201`` does not prove labels attached, and an unlabelled bot issue must
    still be adopted rather than duplicated. The marker is what proves identity.
    """

    batches = [client.list_issues(["ci-failure"], state="open")]
    if issue_author:
        batches.append(client.list_issues([], state="open", creator=issue_author))
    adopted = []
    for issue in _dedupe_issues(*batches):
        marker = _verify_adoptable(issue, issue_author)
        if marker is None or _row_exists(conn, int(issue["number"])):
            continue
        _adopt_issue(conn, issue, marker)
        adopted.append(int(issue["number"]))
    return tuple(adopted)


def sync_issue_states(
    conn: sqlite3.Connection, client: IssueClient, issue_author: str
) -> SyncResult:
    """Read every tracked issue's state back from GitHub into ``issues``.

    A remote close records ``closed_at``/``closed_reason`` and, for a
    ``completed`` close, the commit that closed it as ``fixed_at_sha`` (what
    the freshness rail tests ancestry against). A remote reopen makes the row
    live again. Without this every filed issue stays ``open`` locally forever.
    """

    conn.row_factory = sqlite3.Row
    rows = conn.execute("""
        SELECT claim_id, issue_number, issue_state, closed_at, closed_reason,
               fixed_at_sha
        FROM issues
        WHERE issue_number IS NOT NULL AND issue_state IN ('open', 'closed')
        ORDER BY issue_number
        """).fetchall()
    if not rows:
        return SyncResult()

    remote: Dict[int, Dict[str, Any]] = {}
    if issue_author:
        for issue in client.list_issues([], state="all", creator=issue_author):
            remote[int(issue["number"])] = issue

    closed: List[int] = []
    reopened: List[int] = []
    skipped: List[str] = []
    for row in rows:
        number = int(row["issue_number"])
        try:
            issue = remote.get(number) or client.get_issue(number)
        except IssueBridgeError as exc:
            skipped.append(f"issue {number}: state unavailable ({exc})")
            continue
        state = issue.get("state")
        if state == "closed":
            closed_at = issue.get("closed_at")
            reason = _state_reason(issue)
            if (
                row["closed_reason"] == QUIET_CLOSE_REASON
                and row["closed_at"] == closed_at
            ):
                # Still the bridge's own quiet close; keep the marker that lets
                # a recurrence reopen it.
                continue
            # fixed_at_sha: NULL = closer not looked up yet (e.g. adopted closed,
            # or the lookup failed), '' = looked up, no in-repo closer.
            if (
                row["issue_state"] == "closed"
                and row["closed_at"] == closed_at
                and row["closed_reason"] == reason
                and (reason != "completed" or row["fixed_at_sha"] is not None)
            ):
                continue
            fixed_at_sha = None
            if reason == "completed":
                try:
                    fixed_at_sha = client.closing_commit(number) or ""
                except IssueBridgeError as exc:
                    skipped.append(f"issue {number}: closing commit unknown ({exc})")
            conn.execute(
                """
                UPDATE issues
                SET issue_state = 'closed', closed_at = ?, closed_reason = ?,
                    fixed_at_sha = ?
                WHERE claim_id = ?
                """,
                (closed_at, reason, fixed_at_sha, row["claim_id"]),
            )
            closed.append(number)
        elif state == "open" and row["issue_state"] == "closed":
            try:
                conn.execute(
                    """
                    UPDATE issues
                    SET issue_state = 'open', closed_at = NULL, closed_reason = NULL,
                        fixed_at_sha = NULL, reopened_count = reopened_count + 1
                    WHERE claim_id = ?
                    """,
                    (row["claim_id"],),
                )
            except sqlite3.IntegrityError:
                skipped.append(f"issue {number}: reopened but another issue is live")
                continue
            reopened.append(number)
    return SyncResult(tuple(closed), tuple(reopened), tuple(skipped))


def _match_issue(
    conn: sqlite3.Connection,
    issues: Iterable[Dict[str, Any]],
    candidate: Candidate,
    issue_author: str,
) -> Optional[Dict[str, Any]]:
    for issue in issues:
        marker = _verify_adoptable(issue, issue_author, candidate.substrate)
        if marker is None or marker.signature_id != candidate.signature_id:
            continue
        if not _row_exists(conn, int(issue["number"])):
            _adopt_issue(conn, issue, marker)
        return issue
    return None


def _lookup_issue(
    conn: sqlite3.Connection,
    client: IssueClient,
    candidate: Candidate,
    issue_author: str,
) -> Optional[Dict[str, Any]]:
    labels = [candidate.signature_label, candidate.substrate_label]
    issue = _match_issue(
        conn, client.list_issues(labels, state="all"), candidate, issue_author
    )
    if issue is None and issue_author:
        # Label-independent fallback: scan the bot's own issues by marker.
        issue = _match_issue(
            conn,
            client.list_issues([], state="all", creator=issue_author),
            candidate,
            issue_author,
        )
    return issue


def _ensure_labels(
    client: IssueClient, issue_number: int, issue: Dict[str, Any], labels: Sequence[str]
) -> None:
    present = set(_label_names(issue))
    missing = [label for label in labels if label not in present]
    if missing:
        client.edit_issue(issue_number, labels=sorted(present.union(labels)))


def _today_opened_count(conn: sqlite3.Connection, now: datetime) -> int:
    day = now.date().isoformat()
    row = conn.execute(
        """
        SELECT COUNT(*) FROM issues
        WHERE opened_at IS NOT NULL AND substr(opened_at, 1, 10) = ?
        """,
        (day,),
    ).fetchone()
    return int(row[0])


def _resolved_in_cooldown(row: sqlite3.Row, now: datetime, cooldown_days: int) -> bool:
    if row["issue_state"] != "closed" or row["closed_reason"] != "completed":
        return False
    closed_at = _parse_dt(row["closed_at"])
    if closed_at is None:
        return False
    return closed_at >= now - timedelta(days=cooldown_days)


def _json_list(value: Optional[str]) -> Tuple[str, ...]:
    """Decode a ``json_group_array`` column; values may themselves hold commas."""

    return tuple(str(item) for item in json.loads(value or "[]") if item)


def _candidate_rows(
    conn: sqlite3.Connection,
    *,
    min_occurrences: int,
    min_runs: int,
    rule_notes: Optional[Dict[str, str]] = None,
) -> Iterable[Candidate]:
    rows = conn.execute(
        """
        WITH job_ctx AS (
            SELECT vjc.signature_id, cfg.substrate, vjc.failure_class,
                   s.exemplar_excerpt, j.job_id, j.run_id, j.test_id, j.config_id,
                   j.html_url, j.job_name,
                   COALESCE(r.started_at, r.completed_at) AS started_at, t.nodeid,
                   COALESCE(t.file, '') AS source_path
            FROM v_job_class vjc
            JOIN jobs j USING (job_id)
            JOIN configs cfg USING (config_id)
            JOIN runs r ON r.run_id = j.run_id AND r.attempt = j.attempt
            JOIN tests t USING (test_id)
            JOIN signatures s USING (signature_id)
            WHERE vjc.classified_by = 'rules'
              AND vjc.failure_class IN ('product.bug', 'test.bug')
        )
        SELECT signature_id, substrate, failure_class, exemplar_excerpt,
               COUNT(*) AS occurrences, COUNT(DISTINCT run_id) AS runs_seen,
               COUNT(DISTINCT test_id) AS tests_affected,
               COUNT(DISTINCT config_id) AS configs_affected,
               MIN(started_at) AS first_seen, MAX(started_at) AS last_seen,
               json_group_array(DISTINCT html_url) AS run_urls,
               json_group_array(DISTINCT job_name) AS matrix_cells,
               json_group_array(DISTINCT nodeid) AS test_selectors,
               json_group_array(DISTINCT source_path) AS source_paths,
               json_group_array(json_array(started_at, job_name, html_url))
                   AS failures,
               EXISTS (
                   SELECT 1 FROM v_flakes vf
                   JOIN configs fcfg ON fcfg.config_id = vf.config_id
                   WHERE vf.signature_id = job_ctx.signature_id
                     AND fcfg.substrate = job_ctx.substrate
               ) AS flaky
        FROM job_ctx
        GROUP BY signature_id, substrate, failure_class, exemplar_excerpt
        HAVING occurrences >= ? AND runs_seen >= ?
        ORDER BY last_seen DESC, signature_id, substrate
        """,
        (min_occurrences, min_runs),
    )
    for row in rows:
        class_row = conn.execute(
            """
            SELECT sc.rule_id, sc.confidence
            FROM v_signature_class sc
            WHERE sc.signature_id = ? AND sc.substrate IN ('*', ?)
            ORDER BY (sc.substrate <> '*') DESC
            LIMIT 1
            """,
            (row[0], row[1]),
        ).fetchone()
        if class_row is None:
            continue
        rule_id = str(class_row[0] or "unknown")
        yield Candidate(
            signature_id=row[0],
            substrate=row[1],
            failure_class=row[2],
            exemplar_excerpt=row[3],
            occurrences=int(row[4]),
            runs_seen=int(row[5]),
            tests_affected=int(row[6]),
            configs_affected=int(row[7]),
            first_seen=str(row[8]),
            last_seen=str(row[9]),
            run_urls=_json_list(row[10]),
            matrix_cells=_json_list(row[11]),
            test_selectors=_json_list(row[12]),
            source_paths=_json_list(row[13]),
            failures=_failures(row[14]),
            flaky=bool(row[15]),
            rule_id=rule_id,
            confidence=float(class_row[1] if class_row[1] is not None else 0.0),
            rule_notes=(rule_notes or {}).get(rule_id, ""),
        )


def _failures(raw: Optional[str]) -> Tuple[Tuple[str, str, str], ...]:
    items = []
    for item in json.loads(raw or "[]"):
        if isinstance(item, list) and len(item) == 3:
            items.append(tuple(str(value or "") for value in item))
    return tuple(sorted(set(items), key=lambda item: (item[0], item[2]), reverse=True))


def _spread_by_rule(candidates: Iterable[Candidate]) -> List[Candidate]:
    """Put the first candidate of each rule ahead of the rest, order kept.

    A daily budget spent on two signatures of one rule (the same bug on amd64
    and arm64, say) files the same problem twice and leaves others unfiled.
    """

    first: List[Candidate] = []
    rest: List[Candidate] = []
    seen = set()
    for candidate in candidates:
        if candidate.rule_id in seen:
            rest.append(candidate)
        else:
            seen.add(candidate.rule_id)
            first.append(candidate)
    return first + rest


def pending_candidates(
    conn: sqlite3.Connection,
    *,
    min_occurrences: int = DEFAULT_MIN_OCCURRENCES,
    min_runs: int = DEFAULT_MIN_RUNS,
) -> List[Candidate]:
    """Return eligible signatures that have no issue yet, most failures first.

    These are what the bridge would file next if the daily budget allowed;
    the digest lists them so the team sees the queue, not just what was filed.
    """

    conn.row_factory = sqlite3.Row
    tracked = {
        (row[0], row[1])
        for row in conn.execute("SELECT signature_id, substrate FROM issues")
    }
    pending = [
        candidate
        for candidate in _candidate_rows(
            conn, min_occurrences=min_occurrences, min_runs=min_runs
        )
        if (candidate.signature_id, candidate.substrate) not in tracked
        and MARKER_SUBSTRATE_RE.fullmatch(candidate.substrate)
    ]
    return sorted(pending, key=lambda c: (-c.occurrences, c.signature_id))


def _candidate_tested_commits(
    conn: sqlite3.Connection, candidate: Candidate
) -> Tuple[Tuple[str, ...], bool]:
    rows = conn.execute(
        """
        SELECT cfg.channel, cfg.arch, j.tested_revision
        FROM jobs j
        JOIN configs cfg USING (config_id)
        JOIN v_job_class vjc USING (job_id)
        WHERE j.signature_id = ? AND cfg.substrate = ?
          AND vjc.failure_class = ? AND vjc.classified_by = 'rules'
        """,
        (candidate.signature_id, candidate.substrate, candidate.failure_class),
    )
    commits = []
    unknown = False
    for channel, arch, revision in rows:
        if not channel or not arch or not revision:
            unknown = True
            continue
        provenance = conn.execute(
            """
            SELECT built_sha FROM snap_provenance
            WHERE channel = ? AND arch = ? AND revision = ?
            """,
            (channel, arch, int(revision)),
        ).fetchone()
        if provenance is None:
            unknown = True
        else:
            commits.append(str(provenance[0]))
    return tuple(commits), unknown


def _is_ancestor(repo: Path, ancestor: str, descendant: str) -> bool:
    if not SHA_RE.match(ancestor) or not SHA_RE.match(descendant):
        raise IssueBridgeError("freshness commits must look like git SHAs")
    result = subprocess.run(  # noqa: S603
        ["git", "-C", str(repo), "merge-base", "--is-ancestor", ancestor, descendant],
        check=False,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        timeout=30,
    )
    if result.returncode == 0:
        return True
    if result.returncode == 1:
        return False
    raise IssueBridgeError(
        f"git merge-base --is-ancestor failed with {result.returncode}"
    )


def _freshness(
    conn: sqlite3.Connection,
    candidate: Candidate,
    fixed_at_sha: Optional[str],
    repo: Path,
) -> str:
    if not fixed_at_sha:
        return "unknown"
    commits, unknown = _candidate_tested_commits(conn, candidate)
    if unknown or not commits:
        return "unknown"
    if any(_is_ancestor(repo, fixed_at_sha, commit) for commit in commits):
        return "fresh"
    return "stale"


def _comment_window_elapsed(row: sqlite3.Row, now: datetime, window_days: int) -> bool:
    last = _parse_dt(row["last_comment_at"])
    return last is None or last <= now - timedelta(days=window_days)


def _recurred_since_close(row: sqlite3.Row, candidate: Candidate) -> bool:
    """Whether the signature failed again after its issue was closed.

    Candidates are counted over all history, so a closed issue's signature
    stays eligible forever; only a newer occurrence is evidence worth acting on.
    """

    closed_at = _parse_dt(row["closed_at"])
    last_seen = _parse_dt(candidate.last_seen)
    if closed_at is None or last_seen is None:
        return closed_at is None
    return last_seen > closed_at


def _quiet_close_body(quiet_days: int, runs: int, last_seen: str) -> str:
    return _safe_body(
        "\n".join(
            [
                f"CI metrics has seen no occurrence of this signature in the last "
                f"{quiet_days} days (last seen {last_seen}), across {runs} runs of the same "
                "workflows and matrix configs. Closing it as no longer occurring.",
                "",
                "If the failure comes back, the bridge reopens this issue "
                "automatically rather than filing a new one.",
            ]
        )
    )


def close_quiet_issues(
    conn: sqlite3.Connection,
    client: IssueClient,
    *,
    now: datetime,
    quiet_days: int = DEFAULT_QUIET_CLOSE_DAYS,
    min_runs: int = DEFAULT_QUIET_CLOSE_MIN_RUNS,
    dry_run: bool = True,
) -> Tuple[Tuple[int, ...], Tuple[str, ...], Tuple[str, ...]]:
    """Close open bridge issues whose signature has stopped recurring.

    Silence alone is not evidence: a disabled workflow or an ingest outage is
    also silent. An issue closes only when at least ``min_runs`` stored runs of
    the workflows that produced its failures collected tests in the same
    matrix configs since the signature was last seen (or since the issue was
    opened or reopened, whichever is later). Only per-config test counts are
    stored, so a single test being skipped is not detected. Returns
    ``(closed, dry_run_actions, skipped)``.
    """

    if quiet_days <= 0:
        return (), (), ()
    conn.row_factory = sqlite3.Row
    rows = conn.execute("""
        SELECT claim_id, issue_number, signature_id, substrate, opened_at,
               last_comment_at
        FROM issues
        WHERE issue_state = 'open' AND issue_number IS NOT NULL
        ORDER BY issue_number
        """).fetchall()
    closed: List[int] = []
    actions: List[str] = []
    skipped: List[str] = []
    for row in rows:
        last_seen = conn.execute(
            """
            SELECT MAX(COALESCE(r.started_at, r.completed_at))
            FROM jobs j
            JOIN configs cfg USING (config_id)
            JOIN runs r ON r.run_id = j.run_id AND r.attempt = j.attempt
            WHERE j.signature_id = ? AND (? = '*' OR cfg.substrate = ?)
            """,
            (row["signature_id"], row["substrate"], row["substrate"]),
        ).fetchone()[0]
        number = int(row["issue_number"])
        if last_seen is None:
            # Typically a signature-version bump moved every job to a successor
            # ID; silence here says nothing about the failure itself.
            skipped.append(
                f"issue {number}: signature {row['signature_id']} has no stored "
                "jobs, not closing"
            )
            continue
        marks = [
            _parse_dt(value)
            for value in (last_seen, row["opened_at"], row["last_comment_at"])
        ]
        since = max((mark for mark in marks if mark is not None), default=None)
        if since is None or since > now - timedelta(days=quiet_days):
            continue
        runs = conn.execute(
            """
            WITH failing AS (
                SELECT DISTINCT j.config_id, r.workflow_id
                FROM jobs j
                JOIN configs cfg USING (config_id)
                JOIN runs r ON r.run_id = j.run_id AND r.attempt = j.attempt
                WHERE j.signature_id = ? AND (? = '*' OR cfg.substrate = ?)
            )
            SELECT COUNT(DISTINCT r.run_id)
            FROM runs r
            JOIN run_tests_collected rtc
              ON rtc.run_id = r.run_id AND rtc.attempt = r.attempt
            JOIN failing f
              ON f.config_id = rtc.config_id AND f.workflow_id = r.workflow_id
            WHERE COALESCE(r.started_at, r.completed_at) > ?
            """,
            (
                row["signature_id"],
                row["substrate"],
                row["substrate"],
                since.strftime("%Y-%m-%dT%H:%M:%SZ"),
            ),
        ).fetchone()[0]
        if runs < min_runs:
            skipped.append(
                f"issue {number}: quiet {quiet_days}d but only {runs} runs of its "
                "workflows and configs since, not closing"
            )
            continue
        if dry_run:
            actions.append(f"would close quiet issue {number}")
            continue
        client.add_comment(number, _quiet_close_body(quiet_days, runs, last_seen))
        issue = client.edit_issue(number, state="closed", state_reason="completed")
        conn.execute(
            """
            UPDATE issues
            SET issue_state = 'closed', closed_at = ?, closed_reason = ?,
                fixed_at_sha = '', last_comment_at = ?
            WHERE claim_id = ?
            """,
            (
                issue.get("closed_at") or now.isoformat(),
                QUIET_CLOSE_REASON,
                now.isoformat(),
                row["claim_id"],
            ),
        )
        closed.append(number)
    return tuple(closed), tuple(actions), tuple(skipped)


def open_issues(
    conn: sqlite3.Connection,
    client: IssueClient,
    *,
    dry_run: bool = True,
    issue_author: Optional[str] = None,
    repo_path: Path = Path("."),
    min_occurrences: int = DEFAULT_MIN_OCCURRENCES,
    min_runs: int = DEFAULT_MIN_RUNS,
    daily_budget: int = DEFAULT_DAILY_BUDGET,
    resolved_cooldown_days: int = DEFAULT_RESOLVED_COOLDOWN_DAYS,
    reopen_comment_window_days: int = DEFAULT_REOPEN_COMMENT_WINDOW_DAYS,
    quiet_close_days: int = DEFAULT_QUIET_CLOSE_DAYS,
    quiet_close_min_runs: int = DEFAULT_QUIET_CLOSE_MIN_RUNS,
    rule_notes: Optional[Dict[str, str]] = None,
    refresh_bodies: bool = False,
) -> BridgeResult:
    """Open or update GitHub issues for eligible signature/substrate pairs.

    An open issue's title and body are re-rendered when its failure count has
    changed since the last update, or for every open issue with
    ``refresh_bodies`` (after the issue format changes).
    """

    conn.row_factory = sqlite3.Row
    now = _utc_now()
    author = issue_author or ("" if dry_run else client.current_user())
    created: List[int] = []
    adopted: List[int] = []
    reopened: List[int] = []
    commented: List[int] = []
    updated: List[int] = []
    skipped: List[str] = []
    dry_run_actions: List[str] = []
    synced = SyncResult()

    if not dry_run:
        synced = sync_issue_states(conn, client, author)
        skipped.extend(synced.skipped)
        adopted.extend(reconcile_live_issues(conn, client, author))

    closed_quiet, quiet_actions, quiet_skipped = close_quiet_issues(
        conn,
        client,
        now=now,
        quiet_days=quiet_close_days,
        min_runs=quiet_close_min_runs,
        dry_run=dry_run,
    )
    dry_run_actions.extend(quiet_actions)
    skipped.extend(quiet_skipped)

    budget_remaining = max(0, daily_budget - _today_opened_count(conn, now))

    candidates = _spread_by_rule(
        _candidate_rows(
            conn,
            min_occurrences=min_occurrences,
            min_runs=min_runs,
            rule_notes=rule_notes,
        )
    )
    for candidate in candidates:
        if not MARKER_SUBSTRATE_RE.fullmatch(candidate.substrate):
            # An unparsed substrate cannot carry a verifiable marker; filing it
            # would orphan the issue and duplicate it next run. Leave it to M9.
            skipped.append(f"{candidate.idempotency_key}: substrate not markable")
            continue
        row = _recorded_issue(conn, candidate.signature_id, candidate.substrate)
        if row is not None and row["issue_state"] in ("open", "claiming"):
            stale = row["last_reported_occurrences"] != candidate.occurrences
            if (
                row["issue_state"] == "open"
                and row["issue_number"] is not None
                and (stale or refresh_bodies)
            ):
                number = int(row["issue_number"])
                if dry_run:
                    dry_run_actions.append(f"would update issue {number}")
                    continue
                client.edit_issue(
                    number, title=_issue_title(candidate), body=_issue_body(candidate)
                )
                conn.execute(
                    "UPDATE issues SET last_reported_occurrences = ? WHERE claim_id = ?",
                    (candidate.occurrences, row["claim_id"]),
                )
                updated.append(number)
                continue
            skipped.append(f"{candidate.idempotency_key}: already tracked")
            continue
        if row is not None and _resolved_in_cooldown(row, now, resolved_cooldown_days):
            skipped.append(f"{candidate.idempotency_key}: closed in cooldown")
            continue
        if row is not None and row["issue_state"] == "closed":
            if not _recurred_since_close(row, candidate):
                skipped.append(
                    f"{candidate.idempotency_key}: no recurrence since close"
                )
                continue
        if row is not None and row["closed_reason"] == QUIET_CLOSE_REASON:
            # The bridge closed it for silence, not a fix: there is no fixing
            # commit to be stale against, so a recurrence simply reopens it.
            number = int(row["issue_number"])
            if dry_run:
                dry_run_actions.append(f"would reopen quiet-closed issue {number}")
                continue
            client.edit_issue(number, state="open")
            client.add_comment(
                number, _comment_body(candidate, "recurred after a quiet close")
            )
            conn.execute(
                """
                UPDATE issues
                SET issue_state = 'open', closed_at = NULL, closed_reason = NULL,
                    fixed_at_sha = NULL, reopened_count = reopened_count + 1,
                    last_comment_at = ?
                WHERE claim_id = ?
                """,
                (now.isoformat(), row["claim_id"]),
            )
            reopened.append(number)
            continue
        if row is not None and row["issue_state"] == "closed":
            freshness = _freshness(
                conn, candidate, row["fixed_at_sha"], Path(repo_path).resolve()
            )
            if freshness == "stale":
                skipped.append(f"{candidate.idempotency_key}: stale")
                continue
            if freshness == "unknown":
                if _comment_window_elapsed(row, now, reopen_comment_window_days):
                    if dry_run:
                        dry_run_actions.append(
                            f"would comment on closed {row['issue_number']} "
                            f"for unknown freshness"
                        )
                    else:
                        client.add_comment(
                            int(row["issue_number"]),
                            _comment_body(candidate, "freshness unknown"),
                        )
                        conn.execute(
                            "UPDATE issues SET last_comment_at = ? WHERE claim_id = ?",
                            (now.isoformat(), row["claim_id"]),
                        )
                        commented.append(int(row["issue_number"]))
                skipped.append(f"{candidate.idempotency_key}: freshness unknown")
                continue
            if dry_run:
                dry_run_actions.append(f"would reopen issue {row['issue_number']}")
                continue
            number = int(row["issue_number"])
            client.edit_issue(number, state="open")
            client.add_comment(number, _comment_body(candidate, "provably fresh"))
            conn.execute(
                """
                UPDATE issues
                SET issue_state = 'open', closed_at = NULL, closed_reason = NULL,
                    reopened_count = reopened_count + 1, last_comment_at = ?
                WHERE claim_id = ?
                """,
                (now.isoformat(), row["claim_id"]),
            )
            reopened.append(number)
            continue

        if budget_remaining <= 0:
            skipped.append(f"{candidate.idempotency_key}: daily budget exhausted")
            continue

        if dry_run:
            dry_run_actions.append(f"would create {candidate.idempotency_key}")
            budget_remaining -= 1
            continue

        if not _claim_issue(conn, candidate, now):
            skipped.append(f"{candidate.idempotency_key}: claim conflict")
            continue
        adopted_now = reconcile_live_issues(conn, client, author)
        adopted.extend(adopted_now)
        live_issue = _lookup_issue(conn, client, candidate, author)
        if live_issue is not None:
            number = int(live_issue["number"])
            if number not in adopted:
                skipped.append(f"{candidate.idempotency_key}: already live")
            continue

        labels = _issue_labels(candidate)
        issue = client.create_issue(
            _issue_title(candidate), _issue_body(candidate), labels
        )
        number = int(issue["number"])
        confirmed = client.get_issue(number)
        marker = _verify_adoptable(confirmed, author, candidate.substrate)
        if marker is None or marker.signature_id != candidate.signature_id:
            raise IssueBridgeError(f"created issue {number} does not carry marker")
        _ensure_labels(client, number, confirmed, labels)
        _adopt_issue(conn, confirmed, marker, opened_at=now.isoformat())
        conn.execute(
            """
            UPDATE issues
            SET occurrences_at_open = ?, last_reported_occurrences = ?,
                post_attempts = post_attempts + 1
            WHERE issue_number = ?
            """,
            (candidate.occurrences, candidate.occurrences, number),
        )
        created.append(number)
        budget_remaining -= 1

    return BridgeResult(
        created=tuple(created),
        adopted=tuple(dict.fromkeys(adopted)),
        reopened=tuple(reopened),
        commented=tuple(commented),
        closed_upstream=synced.closed,
        reopened_upstream=synced.reopened,
        closed_quiet=closed_quiet,
        updated=tuple(updated),
        skipped=tuple(skipped),
        dry_run=tuple(dry_run_actions),
    )
