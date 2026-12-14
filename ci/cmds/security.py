#
# Copyright 2026 Canonical, Ltd.
#
"""
Security subcommands for ``k8s-ci``.

``security triage`` fetches open code scanning alerts across the default and
release branches, tracks new vs known alerts between runs, and posts a short
triage summary to Mattermost via incoming webhook, threading the full
new/known/resolved tables as a bot reply underneath. The report replaces
manual triage on the GitHub security page. Requires ``gh`` authenticated with a
token that can read code scanning alerts, plus a Mattermost bot token and
server URL to thread the details reply.

``security check-osv`` checks pinned build-scripts component versions against
the OSV vulnerability API.
"""

import argparse
import json
import os
import re
import sys
from collections import defaultdict
from datetime import datetime, timezone
from itertools import groupby
from pathlib import Path
from typing import Any

from cmds.github import gh_api
from cmds.mattermost import post_summary_and_thread_details
from cmds.osv import add_osv_cmd

DEFAULT_BRANCH = "main"
RELEASE_BRANCH = re.compile(r"release-(\d+)\.(\d+)")

# Alerts older than this are flagged as overdue
OVERDUE_DAYS = 7


# Mattermost caps posts at 16,383 runes; keep attachment text and JSON body safely below
MAX_TEXT_CHARS = 15_000
MAX_TEXT_UTF8_BYTES = 18_000
MAX_NEW_ROWS = 30
MAX_KNOWN_ROWS_PER_TOOL = 10
MAX_RESOLVED_ROWS = 20
TABLE_HEADER = (
    "| Rule | Tool | Severity | Branch | Description | Age |",
    "|------|------|----------|--------|-------------|-----|",
)
_ToolGroup = tuple[str, int, str, list[str], tuple[int, int]]


def add_security_cmds(parser: argparse.ArgumentParser) -> None:
    """Register security-related subcommands to the given CLI parser."""
    security_parser = parser.add_parser("security", help="Security tooling.")
    security_sub = security_parser.add_subparsers(
        dest="security_command", required=True, title="security commands"
    )

    p = security_sub.add_parser(
        "triage", help="Post open code scanning alerts to Mattermost."
    )
    p.add_argument(
        "--repo",
        default=os.environ.get("GITHUB_REPOSITORY", "canonical/k8s-snap"),
        help="Repository to triage (default: $GITHUB_REPOSITORY).",
    )
    p.add_argument(
        "--state-file",
        type=Path,
        default=Path("/tmp/security-triage-state.json"),
        help="Alert IDs from the previous run, used for delta detection.",
    )
    p.add_argument(
        "--webhook",
        "-w",
        help="Incoming webhook URL (or MATTERMOST_BOT_WEBHOOK_URL)",
    )
    p.add_argument("--server", help="Server URL (or MATTERMOST_SERVER)")
    p.add_argument("--bot-token", help="Bot token (or MATTERMOST_BOT_TOKEN)")
    p.add_argument(
        "--channel-id", help="Channel ID to post to (or MATTERMOST_CHANNEL_ID)"
    )
    p.add_argument(
        "--dry-run", action="store_true", help="Print the payload without posting"
    )
    p.add_argument("--full", action="store_true", help="Always post (even if no delta)")
    p.set_defaults(func=cmd_triage)

    add_osv_cmd(security_sub)


def _gh_list(endpoint: str) -> list[dict[str, Any]]:
    """Fetch a list endpoint; abort rather than triage on partial data."""
    data = gh_api(endpoint)
    if not isinstance(data, list):
        print(f"Error: could not fetch {endpoint}", file=sys.stderr)
        raise SystemExit(1)
    return data


def days_ago(iso_date: str) -> int:
    """Return number of days since the given ISO date string."""
    created = datetime.fromisoformat(iso_date.replace("Z", "+00:00"))
    return (datetime.now(timezone.utc) - created).days


def load_previous_state(state_file: Path) -> dict[str, Any]:
    """Load state from the previous run."""
    if state_file.exists():
        try:
            return json.loads(state_file.read_text())
        except json.JSONDecodeError:
            pass
    return {}


def save_state(state_file: Path, alert_ids: set[str]) -> None:
    """Persist current alert IDs for next run's delta comparison."""
    state_file.parent.mkdir(parents=True, exist_ok=True)
    state_file.write_text(
        json.dumps(
            {
                "alert_ids": sorted(alert_ids),
                "updated": datetime.now(timezone.utc).isoformat(),
            },
        )
    )


def _normalize_severity(rule: dict[str, Any]) -> str:
    """Map code scanning alert severity to a uniform level string."""
    sev = rule.get("security_severity_level", "") or ""
    if sev:
        return sev.lower()
    raw = rule.get("severity", "none").lower()
    return {"error": "high", "warning": "medium", "note": "unrated"}.get(raw, "none")


def _description_from_rule(rule: dict[str, Any]) -> str:
    """Extract a short description from a code scanning rule."""
    desc = rule.get("description") or rule.get("full_description") or ""
    if desc:
        return desc
    help_text = rule.get("help", "")
    if not help_text:
        return ""
    first_line = help_text.split("\n", 1)[0].strip()
    if first_line.startswith("`"):
        first_line = first_line.split("`:", 1)[-1].strip().lstrip("`")
    return first_line


def tracked_branches(repo: str) -> list[str]:
    """Release branches oldest to newest, followed by the default branch."""
    refs = _gh_list(f"/repos/{repo}/git/matching-refs/heads/release-")
    names = (r["ref"].removeprefix("refs/heads/") for r in refs)
    releases = sorted(
        (m for name in names if (m := RELEASE_BRANCH.fullmatch(name))),
        key=lambda m: (int(m[1]), int(m[2])),
    )
    return [m[0] for m in releases] + [DEFAULT_BRANCH]


def compact_branches(present: list[int], branches: list[str]) -> str:
    """Collapse adjacent release branches into ranges: 'release-1.32..1.35, main'."""
    if len(present) == len(branches):
        return "all"
    default_idx = len(branches) - 1
    releases = [i for i in present if i != default_idx]
    runs = []
    for _, run in groupby(enumerate(releases), key=lambda p: p[1] - p[0]):
        idx = [i for _, i in run]
        first, last = branches[idx[0]], branches[idx[-1]]
        runs.append(
            first if first == last else f"{first}..{last.removeprefix('release-')}"
        )
    if default_idx in present:
        runs.append(DEFAULT_BRANCH)
    return ", ".join(runs)


def _parse_alert(repo: str, a: dict[str, Any]) -> dict[str, Any]:
    rule = a.get("rule", {})
    created = a.get("created_at", "")
    alert_number = a.get("number", "")
    return {
        "id": f"{repo}#{alert_number}",
        "rule_id": rule.get("id", "unknown"),
        "severity": _normalize_severity(rule),
        "tool": a.get("tool", {}).get("name", "unknown"),
        "age_days": days_ago(created) if created else 0,
        "summary": _description_from_rule(rule),
        "link": f"https://github.com/{repo}/security/code-scanning/{alert_number}",
    }


def fetch_code_scanning_alerts(repo: str) -> list[dict[str, Any]]:
    """Fetch open, actionable code scanning alerts across tracked branches."""
    branches = tracked_branches(repo)
    raw_alerts: dict[int, dict[str, Any]] = {}
    seen_on: dict[int, list[int]] = defaultdict(list)
    for idx, branch in enumerate(branches):
        for raw in _gh_list(
            f"/repos/{repo}/code-scanning/alerts"
            f"?state=open&ref=refs/heads/{branch}&per_page=100"
        ):
            raw_alerts.setdefault(raw["number"], raw)
            seen_on[raw["number"]].append(idx)

    alerts = []
    for number, raw in raw_alerts.items():
        alert = _parse_alert(repo, raw)
        alert["branches"] = compact_branches(seen_on[number], branches)
        alerts.append(alert)
    return alerts


def severity_sort_key(alert: dict[str, Any]) -> tuple[int, int]:
    """Sort key: highest severity first, then oldest first."""
    rank = {"critical": 4, "high": 3, "medium": 2, "low": 1}.get(
        alert["severity"].lower(), 0
    )
    return (-rank, -alert["age_days"])


def sev_emoji(severity: str) -> str:
    return {
        "critical": "🔥",
        "high": "🔴",
        "medium": "🟡",
        "low": "🟢",
    }.get(severity.lower(), "⚪")


def format_alert_row(a: dict[str, Any]) -> str:
    """Format one alert as a markdown table row."""
    sev = a["severity"]
    sev_display = f"{sev_emoji(sev)} {sev.capitalize()}" if sev else "⚪ —"
    summary = a.get("summary", "").replace("\n", " ").replace("|", "\\|")
    if len(summary) > 55:
        summary = summary[:52] + "..."
    link_display = f"[{a['rule_id']}]({a['link']})"
    overdue = (
        " ⏰"
        if a["age_days"] > OVERDUE_DAYS
        and a["severity"].lower() in ("critical", "high")
        else ""
    )
    return (
        f"| {link_display} | {a['tool']} | {sev_display} | "
        f"{a['branches']} | {summary} | {a['age_days']}d{overdue} |"
    )


def _fits_budget(text: str) -> bool:
    return (
        len(text) <= MAX_TEXT_CHARS and len(text.encode("utf-8")) <= MAX_TEXT_UTF8_BYTES
    )


def _bisect_limit(upper: int, render_at_limit: Any) -> str:
    """Return the largest limit in 0..upper whose rendered text fits the budget."""
    best = render_at_limit(0)
    lo, hi = 1, upper
    while lo <= hi:
        mid = (lo + hi) // 2
        candidate = render_at_limit(mid)
        if _fits_budget(candidate):
            best = candidate
            lo = mid + 1
        else:
            hi = mid - 1
    return best


def _render_known_section(
    tool_groups: list[_ToolGroup],
    per_tool_limit: int,
    tool_limit: int,
) -> tuple[list[str], int]:
    if not tool_groups:
        return [], 0

    lines = ["### 📋 KNOWN — previously reported"]
    if per_tool_limit > 0:
        shown = 0
        for tool_name, count, sev_summary, rows, _ in tool_groups:
            lines.append(f"#### {tool_name} ({count} alerts) — {sev_summary}")
            lines.extend(TABLE_HEADER)
            kept = rows[:per_tool_limit]
            lines.extend(kept)
            lines.append("")
            shown += len(kept)
        return lines, shown

    prioritized = sorted(tool_groups, key=lambda g: (g[4], g[0]))
    for tool_name, count, sev_summary, _, _ in prioritized[:tool_limit]:
        lines.append(f"- **{tool_name}** ({count} alerts) — {sev_summary}")
    if tool_limit < len(tool_groups):
        lines.append(f"_...and {len(tool_groups) - tool_limit} more tools_")
    lines.append("")
    return lines, 0


def _render_resolved_section(
    sorted_resolved: list[str], resolved_limit: int
) -> list[str]:
    if not sorted_resolved:
        return []
    if resolved_limit == 0:
        return [f"### ✅ RESOLVED — {len(sorted_resolved)} gone since last run", ""]
    lines = ["### ✅ RESOLVED — gone since last run"]
    lines.extend(f"- ~{rid}~" for rid in sorted_resolved[:resolved_limit])
    if len(sorted_resolved) > resolved_limit:
        lines.append(f"_...and {len(sorted_resolved) - resolved_limit} more resolved_")
    lines.append("")
    return lines


def _assemble_text(
    repo: str,
    new_rows: list[str],
    has_new: bool,
    is_first_run: bool,
    tool_groups: list[_ToolGroup],
    sorted_resolved: list[str],
    total_alerts: int,
    new_limit: int,
    known_per_tool_limit: int,
    known_tool_limit: int,
    resolved_limit: int,
) -> str:
    lines: list[str] = []
    if has_new:
        lines.append("### 🆕 NEW — needs attention")
        if new_limit > 0:
            lines.extend(TABLE_HEADER)
            lines.extend(new_rows[:new_limit])
        lines.append("")
    elif not is_first_run:
        lines.extend(["### 🆕 No new alerts since last run", ""])

    known_lines, shown_known = _render_known_section(
        tool_groups, known_per_tool_limit, known_tool_limit
    )
    lines.extend(known_lines)

    shown_new = new_limit if has_new else 0
    omitted = total_alerts - (shown_new + shown_known)
    if omitted > 0:
        noun = "alert" if omitted == 1 else "alerts"
        alerts_url = f"https://github.com/{repo}/security/code-scanning"
        lines.extend(
            [
                f"_...and {omitted} {noun} omitted · [View all code scanning alerts]({alerts_url})_",
                "",
            ]
        )

    lines.extend(_render_resolved_section(sorted_resolved, resolved_limit))
    workflow_url = f"https://github.com/{repo}/actions/workflows/security-triage.yaml"
    lines.append(f"---\n_Repo: `{repo}` · [Workflow run]({workflow_url})_")
    return "\n".join(lines)


def _fit_message_text(
    repo: str,
    new_rows: list[str],
    has_new: bool,
    is_first_run: bool,
    tool_groups: list[_ToolGroup],
    sorted_resolved: list[str],
    total_alerts: int,
) -> str:
    """Shrink KNOWN before NEW so new alerts stay visible when the post budget is tight."""
    new_limit = len(new_rows)
    tool_limit = len(tool_groups)
    resolved_limit = min(len(sorted_resolved), MAX_RESOLVED_ROWS)

    def render(
        nl: int = new_limit,
        kpt: int = 0,
        ktl: int = tool_limit,
        rl: int = resolved_limit,
    ) -> str:
        return _assemble_text(
            repo,
            new_rows,
            has_new,
            is_first_run,
            tool_groups,
            sorted_resolved,
            total_alerts,
            nl,
            kpt,
            ktl,
            rl,
        )

    known_steps = (MAX_KNOWN_ROWS_PER_TOOL, 5, 0) if tool_groups else (0,)
    for kpt in known_steps:
        text = render(kpt=kpt)
        if _fits_budget(text):
            return text

    if resolved_limit > 0:
        text = render(rl=0)
        if _fits_budget(text):
            return text

    if tool_limit > 0 and _fits_budget(render(ktl=0, rl=0)):
        return _bisect_limit(tool_limit, lambda ktl: render(ktl=ktl, rl=0))

    return _bisect_limit(new_limit, lambda nl: render(nl=nl, ktl=0, rl=0))


def build_summary_payload(
    repo: str,
    all_alerts: list[dict[str, Any]],
    new_ids: set[str],
    resolved_ids: set[str],
) -> dict[str, Any]:
    """Build the concise Mattermost webhook summary; full detail is threaded separately."""
    today = datetime.now(timezone.utc).strftime("%Y-%m-%d")

    total = len(all_alerts)
    n_new = len(new_ids)
    n_resolved = len(resolved_ids)
    n_critical = sum(1 for a in all_alerts if a["severity"].lower() == "critical")
    n_high = sum(1 for a in all_alerts if a["severity"].lower() == "high")

    header_line = (
        f"📊 **{total}** open"
        + (f" · 🆕 **{n_new}** new" if n_new else "")
        + (f" · ✅ **{n_resolved}** resolved" if n_resolved else "")
        + (f" · 🔥 {n_critical} critical" if n_critical else "")
        + (f" · 🔴 {n_high} high" if n_high else "")
    )
    alerts_url = f"https://github.com/{repo}/security/code-scanning"
    text = f"{header_line} · [View alerts]({alerts_url})"

    if n_critical > 0:
        color = "#FF0000"
        status_emoji = "🚨"
    elif n_high > 0 or n_new:
        color = "#FFA500"
        status_emoji = "⚠️"
    else:
        color = "#36A64F"
        status_emoji = "✅"

    return {
        "attachments": [
            {
                "fallback": f"Security Triage {today}: {total} alerts, {n_new} new, {n_resolved} resolved",
                "title": f"{status_emoji} Security Triage — {today}",
                "text": text,
                "color": color,
            }
        ]
    }


def build_details_message(
    repo: str,
    all_alerts: list[dict[str, Any]],
    new_ids: set[str],
    resolved_ids: set[str],
    is_first_run: bool,
) -> str:
    """Build the NEW/KNOWN/RESOLVED tables posted as the threaded bot reply."""
    if not all_alerts and not resolved_ids:
        return "_No open alerts._"

    new_alerts = sorted(
        (a for a in all_alerts if a["id"] in new_ids), key=severity_sort_key
    )
    known_alerts = [a for a in all_alerts if a["id"] not in new_ids]

    by_tool: dict[str, list[dict[str, Any]]] = {}
    for a in known_alerts:
        by_tool.setdefault(a["tool"], []).append(a)
    tool_groups: list[_ToolGroup] = []
    for tool_name, tool_alerts in sorted(by_tool.items()):
        tool_alerts.sort(key=severity_sort_key)
        tool_groups.append(
            (
                tool_name,
                len(tool_alerts),
                _severity_summary(tool_alerts),
                [format_alert_row(a) for a in tool_alerts[:MAX_KNOWN_ROWS_PER_TOOL]],
                severity_sort_key(tool_alerts[0]),
            )
        )

    new_rows = [format_alert_row(a) for a in new_alerts[:MAX_NEW_ROWS]]
    return _fit_message_text(
        repo,
        new_rows,
        bool(new_alerts),
        is_first_run,
        tool_groups,
        sorted(resolved_ids),
        len(all_alerts),
    )


def _severity_summary(alerts: list[dict[str, Any]]) -> str:
    """One-line severity breakdown for a group."""
    counts: dict[str, int] = {}
    for a in alerts:
        sev = a["severity"].lower() if a["severity"] else "unrated"
        counts[sev] = counts.get(sev, 0) + 1
    parts = []
    for sev in ("critical", "high", "medium", "low", "unrated"):
        if sev in counts:
            parts.append(
                f"{sev_emoji(sev) if sev != 'unrated' else '⚪'} {counts[sev]} {sev}"
            )
    return ", ".join(parts) if parts else "—"


def cmd_triage(args: argparse.Namespace) -> int:
    """Fetch open alerts and post the triage summary when anything changed."""
    webhook = args.webhook or os.environ.get("MATTERMOST_BOT_WEBHOOK_URL")
    server = args.server or os.environ.get("MATTERMOST_SERVER")
    token = args.bot_token or os.environ.get("MATTERMOST_BOT_TOKEN")
    channel_id = args.channel_id or os.environ.get("MATTERMOST_CHANNEL_ID")

    if not args.dry_run and not (webhook and server and token and channel_id):
        print(
            "Error: --webhook, --server, --bot-token, and --channel-id "
            "(or their env vars) are required",
            file=sys.stderr,
        )
        return 1

    print(f"Fetching alerts for {args.repo}...", file=sys.stderr)
    all_alerts = fetch_code_scanning_alerts(args.repo)
    print(f"  {args.repo}: {len(all_alerts)} open alerts", file=sys.stderr)

    # Delta detection
    current_ids = {a["id"] for a in all_alerts}
    prev_state = load_previous_state(args.state_file)
    previous_ids = set(prev_state.get("alert_ids", []))
    is_first_run = not prev_state

    new_ids = current_ids - previous_ids
    resolved_ids = previous_ids - current_ids

    has_delta = bool(new_ids or resolved_ids)
    if not has_delta and not args.full and not is_first_run:
        print("No changes since last run — skipping post.", file=sys.stderr)
        if args.dry_run:
            print(
                json.dumps(
                    {
                        "skipped": True,
                        "reason": "no delta",
                        "total_open": len(all_alerts),
                    }
                )
            )
        return 0

    summary_payload = build_summary_payload(
        args.repo, all_alerts, new_ids, resolved_ids
    )
    details_text = build_details_message(
        args.repo, all_alerts, new_ids, resolved_ids, is_first_run
    )

    if channel_id:
        summary_payload["channel_id"] = channel_id

    if args.dry_run:
        print("=== SUMMARY ===")
        print(json.dumps(summary_payload, indent=2, ensure_ascii=False))
        print("=== DETAILS ===")
        print(details_text)
        return 0

    post_summary_and_thread_details(
        webhook, summary_payload, server, token, channel_id, details_text
    )
    print("Posted to Mattermost successfully.", file=sys.stderr)
    # Save state only after a successful post so a delivery failure does not
    # suppress the delta notification on the next run.
    save_state(args.state_file, current_ids)
    return 0
