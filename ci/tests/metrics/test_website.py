#
# Copyright 2026 Canonical, Ltd.
#
"""CI failures website build tests."""

import hashlib
import sqlite3
import sys
import unittest
from datetime import datetime, timezone
from pathlib import Path
from tempfile import TemporaryDirectory
from typing import List

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

from metrics import website  # noqa: E402
from metrics.rules import DEFAULT_RULES_PATH  # noqa: E402
from metrics.website import (  # noqa: E402
    SiteBuildError,
    build_site,
    vendor_files,
)
from tests.metrics.test_dashboard import _store  # noqa: E402

NOW = datetime(2026, 12, 4, 7, 0, tzinfo=timezone.utc)


class FakeFetch:
    """Serves bytes whose digests are pinned in place of the real ones."""

    def __init__(self) -> None:
        self.calls: List[str] = []

    def __call__(self, url: str) -> bytes:
        self.calls.append(url)
        return url.encode()


def _pinned_to_fake() -> tuple:
    return tuple(
        (name, url, hashlib.sha256(url.encode()).hexdigest())
        for name, url, _digest in website.VENDOR
    )


class VendorTest(unittest.TestCase):
    def setUp(self) -> None:
        self._real = website.VENDOR
        website.VENDOR = _pinned_to_fake()

    def tearDown(self) -> None:
        website.VENDOR = self._real

    def test_downloads_verifies_and_caches(self) -> None:
        with TemporaryDirectory() as tmp:
            fetch = FakeFetch()
            dest, cache = Path(tmp) / "vendor", Path(tmp) / "cache"

            vendor_files(dest, cache=cache, fetch=fetch)
            vendor_files(dest, cache=cache, fetch=fetch)

            self.assertEqual(len(fetch.calls), len(website.VENDOR))
            for name, url, _digest in website.VENDOR:
                self.assertEqual((dest / name).read_bytes(), url.encode())

    def test_rejects_a_file_whose_digest_does_not_match(self) -> None:
        website.VENDOR = (("x.js", "https://example.invalid/x.js", "0" * 64),)
        with TemporaryDirectory() as tmp:
            with self.assertRaisesRegex(SiteBuildError, "x.js .* has sha256"):
                vendor_files(Path(tmp), fetch=FakeFetch())
            self.assertFalse((Path(tmp) / "x.js").exists())

    def test_ignores_a_tampered_cache_entry(self) -> None:
        with TemporaryDirectory() as tmp:
            cache = Path(tmp) / "cache"
            cache.mkdir()
            name, url, _digest = website.VENDOR[0]
            (cache / name).write_bytes(b"tampered")
            fetch = FakeFetch()

            vendor_files(Path(tmp) / "vendor", cache=cache, fetch=fetch)

            self.assertIn(url, fetch.calls)
            self.assertEqual((cache / name).read_bytes(), url.encode())


class BuildSiteTest(unittest.TestCase):
    def setUp(self) -> None:
        self._real = website.VENDOR
        website.VENDOR = _pinned_to_fake()

    def tearDown(self) -> None:
        website.VENDOR = self._real

    def _build(self, out: Path) -> sqlite3.Connection:
        store = _store()
        store.commit()
        db = build_site(
            store,
            out,
            rules_path=DEFAULT_RULES_PATH,
            repo="canonical/k8s-snap",
            fetch=FakeFetch(),
            now=NOW,
        )
        return sqlite3.connect(db)

    def test_writes_pages_vendor_files_and_database(self) -> None:
        with TemporaryDirectory() as tmp:
            out = Path(tmp) / "site"
            self._build(out).close()

            for name in ("index.html", "app.js", "style.css", ".nojekyll"):
                self.assertTrue((out / name).exists(), name)
            for name, _url, _digest in website.VENDOR:
                self.assertTrue((out / "vendor" / name).exists(), name)
            html = (out / "index.html").read_text(encoding="utf-8")
            self.assertNotIn("https://", html.split("<body>", 1)[1])

    def test_database_has_flat_views_rules_and_metadata(self) -> None:
        with TemporaryDirectory() as tmp:
            conn = self._build(Path(tmp) / "site")
            failures = conn.execute("""
                SELECT rule_id, failure_class, COUNT(*) FROM v_failures
                GROUP BY 1, 2 ORDER BY 1
                """).fetchall()
            issues = conn.execute(
                "SELECT issue_number, rule_id FROM v_issues"
            ).fetchall()
            meta = dict(conn.execute("SELECT key, value FROM site_meta"))
            first_rule = conn.execute(
                "SELECT position, rule_id FROM rules ORDER BY position LIMIT 1"
            ).fetchone()
            headlines = conn.execute(
                "SELECT COUNT(*) FROM signature_headlines"
            ).fetchone()[0]
            conn.close()

        self.assertEqual(
            failures,
            [(None, "unknown", 1), ("product-node-never-ready", "product.bug", 3)],
        )
        self.assertEqual(issues, [(42, "product-node-never-ready")])
        self.assertEqual(meta["repo"], "canonical/k8s-snap")
        self.assertEqual(meta["built_at"], "2026-12-04T07:00:00Z")
        self.assertEqual(meta["data_through"], "2026-10-13T01:00:00Z")
        self.assertEqual(first_rule, (1, "infra-disk-full"))
        self.assertEqual(headlines, 2)

    def test_config_view_parses_the_matrix_dimensions(self) -> None:
        with TemporaryDirectory() as tmp:
            store = _store()
            store.executemany(
                "INSERT INTO configs (config_id, os, arch, channel, flavor, substrate)"
                " VALUES (?, ?, ?, ?, '', ?)",
                [
                    (2, "ubuntu:24.04", "arm64", "1.35-strict/stable", "lxd"),
                    (3, "jammy", "amd64", "latest/edge", "multipass"),
                    (4, "", "", "", ""),
                ],
            )
            store.commit()
            db = build_site(
                store,
                Path(tmp) / "site",
                rules_path=DEFAULT_RULES_PATH,
                repo="canonical/k8s-snap",
                fetch=FakeFetch(),
                now=NOW,
            )
            conn = sqlite3.connect(db)
            rows = conn.execute("""
                SELECT config_id, ubuntu, track, risk, arch, substrate
                FROM v_config ORDER BY config_id
                """).fetchall()
            exposure = conn.execute("""
                SELECT run_id, ubuntu, track FROM v_exposure ORDER BY run_id
                """).fetchall()
            conn.close()

        self.assertEqual(
            rows,
            [
                (1, "24.04", "1.37", "edge", "amd64", "lxd"),
                (2, "24.04", "1.35", "stable", "arm64", "lxd"),
                (3, "22.04", "latest", "edge", "amd64", "multipass"),
                (4, None, None, None, None, None),
            ],
        )
        # Every run collected tests in config 1 (see _insert_run).
        self.assertEqual(
            exposure,
            [(100, "24.04", "1.37"), (101, "24.04", "1.37"), (102, "24.04", "1.37")],
        )

    def test_rebuild_replaces_the_database(self) -> None:
        with TemporaryDirectory() as tmp:
            out = Path(tmp) / "site"
            self._build(out).close()
            conn = self._build(out)
            rules = conn.execute("SELECT COUNT(*) FROM site_meta").fetchone()[0]
            conn.close()

        self.assertEqual(rules, 4)


if __name__ == "__main__":
    unittest.main()
