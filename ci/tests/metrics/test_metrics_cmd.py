#
# Copyright 2026 Canonical, Ltd.
#
"""Metrics CLI tests."""

import argparse
import io
import json
import sqlite3
import subprocess
import sys
import tempfile
import unittest
from contextlib import redirect_stderr, redirect_stdout
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

from cmds.metrics import cmd_ingest  # noqa: E402
from cmds.metrics import cmd_report  # noqa: E402
from cmds.metrics import (  # noqa: E402
    cmd_audit_secrets,
    cmd_dashboard,
    cmd_digest,
    cmd_rebuild,
    cmd_site,
)
from metrics.gh import GitHubUnavailable  # noqa: E402
from metrics.store import initialise_database  # noqa: E402


class MetricsCommandTest(unittest.TestCase):
    def test_cli_loads_without_third_party_packages(self) -> None:
        # Workflows run other commands (`e2e`, `security`) with a bare python3,
        # and k8s-ci.py loads every command module at startup, so loading the
        # metrics commands must not require requests or PyYAML.
        script = Path(__file__).resolve().parents[2] / "k8s-ci.py"
        code = "\n".join(
            [
                "import runpy, sys",
                "sys.modules['requests'] = None",
                "sys.modules['yaml'] = None",
                "sys.argv = ['k8s-ci.py', 'e2e', '--help']",
                f"runpy.run_path({str(script)!r}, run_name='__main__')",
            ]
        )

        result = subprocess.run(  # noqa: S603
            [sys.executable, "-c", code], capture_output=True, text=True, check=False
        )

        self.assertEqual(result.returncode, 0, result.stderr)

    def test_ingest_skips_a_run_the_api_keeps_failing_on(self) -> None:
        root = Path(tempfile.mkdtemp())
        args = argparse.Namespace(
            run_id=[1, 2],
            workflow=None,
            since=None,
            limit=None,
            repo="o/r",
            token="token",
            db=root / "metrics.db",
            sql=root / "metrics.sql",
            skip_logs=True,
            json=False,
            no_dump=True,
        )
        ingested = []

        def ingest(client, conn, run_id, fetch_logs):
            if run_id == 1:
                raise GitHubUnavailable("Exhausted retries")
            ingested.append(run_id)
            return []

        stderr = io.StringIO()
        with mock.patch("cmds.metrics.GitHubClient"), mock.patch(
            "cmds.metrics.ingest_run", side_effect=ingest
        ), redirect_stderr(stderr):
            code = cmd_ingest(args)

        self.assertEqual(code, 0)
        self.assertEqual(ingested, [2])
        self.assertIn("skipping run 1 for now", stderr.getvalue())

    def test_rebuild_without_dump_fails_unless_init_if_missing(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            db, sql = Path(tmp) / "metrics.db", Path(tmp) / "metrics.sql"
            args = argparse.Namespace(db=db, sql=sql, init_if_missing=False)
            with self.assertRaises(FileNotFoundError):
                cmd_rebuild(args)

            args.init_if_missing = True
            with redirect_stdout(io.StringIO()):
                self.assertEqual(cmd_rebuild(args), 0)

            conn = sqlite3.connect(db)
            self.assertEqual(
                conn.execute("SELECT value FROM schema_meta").fetchone(), ("1",)
            )
            self.assertEqual(conn.execute("SELECT COUNT(*) FROM runs").fetchone(), (0,))

    def test_audit_secrets_exits_nonzero_on_file_finding(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "excerpt.txt"
            path.write_text("token=abc123def456\n", encoding="utf-8")
            args = argparse.Namespace(paths=[path], db=Path(tmp) / "missing.db")

            self.assertEqual(cmd_audit_secrets(args), 1)

    def test_audit_secrets_scans_database_excerpts(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            db = Path(tmp) / "metrics.db"
            conn = sqlite3.connect(db)
            conn.execute("CREATE TABLE job_excerpts (job_id INTEGER, excerpt TEXT)")
            conn.execute(
                "INSERT INTO job_excerpts (job_id, excerpt) VALUES (1, ?)",
                ("sudo k8s join <redacted> failed",),
            )
            conn.commit()
            args = argparse.Namespace(paths=[], db=db)

            self.assertEqual(cmd_audit_secrets(args), 0)

    def test_report_writes_to_explicit_output_directories(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            db = root / "metrics.db"
            conn = sqlite3.connect(db)
            initialise_database(conn)
            conn.close()
            reports_dir = root / "ci-metrics-checkout" / "reports"
            signatures_dir = root / "ci-metrics-checkout" / "signatures"
            args = argparse.Namespace(
                db=db,
                reports_dir=reports_dir,
                signatures_dir=signatures_dir,
            )

            self.assertEqual(cmd_report(args), 0)

            self.assertTrue((reports_dir / "latest.md").exists())
            self.assertTrue((signatures_dir / "catalogue.md").exists())

    def _dashboard_args(self, db: Path, **overrides: object) -> argparse.Namespace:
        conn = sqlite3.connect(db)
        initialise_database(conn)
        conn.commit()
        conn.close()
        values = dict(
            db=db,
            repo="canonical/k8s-snap",
            min_occurrences=0,
            min_runs=1,
            board_url=None,
            site_url=None,
            out=None,
            post=False,
            token=None,
        )
        values.update(overrides)
        return argparse.Namespace(**values)

    def test_dashboard_prints_the_page_and_writes_out(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "reports" / "dashboard.md"
            args = self._dashboard_args(Path(tmp) / "metrics.db", out=out)

            stdout = io.StringIO()
            with redirect_stdout(stdout):
                self.assertEqual(cmd_dashboard(args), 0)

            self.assertIn("# CI health dashboard", stdout.getvalue())
            self.assertEqual(out.read_text(encoding="utf-8"), stdout.getvalue())

    def test_dashboard_post_prints_only_the_issue_url(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            args = self._dashboard_args(Path(tmp) / "metrics.db", post=True, token="t")
            result = {
                "number": 7,
                "url": "https://github.com/canonical/k8s-snap/issues/7",
                "action": "created",
                "pinned": False,
            }

            stdout, stderr = io.StringIO(), io.StringIO()
            with redirect_stdout(stdout), redirect_stderr(stderr), mock.patch(
                "cmds.metrics.publish_dashboard", return_value=result
            ) as publish:
                self.assertEqual(cmd_dashboard(args), 0)

            publish.assert_called_once()
            self.assertEqual(stdout.getvalue(), result["url"] + "\n")
            self.assertIn("#7 created (not pinned)", stderr.getvalue())

    def test_site_builds_into_out(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            db = Path(tmp) / "metrics.db"
            out = Path(tmp) / "site"
            conn = sqlite3.connect(db)
            initialise_database(conn)
            conn.commit()
            conn.close()
            built = out / "explore.db"
            args = argparse.Namespace(
                db=db,
                out=out,
                rules=Path("ignored.yaml"),
                repo="canonical/k8s-snap",
                vendor_cache=None,
            )

            def fake_build(conn, out_dir, **kwargs):
                out_dir.mkdir(parents=True)
                built.write_bytes(b"x" * 2048)
                self.assertEqual(kwargs["repo"], "canonical/k8s-snap")
                return built

            stdout = io.StringIO()
            with redirect_stdout(stdout), mock.patch(
                "cmds.metrics.build_site", side_effect=fake_build
            ):
                self.assertEqual(cmd_site(args), 0)

            self.assertIn("(2 KiB explore.db)", stdout.getvalue())

    def test_digest_prints_mattermost_payload_with_report_link(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            db = Path(tmp) / "metrics.db"
            conn = sqlite3.connect(db)
            initialise_database(conn)
            conn.execute(
                "INSERT INTO workflows (workflow_id, name, file) VALUES (1, 'Nightly', 'nightly-test.yaml')"
            )
            conn.execute("""
                INSERT INTO runs (
                    run_id, attempt, workflow_id, event, completed_at, started_at,
                    conclusion, jobs_total, jobs_success, jobs_failure, jobs_skipped,
                    jobs_cancelled, runner_minutes_total, runner_minutes_failed,
                    ingest_version
                ) VALUES (100, 1, 1, 'schedule', '2026-10-12T00:10:00Z',
                          '2026-10-12T00:00:00Z', 'failure', 10, 9, 1, 0, 0, 10.0, 1.0, 1)
                """)
            conn.commit()
            conn.close()
            args = argparse.Namespace(
                db=db,
                repo="canonical/k8s-snap",
                report_ref="ci-metrics",
                report_path="ci/metrics-data/reports/latest.md",
                min_occurrences=0,
                min_runs=1,
                webhook=None,
                dashboard_url=None,
            )

            stdout = io.StringIO()
            with redirect_stdout(stdout), mock.patch(
                "cmds.metrics.post_webhook"
            ) as post:
                exit_code = cmd_digest(args)
                post.assert_not_called()
                args.webhook = "https://mattermost.invalid/hooks/x"
                cmd_digest(args)

            self.assertEqual(exit_code, 0)
            payload = json.loads(stdout.getvalue().splitlines()[0])
            post.assert_called_once_with("https://mattermost.invalid/hooks/x", payload)
            self.assertIn("text", payload)
            self.assertIn("CI jobs failed in October 2026", payload["text"])
            self.assertIn(
                "https://github.com/canonical/k8s-snap/blob/ci-metrics/"
                "ci/metrics-data/reports/latest.md",
                payload["text"],
            )


if __name__ == "__main__":
    unittest.main()
