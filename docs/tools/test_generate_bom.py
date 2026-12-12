#
# Copyright 2026 Canonical, Ltd.
#
import importlib.util
import os
import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch


def _load_generate_bom():
    repo_root = Path(__file__).resolve().parents[2]
    script_path = repo_root / "build-scripts" / "generate-bom.py"
    spec = importlib.util.spec_from_file_location("generate_bom", script_path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class GenerateBomTests(unittest.TestCase):
    def setUp(self):
        self.module = _load_generate_bom()

    def _populate_parts(self, root: Path, components, revision_fn):
        bom_build = root / "parts" / "bom" / "build"
        bom_build.mkdir(parents=True)
        for idx, component in enumerate(components):
            part_build = root / "parts" / component / "build"
            part_build.mkdir(parents=True)
            rev = revision_fn(idx, component)
            if rev is not None:
                (part_build / f"{component}.revision").write_text(f"{rev}\n")
        return bom_build

    def test_uses_recorded_revisions_via_craft_part_build(self):
        expected = {
            c: f"{idx:040x}" for idx, c in enumerate(self.module.COMPONENTS, start=1)
        }
        with tempfile.TemporaryDirectory() as tmp:
            bom_build = self._populate_parts(
                Path(tmp), self.module.COMPONENTS, lambda _, c: expected[c]
            )
            env = {
                k: v
                for k, v in os.environ.items()
                if k not in ("CRAFT_PART_BUILD", "SNAPCRAFT_PART_BUILD")
            }
            env["CRAFT_PART_BUILD"] = str(bom_build)

            def fake_parse_output(cmd, **kwargs):
                if cmd[:2] == ["git", "rev-parse"]:
                    return "main" if "--abbrev-ref" in cmd else "a" * 40
                if cmd[0] in ("go", "gcc"):
                    return f"{cmd[0]} 1.0"
                return ""

            with (
                patch.dict(os.environ, env, clear=True),
                patch.object(
                    self.module, "_parse_output", side_effect=fake_parse_output
                ),
            ):
                bom = self.module.generate_bom()

        self.assertIn("k8sd", bom["components"])
        for component, sha in expected.items():
            self.assertEqual(bom["components"][component]["revision"], sha)

    def test_falls_back_to_snapcraft_part_build(self):
        sha = "b" * 40
        with tempfile.TemporaryDirectory() as tmp:
            bom_build = self._populate_parts(
                Path(tmp), ["k8sd"], lambda _, __: sha
            )
            env = {
                k: v
                for k, v in os.environ.items()
                if k not in ("CRAFT_PART_BUILD", "SNAPCRAFT_PART_BUILD")
            }
            env["SNAPCRAFT_PART_BUILD"] = str(bom_build)
            with patch.dict(os.environ, env, clear=True):
                part_build = self.module._get_part_build_dir()
                self.assertEqual(part_build, bom_build)
                self.assertEqual(
                    self.module._get_component_revision("k8sd", 0, part_build), sha
                )

    def test_fails_when_component_revision_missing(self):
        def fake_parse_output(cmd, **kwargs):
            if cmd[:3] == ["git", "rev-parse", "--abbrev-ref"]:
                return "main"
            if cmd[:2] == ["git", "rev-parse"] and "cwd" not in kwargs:
                return "a" * 40
            if cmd[0] in ("go", "gcc"):
                return f"{cmd[0]} 1.0"
            return subprocess.check_output(cmd, **kwargs).decode().strip()

        with tempfile.TemporaryDirectory() as tmp:
            bom_build = self._populate_parts(
                Path(tmp),
                self.module.COMPONENTS,
                lambda idx, c: None if c == "k8sd" else f"{idx + 1:040x}",
            )
            with (
                patch.object(
                    self.module, "_parse_output", side_effect=fake_parse_output
                ),
                self.assertRaises(OSError),
            ):
                self.module.generate_bom(part_build=bom_build)

    def test_fails_when_recorded_revision_is_invalid(self):
        with tempfile.TemporaryDirectory() as tmp:
            bom_build = self._populate_parts(
                Path(tmp), ["k8sd"], lambda _, __: "main"
            )
            with self.assertRaises(ValueError):
                self.module._get_component_revision("k8sd", 0, bom_build)

    def test_git_fallback_when_revision_file_absent(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            bom_build = root / "parts" / "bom" / "build"
            bom_build.mkdir(parents=True)
            repo = root / "parts" / "k8sd" / "build" / "k8sd"
            repo.mkdir(parents=True)
            git_env = {
                **os.environ,
                "GIT_AUTHOR_NAME": "Test",
                "GIT_AUTHOR_EMAIL": "test@example.com",
                "GIT_COMMITTER_NAME": "Test",
                "GIT_COMMITTER_EMAIL": "test@example.com",
            }
            subprocess.check_call(["git", "init", "-q"], cwd=repo)
            (repo / "a.txt").write_text("base\n")
            subprocess.check_call(["git", "add", "a.txt"], cwd=repo)
            subprocess.check_call(
                ["git", "commit", "-q", "-m", "base"], cwd=repo, env=git_env
            )
            base_sha = (
                subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=repo)
                .decode()
                .strip()
            )
            (repo / "b.txt").write_text("patch\n")
            subprocess.check_call(["git", "add", "b.txt"], cwd=repo)
            subprocess.check_call(
                ["git", "commit", "-q", "-m", "patch"], cwd=repo, env=git_env
            )

            self.assertEqual(
                self.module._get_component_revision("k8sd", 1, bom_build), base_sha
            )


if __name__ == "__main__":
    unittest.main()
