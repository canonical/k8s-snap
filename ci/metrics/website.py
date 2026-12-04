#
# Copyright 2026 Canonical, Ltd.
#
"""Build the CI failures website: static pages plus the store as one SQLite file.

The site runs every query in the browser (sql.js, SQLite compiled to
WebAssembly) against ``explore.db``, so it needs no server and the same file
opens in Datasette Lite. The third-party scripts are downloaded at build time
from pinned versions and checked against SHA-256 digests taken from the
packages published on npm, so the page never loads code from a CDN at runtime.
"""

from __future__ import annotations

import hashlib
import shutil
import sqlite3
from datetime import datetime, timezone
from pathlib import Path
from typing import Callable, Optional

from metrics import describe
from metrics.rules import load_rules

SITE_DIR = Path(__file__).parent / "website"
STATIC_FILES = ("index.html", "app.js", "style.css")

# (file, URL, sha256). Bump the version in the URL and the digest together,
# after checking the file against the npm tarball of that version.
VENDOR = (
    (
        "sql-wasm.js",
        "https://cdn.jsdelivr.net/npm/sql.js@1.17.0/dist/sql-wasm.js",
        "d6a9cc234ef1104c49d5c3756bc5c85e312213e9d072fdcdb4523089a51d0fcd",
    ),
    (
        "sql-wasm.wasm",
        "https://cdn.jsdelivr.net/npm/sql.js@1.17.0/dist/sql-wasm.wasm",
        "6918fd54c1192011b85af0365a819411285bb5579b9ae6a7308778a1750a2765",
    ),
    (
        "vega.min.js",
        "https://cdn.jsdelivr.net/npm/vega@6.4.0/build/vega.min.js",
        "8f6a3587cf8d4f42c7e08120e3eb05d067e746d554e39d2dcf52acc0bd5ba28f",
    ),
    (
        "vega-lite.min.js",
        "https://cdn.jsdelivr.net/npm/vega-lite@6.5.0/build/vega-lite.min.js",
        "83e215e84e308ee8688fa6503ba0f1cf8a3c05c0d61df2841a0b92bf86809e00",
    ),
    (
        "vega-embed.min.js",
        "https://cdn.jsdelivr.net/npm/vega-embed@7.4.0/build/vega-embed.min.js",
        "ce2af3455101e8c854181c62547064904b4c1f2ad5350c1dee9d7aff8119c4de",
    ),
)

# Views that flatten the store for people writing queries; the site's own
# queries use them too, so a chart's "SQL" link opens something readable.
EXPLORE_VIEWS = """
-- The test matrix's dimensions, parsed out of the raw config: Ubuntu
-- release (LXD images are ubuntu:22.04, Multipass ones jammy), Kubernetes
-- track and risk from the snap channel (1.32-classic/edge).
CREATE VIEW v_config AS
SELECT config_id, os, NULLIF(arch, '') AS arch, channel, flavor,
       NULLIF(substrate, '') AS substrate,
       CASE WHEN os LIKE 'ubuntu:%' THEN substr(os, 8)
            WHEN os = 'jammy' THEN '22.04'
            WHEN os = 'noble' THEN '24.04'
            ELSE NULLIF(os, '') END AS ubuntu,
       CASE WHEN channel = '' THEN NULL
            ELSE replace(replace(substr(channel, 1, instr(channel || '/', '/') - 1),
                                 '-classic', ''), '-strict', '') END AS track,
       CASE WHEN instr(channel, '/') > 0
            THEN substr(channel, instr(channel, '/') + 1) END AS risk
FROM configs;

-- Which matrix configs ran tests in which run: the denominator for "where
-- could this have failed", since only failed jobs are stored.
CREATE VIEW v_exposure AS
SELECT rtc.run_id, rtc.attempt, r.completed_at, c.*
FROM run_tests_collected rtc
JOIN runs r ON r.run_id = rtc.run_id AND r.attempt = rtc.attempt
JOIN v_config c ON c.config_id = rtc.config_id;

CREATE VIEW v_failures AS
SELECT j.job_id, j.run_id, j.attempt, r.completed_at,
       date(r.completed_at) AS day, w.name AS workflow, r.event,
       cfg.os, cfg.arch, cfg.channel, cfg.flavor, cfg.substrate,
       cfg.ubuntu, cfg.track, cfg.risk,
       NULLIF(t.nodeid, '') AS test, j.job_name, j.html_url,
       j.failed_step_name, j.signature_id,
       v.failure_class, v.subclass, v.classified_by,
       COALESCE(
           (SELECT sc.rule_id FROM v_signature_class sc
            WHERE sc.signature_id = j.signature_id
              AND sc.substrate IN ('*', cfg.substrate)
            ORDER BY (sc.substrate <> '*') DESC LIMIT 1),
           j.router_rule_id) AS rule_id
FROM jobs j
JOIN runs r ON r.run_id = j.run_id AND r.attempt = j.attempt
JOIN workflows w ON w.workflow_id = r.workflow_id
JOIN v_config cfg ON cfg.config_id = j.config_id
LEFT JOIN tests t ON t.test_id = j.test_id
JOIN v_job_class v ON v.job_id = j.job_id;

CREATE VIEW v_runs AS
SELECT r.run_id, r.attempt, r.completed_at, date(r.completed_at) AS day,
       w.name AS workflow, r.event, r.conclusion, r.jobs_total, r.jobs_failure,
       ROUND(100.0 * r.jobs_failure / NULLIF(r.jobs_total, 0), 2) AS failure_rate
FROM runs r
JOIN workflows w ON w.workflow_id = r.workflow_id;

CREATE VIEW v_issues AS
SELECT i.issue_number, i.issue_state, i.signature_id, i.substrate,
       i.opened_at, i.closed_at, i.closed_reason, i.reopened_count,
       i.last_reported_occurrences,
       (SELECT sc.rule_id FROM v_signature_class sc
        WHERE sc.signature_id = i.signature_id
          AND sc.substrate IN ('*', i.substrate)
        ORDER BY (sc.substrate <> '*') DESC LIMIT 1) AS rule_id,
       (SELECT sc.failure_class FROM v_signature_class sc
        WHERE sc.signature_id = i.signature_id
          AND sc.substrate IN ('*', i.substrate)
        ORDER BY (sc.substrate <> '*') DESC LIMIT 1) AS failure_class
FROM issues i
WHERE i.issue_number IS NOT NULL;

CREATE TABLE rules (
    position INTEGER PRIMARY KEY,
    rule_id TEXT NOT NULL UNIQUE,
    failure_class TEXT NOT NULL,
    subclass TEXT,
    confidence REAL NOT NULL,
    excerpt_pattern TEXT,
    notes TEXT NOT NULL,
    examples INTEGER NOT NULL
);

CREATE TABLE site_meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);

CREATE TABLE signature_headlines (
    signature_id TEXT PRIMARY KEY,
    headline TEXT NOT NULL
);
"""

Fetch = Callable[[str], bytes]


class SiteBuildError(RuntimeError):
    pass


def build_site(
    conn: sqlite3.Connection,
    out: Path,
    *,
    rules_path: Path,
    repo: str,
    vendor_cache: Optional[Path] = None,
    fetch: Optional[Fetch] = None,
    now: Optional[datetime] = None,
) -> Path:
    """Write the complete site into ``out`` and return the database path."""

    out.mkdir(parents=True, exist_ok=True)
    for name in STATIC_FILES:
        shutil.copyfile(SITE_DIR / name, out / name)
    # Pages would otherwise run the files through Jekyll.
    (out / ".nojekyll").write_text("", encoding="utf-8")
    vendor_files(out / "vendor", cache=vendor_cache, fetch=fetch)
    return build_explore_db(
        conn, out / "explore.db", rules_path=rules_path, repo=repo, now=now
    )


def build_explore_db(
    conn: sqlite3.Connection,
    path: Path,
    *,
    rules_path: Path,
    repo: str,
    now: Optional[datetime] = None,
) -> Path:
    """Copy the store to ``path`` and add the views, rules and metadata tables."""

    if path.exists():
        path.unlink()
    path.parent.mkdir(parents=True, exist_ok=True)
    # VACUUM INTO copies committed data only and refuses to run inside a
    # transaction, so callers pass a connection with nothing pending.
    conn.execute("VACUUM INTO ?", (str(path),))
    pack = load_rules(rules_path)
    copy = sqlite3.connect(path)
    try:
        copy.executescript(EXPLORE_VIEWS)
        copy.executemany(
            "INSERT INTO rules VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
            [
                (
                    position,
                    rule.id,
                    rule.failure_class,
                    rule.subclass,
                    rule.confidence,
                    rule.excerpt_pattern.pattern if rule.excerpt_pattern else None,
                    " ".join(rule.notes.split()),
                    len(rule.examples),
                )
                for position, rule in enumerate(pack.rules, start=1)
            ],
        )
        copy.executemany(
            "INSERT INTO signature_headlines VALUES (?, ?)",
            [
                (signature_id, describe.headline(excerpt or ""))
                for signature_id, excerpt in copy.execute(
                    "SELECT signature_id, exemplar_excerpt FROM signatures"
                ).fetchall()
            ],
        )
        through = copy.execute("SELECT MAX(completed_at) FROM runs").fetchone()[0]
        built = (now or datetime.now(timezone.utc)).strftime("%Y-%m-%dT%H:%M:%SZ")
        copy.executemany(
            "INSERT INTO site_meta (key, value) VALUES (?, ?)",
            [
                ("repo", repo),
                ("built_at", built),
                ("data_through", through or ""),
                ("rule_pack_version", str(pack.version)),
            ],
        )
        copy.commit()
    finally:
        copy.close()
    return path


def vendor_files(
    dest: Path, *, cache: Optional[Path] = None, fetch: Optional[Fetch] = None
) -> None:
    """Place every pinned third-party file in ``dest``, verified by SHA-256."""

    dest.mkdir(parents=True, exist_ok=True)
    for name, url, digest in VENDOR:
        cached = cache / name if cache else None
        if cached and cached.exists() and _sha256(cached.read_bytes()) == digest:
            data = cached.read_bytes()
        else:
            data = (fetch or _download)(url)
            actual = _sha256(data)
            if actual != digest:
                raise SiteBuildError(
                    f"{name} from {url} has sha256 {actual}, expected {digest}"
                )
            if cached:
                cached.parent.mkdir(parents=True, exist_ok=True)
                cached.write_bytes(data)
        (dest / name).write_bytes(data)


def _sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def _download(url: str) -> bytes:
    import requests

    response = requests.get(url, timeout=60)
    response.raise_for_status()
    return response.content
