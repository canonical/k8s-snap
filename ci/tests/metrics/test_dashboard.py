#
# Copyright 2026 Canonical, Ltd.
#
"""CI health dashboard tests."""

import sqlite3
import sys
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from typing import Any, Dict, List, Optional, Sequence
from unittest import mock
from urllib.parse import unquote

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

from metrics.dashboard import (  # noqa: E402
    DASHBOARD_LABEL,
    DASHBOARD_MARKER,
    daily_trend,
    explore_url,
    publish_dashboard,
    render_dashboard_markdown,
)
from metrics.issues import GitHubIssueClient  # noqa: E402
from metrics.report import render_digest_markdown  # noqa: E402
from metrics.rollup import derive_rollups, open_issue_backlog  # noqa: E402
from metrics.store import dump_explore_sql  # noqa: E402
from tests.metrics.test_rollup_report import (  # noqa: E402
    _db,
    _insert_failed_job,
    _insert_open_issue,
    _insert_run,
    _insert_signature,
)

REPO = "canonical/k8s-snap"


def _unclassified_signature(conn: sqlite3.Connection, signature_id: str) -> None:
    conn.execute(
        """
        INSERT INTO signatures (
            signature_id, normalised_pattern, exemplar_excerpt, exemplar_job_id,
            normaliser_version, extractor_version
        ) VALUES (?, 'pattern', 'exemplar', NULL, 1, 1)
        """,
        (signature_id,),
    )


def _store() -> sqlite3.Connection:
    """Two nightly runs and one weekly: three node-never-ready jobs, one unknown."""

    conn = _db()
    conn.execute(
        "INSERT INTO workflows (workflow_id, name, file) "
        "VALUES (3, 'Weekly', 'weekly-test.yaml')"
    )
    _insert_run(conn, 100, jobs_failure=2, started_at="2026-10-12T00:00:00Z")
    _insert_run(conn, 101, jobs_failure=1, started_at="2026-10-13T00:00:00Z")
    _insert_run(
        conn, 102, workflow_id=3, jobs_failure=1, started_at="2026-10-13T01:00:00Z"
    )
    _insert_signature(
        conn,
        "aaaaaaaaaaaaaaaa",
        1001,
        failure_class="product.bug",
        rule_id="product-node-never-ready",
    )
    _unclassified_signature(conn, "bbbbbbbbbbbbbbbb")
    _insert_failed_job(conn, 100, 1001, "aaaaaaaaaaaaaaaa")
    _insert_failed_job(conn, 100, 1002, "bbbbbbbbbbbbbbbb")
    _insert_failed_job(conn, 101, 1003, "aaaaaaaaaaaaaaaa")
    _insert_failed_job(conn, 102, 1004, "aaaaaaaaaaaaaaaa")
    _insert_open_issue(conn, "aaaaaaaaaaaaaaaa", 42)
    return conn


def _render(conn: sqlite3.Connection, **kwargs: Any) -> str:
    return render_dashboard_markdown(
        conn, derive_rollups(conn), open_issue_backlog(conn), repo=REPO, **kwargs
    )


class DashboardRenderTest(unittest.TestCase):
    def test_daily_trend_sums_runs_per_day_oldest_first(self) -> None:
        trend = daily_trend(_store())

        self.assertEqual([day["day"] for day in trend], ["2026-10-12", "2026-10-13"])
        self.assertEqual([day["runs"] for day in trend], [1, 2])
        self.assertEqual([day["failed"] for day in trend], [2, 2])
        self.assertEqual([day["unclassified"] for day in trend], [1, 0])

    def test_page_has_trend_and_class_charts(self) -> None:
        page = _render(_store())

        self.assertIn(DASHBOARD_MARKER, page)
        self.assertIn("xychart-beta", page)
        self.assertIn('x-axis ["10-12", "10-13"]', page)
        self.assertIn("bar [2, 2]", page)
        self.assertIn("line [1, 0]", page)
        self.assertIn("pie showData", page)
        # Slices are coloured by class, largest first, not by theme position.
        self.assertIn('"pie1": "#e5534b", "pie2": "#8b949e"', page)
        self.assertIn('"Product bugs" : 3', page)
        self.assertIn('"Unclassified" : 1', page)

    def test_top_causes_group_by_rule_and_link_open_issues(self) -> None:
        page = _render(_store())

        self.assertIn(
            "| node never ready (`product-node-never-ready`) | Product bug | 3 | 3 |",
            page,
        )
        self.assertIn(f"[#42](https://github.com/{REPO}/issues/42)", page)
        self.assertIn("| _no rule yet_ | Unclassified | 1 | 1 |", page)
        self.assertLess(page.index("node never ready"), page.index("_no rule yet_"))

    def test_page_links_the_report_board_and_datasette(self) -> None:
        page = _render(_store(), board_url="https://github.com/orgs/x/projects/1")

        self.assertIn("[Issue board](https://github.com/orgs/x/projects/1)", page)
        self.assertIn(f"https://github.com/{REPO}/blob/ci-metrics/", page)
        self.assertIn("https://lite.datasette.io/?sql=", page)
        self.assertIn("[unclassified failures](", page)

    def test_page_is_a_pure_function_of_the_store(self) -> None:
        conn = _store()
        self.assertEqual(_render(conn), _render(conn))

    def test_empty_store_says_so(self) -> None:
        page = render_dashboard_markdown(_db(), [], [], repo=REPO)

        self.assertIn("No CI metrics have been ingested yet", page)

    def test_explore_url_points_at_the_published_dump_and_query(self) -> None:
        url = explore_url(REPO, query="SELECT  1\nFROM jobs")

        source, _, fragment = url.partition("#")
        self.assertEqual(
            unquote(source.split("?sql=", 1)[1]),
            f"https://raw.githubusercontent.com/{REPO}/ci-metrics/"
            "ci/metrics-data/reports/explore.sql",
        )
        self.assertEqual(unquote(fragment), "/data?sql=SELECT 1 FROM jobs")

    def test_digest_links_the_dashboard(self) -> None:
        conn = _store()
        digest = render_digest_markdown(
            derive_rollups(conn),
            "https://example.invalid/report",
            dashboard_url="https://example.invalid/issues/7",
        )

        self.assertIn(
            "[Dashboard with charts](https://example.invalid/issues/7) · "
            "[Full report and signature catalogue](https://example.invalid/report)",
            digest,
        )


class ExploreDumpTest(unittest.TestCase):
    def test_explore_sql_rebuilds_tables_views_and_data(self) -> None:
        with TemporaryDirectory() as tmp:
            path = Path(tmp) / "explore.sql"
            dump_explore_sql(_store(), path)
            copy = sqlite3.connect(":memory:")
            copy.executescript(path.read_text(encoding="utf-8"))

        rows = copy.execute(
            "SELECT failure_class, COUNT(*) FROM v_job_class GROUP BY 1 ORDER BY 1"
        ).fetchall()
        self.assertEqual(rows, [("product.bug", 3), ("unknown", 1)])


class FakeDashboardClient:
    def __init__(self, issues: Optional[List[Dict[str, Any]]] = None) -> None:
        self.issues = issues or []
        self.created: List[Dict[str, Any]] = []
        self.edits: List[tuple] = []
        self.pinned: List[int] = []

    def list_issues(
        self, labels: Sequence[str], state: str = "open", creator: Any = None
    ) -> List[Dict[str, Any]]:
        assert list(labels) == [DASHBOARD_LABEL]
        return [dict(issue) for issue in self.issues]

    def create_issue(
        self, title: str, body: str, labels: Sequence[str]
    ) -> Dict[str, Any]:
        issue = {"number": 7, "html_url": "https://x/7", "body": body}
        self.created.append({"title": title, "body": body, "labels": list(labels)})
        return issue

    def edit_issue(self, number: int, **fields: Any) -> Dict[str, Any]:
        self.edits.append((number, fields))
        return {"number": number, "html_url": f"https://x/{number}", **fields}

    def pin_issue(self, number: int) -> bool:
        self.pinned.append(number)
        return True


class PublishDashboardTest(unittest.TestCase):
    BODY = f"# CI health dashboard\n\n{DASHBOARD_MARKER}\n\nnew\n"

    def test_creates_and_pins_when_there_is_no_dashboard(self) -> None:
        client = FakeDashboardClient(
            [{"number": 3, "body": "labelled but not ours", "html_url": "https://x/3"}]
        )

        result = publish_dashboard(client, self.BODY)

        self.assertEqual(result["action"], "created")
        self.assertEqual(client.created[0]["labels"], [DASHBOARD_LABEL])
        self.assertEqual(client.pinned, [7])

    def test_updates_the_oldest_dashboard_only_when_the_body_changed(self) -> None:
        old = f"{DASHBOARD_MARKER}\nold"
        client = FakeDashboardClient(
            [
                {"number": 9, "body": old, "html_url": "https://x/9"},
                {"number": 5, "body": old, "html_url": "https://x/5"},
            ]
        )

        result = publish_dashboard(client, self.BODY)

        self.assertEqual(result["action"], "updated")
        self.assertEqual(client.edits, [(5, {"body": self.BODY.strip()})])

        client = FakeDashboardClient(
            [{"number": 5, "body": self.BODY, "html_url": "https://x/5"}]
        )
        self.assertEqual(publish_dashboard(client, self.BODY)["action"], "unchanged")
        self.assertEqual(client.edits, [])

    def test_scrubs_secrets_from_the_body(self) -> None:
        client = FakeDashboardClient()
        body = self.BODY + "ghp_" + "a" * 36 + "\n"

        published = publish_dashboard(client, body)

        self.assertNotIn("ghp_" + "a" * 36, client.created[0]["body"])
        self.assertEqual(published["action"], "created")


class PinIssueTest(unittest.TestCase):
    def _client(self, *payloads: Dict[str, Any]) -> tuple:
        session = mock.Mock()
        responses = []
        for payload in payloads:
            response = mock.Mock(status_code=200, content=b"{}")
            response.json.return_value = payload
            responses.append(response)
        session.request.side_effect = responses
        return GitHubIssueClient(repo=REPO, token="t", session=session), session

    def test_already_pinned_issue_is_left_alone(self) -> None:
        client, session = self._client(
            {"data": {"repository": {"issue": {"id": "I_1", "isPinned": True}}}}
        )

        self.assertTrue(client.pin_issue(7))
        self.assertEqual(session.request.call_count, 1)

    def test_pins_an_unpinned_issue(self) -> None:
        client, session = self._client(
            {"data": {"repository": {"issue": {"id": "I_1", "isPinned": False}}}},
            {"data": {"pinIssue": {"issue": {"isPinned": True}}}},
        )

        self.assertTrue(client.pin_issue(7))
        mutation = session.request.call_args_list[1].kwargs["json"]
        self.assertEqual(mutation["variables"], {"id": "I_1"})

    def test_a_refused_pin_is_reported_not_raised(self) -> None:
        client, _ = self._client(
            {"data": {"repository": {"issue": {"id": "I_1", "isPinned": False}}}},
            {"errors": [{"message": "You can only pin 3 issues"}]},
        )

        with mock.patch("sys.stderr"):
            self.assertFalse(client.pin_issue(7))


if __name__ == "__main__":
    unittest.main()
