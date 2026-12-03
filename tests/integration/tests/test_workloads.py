#
# Copyright 2026 Canonical, Ltd.
#
import json
import logging
import subprocess
import time
from typing import Callable, List, Set, Tuple

import pytest
import yaml
from test_util import config, harness, tags, util
from test_util.config import MANIFESTS_DIR

LOG = logging.getLogger(__name__)

HOSTPATH_DIR = "/var/snap/k8s/common/workloads-hostpath-test"

# Avoid ">" and "&&" so harness exec preserves shell quoting.
_PROC_CMDLINES_SH = (
    "for f in /proc/[0-9]*/cmdline; do pid=${f#/proc/}; pid=${pid%/cmdline}; "
    'cmd=$(cat "$f" | tr "\\0" " " || true); '
    'if [ -n "$cmd" ]; then printf "%s\\t%s\\n" "$pid" "$cmd"; fi; done'
)


def _exec_out(instance: harness.Instance, cmd: List[str], **kwargs) -> str:
    res = instance.exec(cmd, capture_output=True, **kwargs)
    stdout = res.stdout or b""
    return stdout.decode(errors="replace") if isinstance(stdout, bytes) else stdout


def _pod_logs(instance: harness.Instance, pod: str, namespace: str = "default") -> str:
    return _exec_out(
        instance,
        ["k8s", "kubectl", "logs", "-n", namespace, pod, "--tail=80"],
        check=False,
    ).strip()


def _wait_pod_terminal(
    instance: harness.Instance,
    pod: str,
    namespace: str = "default",
    retries: int = 80,
    delay_s: int = 3,
) -> Tuple[str, str]:
    """Wait until a restartPolicy=Never pod finishes or fails to start."""
    last_phase = "Unknown"
    for _ in range(retries):
        raw = _exec_out(
            instance,
            ["k8s", "kubectl", "get", "pod", "-n", namespace, pod, "-o", "json"],
            check=False,
        ).strip()
        if raw:
            data = json.loads(raw)
            last_phase = data.get("status", {}).get("phase", "Unknown")
            if last_phase in ("Succeeded", "Failed"):
                return last_phase, _pod_logs(instance, pod, namespace)
            for cs in data.get("status", {}).get("containerStatuses", []):
                waiting = cs.get("state", {}).get("waiting", {})
                reason = waiting.get("reason", "")
                if reason in (
                    "ErrImagePull",
                    "ImagePullBackOff",
                    "CreateContainerConfigError",
                    "CreateContainerError",
                    "RunContainerError",
                ):
                    raise AssertionError(
                        f"Pod {namespace}/{pod} stuck in {reason}: {waiting.get('message', '')}"
                    )
        time.sleep(delay_s)
    raise AssertionError(
        f"Timed out waiting for pod {namespace}/{pod} (last phase={last_phase}); "
        f"logs:\n{_pod_logs(instance, pod, namespace)}"
    )


def _wait_pod_ready_or_crashed(
    instance: harness.Instance,
    pod: str,
    namespace: str = "default",
    retries: int = 80,
    delay_s: int = 3,
) -> dict:
    """Wait for a pod to become Ready, failing fast if a container crashes."""
    for _ in range(retries):
        raw = _exec_out(
            instance,
            ["k8s", "kubectl", "get", "pod", "-n", namespace, pod, "-o", "json"],
            check=False,
        ).strip()
        if raw:
            data = json.loads(raw)
            statuses = data.get("status", {}).get("containerStatuses", [])
            for cs in statuses:
                restarts = cs.get("restartCount", 0)
                terminated = cs.get("state", {}).get("terminated") or cs.get(
                    "lastState", {}
                ).get("terminated")
                waiting_reason = (
                    cs.get("state", {}).get("waiting", {}).get("reason", "")
                )
                if (
                    restarts > 0
                    or terminated
                    or waiting_reason
                    in (
                        "CrashLoopBackOff",
                        "RunContainerError",
                        "CreateContainerError",
                        "CreateContainerConfigError",
                    )
                ):
                    logs = _pod_logs(instance, pod, namespace)
                    raise AssertionError(
                        f"Pod {namespace}/{pod} crashed (restarts={restarts}, "
                        f"waiting={waiting_reason!r}, terminated={terminated}):\n{logs}"
                    )
            conditions = data.get("status", {}).get("conditions", [])
            ready = any(
                c.get("type") == "Ready" and c.get("status") == "True"
                for c in conditions
            )
            if ready and statuses and all(cs.get("ready") for cs in statuses):
                return data
        time.sleep(delay_s)
    raise AssertionError(
        f"Timed out waiting for pod {namespace}/{pod} Ready; "
        f"logs:\n{_pod_logs(instance, pod, namespace)}"
    )


def _pod_proc_cmdlines(
    instance: harness.Instance,
    namespace: str,
    pod: str,
    container: str = "",
) -> List[Tuple[int, str]]:
    cmd = ["k8s", "kubectl", "exec", "-n", namespace, pod]
    if container:
        cmd.extend(["-c", container])
    cmd.extend(["--", "sh", "-c", _PROC_CMDLINES_SH])
    out = _exec_out(instance, cmd)
    procs: List[Tuple[int, str]] = []
    for line in out.splitlines():
        if "\t" not in line:
            continue
        pid_str, cmdline = line.split("\t", 1)
        if pid_str.strip().isdigit():
            procs.append((int(pid_str.strip()), cmdline.strip()))
    return procs


def _nginx_worker_pids(
    instance: harness.Instance,
    namespace: str,
    pod: str,
    container: str = "",
) -> Set[int]:
    return {
        pid
        for pid, cmd in _pod_proc_cmdlines(instance, namespace, pod, container)
        if "nginx: worker process" in cmd
    }


def _assert_no_nginx_alerts(logs: str, label: str) -> None:
    alerts = [
        ln
        for ln in logs.splitlines()
        if "invalid ancillary data" in ln or "[alert]" in ln
    ]
    assert not alerts, f"{label} logged ancillary/alert errors:\n" + "\n".join(alerts)


def _make_ingress_manifest(hosts: List[str]) -> bytes:
    doc = {
        "apiVersion": "networking.k8s.io/v1",
        "kind": "Ingress",
        "metadata": {"name": "workloads-ing", "namespace": "default"},
        "spec": {
            "ingressClassName": "nginx",
            "rules": [
                {
                    "host": host,
                    "http": {
                        "paths": [
                            {
                                "path": "/",
                                "pathType": "Prefix",
                                "backend": {
                                    "service": {
                                        "name": "echo-backend",
                                        "port": {"number": 8080},
                                    }
                                },
                            }
                        ]
                    },
                }
                for host in hosts
            ],
        },
    }
    return yaml.safe_dump(doc).encode()


def _check_ingress_nginx(instance: harness.Instance) -> None:
    for job in ("ingress-nginx-admission-create", "ingress-nginx-admission-patch"):
        instance.exec(
            [
                "k8s",
                "kubectl",
                "wait",
                "-n",
                "ingress-nginx",
                "--for=condition=complete",
                f"job/{job}",
                "--timeout=300s",
            ]
        )
    instance.exec(
        [
            "k8s",
            "kubectl",
            "wait",
            "-n",
            "ingress-nginx",
            "--for=condition=Available",
            "deployment/ingress-nginx-controller",
            "--timeout=300s",
        ]
    )
    instance.exec(
        [
            "k8s",
            "kubectl",
            "wait",
            "--for=condition=Available",
            "deployment/echo-backend",
            "--timeout=240s",
        ]
    )

    ctrl_pod = _exec_out(
        instance,
        [
            "k8s",
            "kubectl",
            "get",
            "pod",
            "-n",
            "ingress-nginx",
            "-l",
            "app.kubernetes.io/component=controller",
            "-o",
            "jsonpath={.items[0].metadata.name}",
        ],
    ).strip()
    assert ctrl_pod, "ingress-nginx controller pod not found"

    lb_res = (
        util.stubbornly(retries=40, delay_s=3)
        .on(instance)
        .until(lambda p: bool(p.stdout.decode().strip()))
        .exec(
            [
                "k8s",
                "kubectl",
                "get",
                "svc",
                "-n",
                "ingress-nginx",
                "ingress-nginx-controller",
                "-o",
                "jsonpath={.status.loadBalancer.ingress[0].ip}",
            ]
        )
    )
    lb_ip = lb_res.stdout.decode().strip()

    hosts = ["demo0.local"]
    util.stubbornly(retries=6, delay_s=3).on(instance).exec(
        ["k8s", "kubectl", "apply", "-f", "-"],
        input=_make_ingress_manifest(hosts),
    )
    util.stubbornly(retries=25, delay_s=2).on(instance).until(
        lambda p: "hello-from-ingress-backend" in p.stdout.decode()
    ).exec(util.http_request_cmd(f"http://{lb_ip}/", headers={"Host": "demo0.local"}))

    initial_workers = len(
        _nginx_worker_pids(instance, "ingress-nginx", ctrl_pod, "controller")
    )
    assert initial_workers >= 1, f"Expected nginx workers, got {initial_workers}"

    for idx in range(1, 5):
        host = f"demo{idx}.local"
        hosts.append(host)
        instance.exec(
            ["k8s", "kubectl", "apply", "-f", "-"],
            input=_make_ingress_manifest(hosts),
        )
        util.stubbornly(retries=25, delay_s=2).on(instance).until(
            lambda p: "hello-from-ingress-backend" in p.stdout.decode()
        ).exec(util.http_request_cmd(f"http://{lb_ip}/", headers={"Host": host}))

        settled = False
        current_count = 0
        for _ in range(15):
            time.sleep(2)
            current_count = len(
                _nginx_worker_pids(instance, "ingress-nginx", ctrl_pod, "controller")
            )
            if current_count == initial_workers:
                settled = True
                break
        if not settled:
            logs = _pod_logs(instance, ctrl_pod, "ingress-nginx")
            raise AssertionError(
                f"ingress-nginx leaked workers after update {idx}: "
                f"initial={initial_workers}, current={current_count}\n{logs}"
            )

    _assert_no_nginx_alerts(
        _pod_logs(instance, ctrl_pod, "ingress-nginx"), "ingress-nginx"
    )

    t0 = time.monotonic()
    instance.exec(
        [
            "k8s",
            "kubectl",
            "delete",
            "pod",
            "-n",
            "ingress-nginx",
            ctrl_pod,
            "--wait=true",
        ],
        timeout=120,
    )
    delete_s = time.monotonic() - t0
    assert delete_s < 45.0, (
        f"ingress-nginx pod took {delete_s:.1f}s to terminate "
        "(expected clean shutdown well below 60s grace period)"
    )
    instance.exec(
        [
            "k8s",
            "kubectl",
            "wait",
            "-n",
            "ingress-nginx",
            "--for=condition=Available",
            "deployment/ingress-nginx-controller",
            "--timeout=180s",
        ]
    )


def _check_plain_nginx(instance: harness.Instance) -> None:
    instance.exec(
        [
            "k8s",
            "kubectl",
            "wait",
            "--for=condition=Available",
            "deployment/plain-nginx",
            "--timeout=240s",
        ]
    )
    pod = _exec_out(
        instance,
        [
            "k8s",
            "kubectl",
            "get",
            "pod",
            "-l",
            "app=plain-nginx",
            "-o",
            "jsonpath={.items[0].metadata.name}",
        ],
    ).strip()
    pod_ip = _exec_out(
        instance,
        ["k8s", "kubectl", "get", "pod", pod, "-o", "jsonpath={.status.podIP}"],
    ).strip()
    util.stubbornly(retries=15, delay_s=2).on(instance).until(
        lambda p: "Welcome to nginx!" in p.stdout.decode()
    ).exec(util.http_request_cmd(f"http://{pod_ip}/"))

    prev_pids = _nginx_worker_pids(instance, "default", pod)
    initial_count = len(prev_pids)
    assert initial_count >= 1, f"Expected plain-nginx workers, got {prev_pids}"

    for reload_num in (1, 2):
        instance.exec(["k8s", "kubectl", "exec", pod, "--", "nginx", "-s", "reload"])
        settled = False
        cur_pids: Set[int] = set()
        for _ in range(15):
            time.sleep(2)
            cur_pids = _nginx_worker_pids(instance, "default", pod)
            if cur_pids != prev_pids and len(cur_pids) == initial_count:
                settled = True
                prev_pids = cur_pids
                break
        if not settled:
            logs = _pod_logs(instance, pod)
            raise AssertionError(
                f"plain-nginx reload {reload_num} did not cycle workers cleanly: "
                f"before={prev_pids}, after={cur_pids}\n{logs}"
            )

    _assert_no_nginx_alerts(_pod_logs(instance, pod), "plain-nginx")

    t0 = time.monotonic()
    instance.exec(
        ["k8s", "kubectl", "delete", "pod", pod, "--wait=true"],
        timeout=90,
    )
    delete_s = time.monotonic() - t0
    assert delete_s < 20.0, (
        f"plain-nginx pod took {delete_s:.1f}s to terminate "
        "(expected clean SIGQUIT exit well below 30s grace period)"
    )
    instance.exec(
        [
            "k8s",
            "kubectl",
            "wait",
            "--for=condition=Available",
            "deployment/plain-nginx",
            "--timeout=180s",
        ]
    )


def _check_python_multiprocessing(instance: harness.Instance) -> None:
    phase, logs = _wait_pod_terminal(instance, "py314-mp")
    assert phase == "Succeeded", f"py314-mp failed (phase={phase}):\n{logs}"
    for token in ("START_METHOD=forkserver", "QUEUE_OK", "PIPE_OK", "MP_ALL_OK"):
        assert token in logs, f"Missing {token!r} in py314-mp logs:\n{logs}"


def _check_envoy_hot_restart(instance: harness.Instance) -> None:
    pod_data = _wait_pod_ready_or_crashed(instance, "envoy-hr")
    pod_ip = pod_data["status"]["podIP"]

    util.stubbornly(retries=20, delay_s=2).on(instance).until(
        lambda p: p.stdout.decode().strip() == "envoy-epoch-0"
    ).exec(util.http_request_cmd(f"http://{pod_ip}:10000/"))

    unix_table = _exec_out(
        instance, ["k8s", "kubectl", "exec", "envoy-hr", "--", "cat", "/proc/net/unix"]
    )
    assert (
        "envoy_domain_socket_parent_0" in unix_table
    ), f"Expected Envoy abstract domain socket in /proc/net/unix:\n{unix_table}"

    instance.exec(
        [
            "k8s",
            "kubectl",
            "exec",
            "envoy-hr",
            "--",
            "sh",
            "/etc/envoy-cfg/start-epoch1.sh",
        ]
    )

    try:
        util.stubbornly(retries=20, delay_s=2).on(instance).until(
            lambda p: p.stdout.decode().strip() == "envoy-epoch-1"
        ).exec(util.http_request_cmd(f"http://{pod_ip}:10000/"))
    except Exception as exc:
        epoch1_log = _exec_out(
            instance,
            ["k8s", "kubectl", "exec", "envoy-hr", "--", "cat", "/tmp/envoy1.log"],
            check=False,
        )
        raise AssertionError(
            f"Envoy hot restart did not switch to epoch 1:\n{epoch1_log}"
        ) from exc

    epoch0_drained = False
    procs: List[Tuple[int, str]] = []
    for _ in range(15):
        procs = _pod_proc_cmdlines(instance, "default", "envoy-hr")
        has_e0 = any("--restart-epoch 0" in cmd for _, cmd in procs)
        has_e1 = any("--restart-epoch 1" in cmd for _, cmd in procs)
        if has_e1 and not has_e0:
            epoch0_drained = True
            break
        time.sleep(2)
    assert epoch0_drained, f"Envoy epoch 0 did not drain cleanly; procs={procs}"


def _check_file_locks(instance: harness.Instance) -> None:
    phase, logs = _wait_pod_terminal(instance, "sqlite-flock")
    assert phase == "Succeeded", f"sqlite-flock failed (phase={phase}):\n{logs}"
    assert "FILE_LOCKS_OK" in logs, f"Unexpected sqlite-flock output:\n{logs}"

    prom_data = _wait_pod_ready_or_crashed(instance, "prometheus")
    prom_ip = prom_data["status"]["podIP"]

    def _prom_up(p: subprocess.CompletedProcess) -> bool:
        body = json.loads(p.stdout.decode())
        if body.get("status") != "success":
            return False
        results = body.get("data", {}).get("result", [])
        return any(r.get("value", [None, None])[1] == "1" for r in results)

    util.stubbornly(retries=25, delay_s=2).on(instance).until(_prom_up).exec(
        util.http_request_cmd(f"http://{prom_ip}:9090/api/v1/query?query=up")
    )


def _check_postgres(instance: harness.Instance) -> None:
    _wait_pod_ready_or_crashed(instance, "postgres")
    svc_ip = _exec_out(
        instance,
        [
            "k8s",
            "kubectl",
            "get",
            "svc",
            "postgres",
            "-o",
            "jsonpath={.spec.clusterIP}",
        ],
    ).strip()

    unix_out = _exec_out(
        instance,
        [
            "k8s",
            "kubectl",
            "exec",
            "postgres",
            "--",
            "psql",
            "-h",
            "/var/run/postgresql",
            "-U",
            "postgres",
            "-d",
            "appdb",
            "-v",
            "ON_ERROR_STOP=1",
            "-tAc",
            "CREATE TABLE items (id serial PRIMARY KEY, val text); "
            "INSERT INTO items (val) VALUES ('unix-ok'); "
            "SELECT val FROM items;",
        ],
    ).strip()
    assert (
        "unix-ok" in unix_out.splitlines()
    ), f"Unexpected psql unix output: {unix_out!r}"

    tcp_out = _exec_out(
        instance,
        [
            "k8s",
            "kubectl",
            "exec",
            "postgres",
            "--",
            "env",
            "PGPASSWORD=testpass",
            "psql",
            "-h",
            svc_ip,
            "-p",
            "5432",
            "-U",
            "postgres",
            "-d",
            "appdb",
            "-v",
            "ON_ERROR_STOP=1",
            "-tAc",
            "INSERT INTO items (val) VALUES ('tcp-ok'); "
            "SELECT string_agg(val, ',' ORDER BY id) FROM items;",
        ],
    ).strip()
    assert (
        "unix-ok,tcp-ok" in tcp_out.splitlines()
    ), f"Unexpected psql TCP output: {tcp_out!r}"


def _check_redis(instance: harness.Instance) -> None:
    _wait_pod_ready_or_crashed(instance, "redis")
    svc_ip = _exec_out(
        instance,
        ["k8s", "kubectl", "get", "svc", "redis", "-o", "jsonpath={.spec.clusterIP}"],
    ).strip()

    ping_out = _exec_out(
        instance,
        [
            "k8s",
            "kubectl",
            "exec",
            "redis",
            "--",
            "redis-cli",
            "-s",
            "/data/redis.sock",
            "PING",
        ],
    ).strip()
    assert ping_out == "PONG", f"Unexpected redis unix PING: {ping_out!r}"

    set_out = _exec_out(
        instance,
        [
            "k8s",
            "kubectl",
            "exec",
            "redis",
            "--",
            "redis-cli",
            "-s",
            "/data/redis.sock",
            "SET",
            "workloads:key",
            "unix-val",
        ],
    ).strip()
    assert set_out == "OK", f"Unexpected redis unix SET: {set_out!r}"

    save_out = _exec_out(
        instance,
        [
            "k8s",
            "kubectl",
            "exec",
            "redis",
            "--",
            "redis-cli",
            "-s",
            "/data/redis.sock",
            "SAVE",
        ],
    ).strip()
    assert save_out == "OK", f"Unexpected redis SAVE: {save_out!r}"

    get_out = _exec_out(
        instance,
        [
            "k8s",
            "kubectl",
            "exec",
            "redis",
            "--",
            "redis-cli",
            "-h",
            svc_ip,
            "-p",
            "6379",
            "GET",
            "workloads:key",
        ],
    ).strip()
    assert get_out == "unix-val", f"Unexpected redis TCP GET: {get_out!r}"


def _check_nonroot_nnp(instance: harness.Instance) -> None:
    _wait_pod_ready_or_crashed(instance, "nonroot-nnp")

    uid = _exec_out(
        instance, ["k8s", "kubectl", "exec", "nonroot-nnp", "--", "id", "-u"]
    ).strip()
    gid = _exec_out(
        instance, ["k8s", "kubectl", "exec", "nonroot-nnp", "--", "id", "-g"]
    ).strip()
    assert (uid, gid) == ("1000", "1000"), f"Expected 1000:1000, got {uid}:{gid}"

    status_txt = _exec_out(
        instance,
        ["k8s", "kubectl", "exec", "nonroot-nnp", "--", "cat", "/proc/1/status"],
    )
    for expected in (
        "NoNewPrivs:\t1",
        "CapEff:\t0000000000000000",
        "Seccomp:\t2",
    ):
        assert expected in status_txt, f"Missing {expected!r} in /proc/1/status"

    if config.VARIANT == "strict":
        expected_label = (
            f"cri-containerd.apparmor.d//&snap.{config.SNAP_NAME}.containerd (enforce)"
        )
        for attr_path in ("/proc/1/attr/current", "/proc/self/attr/current"):
            attr = _exec_out(
                instance,
                ["k8s", "kubectl", "exec", "nonroot-nnp", "--", "cat", attr_path],
            ).strip()
            assert (
                attr == expected_label
            ), f"Expected {attr_path}={expected_label!r}, got {attr!r}"

    instance.exec(["k8s", "kubectl", "exec", "nonroot-nnp", "--", "kill", "-TERM", "1"])
    phase, logs = _wait_pod_terminal(instance, "nonroot-nnp", retries=30, delay_s=2)
    assert (
        phase == "Succeeded"
    ), f"nonroot-nnp did not exit cleanly (phase={phase}):\n{logs}"


def _check_hostpath_and_pvc(instance: harness.Instance) -> None:
    try:
        phase, logs = _wait_pod_terminal(instance, "storage-writer")
        assert phase == "Succeeded", f"storage-writer failed (phase={phase}):\n{logs}"

        host_file = _exec_out(instance, ["cat", f"{HOSTPATH_DIR}/from-pod.txt"]).strip()
        assert (
            host_file == "hostpath-from-pod-ok"
        ), f"Unexpected hostPath content on node: {host_file!r}"

        instance.exec(
            ["tee", f"{HOSTPATH_DIR}/from-node.txt"],
            input=b"hostpath-from-node-ok\n",
            capture_output=True,
        )
        instance.exec(
            ["k8s", "kubectl", "delete", "pod", "storage-writer", "--wait=true"]
        )

        reader_manifest = (MANIFESTS_DIR / "workloads-storage-reader.yaml").read_bytes()
        instance.exec(
            ["k8s", "kubectl", "apply", "-f", "-"],
            input=reader_manifest,
        )
        r_phase, r_logs = _wait_pod_terminal(instance, "storage-reader")
        assert (
            r_phase == "Succeeded"
        ), f"storage-reader failed (phase={r_phase}):\n{r_logs}"
        for expected in (
            "PVC=pvc-persisted-ok",
            "HOSTPATH_POD=hostpath-from-pod-ok",
            "HOSTPATH_NODE=hostpath-from-node-ok",
        ):
            assert (
                expected in r_logs
            ), f"Missing {expected!r} in storage-reader:\n{r_logs}"
    finally:
        instance.exec(["rm", "-rf", HOSTPATH_DIR], check=False)


def _check_perf_event_open(instance: harness.Instance) -> None:
    phase, logs = _wait_pod_terminal(instance, "perf-event-check")
    assert phase == "Succeeded", f"perf-event-check failed (phase={phase}):\n{logs}"
    assert "PERF_EVENT_OPEN_OK" in logs, f"Unexpected perf-event-check logs:\n{logs}"


@pytest.mark.node_count(1)
@pytest.mark.bootstrap_config(
    (config.MANIFESTS_DIR / "bootstrap-workloads.yaml").read_text()
)
@pytest.mark.tags(tags.PULL_REQUEST)
def test_workloads(instances: List[harness.Instance]):
    instance = instances[0]
    default_ip = util.get_default_ip(instance)
    default_cidr = util.get_default_cidr(instance, default_ip)
    lb_cidr = util.find_suitable_cidr(
        parent_cidr=default_cidr,
        excluded_ips=[default_ip],
        instance=instance,
    )
    instance.exec(
        ["k8s", "set", f"load-balancer.cidrs={lb_cidr}", "load-balancer.l2-mode=true"]
    )

    util.wait_until_k8s_ready(instance, [instance])
    util.wait_for_network(instance)
    util.wait_for_dns(instance)
    util.wait_for_load_balancer(instance)
    util.stubbornly(retries=20, delay_s=5).on(instance).until(
        lambda p: "ck-storage" in p.stdout.decode()
    ).exec(["k8s", "kubectl", "get", "pod", "-n", "kube-system", "-o", "json"])
    instance.exec(
        [
            "k8s",
            "kubectl",
            "wait",
            "--for=condition=ready",
            "pod",
            "-n",
            "kube-system",
            "-l",
            "app.kubernetes.io/instance=ck-storage",
            "--timeout=180s",
        ]
    )

    # Apply all workload manifests up front so image pulls and pod startups overlap.
    for manifest_name in ("workloads-ingress-nginx.yaml", "workloads-suite.yaml"):
        instance.exec(
            ["k8s", "kubectl", "apply", "-f", "-"],
            input=(MANIFESTS_DIR / manifest_name).read_bytes(),
        )

    checks: List[Tuple[str, Callable[[harness.Instance], None]]] = [
        ("python_multiprocessing", _check_python_multiprocessing),
        ("file_locks", _check_file_locks),
        ("perf_event_open", _check_perf_event_open),
        ("nonroot_nnp", _check_nonroot_nnp),
        ("hostpath_and_pvc", _check_hostpath_and_pvc),
        ("postgres", _check_postgres),
        ("redis", _check_redis),
        ("envoy_hot_restart", _check_envoy_hot_restart),
        ("plain_nginx", _check_plain_nginx),
        ("ingress_nginx", _check_ingress_nginx),
    ]

    failures: List[str] = []
    for name, fn in checks:
        LOG.info("Verifying workload: %s", name)
        t_start = time.monotonic()
        try:
            fn(instance)
            LOG.info("Workload %s passed in %.1fs", name, time.monotonic() - t_start)
        except Exception as exc:
            LOG.error(
                "Workload %s failed after %.1fs: %s",
                name,
                time.monotonic() - t_start,
                exc,
                exc_info=True,
            )
            failures.append(f"[{name}] {exc}")

    assert not failures, "Workload checks failed:\n\n" + "\n\n".join(failures)

    util.check_snap_services_ready(instance)
    util.check_service_restarts(instance)
    util.check_service_logs_for_panics(instance)
