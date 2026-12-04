#
# Copyright 2026 Canonical, Ltd.
#
"""Deterministic Markdown reports for CI failure metrics."""

from __future__ import annotations

import calendar
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence

from metrics import describe
from metrics.rollup import (
    PER_SUBSTRATE,
    delta,
    signature_catalogue,
    top_signatures,
)

CLASS_OWNER_HINT = {
    "infra.runner": "CI/infra",
    "infra.provisioning": "CI/infra",
    "external.dependency": "external dependency",
    "ci.config": "CI owners",
    "product.bug": "product team",
    "test.bug": "test owners",
    "unknown": "unowned triage",
}


def write_reports(
    reports_dir: Path,
    signatures_dir: Path,
    rollups: Sequence[Dict[str, Any]],
    catalogue: Sequence[Dict[str, Any]],
    open_issue_rows: Optional[Sequence[Dict[str, Any]]] = None,
) -> tuple[Path, Path]:
    """Write committed human-facing report exports."""

    latest_path = reports_dir / "latest.md"
    catalogue_path = signatures_dir / "catalogue.md"
    _write_text(latest_path, render_latest_markdown(rollups, open_issue_rows))
    _write_text(catalogue_path, render_catalogue_markdown(catalogue))
    return latest_path, catalogue_path


def build_catalogue(conn: Any) -> List[Dict[str, Any]]:
    """Return the current signature catalogue payload."""

    return signature_catalogue(conn)


def render_latest_markdown(
    rollups: Sequence[Dict[str, Any]],
    open_issue_rows: Optional[Sequence[Dict[str, Any]]] = None,
) -> str:
    """Render the latest trend report with attribution and integrity up front."""

    lines: List[str] = ["# CI failure report", ""]
    if not rollups:
        lines.append("_No CI metrics have been ingested._")
        return "\n".join(lines) + "\n"

    latest = rollups[-1]
    previous = rollups[-2] if len(rollups) > 1 else None
    lines.append(
        f"Data period: `{latest['period']}`"
        + (
            f" (through `{latest['data_through']}`)"
            if latest.get("data_through")
            else ""
        )
    )
    lines.append("")
    lines.extend(_attribution_and_delta(latest, previous))
    lines.append("")
    lines.extend(_headline_table(rollups))
    lines.append("")
    lines.extend(_class_table(latest))
    lines.append("")
    lines.extend(_integrity_section(latest, previous))
    lines.append("")
    lines.extend(_signature_section(latest))
    lines.append("")
    lines.extend(_open_issues_section(open_issue_rows))
    lines.append("")
    lines.append(
        f"_Derived from durable facts at report time. Rollup v{latest['rollup_version']}._"
    )
    return "\n".join(lines) + "\n"


def render_digest_markdown(
    rollups: Sequence[Dict[str, Any]],
    report_url: Optional[str] = None,
    open_issue_rows: Optional[Sequence[Dict[str, Any]]] = None,
    repo: Optional[str] = None,
    pending: Optional[Sequence[Any]] = None,
    dashboard_url: Optional[str] = None,
) -> str:
    """Render the Mattermost digest: a few plain sentences and the open issues.

    A chat digest is read in seconds, so it says what changed in words and
    leaves the metric definitions to the committed report. Issue links are
    absolute because Mattermost does not link a bare ``#123``.
    """

    lines: List[str] = ["#### CI failure digest", ""]
    if not rollups:
        lines.append("_No CI metrics have been ingested yet._")
        return "\n".join(lines) + "\n"

    latest = rollups[-1]
    previous = rollups[-2] if len(rollups) > 1 else None
    lines.extend(_digest_overview(latest, previous))
    lines.append("")
    issue_url = f"https://github.com/{repo}/issues/{{number}}" if repo else None
    count = len(open_issue_rows or [])
    lines.extend(
        _open_issues_section(
            open_issue_rows,
            heading=f"**Open CI issues ({count})**",
            issue_url=issue_url,
        )
    )
    if pending:
        lines.append("")
        lines.extend(_pending_section(pending))
    links = []
    if dashboard_url:
        links.append(f"[Dashboard with charts]({dashboard_url})")
    if report_url:
        links.append(f"[Full report and signature catalogue]({report_url})")
    if links:
        lines.append("")
        lines.append(" · ".join(links))
    return "\n".join(lines) + "\n"


MAX_PENDING_GROUPS = 8


def _pending_section(pending: Sequence[Any]) -> List[str]:
    """Group eligible, not-yet-filed signatures by the rule that classified them.

    One incident often spreads one cause over many tests (a node that never
    becomes Ready fails every test that waits for it), so a row per rule says
    more than a row per signature.
    """

    groups: Dict[str, List[Any]] = {}
    for candidate in pending:
        groups.setdefault(candidate.rule_id, []).append(candidate)
    ranked = sorted(
        groups.items(),
        key=lambda item: (-sum(c.occurrences for c in item[1]), item[0]),
    )
    jobs = sum(c.occurrences for c in pending)
    lines = [
        f"**Not yet filed: {len(pending)} recurring failures in {jobs} jobs**",
        "",
        "| Cause | Type | Variants | Jobs | Runs | Example |",
        "|---|---|---:|---:|---:|---|",
    ]
    for rule_id, members in ranked[:MAX_PENDING_GROUPS]:
        example = max(members, key=lambda c: (c.occurrences, c.last_seen))
        runs = {_run_of(url) for c in members for _s, _j, url in c.failures}
        what = describe.describe(example.test_selectors, example.exemplar_excerpt)
        if example.failures:
            what = f"[{what.replace(']', ')')}]({example.failures[0][2]})"
        lines.append(
            "| {cause} | {klass} | {count} | {jobs} | {runs} | {what} |".format(
                cause=_cause(rule_id),
                klass=describe.class_name(example.failure_class),
                count=len(members),
                jobs=sum(c.occurrences for c in members),
                runs=len(runs) or max(c.runs_seen for c in members),
                what=what.replace("|", "\\|"),
            )
        )
    if len(ranked) > MAX_PENDING_GROUPS:
        lines.append("")
        lines.append(f"…and {len(ranked) - MAX_PENDING_GROUPS} more causes.")
    return lines


def _cause(rule_id: str) -> str:
    """``product-node-never-ready`` -> "node never ready"."""

    words = rule_id.split("-")
    if words and words[0] in ("infra", "external", "ci", "product", "test"):
        words = words[1:]
    return " ".join(words) or rule_id


def _run_of(job_url: str) -> str:
    return job_url.split("/job/", 1)[0]


def _period_name(period: str) -> str:
    try:
        year, month = (int(part) for part in period.split("-", 1))
        return f"{calendar.month_name[month]} {year}"
    except (ValueError, IndexError):
        return period


def _digest_overview(
    latest: Dict[str, Any], previous: Optional[Dict[str, Any]]
) -> List[str]:
    total = int(latest.get("jobs_total") or 0)
    failed = int(latest.get("jobs_failure") or 0)
    rate = latest.get("m3_job_failure_rate")
    sentence = (
        f"**{failed:,} of {total:,} CI jobs failed in "
        f"{_period_name(str(latest.get('period', '')))}"
    )
    sentence += f" ({rate:.1f}%)**" if rate is not None else "**"
    before = previous.get("m3_job_failure_rate") if previous else None
    if previous and before is not None and rate is not None:
        trend = "down" if rate < before else "up" if rate > before else "unchanged"
        sentence += (
            f", {trend} from {before:.1f}% in "
            f"{_period_name(str(previous.get('period', '')))}"
        )
    lines = [sentence + "."]
    classes = _ranked_classes(latest.get("m3_by_class") or {})
    if classes:
        parts = [
            f"{int(payload['count'])} "
            f"{describe.class_name(name, int(payload['count']))}"
            for name, payload in classes[:4]
        ]
        lines += ["", "Where they come from: " + " · ".join(parts) + "."]
    return lines


def render_catalogue_markdown(catalogue: Sequence[Dict[str, Any]]) -> str:
    """Render the deterministic signature catalogue."""

    lines = [
        "# CI failure signature catalogue",
        "",
        "| Signature | Occurrences | Runs | Class | Rule | State | First seen | Last seen | Contexts |",
        "|---|---:|---:|---|---|---|---|---|---|",
    ]
    for row in catalogue:
        contexts = ", ".join(
            f"{ctx['substrate']}:{ctx['occurrences']}"
            + (
                f" {_class_label(ctx)}"
                if row.get("failure_class") == PER_SUBSTRATE
                else ""
            )
            for ctx in row.get("contexts", [])
        )
        lines.append(
            "| `{signature_id}` | {occurrences} | {runs_seen} | {klass} | {rule} | "
            "{state} | {first} | {last} | {contexts} |".format(
                signature_id=row["signature_id"],
                occurrences=row["occurrences"],
                runs_seen=row["runs_seen"],
                klass=_class_label(row),
                rule=row.get("rule_id") or "_unowned_",
                state=row.get("state") or "",
                first=row.get("first_seen") or "",
                last=row.get("last_seen") or "",
                contexts=contexts,
            )
        )
    return "\n".join(lines) + "\n"


def _attribution_and_delta(
    latest: Dict[str, Any], previous: Optional[Dict[str, Any]]
) -> List[str]:
    lines = ["## Attribution and delta", ""]
    lines.append(
        "- Observed failed jobs: {failed}/{total} = {rate}{change}".format(
            failed=latest["jobs_failure"],
            total=latest["jobs_total"],
            rate=_format_rate(
                latest.get("m3_job_failure_rate"), latest.get("jobs_total"), "jobs"
            ),
            change=_format_delta(delta(latest, previous, "m3_job_failure_rate")),
        )
    )
    lines.append(
        "- Failure pressure including blocked jobs: {rate}{change}".format(
            rate=_format_rate(
                latest.get("m11_failure_pressure_rate"),
                latest.get("m11_failure_pressure_denominator"),
                "jobs plus blocked",
            ),
            change=_format_delta(delta(latest, previous, "m11_failure_pressure_rate")),
        )
    )

    classes = list(_ranked_classes(latest.get("m3_by_class") or {}))
    if not classes:
        lines.append("- No failed jobs have classified facts yet.")
        return lines

    name, payload = classes[0]
    lines.append(
        "- Top attribution: `{}` owned by {} ({} of inspected failures).".format(
            name,
            CLASS_OWNER_HINT.get(name, "unknown owner"),
            _format_rate(
                payload.get("share"), latest.get("m9_failed_job_facts"), "facts"
            ),
        )
    )
    return lines


def _open_issues_section(
    rows: Optional[Sequence[Dict[str, Any]]],
    heading: str = "## Open CI-filed issues",
    issue_url: Optional[str] = None,
    trend_url: Optional[str] = None,
) -> List[str]:
    """Render the open-issue-bridge backlog, oldest first, with age in days.

    Surfaces anything the bridge has filed and not yet closed, so nothing sits
    untriaged indefinitely (delivery plan, Movement 3, "Closing the loop").
    ``issue_url`` is a format string with ``{number}``, for renderers that do
    not link ``#123`` themselves; ``trend_url``, also with ``{number}``, adds a
    link to the issue's page on the CI failures website.
    """

    lines = [heading, ""]
    if not rows:
        lines.append("_No open CI-filed issues._")
        return lines
    lines.append("| Issue | What is failing | Type | Failures | Open for |")
    lines.append("|---|---|---|---:|---|")
    for row in rows:
        number = row["issue_number"]
        link = (
            f"[#{number}]({issue_url.format(number=number)})"
            if issue_url
            else f"#{number}"
        )
        if trend_url:
            link += f" ([trend]({trend_url.format(number=number)}))"
        what = describe.describe(
            row.get("tests") or [], row.get("exemplar_excerpt") or ""
        )
        age = row.get("age_days")
        lines.append(
            "| {link} | {what} | {klass} | {occurrences} | {age} |".format(
                link=link,
                what=what.replace("|", "\\|"),
                klass=describe.class_name(row.get("failure_class") or "unknown"),
                occurrences=row.get("last_reported_occurrences", 0),
                age=_age(age),
            )
        )
    return lines


def _age(days: Optional[int]) -> str:
    if days is None:
        return "n/a"
    if days == 0:
        return "today"
    return "1 day" if days == 1 else f"{days} days"


def _headline_table(rollups: Sequence[Dict[str, Any]]) -> List[str]:
    lines = [
        "## Headline metrics",
        "",
        "| Period | Runs | Failed jobs | Failure rate | Scheduled green | "
        "PR first-pass | Unclassified | M12 fact coverage |",
        "|---|---:|---:|---|---|---|---|---|",
    ]
    for row in rollups:
        lines.append(
            "| {period} | {runs} | {failed} | {failure} | {scheduled} | {pr} | "
            "{unclassified} | {coverage} |".format(
                period=row["period"],
                runs=row["runs"],
                failed=row["jobs_failure"],
                failure=_format_rate(
                    row.get("m3_job_failure_rate"), row.get("jobs_total"), "jobs"
                ),
                scheduled=_format_rate(
                    row.get("m1_scheduled_green_rate"),
                    row.get("m1_scheduled_runs"),
                    "runs",
                ),
                pr=_format_rate(
                    row.get("m2_pr_first_pass_rate"), row.get("m2_pr_runs"), "runs"
                ),
                unclassified=_format_rate(
                    row.get("m9_unclassified_rate"),
                    row.get("m9_failed_job_facts"),
                    "facts",
                ),
                coverage=_format_rate(
                    row.get("m12_failed_job_fact_coverage"),
                    row.get("m12_failed_job_fact_denominator"),
                    "expected failed jobs",
                ),
            )
        )
    return lines


def _class_table(latest: Dict[str, Any]) -> List[str]:
    lines = [
        "## Failure attribution",
        "",
        "| Class | Count | Share | Owner |",
        "|---|---:|---|---|",
    ]
    rows = list(_ranked_classes(latest.get("m3_by_class") or {}))
    if not rows:
        lines.append("| _none_ | 0 | n/a | n/a |")
        return lines
    for name, payload in rows:
        lines.append(
            f"| `{name}` | {payload['count']} | "
            f"{_format_rate(payload.get('share'), latest.get('m9_failed_job_facts'), 'facts')} | "
            f"{CLASS_OWNER_HINT.get(name, 'unknown owner')} |"
        )
    return lines


def _integrity_section(
    latest: Dict[str, Any], previous: Optional[Dict[str, Any]]
) -> List[str]:
    lines = [
        "## Integrity metrics",
        "",
        "These are report metrics, not appendix material: they show whether "
        "apparent improvement came from running less.",
        "",
        "- M9 unclassified share: {rate}{change}".format(
            rate=_format_rate(
                latest.get("m9_unclassified_rate"),
                latest.get("m9_failed_job_facts"),
                "failed job facts",
            ),
            change=_format_delta(delta(latest, previous, "m9_unclassified_rate")),
        ),
        "- M11 jobs blocked by failed `Prepare Environment`: {blocked} across {prepare} prepare job(s).".format(
            blocked=latest.get("m11_jobs_not_run_due_to_prepare", 0),
            prepare=latest.get("m11_failed_prepare_jobs", 0),
        ),
        "- M12 failed-job fact coverage: {coverage}.".format(
            coverage=_format_rate(
                latest.get("m12_failed_job_fact_coverage"),
                latest.get("m12_failed_job_fact_denominator"),
                "expected failed jobs",
            )
        ),
        "- M12 log availability among failed job facts: {coverage}.".format(
            coverage=_format_rate(
                latest.get("m12_log_available_rate"),
                latest.get("m9_failed_job_facts"),
                "failed job facts",
            )
        ),
    ]
    tests = latest.get("m10_tests_collected") or []
    lines.extend(["", "### M10 tests collected per config", ""])
    if not tests:
        lines.append("_No collected-test counts were stored for this period._")
        return lines
    lines.extend(["| Config | Min | Median | Max |", "|---|---:|---:|---:|"])
    for row in tests:
        lines.append(
            f"| `{row['config']}` | {row['min']} | {row['median']} | {row['max']} |"
        )
    return lines


def _signature_section(latest: Dict[str, Any]) -> List[str]:
    lines = [
        "## Top signatures",
        "",
        "| Signature | Occurrences | Runs | Class | Rule | Tests | Configs | Example |",
        "|---|---:|---:|---|---|---:|---:|---|",
    ]
    signatures = top_signatures(latest)
    if not signatures:
        lines.append("| _none_ | 0 | 0 | n/a | n/a | 0 | 0 | |")
        return lines
    for sig in signatures:
        url = sig.get("exemplar_job_url")
        example = f"[job]({url})" if url else ""
        lines.append(
            "| `{signature}` | {occurrences} | {runs} | {klass} | {rule} | "
            "{tests} | {configs} | {example} |".format(
                signature=sig["signature_id"],
                occurrences=sig["occurrences"],
                runs=sig["runs_seen"],
                klass=_class_label(sig),
                rule=sig.get("rule_id") or "_unowned_",
                tests=sig.get("tests_affected_count", 0),
                configs=sig.get("configs_affected_count", 0),
                example=example,
            )
        )
    return lines


def _ranked_classes(
    rows: Dict[str, Dict[str, Any]],
) -> List[tuple[str, Dict[str, Any]]]:
    return sorted(rows.items(), key=lambda item: (-int(item[1]["count"]), item[0]))


def _format_rate(value: Optional[float], denominator: Optional[int], noun: str) -> str:
    if value is None or not denominator:
        return "n/a"
    return f"{value:.1f}% (n={denominator} {noun})"


def _format_delta(value: Optional[float]) -> str:
    if value is None:
        return ""
    if value == 0:
        return " (no change)"
    return f" ({value:+.1f} pp)"


def _class_label(row: Dict[str, Any]) -> str:
    subclass = row.get("subclass")
    return row.get("failure_class", "unknown") + (f"/{subclass}" if subclass else "")


def _write_text(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.exists() and path.read_text(encoding="utf-8") == text:
        return
    path.write_text(text, encoding="utf-8")
