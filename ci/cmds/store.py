#
# Copyright 2026 Canonical, Ltd.
#
"""Snap Store and Charmhub channel helpers shared by ``k8s-ci`` and CI tests."""

import argparse
import json
import os
import random
import re
import subprocess
import sys
import time
from datetime import timezone
from email.utils import parsedate_to_datetime
from http.client import HTTPException
from typing import Optional
from urllib.error import HTTPError
from urllib.request import Request, urlopen

_INFO_URLS = {
    "charm": "https://api.charmhub.io/v2/charms/info/{}?fields=channel-map",
    "snap": "https://api.snapcraft.io/v2/snaps/info/{}?fields=channel-map",
}
# Store APIs occasionally drop connections or return 5xx/429; retry transient
# failures so one blip does not fail CI.
_ATTEMPTS = 5
_RETRY_STATUSES = {429, 500, 502, 503, 504}
_MAX_RETRY_DELAY = 30.0


def _parse_retry_after(retry_after: str) -> Optional[float]:
    try:
        return float(retry_after)
    except ValueError:
        pass
    try:
        parsed = parsedate_to_datetime(retry_after)
    except (TypeError, ValueError):
        return None
    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=timezone.utc)
    return parsed.timestamp() - time.time()


def _retry_delay(attempt: int, retry_after: Optional[str] = None) -> float:
    delay = min(
        float(2**attempt) + random.uniform(0, 1), _MAX_RETRY_DELAY
    )  # nosec B311
    if retry_after:
        requested = _parse_retry_after(retry_after)
        if requested is not None:
            delay = min(max(delay, requested), _MAX_RETRY_DELAY)
    return delay


def query_info(kind: str, name: str, auth_token: Optional[str] = None) -> dict:
    """
    Query the store for a charm or snap's published channels.

    Args:
        kind: Either "charm" (Charmhub) or "snap" (Snap Store).
        name: The name of the charm or snap.
        auth_token: Optional authentication token for private charms.

    Returns:
        JSON response from the store API.
    """
    headers = {
        "Accept": "application/json",
        "Snap-Device-Series": "16",
        "User-Agent": "Mozilla/5.0",
    }
    if auth_token:
        headers["Authorization"] = f"Bearer {auth_token}"

    req = Request(_INFO_URLS[kind].format(name), headers=headers)
    for attempt in range(1, _ATTEMPTS + 1):
        retry_after = None
        try:
            with urlopen(req, timeout=20) as resp:  # nosec B310
                return json.load(resp)
        except HTTPError as e:
            try:
                if e.code not in _RETRY_STATUSES or attempt == _ATTEMPTS:
                    raise
                retry_after = e.headers.get("Retry-After") if e.headers else None
            finally:
                e.close()
        except (OSError, HTTPException, ValueError):
            if attempt == _ATTEMPTS:
                raise
        time.sleep(_retry_delay(attempt, retry_after))


def _channel_matches(ch: dict, channel: str, arch: Optional[str] = None) -> bool:
    if arch and ch.get("architecture") != arch:
        return False
    if ch.get("name") == channel:
        return True
    track = ch.get("track")
    risk = ch.get("risk")
    if not track or not risk:
        return False
    branch = ch.get("branch")
    canonical = f"{track}/{risk}/{branch}" if branch else f"{track}/{risk}"
    return canonical == channel


def channel_available(info: dict, channel: str, arch: Optional[str] = None) -> bool:
    """
    Check if a channel is published in a store info response.

    Args:
        info: The response from ``query_info``.
        channel: The full channel name (e.g. '1.33/stable', 'latest/edge').
        arch: Optional architecture filter (e.g. 'amd64').

    Returns:
        True if the channel exists, False otherwise.
    """
    return any(
        _channel_matches(entry.get("channel", {}), channel, arch=arch)
        for entry in info.get("channel-map", [])
    )


_RELEASE_BRANCH_RE = re.compile(r"^release-(\d+)\.(\d+)$")
_CHANNEL_VERSION_RE = re.compile(r"^(\d+)\.(\d+)(?:-[^/]+)?/")


def list_git_release_branches(remote: str = "origin") -> set[str]:
    """Return remote release-X.Y branch names via git ls-remote."""
    env = {**os.environ, "GIT_TERMINAL_PROMPT": "0"}
    proc = subprocess.run(
        ["git", "ls-remote", "--heads", remote, "refs/heads/release-*"],
        capture_output=True,
        text=True,
        check=True,
        timeout=30,
        env=env,
    )
    branches: set[str] = set()
    for line in proc.stdout.splitlines():
        parts = line.split("\t", 1)
        if len(parts) != 2:
            continue
        name = parts[1].removeprefix("refs/heads/")
        if _RELEASE_BRANCH_RE.match(name):
            branches.add(name)
    return branches


def channel_to_branch(channel: str) -> str:
    """Map a snap channel name to its corresponding git branch."""
    if channel.startswith("latest/") or "/" not in channel:
        return "main"
    m = _CHANNEL_VERSION_RE.match(channel)
    if m:
        return f"release-{m.group(1)}.{m.group(2)}"
    raise ValueError(f"cannot map channel {channel!r} to a git branch")


def list_release_channels(
    info: dict,
    *,
    arch: str = "amd64",
    arches: Optional[list[str]] = None,
    flavor: str = "classic",
    risk: str = "stable",
    allowed_branches: Optional[set[str]] = None,
) -> list[str]:
    """Return sorted release channels published for all target arches."""
    target_arches = set(arches or [arch])
    if flavor and flavor != "strict":
        track_re = re.compile(rf"^(\d+)\.(\d+)-{re.escape(flavor)}$")
    else:
        track_re = re.compile(r"^(\d+)\.(\d+)$")

    seen_arches: dict[tuple[int, int], set[str]] = {}
    channel_names: dict[tuple[int, int], str] = {}
    for entry in info.get("channel-map", []):
        ch = entry.get("channel", {})
        entry_arch = ch.get("architecture")
        if (
            entry_arch not in target_arches
            or ch.get("risk") != risk
            or ch.get("branch")
        ):
            continue
        track = ch.get("track") or ""
        m = track_re.match(track)
        if not m:
            continue
        key = (int(m.group(1)), int(m.group(2)))
        if (
            allowed_branches is not None
            and f"release-{key[0]}.{key[1]}" not in allowed_branches
        ):
            continue
        seen_arches.setdefault(key, set()).add(entry_arch)
        channel_names[key] = f"{track}/{risk}"

    return [
        channel_names[key]
        for key in sorted(channel_names)
        if seen_arches[key] == target_arches
    ]


def add_store_cmds(parser: argparse.ArgumentParser) -> None:
    """Register Snap Store and Charmhub subcommands."""
    store_parser = parser.add_parser(
        "store", help="Snap Store and Charmhub channel helpers."
    )
    store_sub = store_parser.add_subparsers(
        dest="store_command", required=True, title="store commands"
    )

    p = store_sub.add_parser(
        "list-channels",
        help="Print published release channels or branches as a JSON array.",
    )
    p.add_argument(
        "--kind",
        choices=sorted(_INFO_URLS),
        default="snap",
        help="Store type to query (default: snap)",
    )
    p.add_argument(
        "--name",
        default="k8s",
        help="Snap or charm name to query (default: k8s)",
    )
    p.add_argument(
        "--arch",
        action="append",
        default=None,
        help="Architecture to require (repeatable; default: amd64)",
    )
    p.add_argument(
        "--flavor",
        default="classic",
        help="Track flavor to match, e.g. 'classic' or 'strict' (default: classic)",
    )
    p.add_argument(
        "--risk",
        default="stable",
        help="Channel risk level to match (default: stable)",
    )
    p.add_argument(
        "--include",
        action="append",
        default=[],
        help="Additional published channel to prepend (repeatable, e.g. latest/edge)",
    )
    p.add_argument(
        "--require-git-branch",
        action="store_true",
        help="Only keep releases that have a matching release-X.Y branch on the git remote",
    )
    p.add_argument(
        "--git-remote",
        default="origin",
        help="Git remote queried by --require-git-branch (default: origin)",
    )
    p.add_argument(
        "--format",
        choices=["channels", "branches", "branch-channel"],
        default="channels",
        help="Output JSON shape (default: channels)",
    )
    p.set_defaults(func=cmd_list_channels)


def cmd_list_channels(args: argparse.Namespace) -> int:
    """Query the store and print matching release channels as a JSON array."""
    arches = (
        args.arch
        if isinstance(args.arch, list)
        else ([args.arch] if args.arch else ["amd64"])
    )
    arch_label = ",".join(arches)
    try:
        info = query_info(args.kind, args.name)
    except (OSError, HTTPException, ValueError) as exc:
        print(f"failed to query {args.kind} '{args.name}': {exc}", file=sys.stderr)
        return 1

    allowed_branches = None
    if getattr(args, "require_git_branch", False):
        remote = getattr(args, "git_remote", "origin")
        try:
            allowed_branches = list_git_release_branches(remote)
        except (OSError, subprocess.SubprocessError) as exc:
            print(
                f"failed to list release branches from '{remote}': {exc}",
                file=sys.stderr,
            )
            return 1
        if not allowed_branches:
            print(
                f"no release-X.Y branches found on git remote '{remote}'",
                file=sys.stderr,
            )
            return 1

    release_channels = list_release_channels(
        info,
        arches=arches,
        flavor=args.flavor,
        risk=args.risk,
        allowed_branches=allowed_branches,
    )
    if not release_channels:
        print(
            f"no matching {args.flavor}/{args.risk} channels found for "
            f"{args.kind} '{args.name}' ({arch_label})",
            file=sys.stderr,
        )
        return 1

    channels: list[str] = []
    for extra in args.include or []:
        if not all(channel_available(info, extra, arch=a) for a in arches):
            print(
                f"requested channel '{extra}' not available for "
                f"{args.kind} '{args.name}' ({arch_label})",
                file=sys.stderr,
            )
            return 1
        if extra not in channels:
            channels.append(extra)

    for ch in release_channels:
        if ch not in channels:
            channels.append(ch)

    output_format = getattr(args, "format", "channels")
    if output_format == "channels":
        payload: object = channels
    elif output_format == "branches":
        branches: list[str] = []
        for ch in channels:
            branch = channel_to_branch(ch)
            if branch not in branches:
                branches.append(branch)
        payload = branches
    else:
        payload = [{"branch": channel_to_branch(ch), "channel": ch} for ch in channels]

    print(json.dumps(payload))
    return 0
