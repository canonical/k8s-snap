#
# Copyright 2026 Canonical, Ltd.
#
import argparse
import io
import json
import subprocess
import sys
import unittest
from contextlib import redirect_stderr, redirect_stdout
from email.message import Message
from email.utils import formatdate
from pathlib import Path
from unittest.mock import MagicMock, patch
from urllib.error import HTTPError, URLError

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cmds import charm, store  # noqa: E402


def _channel_entry(
    name: str,
    track: str,
    risk: str,
    arch: str = "amd64",
    branch: str | None = None,
) -> dict:
    ch = {
        "architecture": arch,
        "name": name,
        "released-at": "2026-01-15T10:00:00Z",
        "risk": risk,
        "track": track,
    }
    if branch is not None:
        ch["branch"] = branch
    return {"channel": ch}


def _json_response(payload: dict) -> MagicMock:
    body = io.BytesIO(json.dumps(payload).encode("utf-8"))
    resp = MagicMock()
    resp.__enter__.return_value = body
    resp.__exit__.return_value = False
    return resp


class StoreQueryTests(unittest.TestCase):
    def test_query_info_sends_user_agent_and_series_headers(self):
        payload = {
            "channel-map": [
                _channel_entry("1.35-classic/stable", "1.35-classic", "stable")
            ]
        }
        with patch.object(store, "urlopen", return_value=_json_response(payload)) as m:
            result = store.query_info("snap", "k8s")

        self.assertEqual(result, payload)
        req = m.call_args[0][0]
        headers = {k.lower(): v for k, v in req.header_items()}
        self.assertEqual(headers.get("snap-device-series"), "16")
        self.assertEqual(headers.get("user-agent"), "Mozilla/5.0")

    def test_query_info_honors_retry_after_and_closes_429_response(self):
        hdrs = Message()
        hdrs["Retry-After"] = "12"
        err_fp = MagicMock()
        rate_limited = HTTPError(
            "https://api.snapcraft.io/v2/snaps/info/k8s?fields=channel-map",
            429,
            "Too Many Requests",
            hdrs,
            err_fp,
        )
        payload = {"channel-map": []}
        with patch.object(
            store, "urlopen", side_effect=[rate_limited, _json_response(payload)]
        ), patch.object(store.time, "sleep") as sleep_mock:
            result = store.query_info("snap", "k8s")

        self.assertEqual(result, payload)
        err_fp.close.assert_called_once()
        sleep_mock.assert_called_once()
        self.assertGreaterEqual(sleep_mock.call_args[0][0], 12.0)

    def test_query_info_caps_large_retry_after_and_honors_http_date(self):
        self.assertEqual(store._retry_delay(1, "3600"), store._MAX_RETRY_DELAY)
        with patch.object(store.time, "time", return_value=1_700_000_000.0):
            future_date = formatdate(1_700_000_018.0, usegmt=True)
            delay = store._retry_delay(1, future_date)
            past_date = formatdate(1_699_999_990.0, usegmt=True)
            past_delay = store._retry_delay(1, past_date)
        self.assertEqual(delay, 18.0)
        self.assertGreaterEqual(past_delay, 2.0)
        self.assertLess(past_delay, 4.0)

    def test_query_info_does_not_retry_and_closes_non_transient_http_error(self):
        err_fp = MagicMock()
        not_found = HTTPError(
            "https://api.snapcraft.io/v2/snaps/info/missing?fields=channel-map",
            404,
            "Not Found",
            Message(),
            err_fp,
        )
        with patch.object(store, "urlopen", side_effect=not_found), patch.object(
            store.time, "sleep"
        ) as sleep_mock, self.assertRaises(HTTPError) as ctx:
            store.query_info("snap", "missing")

        self.assertEqual(ctx.exception.code, 404)
        err_fp.close.assert_called_once()
        sleep_mock.assert_not_called()

    def test_query_info_closes_exhausted_retryable_http_errors(self):
        fps = [MagicMock() for _ in range(store._ATTEMPTS)]
        errors = [
            HTTPError(
                "https://api.snapcraft.io/v2/snaps/info/k8s?fields=channel-map",
                429,
                "Too Many Requests",
                Message(),
                fp,
            )
            for fp in fps
        ]
        with patch.object(store, "urlopen", side_effect=errors), patch.object(
            store.time, "sleep"
        ), self.assertRaises(HTTPError):
            store.query_info("snap", "k8s")

        for fp in fps:
            fp.close.assert_called_once()

    def test_charm_channel_available_returns_nonzero_when_store_errors(self):
        args = argparse.Namespace(
            channel="1.37/stable",
            charm_auth=None,
            charm_name="k8s",
        )
        buf = io.StringIO()
        with patch.object(
            charm, "query_info", side_effect=URLError("connection reset")
        ), redirect_stdout(buf):
            rc = charm.cmd_channel_available(args)

        self.assertEqual(rc, 1)

    def test_list_release_channels_filters_and_sorts_semver(self):
        info = {
            "channel-map": [
                _channel_entry("1.36-classic/stable", "1.36-classic", "stable"),
                _channel_entry("1.9-classic/stable", "1.9-classic", "stable"),
                _channel_entry("1.32-classic/stable", "1.32-classic", "stable"),
                _channel_entry("1.37-classic/candidate", "1.37-classic", "candidate"),
                _channel_entry(
                    "1.35-classic/stable", "1.35-classic", "stable", arch="arm64"
                ),
                _channel_entry("1.36/stable", "1.36", "stable"),
                _channel_entry(
                    "1.36-classic/stable/hotfix",
                    "1.36-classic",
                    "stable",
                    branch="hotfix",
                ),
                _channel_entry("edge", "latest", "edge"),
            ]
        }

        self.assertEqual(
            store.list_release_channels(
                info, arch="amd64", flavor="classic", risk="stable"
            ),
            ["1.9-classic/stable", "1.32-classic/stable", "1.36-classic/stable"],
        )
        self.assertEqual(
            store.list_release_channels(
                info, arch="amd64", flavor="strict", risk="stable"
            ),
            ["1.36/stable"],
        )
        self.assertTrue(store.channel_available(info, "latest/edge", arch="amd64"))
        self.assertFalse(store.channel_available(info, "latest/edge", arch="arm64"))

    def test_cmd_list_channels_prepends_included_channel(self):
        info = {
            "channel-map": [
                _channel_entry("1.36-classic/stable", "1.36-classic", "stable"),
                _channel_entry("1.35-classic/stable", "1.35-classic", "stable"),
                _channel_entry("1.37-classic/candidate", "1.37-classic", "candidate"),
                _channel_entry("edge", "latest", "edge"),
            ]
        }
        args = argparse.Namespace(
            kind="snap",
            name="k8s",
            arch="amd64",
            flavor="classic",
            risk="stable",
            include=["latest/edge"],
        )
        out = io.StringIO()
        with patch.object(store, "query_info", return_value=info), redirect_stdout(out):
            rc = store.cmd_list_channels(args)

        self.assertEqual(rc, 0)
        self.assertEqual(
            json.loads(out.getvalue()),
            ["latest/edge", "1.35-classic/stable", "1.36-classic/stable"],
        )

    def test_cmd_list_channels_fails_when_no_release_channels_or_missing_include(self):
        empty_args = argparse.Namespace(
            kind="snap",
            name="k8s",
            arch="amd64",
            flavor="classic",
            risk="stable",
            include=["latest/edge"],
        )
        err = io.StringIO()
        with patch.object(
            store,
            "query_info",
            return_value={"channel-map": [_channel_entry("edge", "latest", "edge")]},
        ), redirect_stderr(err):
            rc = store.cmd_list_channels(empty_args)
        self.assertEqual(rc, 1)
        self.assertIn("no matching classic/stable channels found", err.getvalue())

        missing_include_err = io.StringIO()
        with patch.object(
            store,
            "query_info",
            return_value={
                "channel-map": [
                    _channel_entry("1.36-classic/stable", "1.36-classic", "stable")
                ]
            },
        ), redirect_stderr(missing_include_err):
            rc = store.cmd_list_channels(empty_args)
        self.assertEqual(rc, 1)
        self.assertIn("latest/edge", missing_include_err.getvalue())

    def test_cmd_list_channels_fails_on_store_error(self):
        args = argparse.Namespace(
            kind="snap",
            name="k8s",
            arch="amd64",
            flavor="classic",
            risk="stable",
            include=[],
        )
        err = io.StringIO()
        with patch.object(
            store, "query_info", side_effect=URLError("timeout")
        ), redirect_stderr(err):
            rc = store.cmd_list_channels(args)
        self.assertEqual(rc, 1)

    def test_list_release_channels_intersects_arches_and_git_branches(self):
        info = {
            "channel-map": [
                _channel_entry(
                    "1.35-classic/edge", "1.35-classic", "edge", arch="amd64"
                ),
                _channel_entry(
                    "1.35-classic/edge", "1.35-classic", "edge", arch="arm64"
                ),
                _channel_entry(
                    "1.36-classic/edge", "1.36-classic", "edge", arch="amd64"
                ),
                _channel_entry(
                    "1.37-classic/edge", "1.37-classic", "edge", arch="amd64"
                ),
                _channel_entry(
                    "1.37-classic/edge", "1.37-classic", "edge", arch="arm64"
                ),
                _channel_entry(
                    "1.39-classic/edge", "1.39-classic", "edge", arch="amd64"
                ),
                _channel_entry(
                    "1.39-classic/edge", "1.39-classic", "edge", arch="arm64"
                ),
            ]
        }

        self.assertEqual(
            store.list_release_channels(
                info,
                arches=["amd64", "arm64"],
                flavor="classic",
                risk="edge",
                allowed_branches={"release-1.35", "release-1.36", "release-1.37"},
            ),
            ["1.35-classic/edge", "1.37-classic/edge"],
        )

    def test_list_git_release_branches_filters_exact_release_refs(self):
        stdout = (
            "aaa\trefs/heads/release-1.34\n"
            "bbb\trefs/heads/release-1.34-ci\n"
            "ccc\trefs/heads/release-1.37\n"
        )
        fake_proc = subprocess.CompletedProcess([], 0, stdout=stdout, stderr="")
        with patch.object(store.subprocess, "run", return_value=fake_proc):
            branches = store.list_git_release_branches("origin")

        self.assertEqual(branches, {"release-1.34", "release-1.37"})

    def test_cmd_list_channels_supports_branches_and_branch_channel_formats(self):
        info = {
            "channel-map": [
                _channel_entry("1.36-classic/edge", "1.36-classic", "edge"),
                _channel_entry("1.37-classic/edge", "1.37-classic", "edge"),
                _channel_entry("1.39-classic/edge", "1.39-classic", "edge"),
                _channel_entry("edge", "latest", "edge"),
            ]
        }
        base_kwargs = dict(
            kind="snap",
            name="k8s",
            arch=["amd64"],
            flavor="classic",
            risk="edge",
            include=["latest/edge"],
            require_git_branch=True,
            git_remote="origin",
        )
        with patch.object(store, "query_info", return_value=info), patch.object(
            store,
            "list_git_release_branches",
            return_value={"release-1.36", "release-1.37"},
        ):
            branches_out = io.StringIO()
            with redirect_stdout(branches_out):
                rc = store.cmd_list_channels(
                    argparse.Namespace(format="branches", **base_kwargs)
                )
            self.assertEqual(rc, 0)
            self.assertEqual(
                json.loads(branches_out.getvalue()),
                ["main", "release-1.36", "release-1.37"],
            )

            pairs_out = io.StringIO()
            with redirect_stdout(pairs_out):
                rc = store.cmd_list_channels(
                    argparse.Namespace(format="branch-channel", **base_kwargs)
                )
            self.assertEqual(rc, 0)
            self.assertEqual(
                json.loads(pairs_out.getvalue()),
                [
                    {"branch": "main", "channel": "latest/edge"},
                    {"branch": "release-1.36", "channel": "1.36-classic/edge"},
                    {"branch": "release-1.37", "channel": "1.37-classic/edge"},
                ],
            )

    def test_cmd_list_channels_fails_when_zero_git_release_branches_found(self):
        info = {
            "channel-map": [
                _channel_entry("1.36-classic/edge", "1.36-classic", "edge"),
                _channel_entry("edge", "latest", "edge"),
            ]
        }
        args = argparse.Namespace(
            kind="snap",
            name="k8s",
            arch=["amd64"],
            flavor="classic",
            risk="edge",
            include=["latest/edge"],
            require_git_branch=True,
            git_remote="origin",
            format="branches",
        )
        err = io.StringIO()
        with patch.object(store, "query_info", return_value=info), patch.object(
            store, "list_git_release_branches", return_value=set()
        ), redirect_stderr(err):
            rc = store.cmd_list_channels(args)

        self.assertEqual(rc, 1)
        self.assertIn("no release-X.Y branches found", err.getvalue())


if __name__ == "__main__":
    unittest.main()
