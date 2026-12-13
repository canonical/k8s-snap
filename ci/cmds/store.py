#
# Copyright 2026 Canonical, Ltd.
#
"""Snap Store and Charmhub channel helpers shared by ``k8s-ci`` and CI tests."""

import argparse
import json
import random
import re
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


def list_release_channels(
    info: dict,
    *,
    arch: str = "amd64",
    flavor: str = "classic",
    risk: str = "stable",
) -> list[str]:
    """Return sorted release channels matching arch, flavor, and risk."""
    if flavor and flavor != "strict":
        track_re = re.compile(rf"^(\d+)\.(\d+)-{re.escape(flavor)}$")
    else:
        track_re = re.compile(r"^(\d+)\.(\d+)$")

    matched: dict[tuple[int, int], str] = {}
    for entry in info.get("channel-map", []):
        ch = entry.get("channel", {})
        if ch.get("architecture") != arch or ch.get("risk") != risk or ch.get("branch"):
            continue
        track = ch.get("track") or ""
        m = track_re.match(track)
        if m:
            matched[(int(m.group(1)), int(m.group(2)))] = f"{track}/{risk}"

    return [matched[key] for key in sorted(matched)]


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
        help="Print published release channels as a JSON array.",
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
        default="amd64",
        help="Architecture to filter by (default: amd64)",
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
    p.set_defaults(func=cmd_list_channels)


def cmd_list_channels(args: argparse.Namespace) -> int:
    """Query the store and print matching release channels as a JSON array."""
    try:
        info = query_info(args.kind, args.name)
    except (OSError, HTTPException, ValueError) as exc:
        print(f"failed to query {args.kind} '{args.name}': {exc}", file=sys.stderr)
        return 1

    release_channels = list_release_channels(
        info, arch=args.arch, flavor=args.flavor, risk=args.risk
    )
    if not release_channels:
        print(
            f"no matching {args.flavor}/{args.risk} channels found for "
            f"{args.kind} '{args.name}' ({args.arch})",
            file=sys.stderr,
        )
        return 1

    channels: list[str] = []
    for extra in args.include or []:
        if not channel_available(info, extra, arch=args.arch):
            print(
                f"requested channel '{extra}' not available for "
                f"{args.kind} '{args.name}' ({args.arch})",
                file=sys.stderr,
            )
            return 1
        if extra not in channels:
            channels.append(extra)

    for ch in release_channels:
        if ch not in channels:
            channels.append(ch)

    print(json.dumps(channels))
    return 0
