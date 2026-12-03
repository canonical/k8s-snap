#
# Copyright 2026 Canonical, Ltd.
#
from __future__ import annotations

import base64
import concurrent.futures
import ipaddress
import json
import logging
import os
import re
import shlex
import subprocess
import time
import urllib.error
import urllib.request
import uuid
from datetime import datetime
from functools import partial
from pathlib import Path
from typing import Any, Callable, Dict, List, Mapping, Optional, Sequence, Tuple, Union

import pytest
from tenacity import (
    RetryCallState,
    RetryError,
    Retrying,
    retry,
    retry_if_exception,
    retry_if_exception_type,
    stop_after_attempt,
    stop_never,
    wait_exponential,
    wait_fixed,
)
from test_util import config, harness

# Postponed annotation evaluation is required: `test_util.harness` imports
# `bare_metal` first (isort order), which imports this module while the
# `harness` package is still half-initialised, so annotations such as
# `harness.Instance` can't be evaluated at definition time.


LOG = logging.getLogger(__name__)
RISKS = ["stable", "candidate", "beta", "edge"]
TRACK_RE = re.compile(r"^v?(\d+)\.(\d+)(.\d+)?(\S*)$")
MAIN_BRANCH = "main"
# kube-proxy was replaced by the Cilium kube-proxy replacement in 1.36. Snaps older
# than this always run kube-proxy and ignore `network.kube-proxy-enabled`.
KUBE_PROXY_REPLACEMENT_MIN_VERSION = (1, 36)
MAX_LOGGED_OUTPUT_CHARS = 1000


def _is_retryable_http_error(exc: BaseException) -> bool:
    """True for 429, 5xx, or network-level errors."""
    if isinstance(exc, urllib.error.HTTPError):
        return exc.code == 429 or 500 <= exc.code < 600
    if isinstance(exc, (urllib.error.URLError, TimeoutError)):
        return True
    return False


def fetch_text(
    url: str,
    headers: Optional[dict] = None,
    retries: int = 6,
    min_wait_s: float = 1.0,
    max_wait_s: float = 30.0,
    timeout: float = 30.0,
) -> str:
    """GET url as text with exponential backoff on transient errors."""
    req = urllib.request.Request(url, headers=headers or {})
    for attempt in Retrying(
        stop=stop_after_attempt(retries),
        wait=wait_exponential(multiplier=min_wait_s, max=max_wait_s),
        retry=retry_if_exception(_is_retryable_http_error),
        reraise=True,
    ):
        with attempt:
            with urllib.request.urlopen(req, timeout=timeout) as response:  # nosec
                return response.read().decode()


def fetch_json(url: str, headers: Optional[dict] = None, **kwargs) -> dict:
    """Like fetch_text() but parses the response as JSON."""
    return json.loads(fetch_text(url, headers=headers, **kwargs))


def run(command: list, **kwargs) -> subprocess.CompletedProcess:
    """Log and run command."""
    kwargs.setdefault("check", True)

    sensitive_command = kwargs.pop("sensitive_command", False)
    sensitive_kwargs = kwargs.pop("sensitive_kwargs", sensitive_command)

    logged_command = shlex.join(command) if not sensitive_command else "<sanitized>"
    logged_kwargs = kwargs if not sensitive_kwargs else "<sanitized>"

    LOG.debug("Execute command %s (kwargs=%s)", logged_command, logged_kwargs)
    return subprocess.run(command, **kwargs)


def _decode_output(stream: Union[bytes, str, None]) -> str:
    if stream is None:
        return ""
    if isinstance(stream, bytes):
        return stream.decode(errors="replace")
    return stream


def _truncate_output(text: str, max_chars: int = MAX_LOGGED_OUTPUT_CHARS) -> str:
    """Keep head and tail of long command output so logs stay bounded."""
    omitted = len(text) - max_chars
    if omitted <= 0:
        return text
    head_len = max_chars // 2
    tail_start = len(text) - (max_chars - head_len)
    return f"{text[:head_len]}...[truncated {omitted} chars]...{text[tail_start:]}"


class _ConditionNotMetError(AssertionError):
    """Raised when a polled command's output fails Retriable.until()."""

    def __init__(self, returncode: int, stdout: str, stderr: str) -> None:
        self.returncode = returncode
        self.stdout = _truncate_output(stdout)
        self.stderr = _truncate_output(stderr)
        super().__init__(
            f"Failed to meet condition: rc={returncode} "
            f"stdout={self.stdout!r} stderr={self.stderr!r}"
        )


class Retriable:
    def __init__(self, retry_kwargs: Optional[Mapping[str, Any]]) -> None:
        self._condition = None
        self._run = partial(run, capture_output=True)
        if not retry_kwargs:
            retry_kwargs = {}
        self._retry_kwargs = retry_kwargs

    def exec(
        self,
        command_args: List[str],
        **command_kwds,
    ):
        return retry(**self._retry_kwargs)(self._exec)(command_args, **command_kwds)

    def _exec(
        self,
        command_args: List[str],
        **command_kwds,
    ):
        """
        Execute a command against a harness or locally with subprocess to be retried.

        :param List[str]        command_args: The command to be executed, as a str or list of str
        :param Mapping[str,str] command_kwds: Additional keyword arguments to be passed to exec
        """

        try:
            resp = self._run(command_args, **command_kwds)
        except subprocess.TimeoutExpired as e:
            stdout = _truncate_output(_decode_output(e.stdout))
            stderr = _truncate_output(_decode_output(e.stderr))

            LOG.warning(f"  timed out after {e.timeout}s")
            if stdout:
                LOG.warning(f"  stdout={stdout}")
            if stderr:
                LOG.warning(f"  stderr={stderr}")
            raise
        except subprocess.CalledProcessError as e:
            stdout = _truncate_output(_decode_output(e.stdout))
            stderr = _truncate_output(_decode_output(e.stderr))

            LOG.warning(f"  rc={e.returncode}")
            LOG.warning(f"  stdout={stdout}")
            LOG.warning(f"  stderr={stderr}")
            raise
        if self._condition and not self._condition(resp):
            raise _ConditionNotMetError(
                resp.returncode,
                _decode_output(resp.stdout),
                _decode_output(resp.stderr),
            )
        return resp

    def on(self, instance: harness.Instance) -> "Retriable":
        """
        Target the command at some instance.

        :param instance Instance: Instance on a test harness.
        """
        self._run = partial(instance.exec, capture_output=True)
        return self

    def until(
        self, condition: Callable[[subprocess.CompletedProcess], bool] | None = None
    ) -> "Retriable":
        """
        Test the output of the executed command against an expected response

        :param Callable condition: a callable which returns a truth about the command output
        """
        self._condition = condition
        return self


def stubbornly(
    retries: Optional[int] = None,
    delay_s: Optional[Union[float, int]] = None,
    exceptions: Optional[tuple] = None,
    **retry_kds,
):
    """
    Retry a command for a while, using tenacity

    By default, retry immediately and forever until no exceptions occur.

    Some commands need to execute until they pass some condition
    > stubbornly(*retry_args).until(*some_condition).exec(*some_command)

    Some commands need to execute until they complete
    > stubbornly(*retry_args).exec(*some_command)

    : param    retries              int: convenience param to use stop=retry.stop_after_attempt(<int>)
    : param    delay_s        float|int: convenience param to use wait=retry.wait_fixed(delay_s)
    : param exceptions Tuple[Exception]: convenience param to use retry=retry.retry_if_exception_type(exceptions)
    : param retry_kds           Mapping: direct interface to all tenacity arguments for retrying
    """

    def _before_sleep(retry_state: RetryCallState):
        attempt = retry_state.attempt_number
        tries = f"/{retries}" if retries else ""
        exc = retry_state.outcome.exception() if retry_state.outcome else None
        if isinstance(exc, _ConditionNotMetError):
            LOG.info(
                f"Attempt {attempt}{tries} failed: condition not met (rc={exc.returncode})"
            )
        else:
            errstr = f" Error: {exc}" if exc is not None else ""
            LOG.info(f"Attempt {attempt}{tries} failed.{errstr}")
        LOG.info(f"Retrying in {delay_s} seconds...")

    waits = wait_fixed(delay_s) if delay_s else wait_fixed(0)
    stops = stop_after_attempt(retries) if retries else stop_never
    exceptions = exceptions or (Exception,)  # default to retry on all exceptions

    retry_args = dict(
        wait=waits,
        stop=stops,
        retry=retry_if_exception_type(exceptions),
        before_sleep=_before_sleep,
    )
    # Permit any tenacity retry overrides from these ^defaults
    retry_args.update(retry_kds)

    return Retriable(retry_args)


def _as_int(value: Optional[str]) -> Optional[int]:
    """Convert a string to an integer."""
    if value is None:
        return value
    try:
        return int(value)
    except (TypeError, ValueError):
        return None


def _parse_preloaded_snap(spec: str) -> Tuple[str, Optional[str]]:
    """Parse a preloaded snap spec of the form ``name`` or ``name=channel``."""
    if "=" in spec:
        name, channel = spec.split("=", 1)
        if not name or not channel:
            raise ValueError(f"Invalid preloaded snap spec: {spec!r}")
        return name, channel

    if not spec:
        raise ValueError(f"Invalid preloaded snap spec: {spec!r}")

    if config.REQUIRE_FIPS and spec == "core22":
        return spec, "fips-updates/stable"
    return spec, None


def download_preloaded_snaps():
    if not config.PRELOAD_SNAPS:
        LOG.info("Snap preloading disabled, skipping...")
        return

    LOG.info(f"Downloading snaps for preloading: {config.PRELOADED_SNAPS}")
    for spec in config.PRELOADED_SNAPS:
        name, channel = _parse_preloaded_snap(spec)
        cmd = ["snap", "download", name]
        if channel:
            cmd.extend(["--channel", channel])
        cmd.extend([f"--basename={name}", "--target-directory=/tmp"])
        # Retry with backoff to survive transient network/Snap Store errors.
        stubbornly(retries=5, delay_s=5).exec(cmd, timeout=60 * 5)


def preload_snaps(instance: harness.Instance):
    if not config.PRELOAD_SNAPS:
        LOG.info("Snap preloading disabled.")
        return

    preload_dir, remote_dir = Path("/tmp"), Path("/tmp")
    for spec in config.PRELOADED_SNAPS:
        name, _ = _parse_preloaded_snap(spec)
        ack = preload_dir / f"{name}.assert"
        snap = preload_dir / f"{name}.snap"

        LOG.info("Acknowledge snap file %s.", name)
        remote = remote_dir / ack.name
        instance.send_file(source=ack.as_posix(), destination=remote.as_posix())

        LOG.info("Running snap ack for %s", remote.as_posix())
        stubbornly(retries=5, delay_s=5).on(instance).exec(
            ["snap", "ack", remote.as_posix()], timeout=60 * 5
        )

        LOG.info("Install snap file %s.", name)
        remote = remote_dir / snap.name
        instance.send_file(source=snap.as_posix(), destination=remote.as_posix())
        stubbornly(retries=5, delay_s=10).on(instance).exec(
            ["snap", "install", remote.as_posix()], timeout=60 * 5
        )


def setup_core_dumps(instance: harness.Instance):
    core_pattern = os.path.join(config.CORE_DUMP_DIR, config.CORE_DUMP_PATTERN)
    LOG.info("Configuring core dumps. Pattern: %s", core_pattern)
    instance.exec(["echo", core_pattern, ">", "/proc/sys/kernel/core_pattern"])
    instance.exec(["echo", "1", ">", "/proc/sys/fs/suid_dumpable"])
    # Ubuntu Core 24 rejects this option; the core_pattern above is enough there.
    if not config.UBUNTU_CORE:
        instance.exec(["snap", "set", "system", "system.coredump.enable=true"])


# Must not contain ">" or "&&": harness exec skips shell quoting for those.
_HTTP_REQUEST_SCRIPT = """
import http.client, json, socket, ssl, sys
from urllib.parse import urlsplit
a = json.loads(sys.argv[1])
u = urlsplit(a["url"])
if u.scheme == "https":
    ctx = ssl.create_default_context(cafile=a["cacert"])
    if a["cert"]:
        ctx.load_cert_chain(a["cert"], a["key"])
    conn = http.client.HTTPSConnection(u.hostname, u.port or 443, context=ctx, timeout=30)
else:
    conn = http.client.HTTPConnection(u.hostname, u.port or 80, timeout=30)
if a["unix_socket"]:
    conn.sock = socket.socket(socket.AF_UNIX)
    conn.sock.connect(a["unix_socket"])
path = (u.path or "/") + ("?" + u.query if u.query else "")
conn.request(a["method"], path, body=a["data"], headers=a["headers"])
sys.stdout.write(conn.getresponse().read().decode())
"""


def http_request_cmd(
    url: str,
    method: str = "GET",
    headers: Optional[Dict[str, str]] = None,
    data: Optional[str] = None,
    unix_socket: Optional[str] = None,
    cacert: Optional[str] = None,
    cert: Optional[str] = None,
    key: Optional[str] = None,
) -> List[str]:
    """Return a command that sends an HTTP request and prints the response body.

    Uses python3, as curl is not available on Ubuntu Core.
    """
    args = {
        "url": url,
        "method": method,
        "headers": headers or {},
        "data": data,
        "unix_socket": unix_socket,
        "cacert": cacert,
        "cert": cert,
        "key": key,
    }
    return ["python3", "-c", _HTTP_REQUEST_SCRIPT, json.dumps(args)]


def configure_cpuset_controller(instance: harness.Instance):
    """Make the cpuset controller available to system services."""
    online_cpus = (
        instance.exec(["cat", "/sys/devices/system/cpu/online"], capture_output=True)
        .stdout.decode()
        .strip()
    )
    instance.exec(
        [
            "systemctl",
            "set-property",
            "--runtime",
            "system.slice",
            f"AllowedCPUs={online_cpus}",
        ]
    )


SETTLED_SNAP_STATUSES = {"Done", "Undone", "Hold", "Error"}


def _has_no_in_flight_snap_changes(res: subprocess.CompletedProcess) -> bool:
    stdout = _decode_output(res.stdout)
    for line in stdout.splitlines():
        parts = line.strip().split()
        if (
            len(parts) >= 2
            and parts[0].isdigit()
            and parts[1] not in SETTLED_SNAP_STATUSES
        ):
            return False
    return True


def wait_for_snap_change(
    instance: harness.Instance,
    snap_name: str = config.SNAP_NAME,
    retries: int = 120,
    delay_s: Union[float, int] = 5,
) -> None:
    """Wait until all in-flight snapd changes for snap_name have settled."""
    LOG.info("Waiting for in-flight %s snap changes on %s", snap_name, instance.id)
    stubbornly(retries=retries, delay_s=delay_s).on(instance).until(
        _has_no_in_flight_snap_changes
    ).exec(["snap", "changes", snap_name])


def wait_for_snap_change_hook(
    instance: harness.Instance,
    max_attempts: int,
    snap_name: str = config.SNAP_NAME,
    **wait_kwargs,
) -> Callable[[RetryCallState], None]:
    """Return a tenacity hook that waits for snap changes only between attempts."""

    def _hook(retry_state: RetryCallState) -> None:
        if retry_state.attempt_number < max_attempts:
            wait_for_snap_change(instance, snap_name=snap_name, **wait_kwargs)

    return _hook


def download_k8s_snaps(
    channels: Sequence[str],
    cache_dir: Union[str, Path],
    arch: Optional[str] = None,
    retries: int = 5,
    delay_s: int = 5,
    timeout: int = 60 * 5,
) -> Dict[str, Tuple[Path, Path]]:
    """Download k8s snaps and assertions for channels to cache_dir on host."""
    if not config.CACHE_SNAPS:
        return {}

    cache_path = Path(cache_dir)
    cache_path.mkdir(parents=True, exist_ok=True)

    unique_channels: List[str] = []
    for ch in channels:
        if ch.startswith("/"):
            continue
        if ch not in unique_channels:
            unique_channels.append(ch)

    if not unique_channels:
        return {}

    env = os.environ.copy()
    if arch:
        env["UBUNTU_STORE_ARCH"] = arch

    def _download(channel: str) -> Tuple[str, Tuple[Path, Path]]:
        if _as_int(channel):
            channel_args = ["--revision", str(channel)]
            basename = f"k8s_{channel}"
        elif "@" in channel:
            chan, rev = channel.split("@", maxsplit=1)
            # snap download rejects --channel combined with --revision.
            channel_args = ["--revision", rev]
            sanitized = re.sub(r"[^a-zA-Z0-9_.-]", "_", f"{chan}@{rev}")
            basename = f"k8s_{sanitized}"
        else:
            channel_args = ["--channel", channel]
            sanitized = re.sub(r"[^a-zA-Z0-9_.-]", "_", channel)
            basename = f"k8s_{sanitized}"

        snap_file = cache_path / f"{basename}.snap"
        assert_file = cache_path / f"{basename}.assert"

        def _cleanup(state: Optional[RetryCallState] = None) -> None:
            if (
                state is not None
                and state.outcome is not None
                and not state.outcome.failed
            ):
                return
            for ext in (".snap", ".assert", ".snap.partial", ".assert.partial"):
                (cache_path / f"{basename}{ext}").unlink(missing_ok=True)

        if not (snap_file.is_file() and assert_file.is_file()):
            _cleanup()
            cmd = [
                "snap",
                "download",
                f"--target-directory={cache_path}",
                f"--basename={basename}",
                config.SNAP_NAME,
                *channel_args,
            ]
            try:
                stubbornly(
                    retries=retries,
                    delay_s=delay_s,
                    reraise=True,
                    after=_cleanup,
                ).exec(
                    cmd,
                    env=env,
                    sensitive_kwargs=True,
                    timeout=timeout,
                )
            except Exception:
                _cleanup()
                raise
        return channel, (snap_file, assert_file)

    results: Dict[str, Tuple[Path, Path]] = {}
    max_workers = min(4, len(unique_channels))
    with concurrent.futures.ThreadPoolExecutor(max_workers=max_workers) as executor:
        future_to_channel = {
            executor.submit(_download, channel): channel for channel in unique_channels
        }
        for future in concurrent.futures.as_completed(future_to_channel):
            ch, paths = future.result()
            results[ch] = paths

    return {ch: results[ch] for ch in unique_channels}


def _install_cached_snap(
    instance: harness.Instance,
    snap_path: Union[str, Path],
    assert_path: Union[str, Path],
    extra_flags: Optional[List[str]] = None,
    timeout: int = 60 * 5,
    retries: int = 3,
    delay_s: int = 30,
) -> None:
    token = uuid.uuid4().hex[:8]
    assert_p = Path(assert_path)
    snap_p = Path(snap_path)
    remote_assert = f"/tmp/{token}_{assert_p.name}"
    remote_snap = f"/tmp/{token}_{snap_p.name}"
    cmd = ["snap", "install", "--classic"]
    if extra_flags:
        cmd.extend(extra_flags)
    cmd.append(remote_snap)

    try:
        instance.send_file(str(assert_p), remote_assert)
        instance.send_file(str(snap_p), remote_snap)
        instance.exec(["snap", "ack", remote_assert], timeout=timeout)

        stubbornly(
            retries=retries,
            delay_s=delay_s,
            after=wait_for_snap_change_hook(instance, max_attempts=retries),
        ).on(instance).exec(cmd, timeout=timeout)
    finally:
        instance.exec(["rm", "-f", remote_snap, remote_assert], timeout=60, check=False)


def setup_k8s_snap(
    instance: harness.Instance,
    snap: Optional[str] = None,
    connect_interfaces=True,
    tmp_path: Optional[Path] = Path("/home/ubuntu"),
    timeout: int = 60 * 5,
    cached_snaps: Optional[Dict[str, Tuple[Union[str, Path], Union[str, Path]]]] = None,
    delay_s: int = 30,
):
    """Installs and sets up the snap on the given instance and connects the interfaces.

    Args:
        instance:   instance on which to install the snap
        snap: choice of track, channel, revision, or file path
            a snap track to install
            a snap channel to install
            a snap revision to install
            a snap channel@revision to install
            a path to the snap to install
        tmp_path:   path to store the snap on the instance (optional, defaults to /home/ubuntu)
        timeout:    timeout in seconds for the snap install command (default: 300)
        cached_snaps: optional pre-downloaded snaps on host
    """
    cmd = ["snap", "install", "--classic"]
    which_snap = snap or config.SNAP

    if not which_snap:
        pytest.fail(
            "Cannot install without either a channel, revision, or path to the snap "
            + f"argument {snap=} and {config.SNAP=}"
        )

    configure_cpuset_controller(instance)
    install_snapd(instance, tmp_path)

    if cached_snaps and which_snap in cached_snaps:
        LOG.info("Install k8s snap from cache for %s", which_snap)
        snap_file, assert_file = cached_snaps[which_snap]
        _install_cached_snap(
            instance,
            snap_file,
            assert_file,
            timeout=timeout,
            delay_s=delay_s,
        )
    else:
        if isinstance(which_snap, str) and which_snap.startswith("/"):
            LOG.info("Install k8s snap by path")
            snap_path = (tmp_path / "k8s.snap").as_posix()
            instance.send_file(which_snap, snap_path)
            cmd += ["--dangerous", snap_path]
        elif _as_int(which_snap):
            LOG.info("Install k8s snap by revision")
            cmd += [config.SNAP_NAME, "--revision", which_snap]
        elif "/" in which_snap or which_snap in RISKS:
            LOG.info("Install k8s snap by specific channel: %s", which_snap)
            cmd += [config.SNAP_NAME, *snap_channel_args(which_snap)]
        elif channel := tracks_least_risk(which_snap, instance.arch):
            LOG.info("Install k8s snap by least risky channel: %s", channel)
            cmd += [config.SNAP_NAME, "--channel", channel]

        stubbornly(
            retries=3,
            delay_s=30,
            after=wait_for_snap_change_hook(instance, max_attempts=3),
        ).on(instance).exec(cmd, timeout=timeout)
    if connect_interfaces:
        LOG.info("Ensure k8s interfaces and network requirements")
        instance.exec(["/snap/k8s/current/k8s/hack/init.sh"], stdout=subprocess.DEVNULL)


def install_snapd(instance: harness.Instance, tmp_path: Path = Path("/home/ubuntu")):
    """Install snapd from TEST_SNAPD_SNAP, if set."""
    if not config.SNAPD_SNAP:
        return
    LOG.info("Install snapd from %s", config.SNAPD_SNAP)
    remote = (tmp_path / "snapd.snap").as_posix()
    instance.send_file(config.SNAPD_SNAP, remote)
    cmd = ["snap", "install", "--dangerous", remote]
    stubbornly(retries=5, delay_s=10).on(instance).exec(cmd, timeout=60 * 5)
    out = instance.exec(["snap", "version"], capture_output=True, text=True)
    LOG.info("snap version:\n%s", out.stdout)


def snap_channel_args(channel: str) -> List[str]:
    """Parse channel string and return snap arguments.

    If the channel includes an '@' symbol, the part after '@' is treated as the snap revision.
    """
    # Options for channel include
    # 1. a channel name like '1.32-classic/stable'
    # 2. a channel and revision number like '1.32-classic/stable@1234'
    if "@" in channel:
        chan, revision = channel.split("@", maxsplit=1)
        return ["--channel", chan, "--revision", revision]
    else:
        return ["--channel", channel]


def snap_refresh(
    instance: harness.Instance,
    channel: str,
    *extra_args: str,
    timeout: int = 60 * 5,
    retries: int = 3,
    delay_s: int = 30,
    cached_snaps: Optional[Dict[str, Tuple[Union[str, Path], Union[str, Path]]]] = None,
):
    """Refresh the k8s snap on an instance with retry logic."""
    if cached_snaps and channel in cached_snaps:
        LOG.info(
            "Refreshing %s via cached snap for channel %s on %s",
            config.SNAP_NAME,
            channel,
            instance.id,
        )
        snap_file, assert_file = cached_snaps[channel]
        install_flags = [arg for arg in extra_args if arg != "--amend"]
        _install_cached_snap(
            instance,
            snap_file,
            assert_file,
            extra_flags=install_flags,
            timeout=timeout,
            retries=retries,
            delay_s=delay_s,
        )
        return

    cmd = [
        "snap",
        "refresh",
        config.SNAP_NAME,
        *snap_channel_args(channel),
        # note: the `--classic` flag will be ignored by snapd for strict snaps.
        "--classic",
        *extra_args,
    ]
    LOG.info(
        "Refreshing %s to channel %s on %s", config.SNAP_NAME, channel, instance.id
    )
    stubbornly(
        retries=retries,
        delay_s=delay_s,
        after=wait_for_snap_change_hook(instance, max_attempts=retries),
    ).on(instance).exec(cmd, timeout=timeout)


def snap_revert(
    instance: harness.Instance,
    snap_name: str = config.SNAP_NAME,
    timeout: int = 60 * 5,
    retries: int = 3,
    delay_s: int = 30,
) -> None:
    """Revert a snap on an instance with retry logic."""
    LOG.info("Reverting %s on %s", snap_name, instance.id)
    stubbornly(
        retries=retries,
        delay_s=delay_s,
        after=wait_for_snap_change_hook(
            instance, max_attempts=retries, snap_name=snap_name
        ),
    ).on(instance).exec(["snap", "revert", snap_name], timeout=timeout)


def remove_k8s_snap(instance: harness.Instance, retries: int = 40):
    LOG.info("Uninstall k8s...")
    stubbornly(retries=20, delay_s=5).on(instance).exec(
        ["snap", "remove", config.SNAP_NAME, "--purge"], timeout=60 * 5
    )

    LOG.info("Waiting for shims to go away...")
    target_procs = ["containerd-shim", "cilium", "coredns", "/pause"]
    last_lingering_procs: List[str] = []

    def _no_lingering_procs(p: subprocess.CompletedProcess) -> bool:
        nonlocal last_lingering_procs
        stdout = p.stdout.decode() if isinstance(p.stdout, bytes) else (p.stdout or "")
        last_lingering_procs = [
            line.strip()
            for line in stdout.splitlines()
            if any(target in line for target in target_procs)
        ]
        if last_lingering_procs:
            LOG.debug(
                "Lingering processes on %s: %s", instance.id, last_lingering_procs
            )
            return False
        return True

    try:
        stubbornly(retries=retries, delay_s=5).on(instance).until(
            _no_lingering_procs
        ).exec(["ps", "-fea"])
    except RetryError:
        if last_lingering_procs:
            LOG.error(
                "Timed out waiting for shims to go away on %s. Lingering processes: %s",
                instance.id,
                last_lingering_procs,
            )
        raise

    LOG.info("Waiting for kubelet and containerd mounts to go away...")
    if config.FLAVOR == "strict":
        target_mounts = [
            "/var/snap/k8s/common/var/lib/kubelet/pods",
            "/var/snap/k8s/common/run/containerd",
        ]
    else:
        target_mounts = ["/var/lib/kubelet/pods", "/run/containerd/io.containerd"]
    last_lingering_mounts: List[str] = []

    def _no_lingering_mounts(p: subprocess.CompletedProcess) -> bool:
        nonlocal last_lingering_mounts
        stdout = p.stdout.decode() if isinstance(p.stdout, bytes) else (p.stdout or "")
        last_lingering_mounts = [
            line.strip()
            for line in stdout.splitlines()
            if any(target in line for target in target_mounts)
        ]
        if last_lingering_mounts:
            LOG.debug("Lingering mounts on %s: %s", instance.id, last_lingering_mounts)
            return False
        return True

    try:
        stubbornly(retries=retries, delay_s=5).on(instance).until(
            _no_lingering_mounts
        ).exec(["mount"])
    except RetryError:
        if last_lingering_mounts:
            LOG.error(
                "Timed out waiting for mounts to go away on %s. Lingering mounts: %s",
                instance.id,
                last_lingering_mounts,
            )
        raise

    # NOTE(neoaggelos): Temporarily disable this as it fails on strict.
    # For details, `snap changes` then `snap change $remove_k8s_snap_change`.
    # Example output follows:
    #
    # 2024-02-23T14:10:42Z ERROR ignoring failure in hook "remove":
    # -----
    # ...
    # ip netns delete cni-UUID1
    # Cannot remove namespace file "/run/netns/cni-UUID1": Device or resource busy
    # ip netns delete cni-UUID2
    # Cannot remove namespace file "/run/netns/cni-UUID2": Device or resource busy
    # ip netns delete cni-UUID3
    # Cannot remove namespace file "/run/netns/cni-UUID3": Device or resource busy

    # LOG.info("Waiting for CNI network namespaces to go away...")
    # stubbornly(retries=5, delay_s=5).on(instance).until(
    #     lambda p: "cni-" not in p.stdout.decode()
    # ).exec(["ip", "netns", "list"])


def wait_until_k8s_ready(
    control_node: harness.Instance,
    instances: List[harness.Instance],
    retries: int = config.DEFAULT_WAIT_RETRIES,
    delay_s: int = config.DEFAULT_WAIT_DELAY_S,
    node_names: Mapping[str, str] = {},
    skip_services: Optional[List[str]] = None,
    wait_for_daemonsets: bool = False,
):
    """
    Validates that the K8s node is in Ready state.

    By default, the hostname of the instances is used as the node name.
    If the instance name is different from the hostname, the instance name should be passed to the
    node_names dictionary, e.g. {"instance_id": "node_name"}.
    """
    for instance in instances:
        node_name = node_names.get(instance.id)
        if not node_name:
            node_name = hostname(instance)

        for attempt in Retrying(
            stop=stop_after_attempt(retries), wait=wait_fixed(delay_s), reraise=True
        ):
            with attempt:
                assert is_node_ready(
                    control_node, node_name
                ), f"Node {node_name} did not reach Ready state (see log above for condition detail)"
                check_snap_services_ready(instance, skip_services=skip_services)
                if wait_for_daemonsets:
                    assert is_daemonset_ready(
                        control_node, node_name=node_name
                    ), f"Daemonsets on node {node_name} did not reach Ready state"

    LOG.info("Successfully checked Kubelet registered on all harness instances.")
    result = control_node.exec(["k8s", "kubectl", "get", "node"], capture_output=True)
    LOG.info("%s", result.stdout.decode().strip())


_AUDIT_STREAM_SEPARATOR = "---audit-stream---"
_AUDIT_SUPPRESSED_WINDOW = 20


def _is_benign_glibc_hugepages_probe(line: str) -> bool:
    """Ignore glibc's read-only startup opendir(/sys/kernel/mm/hugepages/)."""
    return (
        'operation="open"' in line
        and 'name="/sys/kernel/mm/hugepages/"' in line
        and 'requested_mask="r"' in line
    )


def _is_audit_drop_notice(line: str) -> bool:
    """Return True when printk rate limiting dropped audit records from dmesg.

    `audit: backlog limit exceeded` is ignored: it's the queue to auditd, which these instances don't run.
    """
    return "kauditd_printk_skb" in line and "callbacks suppressed" in line


def _mentions_k8s_confinement(line: str, snap_token: str) -> bool:
    return snap_token in line or "cri-containerd.apparmor.d" in line


def _filter_k8s_apparmor_denials(raw_output: str) -> List[str]:
    """Return AppArmor DENIED lines and nearby audit drop notices for k8s."""
    snap_token = f"snap.{config.SNAP_NAME}."
    seen = set()
    matched: List[str] = []
    for stream in raw_output.split(_AUDIT_STREAM_SEPARATOR):
        lines = [
            raw_line.strip() for raw_line in stream.splitlines() if raw_line.strip()
        ]
        k8s_indices = [
            idx
            for idx, line in enumerate(lines)
            if _mentions_k8s_confinement(line, snap_token)
        ]
        for idx, line in enumerate(lines):
            if _is_audit_drop_notice(line):
                near_k8s = any(
                    abs(idx - k8s_idx) <= _AUDIT_SUPPRESSED_WINDOW
                    for k8s_idx in k8s_indices
                )
                if near_k8s and line not in seen:
                    seen.add(line)
                    matched.append(line)
                continue
            if 'apparmor="DENIED"' not in line or 'operation="not mount"' in line:
                continue
            if _is_benign_glibc_hugepages_probe(line):
                continue
            if not _mentions_k8s_confinement(line, snap_token):
                continue
            if line not in seen:
                seen.add(line)
                matched.append(line)
    return matched


def prepare_instance_apparmor_denials(instance: harness.Instance) -> List[str]:
    """Disable kernel audit printk rate limiting on instance and snapshot baseline."""
    instance.exec(
        [
            "sysctl",
            "-w",
            "kernel.printk_ratelimit=0",
            "kernel.printk_ratelimit_burst=10000",
        ],
        capture_output=True,
        check=False,
    )
    return collect_instance_apparmor_denials(instance)


def prepare_host_apparmor_denials() -> List[str]:
    """Disable kernel audit printk rate limiting on CI LXD hosts and snapshot baseline."""
    if config.SUBSTRATE == "lxd" and os.getenv("CI"):
        run(
            [
                "sudo",
                "-n",
                "sysctl",
                "-w",
                "kernel.printk_ratelimit=0",
                "kernel.printk_ratelimit_burst=10000",
            ],
            capture_output=True,
            check=False,
        )
    return collect_host_apparmor_denials()


def collect_instance_apparmor_denials(instance: harness.Instance) -> List[str]:
    """Collect k8s AppArmor denials visible from inside an instance."""
    # Avoid ">" and "&&" so harness exec keeps shell quoting intact.
    script = (
        f"journalctl -k --no-pager || true; printf '\\n{_AUDIT_STREAM_SEPARATOR}\\n'; "
        f"dmesg || true; printf '\\n{_AUDIT_STREAM_SEPARATOR}\\n'; "
        "grep -h 'apparmor=\"DENIED\"' /var/log/audit/audit.log || true"
    )
    out = instance.exec(
        ["sh", "-c", script],
        capture_output=True,
        check=False,
    )
    return _filter_k8s_apparmor_denials(_decode_output(out.stdout))


def collect_host_apparmor_denials() -> List[str]:
    """Collect k8s AppArmor denials from the LXD host kernel and audit logs."""
    if config.SUBSTRATE != "lxd":
        return []
    script = (
        f"journalctl -k --no-pager 2>/dev/null; printf '\\n{_AUDIT_STREAM_SEPARATOR}\\n'; "
        f"dmesg 2>/dev/null; printf '\\n{_AUDIT_STREAM_SEPARATOR}\\n'; "
        "grep -h 'apparmor=\"DENIED\"' /var/log/audit/audit.log 2>/dev/null || true"
    )
    out = run(
        ["sudo", "-n", "sh", "-c", script],
        capture_output=True,
        text=True,
        check=False,
    )
    return _filter_k8s_apparmor_denials(out.stdout or "")


def is_node_ready(
    control_node: harness.Instance,
    node_name: str = "",
    node_dict: Optional[dict] = None,
) -> bool:
    if not (node_name or node_dict):
        raise ValueError("No node name or dict specified.")

    try:
        if not node_dict:
            out = control_node.exec(
                [
                    "k8s",
                    "kubectl",
                    "get",
                    "node",
                    node_name,
                    "-o",
                    "json",
                    "--no-headers",
                ],
                capture_output=True,
            )
            node_dict = json.loads(out.stdout.decode())
        if not node_name:
            node_name = node_dict["metadata"]["name"]

        for condition in node_dict["status"]["conditions"]:
            # TODO: consider having a map that explicitly defines the state
            # of each condition. Another option would be to rely solely on the
            # "Ready" condition.
            if condition["type"] == "Ready":
                exp_status = "True"
            else:
                exp_status = "False"
            if condition["status"] != exp_status:
                LOG.info(
                    f"Node not ready yet: {node_name}, "
                    f"condition {condition['type']}={condition['status']}"
                )
                return False

    except Exception as ex:
        LOG.info(f"Node not ready yet: {node_name}, failed to retrieve node info: {ex}")
        return False

    LOG.info(f"Node ready: {node_name}")
    return True


def is_daemonset_ready(
    control_node: harness.Instance,
    node_name: Optional[str] = None,
    namespace: str = "kube-system",
    daemonset_name: Optional[str] = None,
) -> bool:
    """Check if kube-system DaemonSets and the node's Cilium pod are ready."""
    try:
        if daemonset_name:
            cmd = [
                "k8s",
                "kubectl",
                "get",
                "daemonset",
                daemonset_name,
                "-n",
                namespace,
                "-o",
                "json",
            ]
        else:
            cmd = ["k8s", "kubectl", "get", "daemonsets", "-n", namespace, "-o", "json"]

        proc = control_node.exec(cmd, capture_output=True)
        raw = proc.stdout.decode() if isinstance(proc.stdout, bytes) else proc.stdout
        data = json.loads(raw)
        items = [data] if daemonset_name else data.get("items", [])

        has_cilium = False
        for ds in items:
            name = ds.get("metadata", {}).get("name", "")
            status = ds.get("status", {})
            desired = status.get("desiredNumberScheduled", 0)
            if desired == 0:
                continue
            if name == "cilium":
                has_cilium = True

            ready = status.get("numberReady", 0)
            updated = status.get("updatedNumberScheduled", 0)
            if ready != desired or updated != desired:
                LOG.info(
                    "Daemonset %s not fully ready: %d/%d ready, %d/%d updated",
                    name,
                    ready,
                    desired,
                    updated,
                    desired,
                )
                return False

            if node_name and (name == "cilium" or daemonset_name):
                selector_map = (
                    ds.get("spec", {}).get("selector", {}).get("matchLabels", {})
                )
                selector = ",".join(f"{k}={v}" for k, v in selector_map.items())
                pods_cmd = [
                    "k8s",
                    "kubectl",
                    "get",
                    "pods",
                    "-n",
                    namespace,
                    "--field-selector",
                    f"spec.nodeName={node_name}",
                    "-o",
                    "json",
                ]
                if selector:
                    pods_cmd.extend(["-l", selector])

                pods_proc = control_node.exec(pods_cmd, capture_output=True)
                pods_raw = (
                    pods_proc.stdout.decode()
                    if isinstance(pods_proc.stdout, bytes)
                    else pods_proc.stdout
                )
                pods = json.loads(pods_raw).get("items", [])

                if not pods:
                    LOG.info("Daemonset %s has no pod on node %s yet", name, node_name)
                    return False

                for pod in pods:
                    if pod.get("metadata", {}).get("deletionTimestamp"):
                        return False
                    conditions = pod.get("status", {}).get("conditions", [])
                    ready_cond = next(
                        (c for c in conditions if c.get("type") == "Ready"), None
                    )
                    if (
                        not ready_cond
                        or str(ready_cond.get("status")).lower() != "true"
                    ):
                        LOG.info(
                            "Pod %s on %s Ready condition is not True",
                            pod.get("metadata", {}).get("name"),
                            node_name,
                        )
                        return False

        if not daemonset_name and namespace == "kube-system" and not has_cilium:
            LOG.info("Cilium daemonset not found in kube-system yet")
            return False

        LOG.info(
            f"Daemonsets in {namespace} are ready"
            + (f" on node {node_name}" if node_name else "")
        )
        return True

    except (subprocess.CalledProcessError, json.JSONDecodeError, KeyError) as ex:
        LOG.info("Daemonsets in %s not ready yet: %s", namespace, ex)
        return False


def wait_for_pods_ready(
    instance: harness.Instance,
    namespace: str = "",
    retries: int = config.DEFAULT_WAIT_RETRIES,
    delay_s: int = config.DEFAULT_WAIT_DELAY_S,
    expect_pods: bool = True,
    label_selector: str = "",
):
    """
    Wait for all pods to be Running and Ready.

    A pod is considered ready when:
    - It is not terminating (no deletionTimestamp)
    - Its phase is "Running" (or "Succeeded" for completed Jobs)
    - The pod's "Ready" condition is "True"
    - All containers are ready

    Args:
        instance: instance on which to execute the command
        namespace: namespace to check pods in. If empty, checks all namespaces.
        retries: number of retries
        delay_s: delay between retries in seconds
        expect_pods: if False, consider no pods as ready
        label_selector: if set, only consider pods matching this label selector (kubectl -l syntax).
    """
    ns_args = ["-n", namespace] if namespace else ["--all-namespaces"]
    selector_args = ["-l", label_selector] if label_selector else []
    LOG.info(
        "Waiting for all pods to be ready%s%s",
        f" in namespace {namespace}" if namespace else "",
        f" matching {label_selector}" if label_selector else "",
    )

    def all_pods_ready(p: subprocess.CompletedProcess) -> bool:
        output = p.stdout.decode().strip()
        if not output:
            if not expect_pods:
                LOG.info(
                    "No pods found yet, but pods are not necessarily expected. Considering pods as ready."
                )
                return True
            else:
                LOG.info("No pods found yet")
                return False

        pods = json.loads(output)
        items = pods.get("items", [])
        if not items:
            if not expect_pods:
                LOG.info(
                    "No pods found yet, but pods are not necessarily expected. Considering pods as ready."
                )
                return True
            else:
                LOG.info("No pods found yet")
                return False

        for pod in items:
            pod_name = pod["metadata"]["name"]
            pod_namespace = pod["metadata"]["namespace"]
            phase = pod["status"].get("phase", "Unknown")

            # Skip completed pods (e.g., Jobs)
            if phase == "Succeeded":
                continue

            # Check if pod is terminating
            if pod["metadata"].get("deletionTimestamp"):
                LOG.info(f"Pod {pod_namespace}/{pod_name} is terminating")
                return False

            if phase != "Running":
                LOG.info(f"Pod {pod_namespace}/{pod_name} is in phase {phase}")
                return False

            # Check pod Ready condition
            conditions = pod["status"].get("conditions", [])
            pod_ready_condition = next(
                (c for c in conditions if c.get("type") == "Ready"), None
            )
            if (
                not pod_ready_condition
                or str(pod_ready_condition.get("status")).lower() != "true"
            ):
                LOG.info(f"Pod {pod_namespace}/{pod_name} Ready condition is not True")
                return False

            # Check container statuses
            container_statuses = pod["status"].get("containerStatuses", [])
            if not container_statuses:
                LOG.info(
                    f"Pod {pod_namespace}/{pod_name} has no container statuses yet"
                )
                return False

            for container in container_statuses:
                if str(container.get("ready")).lower() != "true":
                    LOG.info(
                        f"Pod {pod_namespace}/{pod_name} container "
                        f"{container['name']} is not ready"
                    )
                    return False

        LOG.info("All pods are running and ready")
        return True

    stubbornly(retries=retries, delay_s=delay_s).on(instance).until(
        all_pods_ready
    ).exec(
        ["k8s", "kubectl", "get", "pods", *ns_args, *selector_args, "-o", "json"],
        timeout=60,
    )


def wait_for_dns(instance: harness.Instance):
    LOG.info("Waiting for DNS to be ready")
    instance.exec(["k8s", "x-wait-for", "dns", "--timeout", "20m"], capture_output=True)


def wait_for_network(instance: harness.Instance):
    LOG.info("Waiting for network to be ready")
    instance.exec(
        ["k8s", "x-wait-for", "network", "--timeout", "20m"], capture_output=True
    )


def wait_for_load_balancer(instance: harness.Instance):
    """Wait for the load balancer to be ready."""
    LOG.info("Waiting for load balancer to be ready")
    stubbornly(retries=3, delay_s=5).on(instance).exec(
        [
            "k8s",
            "kubectl",
            "wait",
            "--for=condition=available",
            "-n",
            "metallb-system",
            "deployment.apps/metallb-controller",
            "--timeout=20m",
        ]
    )


def wait_for_json(
    instance: harness.Instance,
    command: List[str],
    condition: Callable[[Any], bool],
    retries: int = 30,
    delay_s: int = 10,
) -> Any:
    """Re-run command until condition holds on its JSON output, and return it."""
    p = (
        stubbornly(retries=retries, delay_s=delay_s)
        .on(instance)
        .until(lambda p: condition(json.loads(p.stdout.decode())))
        .exec(command)
    )
    return json.loads(p.stdout.decode())


def hostname(instance: harness.Instance) -> str:
    """Return the hostname for a given instance."""
    resp = instance.exec(["hostname"], capture_output=True)
    return resp.stdout.decode().strip()


def get_local_node_status(instance: harness.Instance) -> str:
    resp = instance.exec(["k8s", "local-node-status"], capture_output=True)
    return resp.stdout.decode().strip()


def get_datastore_type(control_node: harness.Instance) -> str:
    """Get the type of datastore used by the Kubernetes cluster.

    Should only be used with control plane nodes.
    """
    resp = control_node.exec(
        ["k8s", "status", "--output-format", "json"], capture_output=True
    )
    status = json.loads(resp.stdout.decode().strip())
    return status["datastore"]["type"]


def get_nodes(control_node: harness.Instance) -> List[Any]:
    """Get a list of existing nodes.

    Args:
        control_node: instance on which to execute check

    Returns:
        list of nodes
    """
    result = control_node.exec(
        ["k8s", "kubectl", "get", "nodes", "-o", "json"], capture_output=True
    )
    assert result.returncode == 0, "Failed to get nodes with kubectl"
    node_list = json.loads(result.stdout.decode())
    assert node_list["kind"] == "List", "Should have found a list of nodes"
    return [node for node in node_list["items"]]


def ready_nodes(control_node: harness.Instance) -> List[Any]:
    """Get a list of the ready nodes.

    Args:
        control_node: instance on which to execute check

    Returns:
        list of nodes
    """
    return [
        node
        for node in get_nodes(control_node)
        if is_node_ready(control_node, node_dict=node)
    ]


# Create a token to join a node to an existing cluster
def get_join_token(
    initial_node: harness.Instance,
    joining_node: harness.Instance,
    *args: str,
    name: Optional[str] = None,
) -> str:
    node_name = name or joining_node.id
    out = (
        stubbornly(retries=5, delay_s=3)
        .on(initial_node)
        .until(lambda p: len(p.stdout.decode().strip()) > 0)
        .exec(
            ["k8s", "get-join-token", node_name, *args],
            capture_output=True,
        )
    )

    return out.stdout.decode().strip()


# Join an existing cluster.
def join_cluster(
    instance: harness.Instance,
    join_token: str,
    cfg: Optional[str] = None,
    name: Optional[str] = None,
    wait_ready: bool = True,
    control_node: Optional[harness.Instance] = None,
):
    cmd = ["k8s", "join-cluster", join_token]
    if name:
        cmd.extend(["--name", name])
    if cfg:
        cmd.extend(["--file", "-"])
        instance.exec(cmd, input=str.encode(cfg))
    else:
        instance.exec(cmd)

    # Avoid racing subsequent joins while networking is still initializing.
    if wait_ready and not _is_worker_join_token(join_token):
        ctrl = control_node or instance
        node_name = name or hostname(instance)
        wait_until_k8s_ready(
            ctrl,
            [instance],
            node_names={instance.id: node_name},
            wait_for_daemonsets=True,
        )


def _is_worker_join_token(join_token: str) -> bool:
    # k8sd marks worker tokens with this magic field; pre-1.33 snaps omit '=' padding.
    token = join_token.strip()
    padded = token + "=" * (-len(token) % 4)
    try:
        decoded = json.loads(base64.b64decode(padded))
    except ValueError:
        return False
    return isinstance(decoded, dict) and decoded.get("_") == "m!!"


def remove_node_with_retry(
    cluster_node: harness.Instance,
    remove_node_id: str,
    retries: int = 25,
    delay_s: int = 1,
    force: bool = False,
):
    """Remove node with retry.

    Args:
        cluster_node: The node from which to execute the remove command
        remove_node_id: The ID of the node to remove
        retries: Number of retry attempts (default: 25)
        delay_s: Delay between retries in seconds (default: 1)
        force: Whether to use --force flag (default: False)
    """
    for attempt in range(retries):
        try:
            cmd = ["k8s", "remove-node", remove_node_id]
            if force:
                cmd.append("--force")
            cluster_node.exec(cmd)
            break
        except Exception as e:
            if attempt == retries - 1:  # Last attempt
                raise
            LOG.info(
                f"Remove attempt {attempt + 1} failed, retrying in {delay_s} second(s): {e}"
            )
            time.sleep(delay_s)


def is_ipv6(ip: str) -> bool:
    addr = ipaddress.ip_address(ip)
    return isinstance(addr, ipaddress.IPv6Address)


def get_default_cidr(instance: harness.Instance, instance_default_ip: str):
    # ----
    # 1:  lo    inet 127.0.0.1/8 scope host lo .....
    # 28: eth0  inet 10.42.254.197/24 metric 100 brd 10.42.254.255 scope global dynamic eth0 ....
    # ----
    # Fetching the cidr for the default interface by matching with instance ip from the output
    addr_family = "-6" if is_ipv6(instance_default_ip) else "-4"
    p = instance.exec(["ip", "-o", addr_family, "addr", "show"], capture_output=True)
    out = p.stdout.decode().split(" ")
    return [i for i in out if instance_default_ip in i][0]


def get_default_ip(instance: harness.Instance, ipv6=False):
    # ---
    # default via 10.42.254.1 dev eth0 proto dhcp src 10.42.254.197 metric 100
    # ---
    # Fetching the default IP address from the output, e.g. 10.42.254.197
    if ipv6:
        p = instance.exec(
            ["ip", "-json", "-6", "addr", "show", "scope", "global"],
            capture_output=True,
        )
        addr_json = json.loads(p.stdout.decode())
        if not addr_json or not addr_json[0].get("addr_info"):
            raise ValueError(
                "No IPv6 address found in the output of 'ip -json -6 addr show scope global'"
            )
        return addr_json[0]["addr_info"][0]["local"]
    else:
        p = instance.exec(
            ["ip", "-o", "-4", "route", "show", "to", "default"], capture_output=True
        )
        return p.stdout.decode().split(" ")[8]


# Checks if a datastring is a valid RFC3339 date.
def is_valid_rfc3339(date_str):
    try:
        # Attempt to parse the string according to the RFC3339 format
        datetime.strptime(date_str, "%Y-%m-%dT%H:%M:%S%z")
        return True
    except ValueError:
        return False


def tracks_least_risk(track: str, arch: str) -> str:
    """Determine the snap channel with the least risk in the provided track.

    Args:
        track: the track to determine the least risk channel for
        arch: the architecture to narrow the revision

    Returns:
        the channel associated with the least risk
    """
    LOG.debug("Determining least risk channel for track: %s on %s", track, arch)
    if track == "latest":
        return f"latest/edge/{config.FLAVOR or 'classic'}"

    INFO_URL = f"https://api.snapcraft.io/v2/snaps/info/{config.SNAP_NAME}"
    HEADERS = {
        "Snap-Device-Series": "16",
        "User-Agent": "Mozilla/5.0",
    }

    snap_info = fetch_json(INFO_URL, headers=HEADERS)

    risks = [
        channel["channel"]["risk"]
        for channel in snap_info["channel-map"]
        if channel["channel"]["track"] == track
        and channel["channel"]["architecture"] == arch
    ]
    if not risks:
        raise ValueError(f"No risks found for track: {track}")
    risk_level = {"stable": 0, "candidate": 1, "beta": 2, "edge": 3}
    channel = f"{track}/{min(risks, key=lambda r: risk_level[r])}"
    LOG.info("Least risk channel from track %s is %s", track, channel)
    return channel


def major_minor(version: str) -> Optional[tuple]:
    """Determine the major and minor version of a Kubernetes version string.

    Args:
        version: the version string to determine the major and minor version for

    Returns:
        a tuple containing the major and minor version or None if the version string is invalid
    """
    if match := TRACK_RE.match(version):
        maj, min, _, _ = match.groups()
        return int(maj), int(min)
    return None


def _get_flavor() -> str:
    """Determine the flavor of the snap."""
    return {"": "classic", "strict": ""}.get(config.FLAVOR, config.FLAVOR)


def _major_minor_from_stable_upstream(maj: Optional[int] = None) -> Optional[tuple]:
    """Determine the major and minor version of the latest stable upstream release.

    Args:
        maj: the major version to use for the URL

    Returns:
        a tuple containing the major and minor version or None if the version string is invalid
    """
    addr = "https://dl.k8s.io/release/stable{dash_maj}.txt".format(
        dash_maj=f"-{maj}" if maj else ""
    )
    stable = fetch_text(addr).strip()
    LOG.info("Successfully fetched upstream version: %s", stable)
    return major_minor(stable)


def _find_stable_track(major: int, minor: int, flavor: str) -> Optional[str]:
    """Find the latest track with a stable snap, walking back from (major, minor).

    Queries the snap store once and checks each minor version starting from
    the given one until a track with a stable revision for the host
    architecture is found.

    Args:
        major: the major Kubernetes version
        minor: the minor Kubernetes version to start from
        flavor: the snap flavor (e.g. 'classic', '')

    Returns:
        the track string (e.g. '1.36-classic') or None if no stable track is found
    """
    INFO_URL = f"https://api.snapcraft.io/v2/snaps/info/{config.SNAP_NAME}"
    HEADERS = {
        "Snap-Device-Series": "16",
        "User-Agent": "Mozilla/5.0",
    }

    try:
        snap_info = fetch_json(INFO_URL, headers=HEADERS)
    except (urllib.error.HTTPError, urllib.error.URLError):
        LOG.warning(
            "Failed to query snap store for %s", config.SNAP_NAME, exc_info=True
        )
        return None

    arch = subprocess.run(
        ["dpkg", "--print-architecture"],
        text=True,
        capture_output=True,
        check=True,
    ).stdout.strip()

    stable_tracks = {
        ch["channel"]["track"]
        for ch in snap_info.get("channel-map", [])
        if ch["channel"]["risk"] == "stable" and ch["channel"]["architecture"] == arch
    }

    _min = minor
    while _min >= 0:
        track = f"{major}.{_min}" + (flavor and f"-{flavor}")
        if track in stable_tracks:
            LOG.info("Found stable snap for track %s (arch=%s)", track, arch)
            return track
        LOG.info(
            "No stable snap for track %s (arch=%s), trying previous minor",
            track,
            arch,
        )
        _min -= 1

    return None


def get_local_snap_version(
    snap_path: Optional[str] = None,
) -> Optional[Tuple[int, int]]:
    """Determine the major and minor version of a local snap file."""
    path = snap_path or config.SNAP
    if not path or not Path(path).is_file():
        return None
    try:
        res = subprocess.run(
            ["snap", "info", path],
            capture_output=True,
            text=True,
            check=False,
            timeout=10,
        )
        if res.returncode == 0 and res.stdout:
            if m := re.search(r"^version:\s*v?(\d+\.\d+)", res.stdout, re.MULTILINE):
                return major_minor(m.group(1))
    except Exception as e:
        LOG.debug("Failed to determine snap version from %s: %s", path, e)
    return None


def _get_repo_version() -> Optional[Tuple[int, int]]:
    """Determine the Kubernetes version from the repository."""
    repo_root = Path(__file__).resolve().parents[4]
    version_file = repo_root / "build-scripts" / "components" / "kubernetes" / "version"
    if version_file.is_file():
        try:
            content = version_file.read_text().strip().lstrip("v")
            if maj_min := major_minor(content):
                return maj_min
        except OSError:
            pass
    try:
        res = subprocess.run(
            ["git", "rev-parse", "--abbrev-ref", "HEAD"],
            cwd=repo_root,
            capture_output=True,
            text=True,
            check=False,
            timeout=5,
        )
        if res.returncode == 0 and res.stdout.strip():
            branch = res.stdout.strip().removeprefix("release-")
            if maj_min := major_minor(branch):
                return maj_min
    except Exception:
        pass
    return None


def _previous_track_from_branch(
    branch: str, snap_path: Optional[str] = None
) -> Optional[str]:
    """Determine the previous track from the branch.

    Args:
        branch: the branch to determine the previous track for
        snap_path: optional local snap path for version fallback

    Returns:
        the previous track or None if fails to determine
    """
    clean_branch = branch.removeprefix("refs/heads/") if branch else ""
    maj_min = None

    if clean_branch == MAIN_BRANCH:
        # NOTE(Hue): `latest/stable` is not populated at the moment.
        # When it is, we should return `latest` instead.
        LOG.info("Getting current version from upstream k8s")
        # For the main branch, the previous track is the latest release that
        # has a snap published to the stable channel. Start from the current
        # upstream version and walk back until we find one.
        maj_min = _major_minor_from_stable_upstream()
        if not maj_min:
            LOG.info("Failed to determine upstream version")
            return None

    elif clean_branch.startswith("release-"):
        LOG.info("Getting current version from branch %s", branch)
        maj_min = major_minor(clean_branch.removeprefix("release-"))
    elif m := re.search(r"release-(\d+\.\d+)", clean_branch):
        LOG.info("Getting current version from branch release substring %s", branch)
        maj_min = major_minor(m.group(1))
    elif m := re.search(r"(?:^|[/_-])(\d+\.\d+)(?:$|[/_-])", clean_branch):
        LOG.info("Getting current version from branch version substring %s", branch)
        maj_min = major_minor(m.group(1))
    else:
        LOG.info(
            "Branch %s is non-standard, falling back to local snap or repository version",
            branch,
        )
        maj_min = get_local_snap_version(snap_path) or _get_repo_version()

    if not maj_min:
        return None

    if clean_branch != MAIN_BRANCH:
        _maj, _min = maj_min[0], maj_min[1]
        if _min == 0:
            maj_min = _major_minor_from_stable_upstream(_maj - 1)
        else:
            maj_min = (_maj, _min - 1)

    if not maj_min:
        return None

    flavor = _get_flavor()
    return _find_stable_track(maj_min[0], maj_min[1], flavor)


def previous_track(snap_version: str) -> str:
    """Determine the snap track preceding the provided version.

    Args:
        snap_version: the snap version to determine the previous track for

    Returns:
        the previous track
    """
    LOG.debug("Determining previous track for %s", snap_version)

    if not snap_version:
        assumed = "latest"
        LOG.info(
            "Cannot determine previous track for undefined snap -- assume %s",
            snap_version,
            assumed,
        )
        return assumed

    if snap_version.startswith("/") or _as_int(snap_version) is not None:
        branch = config.GH_BASE_REF or config.GH_REF or MAIN_BRANCH
        snap_path = snap_version if snap_version.startswith("/") else None
        prev = _previous_track_from_branch(branch, snap_path=snap_path)
        if prev:
            LOG.info(
                "Previous track for %s from branch %s is %s", snap_version, branch, prev
            )
            return prev
        else:
            LOG.info(
                "Previous track for %s from branch %s is not found -- assume latest",
                snap_version,
                branch,
            )
            return f"latest/edge/{_get_flavor()}"

    if maj_min := major_minor(snap_version):
        maj, min = maj_min
        if min == 0:
            maj_min = _major_minor_from_stable_upstream(maj - 1)
        else:
            maj_min = (maj, min - 1)
    elif snap_version.startswith("latest") or "/" not in snap_version:
        maj_min = _major_minor_from_stable_upstream()

    if not maj_min:
        raise ValueError(
            "Failed to determine previous snap version track for "
            f"current version: {snap_version}"
        )

    flavor_track = _get_flavor()
    track = _find_stable_track(maj_min[0], maj_min[1], flavor_track)
    if track:
        LOG.info("Previous track for %s is from track: %s", snap_version, track)
        return track

    raise ValueError(
        f"Failed to find a stable snap track for current version: {snap_version}"
    )


def get_in_use_ips(
    parent_cidr: str, instance: Optional[harness.Instance] = None
) -> List[str]:
    """Return in-use IP addresses on the bridge network matching parent_cidr."""
    is_lxd = False
    if instance is not None:
        if getattr(getattr(instance, "_h", None), "name", None) != "lxd":
            return []
        is_lxd = True

    parent_net = ipaddress.ip_network(parent_cidr, strict=False)
    in_use_ips = set()
    try:
        net_proc = run(
            ["lxc", "network", "list", "--format", "json"],
            capture_output=True,
            text=True,
            timeout=10,
        )
        networks = json.loads(net_proc.stdout)
        target_bridges = []
        for net in networks:
            if net.get("type") != "bridge" or not net.get("managed"):
                continue
            cfg = net.get("config", {})
            for key in ("ipv4.address", "ipv6.address"):
                addr = cfg.get(key)
                if addr and addr != "none":
                    try:
                        b_net = ipaddress.ip_network(addr, strict=False)
                        if b_net.version == parent_net.version and (
                            b_net == parent_net
                            or parent_net.subnet_of(b_net)
                            or b_net.subnet_of(parent_net)
                        ):
                            target_bridges.append(net["name"])
                            break
                    except ValueError:
                        pass

        if not target_bridges and is_lxd:
            raise RuntimeError(
                f"Could not find matching LXD bridge network for {parent_cidr}"
            )

        for br in target_bridges:
            leases_proc = run(
                ["lxc", "network", "list-leases", br, "--format", "json"],
                capture_output=True,
                text=True,
                timeout=10,
            )
            for item in json.loads(leases_proc.stdout):
                addr = item.get("address")
                if addr:
                    try:
                        ip_obj = ipaddress.ip_address(addr)
                        if (
                            ip_obj.version == parent_net.version
                            and ip_obj in parent_net
                        ):
                            in_use_ips.add(addr)
                    except ValueError:
                        pass

        list_proc = run(
            ["lxc", "list", "--format", "json"],
            capture_output=True,
            text=True,
            timeout=10,
        )
        for inst in json.loads(list_proc.stdout):
            state = inst.get("state") or {}
            for iface in (state.get("network") or {}).values():
                for addr_info in iface.get("addresses", []):
                    addr = addr_info.get("address")
                    if addr:
                        try:
                            ip_obj = ipaddress.ip_address(addr)
                            if (
                                ip_obj.version == parent_net.version
                                and ip_obj in parent_net
                            ):
                                in_use_ips.add(addr)
                        except ValueError:
                            pass
    except Exception as e:
        if is_lxd:
            raise RuntimeError(
                f"Failed to query LXD bridge network for {parent_cidr}"
            ) from e
        LOG.debug("Could not inspect LXD bridge network for %s: %s", parent_cidr, e)
    return sorted(in_use_ips)


def find_suitable_cidr(
    parent_cidr: str,
    excluded_ips: Optional[List[str]] = None,
    instance: Optional[harness.Instance] = None,
) -> str:
    """Find a suitable CIDR for LoadBalancer services."""
    net = ipaddress.ip_network(parent_cidr, False)
    ipv6 = isinstance(net, ipaddress.IPv6Network)
    if ipv6:
        ip_range = 126
    else:
        ip_range = 30

    excluded_set = set(excluded_ips or [])
    if instance is not None:
        excluded_set.update(get_in_use_ips(parent_cidr, instance=instance))

    # Search for an unallocated /30 block (or /126 for IPv6) starting at .4
    for i in range(4, 255, 4):
        lb_net = ipaddress.ip_network(f"{str(net[0]+i)}/{ip_range}", False)

        contains_excluded = False
        for excluded in excluded_set:
            try:
                ip_obj = ipaddress.ip_address(excluded)
            except ValueError:
                continue
            if ip_obj.version == lb_net.version and ip_obj in lb_net:
                contains_excluded = True
                break

        if contains_excluded:
            continue

        return str(lb_net)
    raise RuntimeError("Could not find a suitable CIDR for LoadBalancer services")


def check_file_paths_exist(
    instance: harness.Instance, paths: List[str]
) -> Mapping[str, bool]:
    """Returns whether the given path(s) exist within the given harness instance
    by checking the output of a single `ls` command containing all of them.

    It is recommended to always use absolute paths, as the cwd relative to
    which the `ls` will get executed depends on the harness instance.
    """
    process = instance.exec(["ls", *paths], capture_output=True, text=True, check=False)
    return {
        p: f"cannot access '{p}': No such file or directory" not in process.stderr
        for p in paths
    }


def get_os_version_id_for_instance(instance: harness.Instance) -> str:
    """Returns the version of the OS on the given harness Instance
    by reading the `VERSION_ID` from `/etc/os-release`.
    """
    proc = instance.exec(["cat", "/etc/os-release"], capture_output=True)

    release = None
    var = "VERSION_ID"
    for line in proc.stdout.split(b"\n"):
        line = line.decode()
        if line.startswith(var):
            release = line.lstrip(f"{var}=").strip('"')
            break

    if not release:
        raise ValueError(
            f"Failed to parse OS release var '{var}' from OS release "
            f"info: {proc.stdout}"
        )

    return release


def wait_for_daemonset(
    instance: harness.Instance,
    name: str,
    namespace: str = "default",
    retry_times: int = 5,
    retry_delay_s: int = 60,
    expected_pods_ready: int = 1,
):
    """Waits for the daemonset with the given name to have at least
    `expected_pods_ready` pods ready."""
    proc = None
    for i in range(retry_times):
        # NOTE: we can't reliably use `rollout status` on Daemonsets unless
        # they have `RollingUpdate` strategy, so we must go by the number of
        # pods which are Ready.
        try:
            proc = instance.exec(
                [
                    "k8s",
                    "kubectl",
                    "-n",
                    namespace,
                    "get",
                    "daemonset",
                    name,
                    "-o",
                    "jsonpath={.status.numberReady}",
                ],
                check=True,
                capture_output=True,
            )
        except subprocess.CalledProcessError:
            LOG.info(
                f"Daemonset '{name}' not found yet. "
                f"Waiting {retry_delay_s} seconds..."
            )
            time.sleep(retry_delay_s)
            continue
        if int(proc.stdout.decode() or "0") >= expected_pods_ready:
            LOG.info(
                f"Successfully waited for daemonset '{name}' after "
                f"{(i+1)*retry_delay_s} seconds"
            )
            return

        LOG.info(
            f"Waiting {retry_delay_s} seconds for daemonset '{name}'.\n"
            f"code: {proc.returncode}\nstdout: {proc.stdout}\nstderr: {proc.stderr}"
        )
        time.sleep(retry_delay_s)

    raise AssertionError(
        f"Daemonset '{name}' failed to have at least one pod ready after "
        f"{retry_times} x {retry_delay_s} seconds."
    )


# sonobuoy_tar_gz returns the download URL of sonobuoy.
def sonobuoy_tar_gz(architecture: str) -> str:
    version = config.SONOBUOY_VERSION
    return f"https://github.com/vmware-tanzu/sonobuoy/releases/download/{version}/sonobuoy_{version[1:]}_linux_{architecture}.tar.gz"  # noqa


def _parse_snap_service_status(stdout: str) -> dict:
    services_output = stdout.split("\n")[1:-1]  # Skip the header line

    service_status = {}
    for line in services_output:
        parts = line.split()
        if len(parts) >= 3:  # Ensure there are enough columns
            service_name = parts[0].replace("k8s.", "", 1)
            service_status[service_name] = parts[2]  # "active" or "inactive"

    return service_status


def get_snap_service_status(instance: harness.Instance) -> dict:
    """Get the status of all k8s snap services.

    Args:
        instance: the harness instance to check the snap services on

    Returns:
        A dictionary mapping service names to their status ("active" or "inactive")
    """
    result = instance.exec(["snap", "services", "k8s"], capture_output=True, text=True)
    return _parse_snap_service_status(result.stdout)


def wait_for_services_stopped(
    instance: harness.Instance,
    exclude_services: List[str] = None,
    retries: int = 30,
    delay_s: int = 2,
):
    """Wait for k8s snap services to stop, except for specified exclusions.

    Args:
        instance: the harness instance to check the snap services on
        exclude_services: list of service names that are allowed to remain active
        retries: number of times to retry
        delay_s: delay in seconds between retries
    """
    exclude_services = exclude_services or []

    def services_stopped(result: subprocess.CompletedProcess) -> bool:
        stdout = (
            result.stdout.decode()
            if isinstance(result.stdout, bytes)
            else result.stdout
        )
        service_status = _parse_snap_service_status(stdout)
        for service_name, status in service_status.items():
            if service_name not in exclude_services and status == "active":
                LOG.debug(f"Service {service_name} is still {status}")
                return False
        return True

    stubbornly(retries=retries, delay_s=delay_s).on(instance).until(
        services_stopped
    ).exec(["snap", "services", "k8s"], text=True)


def wait_for_ports_available(
    instance: harness.Instance,
    ports: List[int] = None,
    retries: int = 60,
    delay_s: int = 5,
):
    """Wait for specified ports to become available (not in use).

    Args:
        instance: the harness instance to check the ports on
        ports: list of port numbers to check. If None, checks default k8s ports
        retries: number of times to retry
        delay_s: delay in seconds between retries
    """
    if ports is None:
        # Default Kubernetes service ports (including kube-apiserver)
        ports = [6443, 10248, 10249, 10250, 10256, 10257, 10259, 2379, 2380]

    LOG.info(f"Waiting for ports {ports} to become available...")

    def ports_available(result: subprocess.CompletedProcess) -> bool:
        stdout = (
            result.stdout.decode()
            if isinstance(result.stdout, bytes)
            else result.stdout
        )
        ports_in_use = []
        for port in ports:
            # Check for both IPv4 and IPv6 patterns
            port_with_space = f":{port} "
            port_with_newline = f":{port}\n"
            if port_with_space in stdout or port_with_newline in stdout:
                ports_in_use.append(port)

        if ports_in_use:
            LOG.info(f"Ports still in use: {ports_in_use}")
            return False
        LOG.info("All ports are now available")
        return True

    stubbornly(retries=retries, delay_s=delay_s).on(instance).until(
        ports_available
    ).exec(["ss", "-tuln"], text=True)


def check_snap_services_ready(
    instance: harness.Instance,
    node_type: Optional[str] = None,
    skip_services: Optional[List[str]] = None,
    datastore_type: Optional[str] = None,
    retries: int = 1,
    delay_s: int = 5,
):
    """Check that the snap services are active on the given harness instance.

    The expected services differ between control-plane and worker nodes.
    The function will determine the node type by checking the local node status.

    Args:
        instance: the harness instance to check the snap services on
        node_type: the node type to check the services for. If not provided, the
            function will determine the node type by checking the local node status.
            This is not always possible (e.g. if a node was already removed from the cluster).
            So, the user can provide the node type explicitly.
        skip_services: a list of services to ignore when checking for service readiness.
        retries: number of attempts before raising an AssertionError (default: 1, no retry).
        delay_s: seconds to wait between retries (default: 5).
    """
    skip_services = skip_services or []
    assert retries >= 1, "retries must be >= 1"

    expected_worker_services = {
        "containerd",
        "k8sd",
        "kubelet",
        "k8s-apiserver-proxy",
    }
    expected_control_plane_services = {
        "containerd",
        "k8sd",
        "kubelet",
        "kube-apiserver",
        "kube-controller-manager",
        "kube-scheduler",
    }

    if node_type:
        assert node_type in ("control-plane", "worker"), "Invalid node type provided"
        expected_active_services = (
            expected_control_plane_services
            if node_type == "control-plane"
            else expected_worker_services
        )
    else:
        node_type = (
            "control-plane"
            if "control-plane" in get_local_node_status(instance)
            else "worker"
        )

    if node_type == "control-plane":
        # If the node is a control-plane node, we need to check the datastore service.
        # The datastore type can be provided explicitly or determined from the instance.
        if datastore_type:
            assert datastore_type in (
                "etcd",
                "external",
            ), "Invalid datastore type provided"
        else:
            datastore_type = get_datastore_type(instance)

        if datastore_type != "external":
            expected_control_plane_services.add(datastore_type)

    base_expected_services = (
        expected_control_plane_services
        if node_type == "control-plane"
        else expected_worker_services
    )

    last_error = None
    for attempt in range(1, retries + 1):
        kube_proxy_check_skip: set = set(skip_services)
        expected_active_services = set(base_expected_services)

        if "kube-proxy" not in skip_services:
            kube_proxy_active = _is_kube_proxy_expected_active(instance)
            if kube_proxy_active is True:
                expected_active_services.add("kube-proxy")
            elif kube_proxy_active is False:
                expected_active_services.discard("kube-proxy")
            else:
                # The expected kube-proxy state could not be determined — skip the
                # check entirely to avoid false failures in upgrade scenarios.
                kube_proxy_check_skip.add("kube-proxy")

        expected_active_services -= set(skip_services)

        service_status = get_snap_service_status(instance)
        try:
            for service in expected_active_services:
                if service in kube_proxy_check_skip:
                    continue
                assert (
                    service in service_status
                ), f"Service {service} is missing from 'snap services' output"
                assert (
                    service_status[service] == "active"
                ), f"Service {service} should be active, but it is {service_status[service]}"

            for service, status in service_status.items():
                if service in kube_proxy_check_skip:
                    continue
                if service not in expected_active_services:
                    assert (
                        status == "inactive"
                    ), f"Unexpected service {service} is {status} but should be inactive"
            return
        except AssertionError as e:
            last_error = e
            if attempt < retries:
                LOG.info(
                    "Attempt %d/%d: %s. Retrying in %ds...",
                    attempt,
                    retries,
                    e,
                    delay_s,
                )
                time.sleep(delay_s)

    raise last_error


def _get_enabled_services(instance: harness.Instance) -> List[str]:
    """Return enabled k8s snap service names without the 'k8s.' prefix."""
    result = instance.exec(["snap", "services", "k8s"], capture_output=True, text=True)
    services = []
    for line in result.stdout.strip().split("\n")[1:]:
        parts = line.split()
        if len(parts) >= 3 and parts[1] == "enabled":
            services.append(parts[0].replace("k8s.", "", 1))
    return services


def _get_service_restart_counts(
    instance: harness.Instance,
    services: Optional[List[str]] = None,
) -> Dict[str, int]:
    """Read systemd's NRestarts counter per service. Lifetime counter,
    never resets between steps."""
    if services is None:
        services = _get_enabled_services(instance)

    counts = {}
    for service in services:
        result = instance.exec(
            ["systemctl", "show", f"snap.k8s.{service}", "-p", "NRestarts"],
            capture_output=True,
            text=True,
        )
        counts[service] = int(result.stdout.strip().split("=")[1])
    return counts


def check_service_restarts(
    instance: harness.Instance,
    services: Optional[List[str]] = None,
    max_restarts: int = 0,
):
    """Fail if any service restarted more than max_restarts times. Only
    correct for a zero-restarts baseline (e.g. fresh bootstrap). For
    upgrade/downgrade steps use check_no_service_restarts_after_stabilization()
    instead."""
    if services is None:
        services = _get_enabled_services(instance)

    counts = _get_service_restart_counts(instance, services)
    violations = [
        (service, n_restarts)
        for service, n_restarts in counts.items()
        if n_restarts > max_restarts
    ]

    assert (
        not violations
    ), f"Services have restarted more than {max_restarts} time(s): " + ", ".join(
        f"{s} ({n} restarts)" for s, n in violations
    )


def check_no_service_restarts_after_stabilization(
    instance: harness.Instance,
    services: Optional[List[str]] = None,
    retries: int = 3,
    delay_s: int = config.DEFAULT_WAIT_DELAY_S,
):
    """Fail if a service keeps restarting after this point (crash loop).
    Uses a sliding baseline so one expected refresh-triggered restart
    doesn't fail the check - only ongoing restarts do."""
    if services is None:
        services = _get_enabled_services(instance)

    previous = _get_service_restart_counts(instance, services)
    for attempt in Retrying(stop=stop_after_attempt(retries), wait=wait_fixed(delay_s)):
        with attempt:
            current = _get_service_restart_counts(instance, services)
            violations = [
                (service, previous[service], current[service])
                for service in services
                if current[service] > previous[service]
            ]
            previous = current
            assert (
                not violations
            ), "Services still restarting (crash-loop suspected): " + ", ".join(
                f"{s} ({b} -> {n})" for s, b, n in violations
            )


def check_service_logs_for_panics(
    instance: harness.Instance,
    services: Optional[List[str]] = None,
    num_log_lines: int = 10000,
):
    """
    Check that k8s snap service logs do not contain Go panic traces or segfaults.
    Scans the last N lines of journalctl output for each service, looking for
    panic indicators and segmentation faults.
    """
    PANIC_PATTERNS = [
        r"panic:",
        r"runtime error:",
        r"goroutine \d+ \[",
        r"SIGSEGV",
        r"segfault",
    ]
    panic_re = re.compile("|".join(PANIC_PATTERNS), flags=re.IGNORECASE)

    if services is None:
        services = _get_enabled_services(instance)

    panics_found = {}
    for service in services:
        result = instance.exec(
            [
                "journalctl",
                "-n",
                str(num_log_lines),
                "-u",
                f"snap.k8s.{service}",
                "--no-pager",
            ],
            capture_output=True,
            text=True,
        )
        matching_lines = [
            line.strip() for line in result.stdout.split("\n") if panic_re.search(line)
        ]
        if matching_lines:
            panics_found[service] = matching_lines

    if panics_found:
        details = []
        for service, lines in panics_found.items():
            sample = lines[:5]
            suffix = f"\n    (... and {len(lines) - 5} more)" if len(lines) > 5 else ""
            details.append(
                f"  {service}:\n" + "\n".join(f"    {line}" for line in sample) + suffix
            )
        assert False, "Panic/segfault traces found in service logs:\n" + "\n".join(
            details
        )


def is_fips_enabled(instance: harness.Instance):
    """
    Returns True if the provided instance is running with FIPS enabled, False otherwise.
    """
    fips_path = "/proc/sys/crypto/fips_enabled"
    try:
        result = instance.exec(["cat", fips_path], capture_output=True, text=True)
        return result.stdout.strip() == "1"
    except subprocess.CalledProcessError:
        return False


def verify_fips_enabled(instance: harness.Instance) -> None:
    """Assert the instance runs a FIPS kernel and a FIPS-certified core22 snap."""
    assert is_fips_enabled(
        instance
    ), f"Instance {instance.id} is not running with kernel FIPS enabled"

    result = instance.exec(
        ["snap", "list", "core22"], capture_output=True, text=True, check=False
    )
    output = (result.stdout or "").strip()
    core22_version = None
    if result.returncode == 0:
        for line in output.splitlines()[1:]:
            cols = line.split()
            if len(cols) >= 2 and cols[0] == "core22":
                core22_version = cols[1]
                break

    assert core22_version and "+fips" in core22_version, (
        f"Instance {instance.id} does not have a FIPS core22 snap installed "
        f"(rc={result.returncode}, stdout={output!r}, stderr={(result.stderr or '').strip()!r})"
    )


def configure_lxd_fips_openssl(instance: harness.Instance) -> None:
    """Copy FIPS OpenSSL libraries from core22 into an LXD container's system libdir."""
    # Host-namespace helpers (e.g. cilium's nsenter mount-cgroup) resolve container libcrypto.so.3.
    script = (
        "found=0; "
        "for fips in /snap/core22/current/usr/lib/*/ossl-modules-3/fips.so; do "
        '  [ -f "$fips" ] || continue; '
        "  found=1; "
        '  arch=$(basename "$(dirname "$(dirname "$fips")")"); '
        '  src="/snap/core22/current/usr/lib/${arch}"; '
        '  dst="/usr/lib/${arch}"; '
        '  mkdir -p "${dst}/ossl-modules-3"; '
        '  cp -f "${src}/libcrypto.so.3" "${dst}/libcrypto.so.3"; '
        '  cp -f "${src}/libssl.so.3" "${dst}/libssl.so.3"; '
        '  cp -f "$fips" "${dst}/ossl-modules-3/fips.so"; '
        "done; "
        'test "$found" -eq 1'
    )
    instance.exec(["sh", "-ec", script])


def ensure_fips_instance(instance: harness.Instance) -> None:
    """Verify FIPS is active and configure LXD containers with core22 FIPS OpenSSL libs."""
    if not config.REQUIRE_FIPS:
        return
    verify_fips_enabled(instance)
    if config.SUBSTRATE == "lxd":
        configure_lxd_fips_openssl(instance)


def status_output_matches(
    p: subprocess.CompletedProcess, status_pattern: List[str]
) -> bool:
    """
    Check if the output of the `k8s status` command matches the expected pattern.
    """
    result_lines = p.stdout.decode().strip().split("\n")
    if len(result_lines) != len(status_pattern):
        LOG.info(
            "wrong number of results lines, expected %s, got %s",
            len(status_pattern),
            len(result_lines),
        )
        return False

    for i, l in enumerate(result_lines):
        line, pattern = l, status_pattern[i]
        if not re.search(pattern, line):
            LOG.info(
                "could not match `%s` with `%s`",
                line.strip(),
                pattern,
            )
            return False

    return True


def set_node_labels(
    instance: harness.Instance,
    node_name: str,
    labels: dict[str, str],
):
    """Set the given labels on the given node.

    Args:
        instance:   instance on which to execute the command
        node_name:  name of the node to label
        labels:     dictionary of labels to set
    """
    labels_str = " ".join(f"{key}={value}" for key, value in labels.items())

    instance.exec(
        [
            "k8s",
            "kubectl",
            "label",
            "nodes",
            node_name,
            f"{labels_str}",
        ],
        check=True,
    )


def _is_kube_proxy_enabled(
    instance: harness.Instance,
) -> Optional[bool]:
    """Return the kube-proxy enabled state from the cluster config.

    Queries the k8sd datastore for the `network.kube-proxy-enabled` config value.

    Returns:
        True  — field is present and set to true
        False — field is present and set to false
        None  — field is absent (older snap without this config key) or query failed.
                Callers should treat None as "unknown" and avoid asserting either way.

    Args:
        instance: instance on which to execute the command
    """
    try:
        result = instance.exec(
            [
                "/snap/k8s/current/bin/k8sd",
                "sql",
                "--state-dir",
                "/var/snap/k8s/common/var/lib/k8sd/state",
                "select value from cluster_configs where key = 'v1alpha2'",
            ],
            capture_output=True,
            text=True,
            check=True,
        )
    except subprocess.CalledProcessError:
        LOG.warning(
            "Failed to query kube-proxy-enabled on %s, returning None",
            instance.id,
        )
        return None

    try:
        rows = json.loads(result.stdout)
        for row in rows:
            for value in row:
                network = value.get("network", {})
                if "kube-proxy-enabled" in network:
                    LOG.info(
                        f"kube-proxy-enabled in cluster config: {network['kube-proxy-enabled']}"
                    )
                    return str(network["kube-proxy-enabled"]).lower() == "true"
                else:
                    LOG.info("kube-proxy-enabled was not found in cluster_config")
    except json.decoder.JSONDecodeError as e:
        LOG.error(f"failed to load cluster config json: {e}")

    # Field absent: this is an older snap that predates the kube-proxy-enabled config
    # key. Return None so callers skip the kube-proxy service assertion entirely.
    return None


def _installed_k8s_version(instance: harness.Instance) -> Optional[tuple]:
    """Return the (major, minor) version of the k8s snap installed on the instance.

    Returns None if the snap is not installed or the version cannot be parsed.

    Args:
        instance: instance on which to execute the command
    """
    try:
        result = instance.exec(
            ["snap", "list", config.SNAP_NAME],
            capture_output=True,
            text=True,
            check=True,
        )
    except subprocess.CalledProcessError:
        LOG.warning("Failed to list the k8s snap on %s, returning None", instance.id)
        return None

    lines = result.stdout.strip().split("\n")
    if len(lines) < 2:
        return None

    for line in lines[1:]:
        fields = line.split()
        if len(fields) >= 2 and fields[0] == config.SNAP_NAME:
            return major_minor(fields[1])

    return None


def _is_kube_proxy_expected_active(instance: harness.Instance) -> Optional[bool]:
    """Return whether the kube-proxy service is expected to be active on the instance.

    Snaps older than KUBE_PROXY_REPLACEMENT_MIN_VERSION predate the Cilium kube-proxy
    replacement and always run kube-proxy, regardless of the cluster config. The
    `network.kube-proxy-enabled` row survives a downgrade, so on those nodes it
    describes the config a newer peer wrote rather than what the snap actually does.

    Returns:
        True  — kube-proxy should be active
        False — kube-proxy should be inactive
        None  — undeterminable; callers should skip the assertion.

    Args:
        instance: instance on which to execute the command
    """
    version = _installed_k8s_version(instance)
    if version and version < KUBE_PROXY_REPLACEMENT_MIN_VERSION:
        LOG.info(
            "k8s snap %d.%d on %s predates the kube-proxy replacement, "
            "expecting kube-proxy to be active",
            version[0],
            version[1],
            instance.id,
        )
        return True

    return _is_kube_proxy_enabled(instance)


def diverged_cluster_memberships(
    control_node: harness.Instance,
    expected_members: List[harness.Instance],
):
    """Verify the integrity of the cluster membership and returns a list of divergences.

    For that it verifies that only the expected members are part of the:
    * microcluster
    * etcd
    * Kubernetes

    Args:
        control_node:          instance on which to execute the command
        expected_members:      expected list of member instances

    Returns:
        List of divergences found (["kubernetes", "microcluster", "etcd"] or empty)
    """
    divergences = []

    # Kubernetes membership
    nodes = ready_nodes(control_node)
    node_names = [node["metadata"]["name"] for node in nodes]
    expected_node_names = [instance.id for instance in expected_members]
    if set(expected_node_names) != set(node_names):
        LOG.info("Kubernetes membership diverges from expected")
        divergences.append("kubernetes")

    status = json.loads(
        control_node.exec(
            ["k8s", "status", "--output-format", "json"], capture_output=True, text=True
        ).stdout
    )

    # microcluster membership
    microcluster_members = [member["name"] for member in status.get("members", [])]
    LOG.info(
        f"Microcluster members: {microcluster_members}, expected: {expected_node_names}"
    )
    if set(expected_node_names) != set(microcluster_members):
        LOG.info("Microcluster membership diverges from expected")
        divergences.append("microcluster")

    # datastore membership
    datastore = status.get("datastore", {}).get("type")
    if datastore == "etcd":
        pki_dir = (
            "/var/snap/k8s/common/etc/kubernetes/pki"
            if config.FLAVOR == "strict"
            else "/etc/kubernetes/pki"
        )
        proc = control_node.exec(
            http_request_cmd(
                "https://127.0.0.1:2379/v3/cluster/member/list",
                method="POST",
                headers={"Content-Type": "application/json"},
                cacert=f"{pki_dir}/etcd/ca.crt",
                cert=f"{pki_dir}/apiserver-etcd-client.crt",
                key=f"{pki_dir}/apiserver-etcd-client.key",
            ),
            capture_output=True,
            text=True,
        )
        etcd_members = json.loads(proc.stdout).get("members", [])
        etcd_member_names = [member["name"] for member in etcd_members]
        LOG.info(f"etcd members: {etcd_member_names}, expected: {expected_node_names}")
        if set(expected_node_names) != set(etcd_member_names):
            LOG.info("etcd membership diverges from expected")
            divergences.append("etcd")

    return divergences
