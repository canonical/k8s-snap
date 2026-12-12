#
# Copyright 2026 Canonical, Ltd.
#
import argparse
import io
import json
import re
import sys
import tempfile
import unittest
from datetime import datetime, timezone
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cmds import security  # noqa: E402

REPO = "canonical/k8s-snap"
ALERTS_URL = f"https://github.com/{REPO}/security/code-scanning"
WORKFLOW_URL = f"https://github.com/{REPO}/actions/workflows/security-triage.yaml"


def _alert(
    number: int,
    severity: str = "high",
    tool: str = "Trivy",
    age_days: int = 10,
    rule_id: str | None = None,
    branches: str = "release-1.32..1.37, main",
    summary: str = "google.golang.org/grpc: denial of service in stream handler",
) -> dict:
    rid = rule_id or f"CVE-2026-{10000 + number}"
    return {
        "id": f"{REPO}#{number}",
        "rule_id": rid,
        "severity": severity,
        "tool": tool,
        "age_days": age_days,
        "summary": summary,
        "link": f"https://github.com/{REPO}/security/code-scanning/{number}",
        "branches": branches,
    }


def _rendered_alert_rows(text: str) -> list[str]:
    return [line for line in text.splitlines() if line.startswith("| [")]


def _omitted_lines(text: str) -> list[str]:
    return [line for line in text.splitlines() if "omitted" in line.lower()]


class FetchCodeScanningAlertsTests(unittest.TestCase):
    def test_unscored_alerts_are_not_silently_dropped(self):
        """GitHub leaves `security_severity_level` unset for CVEs it can't score
        (e.g. Trivy findings with no CVSS vector yet). Those surface as SARIF
        level "note", same as genuinely informational findings. Dropping the
        whole "note" bucket hid real open vulnerabilities from every report.
        """
        raw_alerts = [
            {
                "number": 1,
                "created_at": "2026-01-01T00:00:00Z",
                "rule": {
                    "id": "CVE-2026-00001",
                    "severity": "note",
                    "security_severity_level": None,
                    "description": "Unscored CVE, no CVSS vector yet",
                },
                "tool": {"name": "Trivy"},
            },
            {
                "number": 2,
                "created_at": "2026-01-01T00:00:00Z",
                "rule": {
                    "id": "CVE-2026-00002",
                    "severity": "error",
                    "security_severity_level": "critical",
                    "description": "Scored critical CVE",
                },
                "tool": {"name": "Trivy"},
            },
        ]
        with (
            patch("cmds.security.tracked_branches", return_value=["main"]),
            patch("cmds.security._gh_list", return_value=raw_alerts),
        ):
            alerts = security.fetch_code_scanning_alerts(REPO)

        severities = {a["rule_id"]: a["severity"] for a in alerts}
        self.assertEqual(
            severities,
            {"CVE-2026-00001": "unrated", "CVE-2026-00002": "critical"},
        )


class SecurityTriageMessageTests(unittest.TestCase):
    def test_zero_alerts_summary_payload(self):
        today = datetime.now(timezone.utc).strftime("%Y-%m-%d")

        payload = security.build_summary_payload(REPO, [], set(), set())

        att = payload["attachments"][0]
        self.assertEqual(att["color"], "#36A64F")
        self.assertEqual(att["title"], f"✅ Security Triage — {today}")
        self.assertEqual(att["text"], f"📊 **0** open · [View alerts]({ALERTS_URL})")
        self.assertEqual(
            att["fallback"], f"Security Triage {today}: 0 alerts, 0 new, 0 resolved"
        )

    def test_zero_alerts_details_message_has_no_sections(self):
        text = security.build_details_message(REPO, [], set(), set(), is_first_run=True)

        self.assertEqual(text, "_No open alerts._")
        self.assertEqual(_omitted_lines(text), [])

    def test_all_resolved_still_reports_resolved_section(self):
        """When the last open alerts are resolved, all_alerts is empty but
        resolved_ids is not: the RESOLVED section must still render."""
        text = security.build_details_message(
            REPO, [], set(), {f"{REPO}#1", f"{REPO}#2"}, is_first_run=False
        )

        self.assertIn("### ✅ RESOLVED — gone since last run", text)
        self.assertIn(f"- ~{REPO}#1~", text)
        self.assertIn(f"- ~{REPO}#2~", text)

    def test_few_alerts_under_cap_preserves_all_rows_and_formatting(self):
        alerts = [
            _alert(
                1,
                severity="low",
                tool="Trivy",
                age_days=2,
                rule_id="CVE-2026-0001",
                branches="main",
                summary="Low issue",
            ),
            _alert(
                2,
                severity="critical",
                tool="CodeQL",
                age_days=9,
                rule_id="go/sql-injection",
                branches="all",
                summary="SQL query built from user input",
            ),
            _alert(
                3,
                severity="high",
                tool="CodeQL",
                age_days=12,
                rule_id="go/path-injection",
                branches="release-1.35",
                summary="Unvalidated path",
            ),
            _alert(
                4,
                severity="medium",
                tool="Trivy",
                age_days=4,
                rule_id="CVE-2026-0004",
                branches="release-1.34..1.36",
                summary="Medium issue",
            ),
        ]
        new_ids = {f"{REPO}#1", f"{REPO}#2"}
        resolved_ids = {f"{REPO}#99"}

        summary = security.build_summary_payload(REPO, alerts, new_ids, resolved_ids)
        summary_text = summary["attachments"][0]["text"]
        self.assertEqual(
            summary_text,
            "📊 **4** open · 🆕 **2** new · ✅ **1** resolved · 🔥 1 critical · 🔴 1 high"
            f" · [View alerts]({ALERTS_URL})",
        )

        text = security.build_details_message(
            REPO, alerts, new_ids, resolved_ids, is_first_run=False
        )

        self.assertEqual(
            text,
            "\n".join(
                [
                    "### 🆕 NEW — needs attention",
                    "| Rule | Tool | Severity | Branch | Description | Age |",
                    "|------|------|----------|--------|-------------|-----|",
                    f"| [go/sql-injection](https://github.com/{REPO}/security/code-scanning/2) "
                    "| CodeQL | 🔥 Critical | all | SQL query built from user input | 9d ⏰ |",
                    f"| [CVE-2026-0001](https://github.com/{REPO}/security/code-scanning/1) "
                    "| Trivy | 🟢 Low | main | Low issue | 2d |",
                    "",
                    "### 📋 KNOWN — previously reported",
                    "#### CodeQL (1 alerts) — 🔴 1 high",
                    "| Rule | Tool | Severity | Branch | Description | Age |",
                    "|------|------|----------|--------|-------------|-----|",
                    f"| [go/path-injection](https://github.com/{REPO}/security/code-scanning/3) "
                    "| CodeQL | 🔴 High | release-1.35 | Unvalidated path | 12d ⏰ |",
                    "",
                    "#### Trivy (1 alerts) — 🟡 1 medium",
                    "| Rule | Tool | Severity | Branch | Description | Age |",
                    "|------|------|----------|--------|-------------|-----|",
                    f"| [CVE-2026-0004](https://github.com/{REPO}/security/code-scanning/4) "
                    "| Trivy | 🟡 Medium | release-1.34..1.36 | Medium issue | 4d |",
                    "",
                    "### ✅ RESOLVED — gone since last run",
                    f"- ~{REPO}#99~",
                    "",
                    "---",
                    f"_Repo: `{REPO}` · [Workflow run]({WORKFLOW_URL})_",
                ]
            ),
        )
        self.assertEqual(_omitted_lines(text), [])

    def test_mixed_1300_alerts_respects_budget_order_and_omitted_count(self):
        severities = ("critical", "high", "medium", "low")
        tools = ("CodeQL", "Semgrep", "Trivy")
        alerts = [
            _alert(
                i,
                severity=severities[i % len(severities)],
                tool=tools[i % len(tools)],
                age_days=(i % 30) + 1,
            )
            for i in range(1, 1301)
        ]
        new_ids = {f"{REPO}#{i}" for i in range(1, 301)}
        resolved_ids = {f"{REPO}#9001", f"{REPO}#9002"}

        text = security.build_details_message(
            REPO, alerts, new_ids, resolved_ids, is_first_run=False
        )

        self.assertLessEqual(len(text), 15_000)

        new_pos = text.index("### 🆕 NEW")
        known_pos = text.index("### 📋 KNOWN")
        self.assertLess(new_pos, known_pos)

        new_section = text[new_pos:known_pos]
        new_rows = _rendered_alert_rows(new_section)
        self.assertGreater(len(new_rows), 0)
        self.assertIn("🔥 Critical", new_rows[0])
        self.assertIn("| 29d ⏰ |", new_rows[0])

        known_rows = _rendered_alert_rows(text[known_pos:])
        self.assertGreater(len(known_rows), 0)
        self.assertIn("🔥 Critical", known_rows[0])
        shown_rows = _rendered_alert_rows(text)
        expected_omitted = 1300 - len(shown_rows)
        omitted = _omitted_lines(text)
        self.assertEqual(len(omitted), 1)
        self.assertIn(ALERTS_URL, omitted[0])
        m = re.search(r"\b(\d+)\b", omitted[0])
        self.assertIsNotNone(m)
        self.assertEqual(int(m.group(1)), expected_omitted)

    def test_first_run_with_1300_alerts_stays_within_bounds(self):
        severities = ("critical", "high", "medium", "low")
        tools = ("CodeQL", "Semgrep", "Trivy")
        alerts = [
            _alert(
                i,
                severity=severities[i % len(severities)],
                tool=tools[i % len(tools)],
                age_days=(i % 45) + 1,
            )
            for i in range(1, 1301)
        ]
        new_ids = {a["id"] for a in alerts}

        text = security.build_details_message(
            REPO, alerts, new_ids, set(), is_first_run=True
        )

        self.assertLessEqual(len(text), 15_000)
        self.assertNotIn("### 📋 KNOWN", text)

        shown_rows = _rendered_alert_rows(text)
        self.assertGreater(len(shown_rows), 0)
        self.assertIn("🔥 Critical", shown_rows[0])
        self.assertNotIn("🟢 Low", shown_rows[-1])

        omitted = _omitted_lines(text)
        self.assertEqual(len(omitted), 1)
        self.assertIn(ALERTS_URL, omitted[0])
        m = re.search(r"\b(\d+)\b", omitted[0])
        self.assertIsNotNone(m)
        self.assertEqual(int(m.group(1)), 1300 - len(shown_rows))

    def test_no_new_alerts_with_1300_known_and_resolved_delta(self):
        alerts = [
            _alert(
                i,
                severity="high" if i % 2 else "low",
                tool="Trivy",
                age_days=i % 20 + 1,
            )
            for i in range(1, 1301)
        ]
        text = security.build_details_message(
            REPO, alerts, set(), {f"{REPO}#9999"}, is_first_run=False
        )

        self.assertLessEqual(len(text), 15_000)
        self.assertIn("### 🆕 No new alerts since last run", text)
        shown_rows = _rendered_alert_rows(text)
        self.assertGreater(len(shown_rows), 0)
        self.assertTrue(all("🔴 High" in row for row in shown_rows))
        omitted = _omitted_lines(text)
        self.assertEqual(len(omitted), 1)
        m = re.search(r"\b(\d+)\b", omitted[0])
        self.assertIsNotNone(m)
        self.assertEqual(int(m.group(1)), 1300 - len(shown_rows))

    def test_tight_budget_collapses_known_alerts_to_tool_severity_counts(self):
        tools = [f"Scanner-{t:02d}" for t in range(12)]
        severities = ("critical", "high", "medium", "low")
        alerts = []
        for i in range(1, 51):
            alerts.append(
                _alert(
                    i,
                    severity=severities[i % len(severities)],
                    tool="Trivy",
                    age_days=20,
                )
            )
        for i in range(51, 651):
            alerts.append(
                _alert(
                    i,
                    severity=severities[i % len(severities)],
                    tool=tools[(i - 51) % len(tools)],
                    age_days=15,
                )
            )
        new_ids = {f"{REPO}#{i}" for i in range(1, 51)}

        text = security.build_details_message(
            REPO, alerts, new_ids, set(), is_first_run=False
        )

        self.assertLessEqual(len(text), 15_000)

        new_pos = text.index("### 🆕 NEW")
        known_pos = text.index("### 📋 KNOWN")
        self.assertLess(new_pos, known_pos)

        new_rows = _rendered_alert_rows(text[new_pos:known_pos])
        known_rows = _rendered_alert_rows(text[known_pos:])
        self.assertGreater(len(new_rows), 0)
        self.assertEqual(len(known_rows), 0)

        for tool in tools:
            self.assertIn(tool, text[known_pos:])
            self.assertIn("50 alerts", text[known_pos:])

        omitted = _omitted_lines(text)
        self.assertEqual(len(omitted), 1)
        m = re.search(r"\b(\d+)\b", omitted[0])
        self.assertIsNotNone(m)
        self.assertEqual(int(m.group(1)), len(alerts) - len(new_rows))

    def test_large_resolved_and_long_rules_still_fit_hard_budget(self):
        alerts = [
            _alert(
                i,
                severity="critical",
                tool=f"Tool-{i:03d}",
                rule_id=f"very-long-rule-identifier-name-{'x' * 120}-{i}",
                age_days=30,
            )
            for i in range(1, 201)
        ]
        new_ids = {f"{REPO}#{i}" for i in range(1, 81)}
        resolved_ids = {f"{REPO}#{10_000 + i}" for i in range(600)}

        text = security.build_details_message(
            REPO, alerts, new_ids, resolved_ids, is_first_run=False
        )

        self.assertLessEqual(len(text), 15_000)

    def test_collapsed_known_truncation_keeps_highest_severity_tools_first(self):
        alerts = [_alert(i, severity="high", tool="Trivy") for i in range(1, 31)]
        for t in range(300):
            alerts.append(_alert(100 + t, severity="low", tool=f"A-Low-{t:03d}"))
        alerts.append(_alert(999, severity="critical", tool="Z-Critical-Scanner"))
        new_ids = {f"{REPO}#{i}" for i in range(1, 31)}

        text = security.build_details_message(
            REPO, alerts, new_ids, set(), is_first_run=False
        )

        self.assertLessEqual(len(text), 15_000)
        known_pos = text.index("### 📋 KNOWN")
        known_section = text[known_pos:]
        self.assertIn("more tools", known_section)
        self.assertIn("Z-Critical-Scanner", known_section)

    def test_cmd_triage_saves_full_alert_set_only_after_successful_post(self):
        alerts = [_alert(i) for i in range(1, 1301)]
        with tempfile.TemporaryDirectory() as tmp:
            state_file = Path(tmp) / "state.json"
            args = argparse.Namespace(
                repo=REPO,
                state_file=state_file,
                webhook="https://chat.example.com/hooks/abc",
                server="https://chat.example.com",
                bot_token="tok",
                channel_id="chan-1",
                dry_run=False,
                full=False,
            )

            with (
                patch("cmds.security.fetch_code_scanning_alerts", return_value=alerts),
                patch(
                    "cmds.security.post_summary_and_thread_details",
                    side_effect=SystemExit(2),
                ),
                patch("sys.stderr", io.StringIO()),
            ):
                with self.assertRaises(SystemExit):
                    security.cmd_triage(args)

            self.assertFalse(state_file.exists())

            posted: list[tuple] = []
            with (
                patch("cmds.security.fetch_code_scanning_alerts", return_value=alerts),
                patch(
                    "cmds.security.post_summary_and_thread_details",
                    side_effect=lambda *call_args: posted.append(call_args),
                ),
                patch("sys.stderr", io.StringIO()),
            ):
                rc = security.cmd_triage(args)

            self.assertEqual(rc, 0)
            self.assertEqual(len(posted), 1)
            webhook, summary_payload, server, token, channel_id, details_text = posted[
                0
            ]
            self.assertEqual(webhook, "https://chat.example.com/hooks/abc")
            self.assertEqual(server, "https://chat.example.com")
            self.assertEqual(token, "tok")
            self.assertEqual(channel_id, "chan-1")
            self.assertEqual(summary_payload["channel_id"], "chan-1")
            self.assertLessEqual(len(details_text), 15_000)
            saved = json.loads(state_file.read_text())
            self.assertEqual(len(saved["alert_ids"]), 1300)


if __name__ == "__main__":
    unittest.main()
