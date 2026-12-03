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


class SecurityTriageMessageTests(unittest.TestCase):
    def test_zero_alerts_renders_without_omitted_line(self):
        today = datetime.now(timezone.utc).strftime("%Y-%m-%d")

        payload = security.build_message(REPO, [], set(), set(), is_first_run=True)

        att = payload["attachments"][0]
        self.assertEqual(att["color"], "#36A64F")
        self.assertEqual(att["title"], f"✅ Security Triage — {today}")
        self.assertEqual(
            att["text"],
            "\n".join(
                [
                    "📊 **0** open",
                    "",
                    "---",
                    f"_Repo: `{REPO}` · [Workflow run]({WORKFLOW_URL})_",
                ]
            ),
        )
        self.assertEqual(_omitted_lines(att["text"]), [])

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

        payload = security.build_message(
            REPO, alerts, new_ids, resolved_ids, is_first_run=False
        )
        text = payload["attachments"][0]["text"]

        self.assertEqual(
            text,
            "\n".join(
                [
                    "📊 **4** open · 🆕 **2** new · ✅ **1** resolved · 🔥 1 critical · 🔴 1 high",
                    "",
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

        payload = security.build_message(
            REPO, alerts, new_ids, resolved_ids, is_first_run=False
        )
        text = payload["attachments"][0]["text"]
        encoded = json.dumps(payload, ensure_ascii=False).encode("utf-8")

        self.assertLessEqual(len(text), 15_000)
        self.assertLess(len(encoded), 20_000)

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

        payload = security.build_message(
            REPO, alerts, new_ids, set(), is_first_run=True
        )
        text = payload["attachments"][0]["text"]
        encoded = json.dumps(payload, ensure_ascii=False).encode("utf-8")

        self.assertLessEqual(len(text), 15_000)
        self.assertLess(len(encoded), 20_000)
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
        payload = security.build_message(
            REPO, alerts, set(), {f"{REPO}#9999"}, is_first_run=False
        )
        text = payload["attachments"][0]["text"]
        encoded = json.dumps(payload, ensure_ascii=False).encode("utf-8")

        self.assertLessEqual(len(text), 15_000)
        self.assertLess(len(encoded), 20_000)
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

        payload = security.build_message(
            REPO, alerts, new_ids, set(), is_first_run=False
        )
        text = payload["attachments"][0]["text"]
        encoded = json.dumps(payload, ensure_ascii=False).encode("utf-8")

        self.assertLessEqual(len(text), 15_000)
        self.assertLess(len(encoded), 20_000)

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

        payload = security.build_message(
            REPO, alerts, new_ids, resolved_ids, is_first_run=False
        )
        text = payload["attachments"][0]["text"]
        encoded = json.dumps(payload, ensure_ascii=False).encode("utf-8")

        self.assertLessEqual(len(text), 15_000)
        self.assertLess(len(encoded), 20_000)

    def test_collapsed_known_truncation_keeps_highest_severity_tools_first(self):
        alerts = [_alert(i, severity="high", tool="Trivy") for i in range(1, 31)]
        for t in range(300):
            alerts.append(_alert(100 + t, severity="low", tool=f"A-Low-{t:03d}"))
        alerts.append(_alert(999, severity="critical", tool="Z-Critical-Scanner"))
        new_ids = {f"{REPO}#{i}" for i in range(1, 31)}

        payload = security.build_message(
            REPO, alerts, new_ids, set(), is_first_run=False
        )
        text = payload["attachments"][0]["text"]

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
                channel_id="chan-1",
                dry_run=False,
                full=False,
            )

            with (
                patch("cmds.security.fetch_code_scanning_alerts", return_value=alerts),
                patch("cmds.security.post_webhook", side_effect=SystemExit(2)),
                patch("sys.stderr", io.StringIO()),
            ):
                with self.assertRaises(SystemExit):
                    security.cmd_triage(args)

            self.assertFalse(state_file.exists())

            posted: list[dict] = []
            with (
                patch("cmds.security.fetch_code_scanning_alerts", return_value=alerts),
                patch(
                    "cmds.security.post_webhook",
                    side_effect=lambda _url, body: posted.append(body),
                ),
                patch("sys.stderr", io.StringIO()),
            ):
                rc = security.cmd_triage(args)

            self.assertEqual(rc, 0)
            self.assertEqual(len(posted), 1)
            self.assertLessEqual(len(posted[0]["attachments"][0]["text"]), 15_000)
            saved = json.loads(state_file.read_text())
            self.assertEqual(len(saved["alert_ids"]), 1300)


if __name__ == "__main__":
    unittest.main()
