#
# Copyright 2026 Canonical, Ltd.
#
"""Derived rollup and report tests."""

import sqlite3
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

from metrics.issues import Candidate  # noqa: E402
from metrics.report import (  # noqa: E402
    render_catalogue_markdown,
    render_digest_markdown,
    render_latest_markdown,
)
from metrics.rollup import (  # noqa: E402
    derive_rollup,
    derive_rollups,
    open_issue_backlog,
    signature_catalogue,
)
from metrics.store import initialise_database  # noqa: E402


def _db() -> sqlite3.Connection:
    conn = sqlite3.connect(":memory:")
    conn.execute("PRAGMA foreign_keys = ON")
    initialise_database(conn)
    conn.execute("""
        INSERT INTO workflows (workflow_id, name, file)
        VALUES (1, 'nightly-test', 'nightly-test.yaml'),
               (2, 'lint-and-integration', 'lint_and_integration.yaml')
        """)
    conn.execute("""
        INSERT INTO configs (config_id, os, arch, channel, flavor, substrate)
        VALUES (1, 'noble', 'amd64', '1.37-classic/edge', 'classic', 'lxd')
        """)
    conn.execute(
        "INSERT INTO tests (test_id, nodeid, file) VALUES (1, 'tests/test_a.py::test_a', 'tests/test_a.py')"
    )
    return conn


def _insert_run(
    conn: sqlite3.Connection,
    run_id: int,
    *,
    workflow_id: int = 1,
    event: str = "schedule",
    conclusion: str = "failure",
    jobs_total: int = 10,
    jobs_success: int = 9,
    jobs_failure: int = 1,
    started_at: str = "2026-10-12T00:00:00Z",
) -> None:
    conn.execute(
        """
        INSERT INTO runs (
            run_id, attempt, workflow_id, event, completed_at, started_at,
            conclusion, jobs_total, jobs_success, jobs_failure, jobs_skipped,
            jobs_cancelled, runner_minutes_total, runner_minutes_failed,
            ingest_version
        ) VALUES (?, 1, ?, ?, ?, ?, ?, ?, ?, ?, 0, 0, 10.0, 1.0, 1)
        """,
        (
            run_id,
            workflow_id,
            event,
            started_at.replace("00:00:00", "00:10:00"),
            started_at,
            conclusion,
            jobs_total,
            jobs_success,
            jobs_failure,
        ),
    )
    conn.execute(
        """
        INSERT INTO run_tests_collected (run_id, attempt, config_id, count)
        VALUES (?, 1, 1, 42)
        """,
        (run_id,),
    )


def _insert_signature(
    conn: sqlite3.Connection,
    signature_id: str,
    job_id: int,
    *,
    failure_class: str = "product.bug",
    subclass: str = "service",
    rule_id: str = "product.service",
) -> None:
    conn.execute(
        """
        INSERT INTO signatures (
            signature_id, normalised_pattern, exemplar_excerpt, exemplar_job_id,
            normaliser_version, extractor_version
        ) VALUES (?, ?, ?, ?, 1, 1)
        """,
        (signature_id, f"pattern {signature_id}", "exemplar", job_id),
    )
    conn.execute(
        """
        INSERT INTO signature_classifications (
            signature_id, substrate, ruleset_version, failure_class, subclass,
            rule_id, confidence, classified_by, classified_at
        ) VALUES (?, '*', 1, ?, ?, ?, 1.0, 'rules', '2026-10-12T00:00:00Z')
        """,
        (signature_id, failure_class, subclass, rule_id),
    )


def _insert_failed_job(
    conn: sqlite3.Connection,
    run_id: int,
    job_id: int,
    signature_id: str,
) -> None:
    conn.execute(
        """
        INSERT INTO jobs (
            job_id, run_id, attempt, config_id, test_id, job_name, html_url,
            started_at, completed_at, duration_s, failed_step_name,
            failed_step_number, log_available, signature_id
        ) VALUES (?, ?, 1, 1, 1, ?, ?, '2026-10-12T00:01:00Z',
                  '2026-10-12T00:02:00Z', 60.0, 'Run pytest', 1, 1, ?)
        """,
        (
            job_id,
            run_id,
            f"job {job_id}",
            f"https://example.invalid/{job_id}",
            signature_id,
        ),
    )


def _insert_open_issue(
    conn: sqlite3.Connection,
    signature_id: str,
    issue_number: int,
    *,
    substrate: str = "*",
    opened_at: str = "2026-10-01T00:00:00Z",
    occurrences: int = 5,
) -> None:
    conn.execute(
        """
        INSERT INTO issues (
            signature_id, substrate, idempotency_key, issue_number, issue_state,
            claimed_at, opened_at, last_reported_occurrences
        ) VALUES (?, ?, ?, ?, 'open', ?, ?, ?)
        """,
        (
            signature_id,
            substrate,
            f"key-{issue_number}",
            issue_number,
            opened_at,
            opened_at,
            occurrences,
        ),
    )


class RollupReportTest(unittest.TestCase):
    def test_report_renders_zero_denominator_rates_as_na(self) -> None:
        conn = _db()
        _insert_run(
            conn,
            100,
            event="schedule",
            conclusion="success",
            jobs_total=1,
            jobs_success=1,
            jobs_failure=0,
        )

        report = render_latest_markdown(derive_rollups(conn))

        self.assertIn("PR first-pass", report)
        self.assertIn(
            "| 2026-10 | 1 | 0 | 0.0% (n=1 jobs) | 100.0% (n=1 runs) | n/a | n/a | n/a |",
            report,
        )

    def test_report_includes_m11_blocked_jobs_in_failure_pressure(self) -> None:
        conn = _db()
        _insert_run(conn, 100, jobs_total=10, jobs_success=9, jobs_failure=1)
        _insert_signature(conn, "1111111111111111", 1001)
        _insert_failed_job(conn, 100, 1001, "1111111111111111")
        conn.execute("""
            INSERT INTO run_blocked_jobs (
                run_id, attempt, prepare_job_name, jobs_not_run
            ) VALUES (100, 1, 'Prepare Environment', 10)
            """)

        rollup = derive_rollup(conn, "2026-10")
        report = render_latest_markdown([rollup])

        self.assertEqual(rollup["m11_failure_pressure_rate"], 55.0)
        self.assertIn(
            "- Failure pressure including blocked jobs: 55.0% (n=20 jobs plus blocked)",
            report,
        )
        self.assertIn(
            "- M11 jobs blocked by failed `Prepare Environment`: 10 across 1 prepare job(s).",
            report,
        )

    def test_report_is_deterministic_for_tied_signatures_inserted_in_different_orders(
        self,
    ) -> None:
        def build(signature_order: list[str]) -> str:
            conn = _db()
            _insert_run(conn, 100)
            for signature_id in signature_order:
                job_id = 1001 if signature_id.startswith("1") else 1002
                _insert_signature(conn, signature_id, job_id)
                _insert_failed_job(conn, 100, job_id, signature_id)
            return render_latest_markdown([derive_rollup(conn, "2026-10")])

        forward = build(["1111111111111111", "2222222222222222"])
        reverse = build(["2222222222222222", "1111111111111111"])

        self.assertEqual(forward, reverse)
        self.assertLess(
            forward.index("`1111111111111111`"),
            forward.index("`2222222222222222`"),
        )

    def test_digest_renders_attribution_and_delta_before_report_link(self) -> None:
        conn = _db()
        _insert_run(conn, 100, jobs_total=10, jobs_success=9, jobs_failure=1)

        digest = render_digest_markdown(
            derive_rollups(conn), report_url="https://example.invalid/report"
        )

        self.assertIn("CI failure digest", digest)
        self.assertIn("**1 of 10 CI jobs failed in October 2026 (10.0%)**", digest)
        self.assertIn("[Full report and signature catalogue]", digest)
        self.assertLess(
            digest.index("CI jobs failed"),
            digest.index("Full report and signature catalogue"),
        )

    def test_digest_says_what_changed_in_plain_words(self) -> None:
        conn = _db()
        _insert_run(
            conn,
            90,
            jobs_total=10,
            jobs_success=7,
            jobs_failure=3,
            started_at="2026-09-12T00:00:00Z",
        )
        _insert_run(
            conn,
            100,
            jobs_total=1000,
            jobs_success=990,
            jobs_failure=10,
            started_at="2026-10-12T00:00:00Z",
        )
        _insert_signature(conn, "1111111111111111", 1001)
        _insert_failed_job(conn, 100, 1001, "1111111111111111")

        digest = render_digest_markdown(derive_rollups(conn))

        self.assertIn(
            "**10 of 1,000 CI jobs failed in October 2026 (1.0%)**, "
            "down from 30.0% in September 2026.",
            digest,
        )
        self.assertIn("Where they come from: 1 product bug.", digest)
        self.assertNotIn("pp", digest)

    def test_digest_groups_the_not_yet_filed_queue_by_cause(self) -> None:
        conn = _db()
        _insert_run(conn, 100, jobs_total=10, jobs_success=9, jobs_failure=1)

        def candidate(sig: str, rule: str, jobs: int, test: str) -> Candidate:
            return Candidate(
                signature_id=sig,
                substrate="lxd",
                failure_class="product.bug",
                rule_id=rule,
                confidence=1.0,
                occurrences=jobs,
                runs_seen=1,
                tests_affected=1,
                configs_affected=1,
                first_seen="",
                last_seen="",
                exemplar_excerpt="AssertionError: node never ready",
                rule_notes="",
                flaky=False,
                run_urls=(),
                matrix_cells=(),
                test_selectors=(test,),
                source_paths=(),
                failures=(("2026-10-12", "job", f"https://x/runs/1/job/{sig}"),),
            )

        pending = [
            candidate("a1", "product-node-never-ready", 6, "tests/t.py::test_a"),
            candidate("a2", "product-node-never-ready", 4, "tests/t.py::test_b"),
            candidate("b1", "product-join-failure", 3, "tests/t.py::test_c"),
        ]

        digest = render_digest_markdown(derive_rollups(conn), pending=pending)

        self.assertIn("**Not yet filed: 3 recurring failures in 13 jobs**", digest)
        self.assertIn(
            "| node never ready | product bug | 2 | 10 | 1 | "
            "[`test_a`: node never ready](https://x/runs/1/job/a1) |",
            digest,
        )
        self.assertLess(
            digest.index("node never ready |"), digest.index("join failure |")
        )

    def test_digest_handles_no_data_and_no_report_url(self) -> None:
        digest = render_digest_markdown([])

        self.assertIn("No CI metrics have been ingested yet.", digest)
        self.assertNotIn("Full report", digest)

    def test_open_issue_backlog_orders_oldest_first_with_age(self) -> None:
        conn = _db()
        _insert_signature(conn, "1111111111111111", 1001)
        _insert_signature(conn, "2222222222222222", 1002)
        _insert_open_issue(
            conn,
            "2222222222222222",
            42,
            opened_at="2026-10-10T00:00:00Z",
            occurrences=3,
        )
        _insert_open_issue(
            conn,
            "1111111111111111",
            7,
            opened_at="2026-10-01T00:00:00Z",
            occurrences=9,
        )

        rows = open_issue_backlog(conn, now="2026-10-12T00:00:00Z")

        self.assertEqual([row["issue_number"] for row in rows], [7, 42])
        self.assertEqual(rows[0]["age_days"], 11)
        self.assertEqual(rows[0]["failure_class"], "product.bug")
        self.assertEqual(rows[0]["last_reported_occurrences"], 9)

    def test_open_issue_backlog_excludes_closed_and_claiming_issues(self) -> None:
        conn = _db()
        _insert_signature(conn, "1111111111111111", 1001)
        _insert_open_issue(conn, "1111111111111111", 7)
        conn.execute(
            "UPDATE issues SET issue_state = 'closed', closed_at = '2026-10-11T00:00:00Z' "
            "WHERE issue_number = 7"
        )

        self.assertEqual(open_issue_backlog(conn), [])

    def test_open_issue_backlog_falls_back_to_wildcard_classification(self) -> None:
        # The bridge always files issues with a concrete substrate (e.g.
        # 'lxd'), but most rules classify at the '*' wildcard unless they
        # carry a substrate guard. The backlog must still resolve the class
        # via that wildcard rather than reporting 'unknown'.
        conn = _db()
        _insert_signature(conn, "1111111111111111", 1001)
        _insert_open_issue(conn, "1111111111111111", 7, substrate="lxd")

        rows = open_issue_backlog(conn)

        self.assertEqual(rows[0]["failure_class"], "product.bug")

    def test_open_issue_backlog_prefers_specific_substrate_classification(
        self,
    ) -> None:
        conn = _db()
        _insert_signature(conn, "1111111111111111", 1001)
        conn.execute("""
            INSERT INTO signature_classifications (
                signature_id, substrate, ruleset_version, failure_class, subclass,
                rule_id, confidence, classified_by, classified_at
            ) VALUES ('1111111111111111', 'multipass', 1, 'infra.provisioning',
                      'timeout', 'infra.timeout', 1.0, 'rules', '2026-10-12T00:00:00Z')
            """)
        _insert_open_issue(conn, "1111111111111111", 7, substrate="multipass")

        rows = open_issue_backlog(conn)

        self.assertEqual(rows[0]["failure_class"], "infra.provisioning")

    def test_catalogue_resolves_substrate_specific_classifications(self) -> None:
        conn = _db()
        conn.execute("""
            INSERT INTO configs (config_id, os, arch, channel, flavor, substrate)
            VALUES (2, 'noble', 'amd64', '1.37-classic/edge', 'classic', 'multipass')
            """)
        _insert_run(conn, 100)
        for signature_id, job_id in (("1111111111111111", 1), ("2222222222222222", 3)):
            conn.execute(
                """
                INSERT INTO signatures (
                    signature_id, normalised_pattern, exemplar_excerpt,
                    exemplar_job_id, normaliser_version, extractor_version
                ) VALUES (?, 'p', 'exemplar', ?, 1, 1)
                """,
                (signature_id, job_id),
            )
        # 1111: classified only for lxd, seen only on lxd.
        # 2222: classified differently on lxd and multipass, seen on both.
        for job_id, signature_id, config_id in (
            (1, "1111111111111111", 1),
            (3, "2222222222222222", 1),
            (4, "2222222222222222", 2),
        ):
            conn.execute(
                """
                INSERT INTO jobs (
                    job_id, run_id, attempt, config_id, test_id, job_name,
                    html_url, signature_id
                ) VALUES (?, 100, 1, ?, 1, 'job', 'https://example.invalid', ?)
                """,
                (job_id, config_id, signature_id),
            )
        for signature_id, substrate, klass in (
            ("1111111111111111", "lxd", "product.bug"),
            ("2222222222222222", "lxd", "product.bug"),
            ("2222222222222222", "multipass", "infra.provisioning"),
        ):
            conn.execute(
                """
                INSERT INTO signature_classifications (
                    signature_id, substrate, ruleset_version, failure_class,
                    subclass, rule_id, confidence, classified_by, classified_at
                ) VALUES (?, ?, 1, ?, NULL, ?, 1.0, 'rules', '')
                """,
                (signature_id, substrate, klass, f"rule-{substrate}"),
            )

        catalogue = {row["signature_id"]: row for row in signature_catalogue(conn)}
        rendered = render_catalogue_markdown(list(catalogue.values()))

        single = catalogue["1111111111111111"]
        self.assertEqual(
            (single["failure_class"], single["rule_id"]), ("product.bug", "rule-lxd")
        )
        split = catalogue["2222222222222222"]
        self.assertEqual(split["failure_class"], "per substrate")
        self.assertEqual(
            [(ctx["substrate"], ctx["failure_class"]) for ctx in split["contexts"]],
            [("lxd", "product.bug"), ("multipass", "infra.provisioning")],
        )
        self.assertIn("lxd:1 product.bug, multipass:1 infra.provisioning", rendered)
        self.assertNotIn("unknown", rendered)

    def test_report_renders_open_issues_section(self) -> None:
        conn = _db()
        _insert_run(conn, 100)
        _insert_signature(conn, "1111111111111111", 1001)
        _insert_open_issue(conn, "1111111111111111", 7, occurrences=4)

        report = render_latest_markdown(
            derive_rollups(conn), open_issue_backlog(conn, now="2026-10-12T00:00:00Z")
        )

        self.assertIn("Open CI-filed issues", report)
        self.assertIn("| #7 | a CI job: exemplar | product bug | 4 |", report)

    def test_report_renders_no_open_issues_fallback(self) -> None:
        report = render_latest_markdown([derive_rollup(_db(), "2026-10")], [])

        self.assertIn("_No open CI-filed issues._", report)

    def test_digest_renders_open_issues_section(self) -> None:
        conn = _db()
        _insert_run(conn, 100, jobs_total=10, jobs_success=9, jobs_failure=1)
        _insert_signature(conn, "1111111111111111", 1001)
        _insert_open_issue(conn, "1111111111111111", 7)

        digest = render_digest_markdown(
            derive_rollups(conn),
            open_issue_rows=open_issue_backlog(conn, now="2026-10-12T00:00:00Z"),
            repo="canonical/k8s-snap",
        )

        self.assertIn("**Open CI issues (1)**", digest)
        # Mattermost does not link a bare #7, so the digest links absolutely.
        self.assertIn(
            "| [#7](https://github.com/canonical/k8s-snap/issues/7) | "
            "a CI job: exemplar | product bug |",
            digest,
        )


if __name__ == "__main__":
    unittest.main()
