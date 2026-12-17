#
# Copyright 2026 Canonical, Ltd.
#
import argparse
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cmds import osv  # noqa: E402
from cmds.security import add_security_cmds  # noqa: E402


class CheckComponentOsvTests(unittest.TestCase):
    mod = osv

    def test_k8s_ci_security_check_osv_cli_registration(self):
        parser = argparse.ArgumentParser(prog="k8s-ci")
        subparsers = parser.add_subparsers(dest="subcommand", required=True)
        add_security_cmds(subparsers)

        args = parser.parse_args(
            [
                "security",
                "check-osv",
                "--fail-on",
                "high",
                "--ignore-unfixed",
                "--github-annotations",
            ]
        )
        self.assertIs(args.func, osv.cmd_check_osv)
        self.assertEqual(args.components_dir, osv.DEFAULT_COMPONENTS_DIR)
        self.assertEqual(args.components_dir.name, "components")
        self.assertEqual(args.components_dir.parent.name, "build-scripts")
        self.assertEqual(args.fail_on, "high")
        self.assertTrue(args.ignore_unfixed)
        self.assertTrue(args.github_annotations)

        default_args = parser.parse_args(["security", "check-osv"])
        self.assertEqual(default_args.fail_on, "high")

    def test_parse_semver_and_ordering(self):
        v1 = self.mod.parse_semver("v1.37.4")
        v2 = self.mod.parse_semver("1.37.4-rc.1")
        v3 = self.mod.parse_semver("1.37.4-alpha.2")
        v4 = self.mod.parse_semver("1.37.4-alpha.10")
        self.assertIsNotNone(v1)
        self.assertIsNotNone(v2)
        self.assertLess(v3, v4)
        self.assertLess(v4, v2)
        self.assertLess(v2, v1)
        self.assertIsNone(self.mod.parse_semver("main"))
        self.assertIsNone(self.mod.parse_semver("release-1.37"))

    def test_resolve_osv_packages_major_versions_and_fallback(self):
        self.assertEqual(
            self.mod.resolve_osv_packages("containerd", 1, ""),
            [("Go", "github.com/containerd/containerd")],
        )
        self.assertEqual(
            self.mod.resolve_osv_packages("containerd", 2, ""),
            [("Go", "github.com/containerd/containerd/v2")],
        )
        self.assertEqual(
            self.mod.resolve_osv_packages("helm", 3, ""),
            [("Go", "helm.sh/helm/v3")],
        )
        self.assertEqual(
            self.mod.resolve_osv_packages("helm", 4, ""),
            [("Go", "helm.sh/helm/v4")],
        )
        self.assertEqual(
            self.mod.resolve_osv_packages("etcd", 3, ""),
            [
                ("Go", "go.etcd.io/etcd/v3"),
                ("Go", "go.etcd.io/etcd/server/v3"),
                ("Go", "go.etcd.io/etcd/client/pkg/v3"),
            ],
        )
        self.assertEqual(
            self.mod.resolve_osv_packages(
                "custom-tool", 1, "https://github.com/example/custom-tool.git"
            ),
            [("Go", "github.com/example/custom-tool")],
        )

    def test_discover_components_skips_non_semver(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            root = Path(tmpdir)
            (root / "k8sd").mkdir()
            (root / "k8sd" / "version").write_text("main\n", encoding="utf-8")
            (root / "k8sd" / "repository").write_text(
                "https://github.com/canonical/k8sd\n", encoding="utf-8"
            )
            (root / "runc").mkdir()
            (root / "runc" / "version").write_text("v1.5.3\n", encoding="utf-8")

            specs = self.mod.discover_components(root)
            by_name = {s.name: s for s in specs}
            self.assertEqual(by_name["k8sd"].skip_reason, "non-semver pin")
            self.assertIsNone(by_name["k8sd"].osv_version)
            self.assertIsNone(by_name["runc"].skip_reason)
            self.assertEqual(by_name["runc"].osv_version, "1.5.3")

    def test_deduplicates_aliases_selects_branch_fix_and_ignores_withdrawn(self):
        spec = self.mod.ComponentSpec(
            name="etcd",
            raw_version="v3.6.6",
            repository="https://github.com/etcd-io/etcd",
            osv_version="3.6.6",
            semver=self.mod.parse_semver("v3.6.6"),
            packages=(
                ("Go", "go.etcd.io/etcd/v3"),
                ("Go", "go.etcd.io/etcd/server/v3"),
            ),
        )
        vulns = {
            "GHSA-aaaa-bbbb-cccc": {
                "id": "GHSA-aaaa-bbbb-cccc",
                "aliases": ["CVE-2026-99999", "GO-2026-9999"],
                "summary": "Example etcd issue",
                "database_specific": {"severity": "HIGH"},
                "affected": [
                    {
                        "package": {"ecosystem": "Go", "name": "go.etcd.io/etcd/v3"},
                        "ranges": [
                            {
                                "type": "SEMVER",
                                "events": [
                                    {"introduced": "0"},
                                    {"fixed": "3.5.32"},
                                    {"introduced": "3.6.0-alpha.0"},
                                    {"fixed": "3.6.13"},
                                    {"introduced": "3.7.0-alpha.0"},
                                    {"fixed": "3.7.1"},
                                ],
                            }
                        ],
                    }
                ],
            },
            "GO-2026-9999": {
                "id": "GO-2026-9999",
                "aliases": ["CVE-2026-99999", "GHSA-aaaa-bbbb-cccc"],
                "summary": "Duplicate Go advisory without severity",
                "affected": [
                    {
                        "package": {
                            "ecosystem": "Go",
                            "name": "go.etcd.io/etcd/server/v3",
                        },
                        "ranges": [
                            {
                                "type": "SEMVER",
                                "events": [
                                    {"introduced": "3.6.0"},
                                    {"fixed": "3.6.13"},
                                ],
                            }
                        ],
                    }
                ],
            },
            "GO-2024-0001": {
                "id": "GO-2024-0001",
                "summary": "Unfixed advisory",
                "affected": [
                    {
                        "package": {"ecosystem": "Go", "name": "go.etcd.io/etcd/v3"},
                        "ranges": [{"type": "SEMVER", "events": [{"introduced": "0"}]}],
                    }
                ],
            },
            "GHSA-dead-beef-0000": {
                "id": "GHSA-dead-beef-0000",
                "withdrawn": "2026-01-01T00:00:00Z",
                "summary": "Withdrawn advisory",
            },
        }

        def fake_batch(queries):
            self.assertEqual(len(queries), 2)
            return [
                ["GHSA-aaaa-bbbb-cccc", "GO-2024-0001", "GHSA-dead-beef-0000"],
                ["GO-2026-9999"],
            ]

        reports = self.mod.check_components([spec], fake_batch, vulns.__getitem__)
        self.assertEqual(len(reports), 1)
        report = reports[0]
        self.assertEqual(len(report.fixable), 1)
        self.assertEqual(len(report.unfixed), 1)

        fixable = report.fixable[0]
        self.assertEqual(fixable.primary_id, "CVE-2026-99999")
        self.assertEqual(fixable.osv_ids, ["GHSA-aaaa-bbbb-cccc", "GO-2026-9999"])
        self.assertEqual(fixable.severity, "HIGH")
        # Only the 3.6.x fix applies to 3.6.6, not 3.5.32 or 3.7.1.
        self.assertEqual(fixable.fixed_versions, ["3.6.13"])

        md = self.mod.render_markdown(reports)
        self.assertIn("CVE-2026-99999", md)
        self.assertIn("`3.6.13`", md)
        self.assertNotIn("3.5.32", md)
        self.assertIn("Unfixed advisories (1", md)

    def test_should_fail_thresholds_and_ignore_unfixed(self):
        spec = self.mod.ComponentSpec(
            name="runc",
            raw_version="v1.3.4",
            repository="",
            osv_version="1.3.4",
            semver=self.mod.parse_semver("v1.3.4"),
            packages=(("Go", "github.com/opencontainers/runc"),),
        )
        unfixed_only = [
            self.mod.ComponentReport(
                spec=spec,
                findings=[
                    self.mod.Finding(
                        component="runc",
                        version="v1.3.4",
                        primary_id="GO-2025-0001",
                        osv_ids=["GO-2025-0001"],
                        cves=[],
                        severity="HIGH",
                        fixed_versions=[],
                        summary="Unfixed",
                    )
                ],
            )
        ]
        self.assertFalse(
            self.mod.should_fail(unfixed_only, "none", ignore_unfixed=False)
        )
        self.assertTrue(
            self.mod.should_fail(unfixed_only, "high", ignore_unfixed=False)
        )
        self.assertFalse(
            self.mod.should_fail(unfixed_only, "high", ignore_unfixed=True)
        )
        self.assertFalse(
            self.mod.should_fail(unfixed_only, "critical", ignore_unfixed=False)
        )

        fixable_medium = [
            self.mod.ComponentReport(
                spec=spec,
                findings=[
                    self.mod.Finding(
                        component="runc",
                        version="v1.3.4",
                        primary_id="CVE-2026-41579",
                        osv_ids=["GHSA-xjvp-4fhw-gc47"],
                        cves=["CVE-2026-41579"],
                        severity="MEDIUM",
                        fixed_versions=["1.3.5"],
                        summary="Example",
                    )
                ],
            )
        ]
        self.assertFalse(
            self.mod.should_fail(fixable_medium, "high", ignore_unfixed=True)
        )
        self.assertTrue(
            self.mod.should_fail(fixable_medium, "medium", ignore_unfixed=True)
        )
        self.assertTrue(
            self.mod.should_fail(fixable_medium, "any", ignore_unfixed=True)
        )

    def test_cvss_v3_vector_severity_parsing(self):
        self.assertEqual(
            self.mod.parse_cvss_v3_base_score(
                "CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:H/A:H"
            ),
            9.8,
        )
        self.assertEqual(
            self.mod.parse_cvss_v3_base_score(
                "CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:C/C:L/I:L/A:N"
            ),
            6.1,
        )
        self.assertEqual(
            self.mod.parse_cvss_v3_base_score(
                "CVSS:3.0/AV:L/AC:L/PR:L/UI:N/S:U/C:H/I:H/A:H"
            ),
            7.8,
        )
        self.assertIsNone(self.mod.parse_cvss_v3_base_score("CVSS:3.1/AV:N/BAD"))

        vuln_high = {
            "id": "CVE-2026-00001",
            "severity": [
                {
                    "type": "CVSS_V3",
                    "score": "CVSS:3.1/AV:L/AC:L/PR:L/UI:N/S:U/C:H/I:H/A:H",
                }
            ],
        }
        self.assertEqual(self.mod._extract_severity(vuln_high), "HIGH")

        vuln_critical = {
            "id": "CVE-2026-00002",
            "severity": [
                {
                    "type": "CVSS_V3",
                    "score": "CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:H/A:H",
                }
            ],
        }
        self.assertEqual(self.mod._extract_severity(vuln_critical), "CRITICAL")

    def test_multi_package_fix_requires_resolving_all_affected_packages(self):
        spec = self.mod.ComponentSpec(
            name="etcd",
            raw_version="v3.6.6",
            repository="https://github.com/etcd-io/etcd",
            osv_version="3.6.6",
            semver=self.mod.parse_semver("v3.6.6"),
            packages=(
                ("Go", "go.etcd.io/etcd/v3"),
                ("Go", "go.etcd.io/etcd/server/v3"),
            ),
        )
        split_fix_vulns = {
            "GHSA-1111-2222-3333": {
                "id": "GHSA-1111-2222-3333",
                "aliases": ["CVE-2026-88888", "GO-2026-8888"],
                "summary": "Split fix advisory",
                "database_specific": {"severity": "HIGH"},
                "affected": [
                    {
                        "package": {"ecosystem": "Go", "name": "go.etcd.io/etcd/v3"},
                        "ranges": [
                            {
                                "type": "SEMVER",
                                "events": [
                                    {"introduced": "3.6.0"},
                                    {"fixed": "3.6.13"},
                                ],
                            }
                        ],
                    }
                ],
            },
            "GO-2026-8888": {
                "id": "GO-2026-8888",
                "aliases": ["CVE-2026-88888", "GHSA-1111-2222-3333"],
                "affected": [
                    {
                        "package": {
                            "ecosystem": "Go",
                            "name": "go.etcd.io/etcd/server/v3",
                        },
                        "ranges": [
                            {
                                "type": "SEMVER",
                                "events": [
                                    {"introduced": "3.6.0"},
                                    {"fixed": "3.6.14"},
                                ],
                            }
                        ],
                    }
                ],
            },
        }
        reports = self.mod.check_components(
            [spec],
            lambda _q: [["GHSA-1111-2222-3333"], ["GO-2026-8888"]],
            split_fix_vulns.__getitem__,
        )
        self.assertEqual(len(reports[0].fixable), 1)
        self.assertEqual(reports[0].fixable[0].fixed_versions, ["3.6.14"])

        partial_unfixed_vulns = {
            "GHSA-1111-2222-4444": {
                "id": "GHSA-1111-2222-4444",
                "aliases": ["CVE-2026-77777", "GO-2026-7777"],
                "affected": [
                    {
                        "package": {"ecosystem": "Go", "name": "go.etcd.io/etcd/v3"},
                        "ranges": [
                            {
                                "type": "SEMVER",
                                "events": [
                                    {"introduced": "3.6.0"},
                                    {"fixed": "3.6.13"},
                                ],
                            }
                        ],
                    }
                ],
            },
            "GO-2026-7777": {
                "id": "GO-2026-7777",
                "aliases": ["CVE-2026-77777", "GHSA-1111-2222-4444"],
                "affected": [
                    {
                        "package": {
                            "ecosystem": "Go",
                            "name": "go.etcd.io/etcd/server/v3",
                        },
                        "ranges": [{"type": "SEMVER", "events": [{"introduced": "0"}]}],
                    }
                ],
            },
        }
        reports = self.mod.check_components(
            [spec],
            lambda _q: [["GHSA-1111-2222-4444"], ["GO-2026-7777"]],
            partial_unfixed_vulns.__getitem__,
        )
        self.assertEqual(reports[0].fixable, [])
        self.assertEqual(len(reports[0].unfixed), 1)

        non_semver_vulns = {
            "GHSA-1111-2222-5555": {
                "id": "GHSA-1111-2222-5555",
                "aliases": ["CVE-2026-66666", "GO-2026-6666"],
                "affected": [
                    {
                        "package": {"ecosystem": "Go", "name": "go.etcd.io/etcd/v3"},
                        "ranges": [
                            {
                                "type": "SEMVER",
                                "events": [
                                    {"introduced": "3.6.0"},
                                    {"fixed": "3.6.13"},
                                ],
                            }
                        ],
                    }
                ],
            },
            "GO-2026-6666": {
                "id": "GO-2026-6666",
                "aliases": ["CVE-2026-66666", "GHSA-1111-2222-5555"],
                "affected": [
                    {
                        "package": {
                            "ecosystem": "Go",
                            "name": "go.etcd.io/etcd/server/v3",
                        },
                        "versions": ["3.6.6"],
                    }
                ],
            },
        }
        reports = self.mod.check_components(
            [spec],
            lambda _q: [["GHSA-1111-2222-5555"], ["GO-2026-6666"]],
            non_semver_vulns.__getitem__,
        )
        self.assertEqual(reports[0].fixable, [])
        self.assertEqual(len(reports[0].unfixed), 1)


if __name__ == "__main__":
    unittest.main()
