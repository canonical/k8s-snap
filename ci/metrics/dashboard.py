#
# Copyright 2026 Canonical, Ltd.
#
"""The CI health dashboard: one Markdown page with charts, for people.

Rendered from the store into ``reports/dashboard.md`` on the ``ci-metrics``
branch, into the workflow's run summary, and into a pinned issue that the
daily digest links to. GitHub renders the Mermaid charts in all three places;
Mattermost does not, which is why the digest only links here.

The page is a pure function of the stored data (its date is the newest run's,
not the wall clock), so the hourly job only commits it when something changed.
"""

from __future__ import annotations

import json
import sqlite3
from typing import Any, Dict, List, Optional, Sequence
from urllib.parse import quote

from metrics import describe
from metrics.issues import _safe_body
from metrics.report import (
    _cause,
    _digest_overview,
    _open_issues_section,
    _pending_section,
)

DASHBOARD_LABEL = "ci-health"
DASHBOARD_MARKER = "<!-- k8s-ci-metrics:dashboard -->"
DASHBOARD_TITLE = "CI health dashboard"
TREND_DAYS = 20
WINDOW_DAYS = 30
TOP_CAUSES = 10
CLASS_COLOURS = {
    "product.bug": "#e5534b",
    "test.bug": "#f0883e",
    "unknown": "#8b949e",
    "external.dependency": "#a371f7",
    "infra.provisioning": "#539bf5",
    "infra.runner": "#39c5cf",
    "ci.config": "#57ab5a",
}
DATASETTE_LITE = "https://lite.datasette.io/"


def daily_trend(
    conn: sqlite3.Connection, days: int = TREND_DAYS
) -> List[Dict[str, Any]]:
    """Failed and unclassified job counts for the newest ``days`` days with runs.

    One bar per day rather than per run keeps the axis readable: a day often
    has both a nightly and a weekly run, or a manual re-run.
    """

    rows = conn.execute(
        """
        SELECT date(r.completed_at) AS day, COUNT(DISTINCT r.run_id) AS runs,
               COUNT(v.job_id) AS failed,
               COALESCE(SUM(v.failure_class = 'unknown'), 0) AS unclassified
        FROM runs r
        LEFT JOIN v_job_class v ON v.run_id = r.run_id AND v.attempt = r.attempt
        GROUP BY day
        ORDER BY day DESC
        LIMIT ?
        """,
        (days,),
    ).fetchall()
    return [
        {
            "day": row[0],
            "runs": int(row[1]),
            "failed": int(row[2]),
            "unclassified": int(row[3]),
        }
        for row in reversed(rows)
    ]


def window_start(conn: sqlite3.Connection, days: int = WINDOW_DAYS) -> Optional[str]:
    """The start of the last ``days`` days of data, as an ISO date."""

    row = conn.execute(
        "SELECT date(MAX(completed_at), ?) FROM runs", (f"-{days} days",)
    ).fetchone()
    return row[0] if row and row[0] else None


def failed_jobs_since(conn: sqlite3.Connection, since: str) -> List[Dict[str, Any]]:
    """Every failed job since ``since`` with its class and the rule that set it."""

    rows = conn.execute(
        """
        SELECT j.job_id, j.run_id, j.html_url, r.completed_at, j.signature_id,
               v.failure_class,
               COALESCE(
                   (SELECT sc.rule_id FROM v_signature_class sc
                    WHERE sc.signature_id = j.signature_id
                      AND sc.substrate IN ('*', cfg.substrate)
                    ORDER BY (sc.substrate <> '*') DESC LIMIT 1),
                   j.router_rule_id) AS rule_id
        FROM jobs j
        JOIN runs r ON r.run_id = j.run_id AND r.attempt = j.attempt
        JOIN configs cfg USING (config_id)
        JOIN v_job_class v USING (job_id)
        WHERE r.completed_at >= ?
        ORDER BY r.completed_at, j.job_id
        """,
        (since,),
    ).fetchall()
    keys = ("job_id", "run_id", "url", "completed_at", "signature_id", "class", "rule")
    return [dict(zip(keys, row)) for row in rows]


def top_causes(
    jobs: Sequence[Dict[str, Any]],
    issue_by_signature: Dict[str, int],
    limit: int = TOP_CAUSES,
) -> List[Dict[str, Any]]:
    """Group failed jobs by the rule that explains them, most jobs first."""

    causes: Dict[tuple, Dict[str, Any]] = {}
    for job in jobs:
        key = (job["rule"] or "", job["class"])
        cause = causes.setdefault(
            key,
            {
                "rule": job["rule"] or "",
                "class": job["class"],
                "jobs": 0,
                "runs": set(),
                "last": job,
                "issues": set(),
            },
        )
        cause["jobs"] += 1
        cause["runs"].add(job["run_id"])
        if job["completed_at"] >= cause["last"]["completed_at"]:
            cause["last"] = job
        if job["signature_id"] in issue_by_signature:
            cause["issues"].add(issue_by_signature[job["signature_id"]])
    ranked = sorted(causes.values(), key=lambda c: (-c["jobs"], c["rule"], c["class"]))
    return ranked[:limit]


def site_link(site_url: str, page: str = "") -> str:
    """A link into the CI failures website, e.g. ``#/cause/<rule>``."""

    return site_url.rstrip("/") + "/" + (f"#/{page}" if page else "")


def datasette_url(site_url: str) -> str:
    """Datasette Lite with the site's published ``explore.db`` loaded."""

    return f"{DATASETTE_LITE}?url=" + quote(site_link(site_url) + "explore.db", safe="")


def render_dashboard_markdown(
    conn: sqlite3.Connection,
    rollups: Sequence[Dict[str, Any]],
    open_issue_rows: Sequence[Dict[str, Any]],
    *,
    repo: str,
    pending: Optional[Sequence[Any]] = None,
    board_url: Optional[str] = None,
    site_url: Optional[str] = None,
    ref: str = "ci-metrics",
) -> str:
    lines = [f"# {DASHBOARD_TITLE}", "", DASHBOARD_MARKER, ""]
    if not rollups:
        lines.append("_No CI metrics have been ingested yet._")
        return "\n".join(lines) + "\n"

    latest = rollups[-1]
    previous = rollups[-2] if len(rollups) > 1 else None
    through = str(latest.get("data_through") or "")[:16].replace("T", " ")
    lines += [
        f"_Data through {through} UTC. Rebuilt by the "
        f"[CI metrics workflow](https://github.com/{repo}/actions/workflows/"
        "ci-metrics.yaml); edits to this page are overwritten._",
        "",
        _digest_overview(latest, previous)[0],
        "",
    ]
    lines += _trend_section(daily_trend(conn))
    since = window_start(conn)
    jobs = failed_jobs_since(conn, since) if since else []
    lines += _class_section(jobs, since)
    issue_by_signature = {
        row["signature_id"]: row["issue_number"] for row in open_issue_rows
    }
    lines += _causes_section(
        top_causes(jobs, issue_by_signature), since, repo, site_url
    )
    lines += _open_issues_section(
        open_issue_rows,
        heading=f"## Open CI issues ({len(open_issue_rows)})",
        issue_url=f"https://github.com/{repo}/issues/{{number}}",
        trend_url=site_link(site_url, "issue/{number}") if site_url else None,
    )
    lines.append("")
    if pending:
        lines += _pending_section(pending)
        lines.append("")
    lines += _links_section(repo, ref, board_url, site_url)
    return "\n".join(lines) + "\n"


def _trend_section(trend: Sequence[Dict[str, Any]]) -> List[str]:
    lines = ["## Failed jobs per day", ""]
    if not trend:
        return lines + ["_No runs stored yet._", ""]
    lines += [
        f"The last {len(trend)} days with a nightly or weekly run. "
        "Bars are failed jobs; the line is the part no rule explains yet.",
        "",
        "```mermaid",
        "xychart-beta",
        "    x-axis [" + ", ".join(f'"{str(day["day"])[5:]}"' for day in trend) + "]",
        '    y-axis "Failed jobs"',
        "    bar [" + ", ".join(str(day["failed"]) for day in trend) + "]",
        "    line [" + ", ".join(str(day["unclassified"]) for day in trend) + "]",
        "```",
        "",
    ]
    return lines


def _class_section(jobs: Sequence[Dict[str, Any]], since: Optional[str]) -> List[str]:
    lines = [f"## What kind of failures (since {since})", ""]
    counts: Dict[str, int] = {}
    for job in jobs:
        counts[job["class"]] = counts.get(job["class"], 0) + 1
    if not counts:
        return lines + ["_No failed jobs in this window._", ""]
    ranked = sorted(counts.items(), key=lambda item: (-item[1], item[0]))
    # Mermaid colours slices by position, so pin each class to its colour;
    # the default palettes are near-black on GitHub's dark theme.
    palette = {
        f"pie{index}": CLASS_COLOURS.get(name, "#768390")
        for index, (name, _count) in enumerate(ranked, start=1)
    }
    palette.update(pieStrokeColor="#ffffff", pieSectionTextColor="#ffffff")
    lines += [
        "```mermaid",
        "%%{init: " + json.dumps({"themeVariables": palette}) + "}%%",
        "pie showData",
    ]
    for name, count in ranked:
        lines.append(f'    "{_class_label(name, count)}" : {count}')
    lines += ["```", ""]
    return lines


def _causes_section(
    causes: Sequence[Dict[str, Any]],
    since: Optional[str],
    repo: str,
    site_url: Optional[str] = None,
) -> List[str]:
    lines = [f"## Top causes (since {since})", ""]
    if not causes:
        return lines + ["_No failed jobs in this window._", ""]
    lines += [
        "| Cause | Type | Jobs | Runs | Last seen | Issues | Latest |",
        "|---|---|---:|---:|---|---|---|",
    ]
    for cause in causes:
        name = (
            f"{_cause(cause['rule'])} (`{cause['rule']}`)"
            if cause["rule"]
            else "_no rule yet_"
        )
        if site_url:
            page = "cause/" + quote(cause["rule"] or "_none", safe="")
            name = f"[{name}]({site_link(site_url, page)})"
        issues = ", ".join(
            f"[#{n}](https://github.com/{repo}/issues/{n})"
            for n in sorted(cause["issues"])
        )
        last = cause["last"]
        lines.append(
            "| {name} | {klass} | {jobs} | {runs} | {seen} | {issues} | "
            "[job]({url}) |".format(
                name=name,
                klass=_class_label(cause["class"]),
                jobs=cause["jobs"],
                runs=len(cause["runs"]),
                seen=str(last["completed_at"])[:10],
                issues=issues or "–",
                url=last["url"],
            )
        )
    return lines + [""]


def _links_section(
    repo: str, ref: str, board_url: Optional[str], site_url: Optional[str]
) -> List[str]:
    blob = f"https://github.com/{repo}/blob/{ref}/ci/metrics-data"
    links = [
        f"[Full report]({blob}/reports/latest.md)",
        f"[Signature catalogue]({blob}/signatures/catalogue.md)",
        f"[Rules](https://github.com/{repo}/blob/main/ci/failure_rules.yaml)",
    ]
    if board_url:
        links.append(f"[Issue board]({board_url})")
    lines = ["## Dig deeper", ""]
    if site_url:
        pages = " · ".join(
            f"[{name}]({site_link(site_url, page)})"
            for name, page in (
                ("causes", "causes"),
                ("tests", "tests"),
                ("heatmap", "heatmap"),
                ("classifier", "classifier"),
                ("SQL", "sql"),
            )
        )
        lines += [
            f"**[CI failures website]({site_link(site_url)})**: trends per cause, "
            f"test and signature, all queryable in your browser ({pages}).",
            "",
        ]
    lines.append(" · ".join(links))
    if site_url:
        lines += [
            "",
            f"Or open the whole store in [Datasette Lite]({datasette_url(site_url)}).",
        ]
    return lines


def _class_label(failure_class: str, count: int = 1) -> str:
    if failure_class == "unknown":
        return "Unclassified"
    name = describe.class_name(failure_class, count)
    return name[:1].upper() + name[1:]


def find_dashboard_issue(client: Any) -> Optional[Dict[str, Any]]:
    """The open dashboard issue: labelled, carrying the marker, oldest first."""

    issues = [
        issue
        for issue in client.list_issues([DASHBOARD_LABEL], state="open")
        if DASHBOARD_MARKER in (issue.get("body") or "")
    ]
    return min(issues, key=lambda issue: issue["number"]) if issues else None


def publish_dashboard(client: Any, body: str) -> Dict[str, Any]:
    """Create or update the dashboard issue and pin it. Returns its number and URL.

    Pinning is best-effort: a repository pins at most three issues, and a
    dashboard that is current but unpinned is still useful.
    """

    body = _safe_body(body)
    issue = find_dashboard_issue(client)
    if issue is None:
        issue = client.create_issue(DASHBOARD_TITLE, body, [DASHBOARD_LABEL])
        action = "created"
    elif (issue.get("body") or "").strip() != body.strip():
        issue = client.edit_issue(int(issue["number"]), body=body)
        action = "updated"
    else:
        action = "unchanged"
    pinned = client.pin_issue(int(issue["number"]))
    return {
        "number": int(issue["number"]),
        "url": str(issue.get("html_url") or ""),
        "action": action,
        "pinned": pinned,
    }
