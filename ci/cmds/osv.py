#
# Copyright 2026 Canonical, Ltd.
#
"""Component OSV vulnerability check subcommand for ``k8s-ci``."""

from __future__ import annotations

import argparse
import http.client
import json
import os
import re
import ssl
import sys
import time
from collections.abc import Callable
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Self
from urllib.parse import quote, urlparse

_REPO_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_COMPONENTS_DIR = _REPO_ROOT / "build-scripts" / "components"

OSV_HOST = "api.osv.dev"
QUERYBATCH_LIMIT = 1000
DEFAULT_TIMEOUT = 20
MAX_RETRIES = 3

SEMVER_RE = re.compile(
    r"^v?(?P<major>0|[1-9]\d*)\.(?P<minor>0|[1-9]\d*)\.(?P<patch>0|[1-9]\d*)"
    r"(?:-(?P<pre>[0-9A-Za-z.-]+))?(?:\+[0-9A-Za-z.-]+)?$"
)
VULN_ID_RE = re.compile(r"^[A-Za-z0-9._-]+$")

SEVERITY_RANK = {
    "UNKNOWN": 0,
    "LOW": 1,
    "MEDIUM": 2,
    "HIGH": 3,
    "CRITICAL": 4,
}
FAIL_ON_CHOICES = ("none", "low", "medium", "high", "critical", "any")


@dataclass(frozen=True)
class SemVer:
    major: int
    minor: int
    patch: int
    prerelease: tuple[str, ...] = ()

    def sort_key(self) -> tuple[int, int, int, int, tuple[tuple[int, int | str], ...]]:
        # SemVer 2.0.0: stable releases sort higher than prereleases (1 vs 0).
        pre_key = tuple(
            (0, int(part)) if part.isdigit() else (1, part) for part in self.prerelease
        )
        return (
            self.major,
            self.minor,
            self.patch,
            0 if self.prerelease else 1,
            pre_key,
        )

    def __lt__(self, other: object) -> bool:
        if not isinstance(other, SemVer):
            return NotImplemented
        return self.sort_key() < other.sort_key()

    def __le__(self, other: object) -> bool:
        if not isinstance(other, SemVer):
            return NotImplemented
        return self.sort_key() <= other.sort_key()


@dataclass(frozen=True)
class ComponentSpec:
    name: str
    raw_version: str
    repository: str
    osv_version: str | None
    semver: SemVer | None
    packages: tuple[tuple[str, str], ...]
    skip_reason: str | None = None


@dataclass
class Finding:
    component: str
    version: str
    primary_id: str
    osv_ids: list[str]
    cves: list[str]
    severity: str
    fixed_versions: list[str]
    summary: str

    @property
    def is_fixable(self) -> bool:
        return bool(self.fixed_versions)


@dataclass
class ComponentReport:
    spec: ComponentSpec
    findings: list[Finding] = field(default_factory=list)

    @property
    def fixable(self) -> list[Finding]:
        return [f for f in self.findings if f.is_fixable]

    @property
    def unfixed(self) -> list[Finding]:
        return [f for f in self.findings if not f.is_fixable]


def parse_semver(raw: str) -> SemVer | None:
    """Parse a SemVer tag (with optional leading 'v'); return None for non-semver pins."""
    match = SEMVER_RE.match(raw.strip())
    if not match:
        return None
    pre_raw = match.group("pre")
    prerelease = tuple(pre_raw.split(".")) if pre_raw else ()
    return SemVer(
        major=int(match.group("major")),
        minor=int(match.group("minor")),
        patch=int(match.group("patch")),
        prerelease=prerelease,
    )


def _parse_osv_bound(raw: str) -> SemVer | None:
    """Parse an OSV SEMVER event version, handling the special '0' sentinel."""
    if raw == "0":
        return SemVer(0, 0, 0, ("",))
    return parse_semver(raw)


def derive_go_module(repository: str) -> str | None:
    """Derive a Go module path from an upstream git repository URL."""
    repo = repository.strip()
    if not repo:
        return None
    if repo.startswith("git@") and ":" in repo:
        host, path = repo[4:].split(":", 1)
        path = path.rstrip("/").removesuffix(".git")
        return f"{host}/{path}" if host and path else None
    parsed = urlparse(repo)
    if not parsed.netloc or not parsed.path:
        return None
    path = parsed.path.strip("/").removesuffix(".git")
    return f"{parsed.netloc}/{path}" if path else None


def resolve_osv_packages(
    component: str, major: int, repository: str
) -> list[tuple[str, str]]:
    """Map a build-scripts component to OSV (ecosystem, package) tuples."""
    if component == "kubernetes":
        return [("Go", "k8s.io/kubernetes")]
    if component == "containerd":
        pkg = (
            f"github.com/containerd/containerd/v{major}"
            if major >= 2
            else "github.com/containerd/containerd"
        )
        return [("Go", pkg)]
    if component == "runc":
        return [("Go", "github.com/opencontainers/runc")]
    if component == "etcd":
        if major >= 2:
            # GHSA publishes etcd advisories under /v3 while Go's vuln DB uses submodules.
            return [
                ("Go", f"go.etcd.io/etcd/v{major}"),
                ("Go", f"go.etcd.io/etcd/server/v{major}"),
                ("Go", f"go.etcd.io/etcd/client/pkg/v{major}"),
            ]
        return [("Go", "go.etcd.io/etcd")]
    if component == "helm":
        pkg = f"helm.sh/helm/v{major}" if major >= 2 else "helm.sh/helm"
        return [("Go", pkg)]
    if component == "cni":
        return [("Go", "github.com/containernetworking/plugins")]
    if component == "pebble":
        return [("Go", "github.com/canonical/pebble")]
    if component == "k8sd":
        return [("Go", "github.com/canonical/k8sd")]
    if component == "k8s-dqlite":
        return [("Go", "github.com/canonical/k8s-dqlite")]

    derived = derive_go_module(repository)
    return [("Go", derived)] if derived else []


def discover_components(
    components_dir: Path, selected: set[str] | None = None
) -> list[ComponentSpec]:
    """Read version and repository files under build-scripts/components."""
    specs: list[ComponentSpec] = []
    for entry in sorted(components_dir.iterdir()):
        if not entry.is_dir():
            continue
        if selected and entry.name not in selected:
            continue
        version_file = entry / "version"
        if not version_file.is_file():
            continue
        raw_version = version_file.read_text(encoding="utf-8").strip()
        repo_file = entry / "repository"
        repository = (
            repo_file.read_text(encoding="utf-8").strip() if repo_file.is_file() else ""
        )

        semver = parse_semver(raw_version)
        if semver is None:
            specs.append(
                ComponentSpec(
                    name=entry.name,
                    raw_version=raw_version,
                    repository=repository,
                    osv_version=None,
                    semver=None,
                    packages=(),
                    skip_reason="non-semver pin",
                )
            )
            continue

        osv_version = raw_version.removeprefix("v")
        packages = tuple(resolve_osv_packages(entry.name, semver.major, repository))
        if not packages:
            specs.append(
                ComponentSpec(
                    name=entry.name,
                    raw_version=raw_version,
                    repository=repository,
                    osv_version=osv_version,
                    semver=semver,
                    packages=(),
                    skip_reason="no OSV package mapping",
                )
            )
            continue

        specs.append(
            ComponentSpec(
                name=entry.name,
                raw_version=raw_version,
                repository=repository,
                osv_version=osv_version,
                semver=semver,
                packages=packages,
            )
        )
    return specs


class OsvError(RuntimeError):
    """Raised when querying the OSV API fails."""


class OsvClient:
    """Minimal HTTPS client for api.osv.dev using only the Python standard library."""

    def __init__(
        self, timeout: int = DEFAULT_TIMEOUT, retries: int = MAX_RETRIES
    ) -> None:
        self.timeout = timeout
        self.retries = retries
        self._ssl_ctx = ssl.create_default_context()
        self._conn: http.client.HTTPSConnection | None = None

    def close(self) -> None:
        if self._conn is not None:
            self._conn.close()
            self._conn = None

    def __enter__(self) -> Self:
        return self

    def __exit__(self, *_exc: object) -> None:
        self.close()

    def _get_conn(self) -> http.client.HTTPSConnection:
        if self._conn is None:
            self._conn = http.client.HTTPSConnection(
                OSV_HOST, timeout=self.timeout, context=self._ssl_ctx
            )
        return self._conn

    def _request_json(
        self, method: str, path: str, payload: dict[str, Any] | None = None
    ) -> Any:
        headers = {
            "Accept": "application/json",
            "User-Agent": "canonical-k8s-snap-osv-check",
        }
        body: bytes | None = None
        if payload is not None:
            body = json.dumps(payload).encode("utf-8")
            headers["Content-Type"] = "application/json"

        last_err: Exception | None = None
        for attempt in range(self.retries):
            try:
                conn = self._get_conn()
                conn.request(method, path, body=body, headers=headers)
                resp = conn.getresponse()
                raw = resp.read()
                if resp.status == 200:
                    return json.loads(raw.decode("utf-8"))
                if (
                    resp.status in (429, 500, 502, 503, 504)
                    and attempt + 1 < self.retries
                ):
                    retry_after = resp.getheader("Retry-After")
                    delay = (
                        min(int(retry_after), 10)
                        if retry_after and retry_after.isdigit()
                        else 2**attempt
                    )
                    self.close()
                    time.sleep(delay)
                    continue
                raise OsvError(f"OSV {method} {path} returned HTTP {resp.status}")
            except (OSError, http.client.HTTPException, json.JSONDecodeError) as exc:
                last_err = exc
                self.close()
                if attempt + 1 < self.retries:
                    time.sleep(2**attempt)
                    continue
                raise OsvError(f"OSV {method} {path} failed: {exc}") from exc
        raise OsvError(f"OSV {method} {path} failed: {last_err}")

    def query_batch(self, queries: list[dict[str, Any]]) -> list[list[str]]:
        """Query OSV /v1/querybatch and return vulnerability ID lists aligned with queries."""
        all_ids: list[list[str]] = []
        for start in range(0, len(queries), QUERYBATCH_LIMIT):
            end = start + QUERYBATCH_LIMIT
            chunk = queries[start:end]
            data = self._request_json("POST", "/v1/querybatch", {"queries": chunk})
            results = data.get("results", [])
            if len(results) != len(chunk):
                raise OsvError(
                    f"OSV querybatch returned {len(results)} results for {len(chunk)} queries"
                )
            for query, item in zip(chunk, results):
                ids = [v["id"] for v in item.get("vulns", []) if "id" in v]
                next_token = item.get("next_page_token")
                while next_token:
                    page_query = dict(query)
                    page_query["page_token"] = next_token
                    page = self._request_json("POST", "/v1/query", page_query)
                    ids.extend(v["id"] for v in page.get("vulns", []) if "id" in v)
                    next_token = page.get("next_page_token")
                all_ids.append(ids)
        return all_ids

    def get_vuln(self, vuln_id: str) -> dict[str, Any]:
        """Fetch full vulnerability details from OSV /v1/vulns/<id>."""
        if not VULN_ID_RE.fullmatch(vuln_id):
            raise OsvError(f"Unexpected OSV vulnerability ID format: {vuln_id!r}")
        return self._request_json("GET", f"/v1/vulns/{quote(vuln_id, safe='')}")


def _cvss_v3_roundup(val: float) -> float:
    int_input = round(val * 100000)
    if (int_input % 10000) == 0:
        return int_input / 100000.0
    return ((int_input // 10000) + 1) / 10.0


def parse_cvss_v3_base_score(vector: str) -> float | None:
    """Compute the FIRST CVSS v3.0/v3.1 base score from a vector string."""
    if not vector.startswith(("CVSS:3.1/", "CVSS:3.0/")):
        return None
    metrics: dict[str, str] = {}
    for part in vector.split("/")[1:]:
        if ":" not in part:
            return None
        key, value = part.split(":", 1)
        metrics[key] = value
    scope = metrics.get("S")
    if scope not in ("U", "C"):
        return None
    try:
        av = {"N": 0.85, "A": 0.62, "L": 0.55, "P": 0.2}[metrics["AV"]]
        ac = {"L": 0.77, "H": 0.44}[metrics["AC"]]
        pr = (
            {"N": 0.85, "L": 0.62, "H": 0.27}
            if scope == "U"
            else {"N": 0.85, "L": 0.68, "H": 0.50}
        )[metrics["PR"]]
        ui = {"N": 0.85, "R": 0.62}[metrics["UI"]]
        cia = {"H": 0.56, "L": 0.22, "N": 0.0}
        conf, integ, avail = cia[metrics["C"]], cia[metrics["I"]], cia[metrics["A"]]
    except KeyError:
        return None

    iss = 1.0 - (1.0 - conf) * (1.0 - integ) * (1.0 - avail)
    if scope == "U":
        impact = 6.42 * iss
    else:
        impact = 7.52 * (iss - 0.029) - 3.25 * ((iss - 0.02) ** 15)
    if impact <= 0:
        return 0.0
    exploitability = 8.22 * av * ac * pr * ui
    if scope == "U":
        return _cvss_v3_roundup(min(impact + exploitability, 10.0))
    return _cvss_v3_roundup(min(1.08 * (impact + exploitability), 10.0))


def _score_to_severity(score: float) -> str:
    if score >= 9.0:
        return "CRITICAL"
    if score >= 7.0:
        return "HIGH"
    if score >= 4.0:
        return "MEDIUM"
    if score > 0.0:
        return "LOW"
    return "UNKNOWN"


def _extract_severity(vuln: dict[str, Any]) -> str:
    """Normalize OSV severity to CRITICAL/HIGH/MEDIUM/LOW/UNKNOWN."""
    db_sev = vuln.get("database_specific", {}).get("severity")
    if isinstance(db_sev, str):
        normalized = db_sev.strip().upper()
        if normalized == "MODERATE":
            return "MEDIUM"
        if normalized in SEVERITY_RANK:
            return normalized

    best = "UNKNOWN"
    for item in vuln.get("severity", []) or []:
        score_raw = item.get("score")
        if not isinstance(score_raw, str):
            continue
        score = parse_cvss_v3_base_score(score_raw.strip())
        if score is None:
            try:
                score = float(score_raw)
            except ValueError:
                continue
        candidate = _score_to_severity(score)
        if SEVERITY_RANK[candidate] > SEVERITY_RANK[best]:
            best = candidate
    return best


@dataclass(frozen=True)
class _SemVerSegment:
    introduced: SemVer
    end: SemVer | None
    end_kind: str  # "fixed", "last_affected", or "open"
    fixed_raw: str | None = None

    def contains(self, version: SemVer) -> bool:
        if version < self.introduced:
            return False
        if self.end is None:
            return True
        if self.end_kind == "fixed":
            return version < self.end
        return version <= self.end


def _extract_package_segments(
    vulns: list[dict[str, Any]],
    queried_packages: set[tuple[str, str]],
) -> tuple[list[_SemVerSegment], bool]:
    """Collect SEMVER affected segments and flag unresolved non-SEMVER affected records."""
    segments: list[_SemVerSegment] = []
    has_unresolved = False
    for vuln in vulns:
        for affected in vuln.get("affected", []) or []:
            pkg = affected.get("package", {})
            key = (pkg.get("ecosystem", ""), pkg.get("name", ""))
            if key not in queried_packages:
                continue
            ranges = affected.get("ranges", []) or []
            saw_semver_range = False
            for rng in ranges:
                if rng.get("type") != "SEMVER":
                    has_unresolved = True
                    continue
                saw_semver_range = True
                intro_bound: SemVer | None = None
                for event in rng.get("events", []) or []:
                    if "introduced" in event:
                        if intro_bound is not None:
                            segments.append(_SemVerSegment(intro_bound, None, "open"))
                        intro_bound = _parse_osv_bound(str(event["introduced"]))
                        if intro_bound is None:
                            has_unresolved = True
                    elif "fixed" in event:
                        fixed_raw = str(event["fixed"])
                        fixed_sv = parse_semver(fixed_raw)
                        if intro_bound is not None and fixed_sv is not None:
                            segments.append(
                                _SemVerSegment(
                                    intro_bound, fixed_sv, "fixed", fixed_raw
                                )
                            )
                        elif intro_bound is not None:
                            has_unresolved = True
                        intro_bound = None
                    elif "last_affected" in event:
                        last_sv = parse_semver(str(event["last_affected"]))
                        if intro_bound is not None and last_sv is not None:
                            segments.append(
                                _SemVerSegment(intro_bound, last_sv, "last_affected")
                            )
                        elif intro_bound is not None:
                            has_unresolved = True
                        intro_bound = None
                if intro_bound is not None:
                    segments.append(_SemVerSegment(intro_bound, None, "open"))
            if not saw_semver_range:
                has_unresolved = True
    return segments, has_unresolved


def _extract_fixed_versions(
    vulns: list[dict[str, Any]],
    queried_packages: set[tuple[str, str]],
    queried_semver: SemVer,
) -> list[str]:
    """Return fixed versions that resolve all affected queried packages for queried_semver."""
    segments, has_unresolved = _extract_package_segments(vulns, queried_packages)
    if has_unresolved:
        return []
    enclosing = [seg for seg in segments if seg.contains(queried_semver)]
    candidates: dict[SemVer, str] = {}
    for seg in enclosing:
        if (
            seg.end_kind == "fixed"
            and seg.end is not None
            and seg.fixed_raw is not None
        ):
            candidates[seg.end] = seg.fixed_raw

    # Keep only candidate fixes that leave no queried package in this advisory still affected.
    resolved = [
        raw
        for sv, raw in sorted(candidates.items(), key=lambda item: item[0].sort_key())
        if not any(seg.contains(sv) for seg in segments)
    ]
    return resolved


def _merge_component_vulns(
    spec: ComponentSpec, vulns: list[dict[str, Any]]
) -> list[Finding]:
    """Deduplicate aliased OSV records for one component into sorted Findings."""
    active = [v for v in vulns if not v.get("withdrawn")]
    if not active or spec.semver is None:
        return []

    parent: dict[int, int] = {idx: idx for idx in range(len(active))}

    def find(x: int) -> int:
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a: int, b: int) -> None:
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[rb] = ra

    seen_token: dict[str, int] = {}
    for idx, vuln in enumerate(active):
        tokens = [vuln["id"], *(vuln.get("aliases") or [])]
        for token in tokens:
            if token in seen_token:
                union(idx, seen_token[token])
            else:
                seen_token[token] = idx

    groups: dict[int, list[dict[str, Any]]] = {}
    for idx, vuln in enumerate(active):
        groups.setdefault(find(idx), []).append(vuln)

    queried_packages = set(spec.packages)
    findings: list[Finding] = []
    for members in groups.values():
        osv_ids = sorted({m["id"] for m in members})
        all_tokens = set(osv_ids)
        for member in members:
            all_tokens.update(member.get("aliases") or [])
        cves = sorted(t for t in all_tokens if t.startswith("CVE-"))

        ghsas = [vid for vid in osv_ids if vid.startswith("GHSA-")]
        if cves:
            primary_id = cves[0]
        elif ghsas:
            primary_id = ghsas[0]
        else:
            primary_id = osv_ids[0]

        severity = max(
            (_extract_severity(m) for m in members),
            key=lambda s: SEVERITY_RANK[s],
        )

        fixed_versions = _extract_fixed_versions(members, queried_packages, spec.semver)

        # Prefer GHSA summary when available since it usually carries the full advisory title.
        ordered_members = sorted(
            members, key=lambda m: (0 if m["id"].startswith("GHSA-") else 1, m["id"])
        )
        summary = ""
        for member in ordered_members:
            raw_summary = (member.get("summary") or "").strip()
            if raw_summary:
                summary = " ".join(raw_summary.split())
                break
        if len(summary) > 140:
            summary = summary[:137].rstrip() + "..."

        findings.append(
            Finding(
                component=spec.name,
                version=spec.raw_version,
                primary_id=primary_id,
                osv_ids=osv_ids,
                cves=cves,
                severity=severity,
                fixed_versions=fixed_versions,
                summary=summary,
            )
        )

    findings.sort(key=lambda f: (-SEVERITY_RANK[f.severity], f.primary_id))
    return findings


def check_components(
    specs: list[ComponentSpec],
    query_batch: Callable[[list[dict[str, Any]]], list[list[str]]],
    get_vuln: Callable[[str], dict[str, Any]],
) -> list[ComponentReport]:
    """Query OSV for all eligible components and assemble structured reports."""
    queries: list[dict[str, Any]] = []
    query_owners: list[int] = []

    for idx, spec in enumerate(specs):
        if spec.skip_reason or spec.osv_version is None:
            continue
        for ecosystem, pkg_name in spec.packages:
            queries.append(
                {
                    "version": spec.osv_version,
                    "package": {"name": pkg_name, "ecosystem": ecosystem},
                }
            )
            query_owners.append(idx)

    component_vuln_ids: dict[int, set[str]] = {}
    unique_vuln_ids: set[str] = set()
    if queries:
        batch_results = query_batch(queries)
        for owner_idx, vuln_ids in zip(query_owners, batch_results):
            if vuln_ids:
                component_vuln_ids.setdefault(owner_idx, set()).update(vuln_ids)
                unique_vuln_ids.update(vuln_ids)

    vuln_details: dict[str, dict[str, Any]] = {}
    for vuln_id in sorted(unique_vuln_ids):
        vuln_details[vuln_id] = get_vuln(vuln_id)

    reports: list[ComponentReport] = []
    for idx, spec in enumerate(specs):
        ids = sorted(component_vuln_ids.get(idx, ()))
        vulns = [vuln_details[vid] for vid in ids if vid in vuln_details]
        findings = _merge_component_vulns(spec, vulns)
        reports.append(ComponentReport(spec=spec, findings=findings))
    return reports


def _md_escape(text: str) -> str:
    return text.replace("|", "\\|").replace("\n", " ")


def _format_osv_links(osv_ids: list[str]) -> str:
    return ", ".join(
        f"[{vid}](https://osv.dev/vulnerability/{quote(vid, safe='')})"
        for vid in osv_ids
    )


def render_markdown(reports: list[ComponentReport]) -> str:
    """Render a Markdown vulnerability summary suitable for stdout or GITHUB_STEP_SUMMARY."""
    lines = [
        "## Component OSV Vulnerability Check",
        "",
        "| Component | Version | OSV Packages | Fixable | Unfixed | Status |",
        "| --- | --- | --- | ---: | ---: | --- |",
    ]

    all_fixable: list[Finding] = []
    all_unfixed: list[Finding] = []

    for report in reports:
        spec = report.spec
        if spec.skip_reason:
            lines.append(
                f"| `{spec.name}` | `{_md_escape(spec.raw_version)}` | - | - | - | "
                f"Skipped ({_md_escape(spec.skip_reason)}) |"
            )
            continue

        pkgs = ", ".join(f"`{name}`" for _, name in spec.packages)
        fixable = report.fixable
        unfixed = report.unfixed
        all_fixable.extend(fixable)
        all_unfixed.extend(unfixed)

        if fixable:
            status = f"{len(fixable)} fixable"
        elif unfixed:
            status = "Unfixed advisories only"
        else:
            status = "Clean"
        lines.append(
            f"| `{spec.name}` | `{_md_escape(spec.raw_version)}` | {pkgs} | "
            f"{len(fixable)} | {len(unfixed)} | {status} |"
        )

    all_fixable.sort(
        key=lambda f: (-SEVERITY_RANK[f.severity], f.component, f.primary_id)
    )
    all_unfixed.sort(
        key=lambda f: (-SEVERITY_RANK[f.severity], f.component, f.primary_id)
    )

    if all_fixable:
        lines.extend(
            [
                "",
                "### Fixable vulnerabilities",
                "",
                "| Component | Version | ID | OSV Advisories | Severity | Fixed in | Summary |",
                "| --- | --- | --- | --- | --- | --- | --- |",
            ]
        )
        for f in all_fixable:
            fixed = ", ".join(f"`{v}`" for v in f.fixed_versions)
            lines.append(
                f"| `{f.component}` | `{_md_escape(f.version)}` | `{_md_escape(f.primary_id)}` | "
                f"{_format_osv_links(f.osv_ids)} | {f.severity} | {fixed} | {_md_escape(f.summary)} |"
            )
    else:
        lines.extend(
            ["", "No fixable vulnerabilities found in pinned component versions."]
        )

    if all_unfixed:
        lines.extend(
            [
                "",
                (
                    f"<details><summary>Unfixed advisories ({len(all_unfixed)} "
                    "without an upstream fix recorded in OSV)</summary>"
                ),
                "",
                "| Component | Version | ID | OSV Advisories | Severity | Summary |",
                "| --- | --- | --- | --- | --- | --- |",
            ]
        )
        for f in all_unfixed:
            lines.append(
                f"| `{f.component}` | `{_md_escape(f.version)}` | `{_md_escape(f.primary_id)}` | "
                f"{_format_osv_links(f.osv_ids)} | {f.severity} | {_md_escape(f.summary)} |"
            )
        lines.extend(["", "</details>"])

    return "\n".join(lines) + "\n"


def render_json(reports: list[ComponentReport]) -> str:
    payload = []
    for report in reports:
        spec = report.spec
        payload.append(
            {
                "component": spec.name,
                "version": spec.raw_version,
                "osv_version": spec.osv_version,
                "packages": [
                    {"ecosystem": eco, "name": name} for eco, name in spec.packages
                ],
                "skip_reason": spec.skip_reason,
                "findings": [
                    {
                        "id": f.primary_id,
                        "osv_ids": f.osv_ids,
                        "cves": f.cves,
                        "severity": f.severity,
                        "fixed_versions": f.fixed_versions,
                        "fixable": f.is_fixable,
                        "summary": f.summary,
                    }
                    for f in report.findings
                ],
            }
        )
    return json.dumps(payload, indent=2) + "\n"


def should_fail(
    reports: list[ComponentReport], fail_on: str, ignore_unfixed: bool
) -> bool:
    """Return True if findings breach the configured fail_on severity threshold."""
    if fail_on == "none":
        return False
    min_rank = 0 if fail_on == "any" else SEVERITY_RANK[fail_on.upper()]
    for report in reports:
        for finding in report.findings:
            if ignore_unfixed and not finding.is_fixable:
                continue
            if SEVERITY_RANK[finding.severity] >= min_rank:
                return True
    return False


def _escape_annotation_data(value: str) -> str:
    return value.replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")


def _escape_annotation_prop(value: str) -> str:
    return _escape_annotation_data(value).replace(":", "%3A").replace(",", "%2C")


def emit_github_annotations(
    reports: list[ComponentReport], components_dir: Path, repo_root: Path
) -> None:
    """Emit GitHub Actions warning annotations for fixable component vulnerabilities."""
    for report in reports:
        version_path = components_dir / report.spec.name / "version"
        try:
            rel_path = (
                version_path.resolve().relative_to(repo_root.resolve()).as_posix()
            )
        except ValueError:
            rel_path = version_path.as_posix()
        escaped_path = _escape_annotation_prop(rel_path)
        for f in report.fixable:
            fixed = ", ".join(f.fixed_versions)
            title = _escape_annotation_prop(f"OSV {f.primary_id} ({f.severity})")
            msg = _escape_annotation_data(
                f"{f.component} {f.version} matches {f.primary_id} "
                f"(fixed in {fixed}): {f.summary}"
            )
            print(
                f"::warning file={escaped_path},title={title}::{msg}", file=sys.stderr
            )


def add_osv_cmd(subparsers: Any) -> None:
    """Register the ``check-osv`` subcommand under ``security``."""
    p = subparsers.add_parser(
        "check-osv",
        help="Check pinned build-scripts component versions against OSV.",
    )
    p.add_argument(
        "--components-dir",
        type=Path,
        default=DEFAULT_COMPONENTS_DIR,
        help="Path to build-scripts/components directory.",
    )
    p.add_argument(
        "--components",
        nargs="+",
        help="Optional list of component names to check.",
    )
    p.add_argument(
        "--format",
        choices=("markdown", "json"),
        default="markdown",
        help="Output format written to stdout (default: markdown).",
    )
    p.add_argument(
        "--summary-file",
        type=Path,
        help="Optional file to append the Markdown summary to (e.g. $GITHUB_STEP_SUMMARY).",
    )
    p.add_argument(
        "--fail-on",
        choices=FAIL_ON_CHOICES,
        default="high",
        help="Exit with status 1 when vulnerabilities at or above this severity are found (default: high).",
    )
    p.add_argument(
        "--ignore-unfixed",
        action="store_true",
        help="Do not count advisories without a known upstream fix toward --fail-on.",
    )
    p.add_argument(
        "--github-annotations",
        action="store_true",
        help="Emit GitHub Actions ::warning annotations for fixable vulnerabilities.",
    )
    p.add_argument(
        "--timeout",
        type=int,
        default=DEFAULT_TIMEOUT,
        help="HTTP request timeout in seconds (default: 20).",
    )
    p.set_defaults(func=cmd_check_osv)


def cmd_check_osv(args: argparse.Namespace) -> int:
    """Query OSV for pinned components and write the vulnerability report."""
    if not args.components_dir.is_dir():
        print(f"Components directory not found: {args.components_dir}", file=sys.stderr)
        return 2

    selected = set(args.components) if args.components else None
    specs = discover_components(args.components_dir, selected=selected)

    try:
        with OsvClient(timeout=args.timeout) as client:
            reports = check_components(specs, client.query_batch, client.get_vuln)
    except OsvError as exc:
        print(f"Error querying OSV API: {exc}", file=sys.stderr)
        return 2

    markdown = render_markdown(reports)
    if args.summary_file:
        with args.summary_file.open("a", encoding="utf-8") as handle:
            handle.write(markdown)

    if args.format == "json":
        sys.stdout.write(render_json(reports))
    else:
        sys.stdout.write(markdown)

    if args.github_annotations:
        repo_root = Path(os.environ.get("GITHUB_WORKSPACE") or Path.cwd())
        emit_github_annotations(reports, args.components_dir, repo_root)

    return 1 if should_fail(reports, args.fail_on, args.ignore_unfixed) else 0
