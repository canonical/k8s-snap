#
# Copyright 2026 Canonical, Ltd.
#
import importlib.util
import sys
import types
import unittest
from pathlib import Path
from unittest.mock import MagicMock, patch


def _load_updater():
    repo_root = Path(__file__).resolve().parents[2]
    hack_dir = repo_root / "build-scripts" / "hack"
    sys.path.insert(0, str(hack_dir))
    saved = {
        name: sys.modules.get(name) for name in ("tenacity", "util", "update_utils")
    }
    if "tenacity" not in sys.modules:
        fake_tenacity = types.ModuleType("tenacity")
        fake_tenacity.retry = lambda *a, **kw: (lambda fn: fn)
        fake_tenacity.before_sleep_log = MagicMock()
        fake_tenacity.retry_if_exception_type = MagicMock()
        fake_tenacity.stop_after_attempt = MagicMock()
        fake_tenacity.wait_exponential = MagicMock()
        sys.modules["tenacity"] = fake_tenacity
    sys.modules.pop("util", None)
    sys.modules.pop("update_utils", None)
    try:
        spec = importlib.util.spec_from_file_location(
            "update_component_versions", hack_dir / "update-component-versions.py"
        )
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module
    finally:
        sys.path.pop(0)
        for name, previous in saved.items():
            if previous is None:
                sys.modules.pop(name, None)
            else:
                sys.modules[name] = previous


class GetEtcdVersionTests(unittest.TestCase):
    def test_selects_latest_stable_root_patch_for_pinned_minor(self):
        module = _load_updater()
        tags = [
            "0",
            "3.6.99",
            "v3.5.18",
            "v3.6.0-alpha.0",
            "v3.6.0-beta.0",
            "v3.6.0-rc.5",
            "v3.6.9",
            "v3.6.17",
            "v3.6.17+git",
            "v3.6.17.post1",
            "v3.6.18-rc.0",
            "v3.7.0",
            "v3.7.4",
            "api/v3.6.18",
            "client/v3.6.18",
            "client/pkg/v3.6.18",
            "etcdctl/v3.6.18",
            "etcdutl/v3.6.18",
            "server/v3.6.18",
            "tests/v3.6.18",
        ]
        with patch.object(module.util, "git_ls_remote_tags", return_value=tags):
            self.assertEqual(module.get_etcd_version(), "v3.6.17")

    def test_preserves_branch_minor_series_from_current_version(self):
        module = _load_updater()
        tags = ["v3.5.17", "v3.5.21", "v3.6.17", "v3.7.4"]
        real_read = module.util.read_file

        def fake_read(path):
            if Path(path).name == "version":
                return "v3.5.17"
            return real_read(path)

        with (
            patch.object(module.util, "read_file", side_effect=fake_read),
            patch.object(module.util, "git_ls_remote_tags", return_value=tags),
        ):
            self.assertEqual(module.get_etcd_version(), "v3.5.21")

    def test_raises_when_current_etcd_version_is_invalid(self):
        module = _load_updater()
        real_read = module.util.read_file

        def fake_read(path):
            if Path(path).name == "version":
                return "not-a-version"
            return real_read(path)

        with (
            patch.object(module.util, "read_file", side_effect=fake_read),
            self.assertRaises(ValueError),
        ):
            module.get_etcd_version()

    def test_raises_when_no_valid_release_matches_minor(self):
        module = _load_updater()
        tags = [
            "v3.6.0-rc.0",
            "api/v3.6.17",
            "v3.7.4",
        ]
        with (
            patch.object(module.util, "git_ls_remote_tags", return_value=tags),
            self.assertRaises(ValueError),
        ):
            module.get_etcd_version()

    def test_git_ls_remote_tags_parses_tag_refs(self):
        module = _load_updater()
        ls_remote_output = "\n".join(
            [
                "aaa\trefs/tags/api/v3.6.17",
                "bbb\trefs/tags/v3.6.17",
                "ccc\trefs/heads/release-3.6",
            ]
        )
        with patch.object(
            module.util, "_run_with_retry", return_value=ls_remote_output
        ) as mock_run:
            tags = module.util.git_ls_remote_tags("https://github.com/etcd-io/etcd")

        self.assertEqual(tags, ["api/v3.6.17", "v3.6.17"])
        mock_run.assert_called_once_with(
            [
                "git",
                "ls-remote",
                "--tags",
                "--refs",
                "--",
                "https://github.com/etcd-io/etcd",
            ]
        )


if __name__ == "__main__":
    unittest.main()
