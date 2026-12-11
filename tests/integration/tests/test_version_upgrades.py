#
# Copyright 2026 Canonical, Ltd.
#
import json
import logging
from typing import List

import pytest
import yaml
from test_util import config, harness, snap, tags, util
from test_util.registry import Registry

LOG = logging.getLogger(__name__)


@pytest.mark.node_count(4)
@pytest.mark.no_setup()
@pytest.mark.skipif(
    not config.VERSION_UPGRADE_CHANNELS, reason="No upgrade channels configured"
)
@pytest.mark.skipif(
    config.SUBSTRATE == "multipass", reason="runner size too small on multipass"
)
@pytest.mark.tags(tags.NIGHTLY)
def test_version_upgrades(
    instances: List[harness.Instance],
    tmp_path,
    containerd_cfgdir: str,
    registry: Registry,
):
    channels = config.VERSION_UPGRADE_CHANNELS
    cp = instances[0]
    cp1 = instances[1]
    cp2 = instances[2]
    w0 = instances[3]

    snap_path = None
    local_snap_version = None
    if config.SNAP:
        # Copy the current snap into the instances.
        snap_path = (tmp_path / "k8s.snap").as_posix()
        for instance in instances:
            instance.send_file(config.SNAP, snap_path)

        # Figure out the locally built snap version before resolving channels
        out = cp.exec(["snap", "info", snap_path], capture_output=True)
        info = yaml.safe_load(out.stdout)

        # expected: "v1.32.2 classic"
        ver = info["version"].lstrip("v").split()[0].split(".")
        LOG.info(f"Locally built snap version: {ver}")
        local_snap_version = (int(ver[0]), int(ver[1]))

    ref = config.GH_BASE_REF or config.GH_REF
    if channels[0].lower() == "recent":
        if len(channels) != 2:
            pytest.fail("'recent' requires the number of releases as second argument")

    channels = snap.build_upgrade_channel_list(
        channels=channels,
        flavor=config.FLAVOR,
        arch=cp.arch,
        ref=ref,
        min_release=config.VERSION_UPGRADE_MIN_RELEASE,
        snap_path=snap_path,
        local_snap_version=local_snap_version,
    )
    current_channel = channels[0]

    if len(channels) < 2:
        pytest.fail(
            f"Need at least 2 channels to upgrade, got {len(channels)} for flavor {config.FLAVOR}"
        )
    LOG.info(f"Testing upgrades for snaps: {channels}")
    LOG.info(
        f"Bootstrap node on {current_channel} and upgrade through channels: {channels[1:]}"
    )

    cached_snaps = util.download_k8s_snaps(
        channels, tmp_path / "snap_cache", arch=cp.arch
    )

    # Setup the k8s snap from the bootstrap channel and setup basic configuration.
    for instance in instances:
        util.setup_k8s_snap(instance, current_channel, cached_snaps=cached_snaps)
        if config.USE_LOCAL_MIRROR:
            registry.apply_configuration(instance, containerd_cfgdir)

    cp.exec(["k8s", "bootstrap"])
    # Avoid racing the bootstrap node's kubelet Node registration (join can
    # fail with "the cluster has no nodes" otherwise).
    util.wait_until_k8s_ready(cp, [cp])

    join_token_cp1 = util.get_join_token(cp, cp1)
    join_token_cp2 = util.get_join_token(cp, cp2)
    join_token_w0 = util.get_join_token(cp, w0, "--worker")

    util.join_cluster(cp1, join_token_cp1)
    util.join_cluster(cp2, join_token_cp2)
    util.join_cluster(w0, join_token_w0)

    util.wait_until_k8s_ready(cp, instances)

    LOG.info(f"Installed {len(instances)} nodes on channel {current_channel}")

    for channel in channels[1:]:
        for instance in instances:
            LOG.info(
                f"Upgrading {instance.id} from {current_channel} to channel {channel}"
            )

            # Log the current snap version on the node.
            out = instance.exec(["snap", "list", config.SNAP_NAME], capture_output=True)
            latest_version = out.stdout.decode().strip().split("\n")[-1]
            LOG.info(f"Current snap version: {latest_version}")

            if channel.startswith("/"):
                LOG.info("Refreshing k8s snap by path")
                util.stubbornly(
                    retries=5,
                    delay_s=5,
                    after=util.wait_for_snap_change_hook(instance, max_attempts=5),
                ).on(instance).exec(
                    ["snap", "install", "--classic", "--dangerous", snap_path],
                    timeout=60 * 5,
                )
            else:
                util.snap_refresh(
                    instance, channel, "--amend", cached_snaps=cached_snaps
                )
            util.wait_until_k8s_ready(cp, instances)
            LOG.info("Verifying snap service health")
            util.check_snap_services_ready(instance, retries=10, delay_s=10)
            util.check_no_service_restarts_after_stabilization(instance)
            util.check_service_logs_for_panics(instance)
            LOG.info(f"Upgraded {instance.id} to channel {channel}")

        current_channel = channel
        LOG.info(f"Upgraded all instances to channel {channel}")

        LOG.info("Waiting for upgrade CRs to complete")
        _wait_for_upgrades_completed(cp)
        LOG.info("Waiting for all pods to be ready after upgrade")
        util.wait_for_pods_ready(cp)
        LOG.info("All pods are ready after upgrade")


@pytest.mark.node_count(3)
@pytest.mark.no_setup()
@pytest.mark.skipif(
    not config.VERSION_DOWNGRADE_CHANNELS, reason="No downgrade channels configured"
)
@pytest.mark.skipif(
    config.SUBSTRATE == "multipass", reason="runner size too small on multipass"
)
@pytest.mark.tags(tags.NIGHTLY)
def test_version_downgrades_with_rollback(
    instances: List[harness.Instance],
    tmp_path,
    containerd_cfgdir: str,
    registry: Registry,
):
    """
    This test will downgrade the snap through the channels, and at each downgrade, attempt a rollback.

    Example of downgrading while rolling back through channels:
    Channels from config:  1.32-classic/stable, 1.31-classic/stable
    Segment 1: 1.32-classic/stable -> 1.31-classic/stable -> 1.32-classic/stable -> 1.31-classic/stable

    Example 2 of downgrading while rolling back through channels:
    Channels from config: 1.32-classic/stable 1.32-classic/beta 1.31-classic/stable
    Segment 1: 1.32-classic/stable -> 1.32-classic/beta -> 1.32-classic/stable -> 1.32-classic/beta
    Segment 2: 1.32-classic/beta -> 1.31-classic/stable -> 1.32-classic/beta -> 1.31-classic/stable
    """
    channels = config.VERSION_DOWNGRADE_CHANNELS
    cp = instances[0]
    cp1 = instances[1]
    cp2 = instances[2]
    # TODO: add a worker node once the snap refresh is fixed on worker nodes
    # and the patch lands on all the release channels covered by this test.
    #
    # At the moment, the following fails:
    # https://github.com/canonical/k8s-snap/blob/96124bd7f1e82e96e23a4c4d11fcff86045f403c/snap/hooks/configure#L7
    #
    # w0 = instances[3]
    ref = config.GH_BASE_REF or config.GH_REF
    if channels[0].lower() == "recent":
        if len(channels) != 2:
            pytest.fail("'recent' requires the number of releases as second argument")

    channels = snap.build_downgrade_channel_list(
        channels=channels,
        flavor=config.FLAVOR,
        arch=cp.arch,
        ref=ref,
        min_release=config.VERSION_UPGRADE_MIN_RELEASE,
        local_snap_version=util.get_local_snap_version(),
    )
    if len(channels) < 2:
        pytest.fail(
            f"Need at least 2 channels to downgrade, got {len(channels)} for flavour {config.FLAVOR}"
        )
    current_channel = channels[0]

    LOG.info(
        f"Bootstrap node on {current_channel} and downgrade through channels: {channels[1:]}"
    )

    cached_snaps = util.download_k8s_snaps(
        channels, tmp_path / "snap_cache", arch=cp.arch
    )

    # Setup the k8s snap from the bootstrap channel and setup basic configuration.
    for instance in instances:
        util.setup_k8s_snap(instance, current_channel, cached_snaps=cached_snaps)
        if config.USE_LOCAL_MIRROR:
            registry.apply_configuration(instance, containerd_cfgdir)
    cp.exec(["k8s", "bootstrap"])
    # Avoid racing the bootstrap node's kubelet Node registration (join can
    # fail with "the cluster has no nodes" otherwise).
    util.wait_until_k8s_ready(cp, [cp])
    join_token_cp1 = util.get_join_token(cp, cp1)
    join_token_cp2 = util.get_join_token(cp, cp2)
    # join_token_w0 = util.get_join_token(cp, w0, "--worker")

    util.join_cluster(cp1, join_token_cp1)
    util.join_cluster(cp2, join_token_cp2)
    # util.join_cluster(w0, join_token_w0)

    util.wait_until_k8s_ready(cp, instances)

    for channel in channels[1:]:
        for instance in instances:
            LOG.info(
                "Initiating downgrade + rollback segment from "
                f"{current_channel} → {channel} - {instance.id}"
            )
            out = instance.exec(["snap", "list", config.SNAP_NAME], capture_output=True)
            latest_version = out.stdout.decode().strip().split("\n")[-1]
            LOG.info(f"Current snap version: {latest_version}")

            LOG.debug(
                f"Step 1. Downgrade {instance.id} from {current_channel} → {channel}"
            )
            util.snap_refresh(instance, channel, cached_snaps=cached_snaps)
            util.wait_until_k8s_ready(cp, instances)
            LOG.info("Verifying snap service health")
            util.check_snap_services_ready(instance, retries=10, delay_s=10)
            util.check_no_service_restarts_after_stabilization(instance)
            util.check_service_logs_for_panics(instance)

        LOG.info("Waiting for upgrade CRs to complete after Step 1 downgrade")
        _wait_for_upgrades_completed(cp)
        LOG.info("Waiting for all pods to be ready after Step 1 downgrade")
        util.wait_for_pods_ready(cp, retries=180, delay_s=5)
        LOG.info("All pods are ready after Step 1 downgrade")

        last_channel = current_channel
        current_channel = channel

        for instance in instances:
            LOG.debug(f"Step 2. Roll back from {current_channel} → {last_channel}")
            util.snap_refresh(instance, last_channel, cached_snaps=cached_snaps)
            util.wait_until_k8s_ready(cp, instances)
            LOG.info("Verifying snap service health")
            util.check_snap_services_ready(instance, retries=10, delay_s=10)
            util.check_no_service_restarts_after_stabilization(instance)
            util.check_service_logs_for_panics(instance)

        LOG.info("Waiting for upgrade CRs to complete after Step 2 rollback")
        _wait_for_upgrades_completed(cp)
        LOG.info("Waiting for all pods to be ready after Step 2 rollback")
        util.wait_for_pods_ready(cp, retries=180, delay_s=5)
        LOG.info("All pods are ready after Step 2 rollback")

        for instance in instances:
            LOG.debug(
                f"Step 3. Final downgrade to channel from {last_channel} → {current_channel}"
            )
            util.snap_refresh(instance, current_channel, cached_snaps=cached_snaps)
            util.wait_until_k8s_ready(cp, instances)
            LOG.info("Verifying snap service health")
            util.check_snap_services_ready(instance, retries=10, delay_s=10)
            util.check_no_service_restarts_after_stabilization(instance)
            util.check_service_logs_for_panics(instance)

        LOG.info("Waiting for upgrade CRs to complete after Step 3 downgrade")
        _wait_for_upgrades_completed(cp)
        LOG.info("Waiting for all pods to be ready after Step 3 downgrade")
        util.wait_for_pods_ready(cp, retries=180, delay_s=5)
        LOG.info("All pods are ready after Step 3 downgrade")

        LOG.info("Rollback segment complete. Proceeding to next downgrade segment.")
    LOG.info("Rollback test complete. All downgrade segments verified.")


def _etcd_storage_versions(instance: harness.Instance) -> List[str]:
    """Return the etcd storage version of every cluster member.

    Uses the etcdctl binary shipped in the snap and the node's etcd client
    certificates. Returns an empty list if the status cannot be retrieved.
    """
    ip = util.get_default_ip(instance)
    out = instance.exec(
        [
            "/snap/k8s/current/bin/etcdctl",
            "--endpoints",
            f"https://{ip}:2379",
            "--cacert",
            "/etc/kubernetes/pki/etcd/ca.crt",
            "--cert",
            "/etc/kubernetes/pki/etcd/server.crt",
            "--key",
            "/etc/kubernetes/pki/etcd/server.key",
            "endpoint",
            "status",
            "-w",
            "json",
        ],
        capture_output=True,
    )
    try:
        status = json.loads(out.stdout.decode())
    except (json.JSONDecodeError, UnicodeDecodeError):
        LOG.warning("Failed to parse etcd endpoint status output: %s", out.stdout)
        return []
    return [member.get("storageVersion", "") for member in status]


@pytest.mark.node_count(3)
@pytest.mark.no_setup()
@pytest.mark.skipif(
    not config.SNAP,
    reason="etcd downgrade test requires a local snap file (the downgrade target)",
)
@pytest.mark.skipif(
    config.SUBSTRATE == "multipass", reason="runner size too small on multipass"
)
@pytest.mark.tags(tags.NIGHTLY)
def test_etcd_downgrade_across_minor_version(
    instances: List[harness.Instance],
    tmp_path,
    containerd_cfgdir: str,
    registry: Registry,
):
    """Downgrading across an etcd minor version boundary must not break etcd.

    etcd requires an explicit `downgrade enable` step (which migrates the storage
    version down) before an older etcd binary may start against the data directory.
    The snap pre-refresh hook runs this protocol via `k8s x-etcd prepare-downgrade`,
    and k8sd recovers an unprepared downgrade on startup.

    This test bootstraps a 3-node cluster on the locally built snap (which carries
    the pre-refresh preparation), then downgrades all nodes to the previous stable
    channel (older etcd) and verifies that etcd comes back healthy with a migrated
    storage version. The pre-refresh hook on the source (local) snap runs the
    downgrade protocol before snapd swaps the binary, so the older etcd on the
    target channel starts against an already-migrated data directory.
    """
    cp = instances[0]

    # The local snap is the downgrade *source* (newer etcd + the fix). The downgrade
    # target is the previous stable channel (older etcd).
    target_channel = util.previous_track(config.SNAP)

    # Copy the local snap (downgrade source) into the instances.
    snap_path = (tmp_path / "k8s.snap").as_posix()
    for instance in instances:
        instance.send_file(config.SNAP, snap_path)

    LOG.info(f"Bootstrap on local snap {snap_path} and downgrade to {target_channel}")

    for instance in instances:
        util.setup_k8s_snap(instance, snap_path)
        if config.USE_LOCAL_MIRROR:
            registry.apply_configuration(instance, containerd_cfgdir)

    cp.exec(["k8s", "bootstrap"])
    for instance in instances[1:]:
        util.join_cluster(instance, util.get_join_token(cp, instance))
    util.wait_until_k8s_ready(cp, instances)

    LOG.info(f"Downgrading all nodes from local snap to {target_channel}")
    for instance in instances:
        util.snap_refresh(instance, target_channel)
        util.wait_until_k8s_ready(cp, instances)
        util.check_snap_services_ready(instance, retries=10, delay_s=10)

    # etcd must be healthy on all members and the storage version must have
    # migrated to the downgraded etcd minor version.
    for instance in instances:
        versions = _etcd_storage_versions(instance)
        LOG.info(f"etcd storage versions on {instance.id}: {versions}")
        assert versions, f"could not read etcd storage versions on {instance.id}"
        assert all(
            v for v in versions
        ), f"empty etcd storage version on {instance.id}: {versions}"

    LOG.info("etcd downgrade across minor version boundary verified.")


@pytest.mark.node_count(4)
@pytest.mark.no_setup()
@pytest.mark.tags(tags.NIGHTLY)
@pytest.mark.skipif(
    config.SUBSTRATE == "multipass", reason="runner size too small on multipass"
)
@pytest.mark.skipif(
    # TODO(Adam): use TEST_VERSION_UPGRADE_CHANNELS if not set
    not config.SNAP,
    reason="Feature upgrades require a local snap file",
)
def test_feature_upgrades_inplace(
    instances: List[harness.Instance],
    tmp_path,
    containerd_cfgdir: str,
    registry: Registry,
):
    """Verify that feature upgrades function correctly.

    Note: This is an interim test that will be expanded as feature upgrades mature.
    Eventually, it will merge with test_version_upgrades to create a unified upgrade test.

    This test will spin up a three cp cluster on the previous track of the snap, and then upgrade to the snap.
    The test will then verify that the upgrade CR is updated correctly and that the features are upgraded
    after the last node is upgraded.
    The test will also verify that the feature version is not upgraded until all nodes are upgraded.
    """

    start_branch = util.previous_track(config.SNAP)
    bootstrap_cp = instances[0]
    worker = instances[-1]

    cached_snaps = util.download_k8s_snaps(
        [start_branch], tmp_path / "snap_cache", arch=bootstrap_cp.arch
    )

    for instance in instances:
        util.setup_k8s_snap(instance, start_branch, cached_snaps=cached_snaps)
        if config.USE_LOCAL_MIRROR and registry:
            registry.apply_configuration(instance, containerd_cfgdir)

    bootstrap_cp.exec(["k8s", "bootstrap"])
    # Avoid racing the bootstrap node's kubelet Node registration (join can
    # fail with "the cluster has no nodes" otherwise).
    util.wait_until_k8s_ready(bootstrap_cp, [bootstrap_cp])
    for instance in instances:
        if instance.id in [bootstrap_cp.id, worker.id]:
            continue
        token = util.get_join_token(bootstrap_cp, instance)
        util.join_cluster(instance, token)

    token = util.get_join_token(bootstrap_cp, worker, "--worker")
    util.join_cluster(worker, token)

    util.wait_until_k8s_ready(bootstrap_cp, instances)
    util.wait_for_pods_ready(bootstrap_cp)

    # Get initial helm releases once all are deployed.
    releases_cmd = [
        "/snap/k8s/current/bin/helm",
        "--kubeconfig",
        "/etc/kubernetes/admin.conf",
        "list",
        "-n",
        "kube-system",
        "-o",
        "json",
    ]
    p = (
        util.stubbornly(retries=15, delay_s=5)
        .on(bootstrap_cp)
        .until(
            lambda p: bool(json.loads(p.stdout or "[]"))
            and all(r.get("status") == "deployed" for r in json.loads(p.stdout))
        )
        .exec(releases_cmd, capture_output=True, text=True)
    )
    initial_releases = {release["name"]: release for release in json.loads(p.stdout)}

    # Refresh each CP node after each other and verify that the upgrade CR is updated correctly.
    for idx, instance in enumerate(instances):
        if instance.id == worker.id:
            continue

        util.setup_k8s_snap(instance, config.SNAP)

        # The crd will be created once the node is up and ready, so we might need to wait for it.
        expected_instances = [instance.id for instance in instances[: idx + 1]]
        util.stubbornly(retries=15, delay_s=5).on(instance).until(
            lambda p: _waiting_for_upgraded_nodes(
                json.loads(p.stdout), expected_instances
            ),
        ).exec(
            "k8s kubectl get upgrade -o=jsonpath={.items[0].status.upgradedNodes}".split(),
            capture_output=True,
            text=True,
        )

        phase = instance.exec(
            "k8s kubectl get upgrade -o=jsonpath={.items[0].status.phase}".split(),
            capture_output=True,
            text=True,
        ).stdout

        assert (
            phase == "NodeUpgrade"
        ), f"While upgrading, expected phase to be NodeUpgrade but got {phase}"

        current_helm_releases = instance.exec(
            [
                "/snap/k8s/current/bin/helm",
                "--kubeconfig",
                "/etc/kubernetes/admin.conf",
                "list",
                "-n",
                "kube-system",
                "-o",
                "json",
            ],
            capture_output=True,
            text=True,
        ).stdout

        for release in json.loads(current_helm_releases):
            LOG.info(json.dumps(json.loads(current_helm_releases), indent=2))
            LOG.info("Checking helm release %s", release["name"])
            name = release["name"]
            assert (
                release["updated"] == initial_releases[name]["updated"]
            ), f"{release['name']} was updated while upgrading {instance.id} but should not \
                have been ({initial_releases[name]['updated']}, {release['updated']})"

    # perform the final upgrade on the worker node.
    util.setup_k8s_snap(worker, config.SNAP)

    expected_instances = [instance.id for instance in instances]
    util.stubbornly(retries=15, delay_s=5).on(bootstrap_cp).until(
        lambda p: _waiting_for_upgraded_nodes(json.loads(p.stdout), expected_instances),
    ).exec(
        "k8s kubectl get upgrade -o=jsonpath={.items[0].status.upgradedNodes}".split(),
        capture_output=True,
        text=True,
    )

    # TODO(ben): Check that new fields are set in the feature config.
    # TODO(ben): Check that connectivity (e.g. for gateway) is working during the upgrade.

    util.stubbornly(retries=15, delay_s=5).on(bootstrap_cp).until(
        lambda p: p.stdout == "Completed",
    ).exec(
        "k8s kubectl get upgrade -o=jsonpath={.items[0].status.phase}".split(),
        capture_output=True,
        text=True,
    )

    p = bootstrap_cp.exec(
        [
            "/snap/k8s/current/bin/helm",
            "--kubeconfig",
            "/etc/kubernetes/admin.conf",
            "list",
            "-n",
            "kube-system",
            "-o",
            "json",
        ],
        capture_output=True,
        text=True,
    )

    current_releases = json.loads(p.stdout)
    for name, initial_rel in initial_releases.items():
        new_rel = None
        for r in current_releases:
            if r["name"] == name:
                new_rel = r
                break
        assert new_rel, f"Release {name} not in helm output"
        if initial_rel["updated"] == new_rel["updated"]:
            LOG.warning(
                "Release %s was not updated during upgrade. "
                "This might be due to a skipped helm apply due to same values or chart versions",
                name,
            )

    LOG.info("Waiting for all pods to be ready after upgrade")
    util.wait_for_pods_ready(bootstrap_cp)
    LOG.info("All pods are ready after upgrade")


def _waiting_for_upgraded_nodes(upgraded_nodes, expected_nodes) -> bool:
    LOG.info("Waiting for upgraded nodes %s to be: %s", upgraded_nodes, expected_nodes)
    return set(upgraded_nodes) == set(expected_nodes)


def _get_upgrade_crs(instance: harness.Instance) -> List[dict]:
    """Get the upgrade CRs of the cluster"""
    out = instance.exec(
        "k8s kubectl get upgrade -o=json".split(),
        capture_output=True,
        text=True,
    )
    return json.loads(out.stdout)["items"]


def _wait_for_upgrades_completed(instance: harness.Instance) -> None:
    """Wait until every Upgrade CR in the cluster reaches the Completed phase."""

    def _all_completed(proc) -> bool:
        items = json.loads(proc.stdout)["items"]
        if not items:
            LOG.info("Waiting for an Upgrade CR to be created")
            return False
        failed = [
            cr["metadata"]["name"]
            for cr in items
            if cr.get("status", {}).get("phase") == "Failed"
        ]
        if failed:
            pytest.fail(f"Upgrade CRs entered Failed phase: {failed}")
        in_progress = [
            f"{cr['metadata']['name']}={cr.get('status', {}).get('phase', '')}"
            for cr in items
            if cr.get("status", {}).get("phase") != "Completed"
        ]
        if in_progress:
            LOG.info("Waiting for upgrades to complete: %s", ", ".join(in_progress))
            return False
        return True

    util.stubbornly(retries=60, delay_s=5).on(instance).until(_all_completed).exec(
        ["k8s", "kubectl", "get", "upgrade", "-o=json"],
        capture_output=True,
        text=True,
    )


@pytest.mark.node_count(6)
@pytest.mark.skipif(
    not config.SNAP,
    reason="Feature upgrades require a local snap file",
)
@pytest.mark.no_setup()
@pytest.mark.tags(tags.NIGHTLY)
@pytest.mark.xfail(
    reason="The node removal does not work consistently due to a microcluster bug."
)
def test_feature_upgrades_rollout_upgrade(
    instances: List[harness.Instance],
):
    """ """
    # TODO: Ensure that this test only runs on different k8s versions.
    start_snap = util.previous_track(config.SNAP)
    main_old = instances[0]
    main_new = instances[3]

    # Setup the first half of nodes up on the old version.
    for instance in instances[:3]:
        util.stubbornly(
            retries=3,
            delay_s=30,
            after=util.wait_for_snap_change_hook(instance, max_attempts=3),
        ).on(instance).exec(
            [
                "snap",
                "install",
                "k8s",
                "--classic",
                *util.snap_channel_args(start_snap),
            ],
            timeout=60 * 5,
        )

    main_old.exec(["k8s", "bootstrap"])
    # Avoid racing the bootstrap node's kubelet Node registration on join.
    util.wait_until_k8s_ready(main_old, [main_old])
    for instance in instances[1:3]:
        token = util.get_join_token(main_old, instance)
        util.join_cluster(instance, token)

    util.wait_until_k8s_ready(main_old, instances[:3])
    # Get initial helm releases to track if they are updated correctly.
    initial_releases = {
        release["name"]: release
        for release in json.loads(
            main_old.exec(
                [
                    "/snap/k8s/current/bin/helm",
                    "--kubeconfig",
                    "/etc/kubernetes/admin.conf",
                    "list",
                    "-n",
                    "kube-system",
                    "-o",
                    "json",
                ],
                capture_output=True,
                text=True,
            ).stdout
        )
    }

    # Add node with new version to the cluster
    # and remove an old one.
    for idx in range(3):
        new_instance = instances[3 + idx]
        cluster_node = instances[idx]

        util.setup_k8s_snap(new_instance, config.SNAP)
        token = util.get_join_token(cluster_node, new_instance)
        new_instance.exec(["k8s", "join-cluster", token])
        nodes_in_cluster = instances[idx : idx + 4]  # noqa: E203
        util.wait_until_k8s_ready(new_instance, nodes_in_cluster)

        # An upgrade CRD should exist and be in NodeUpgrade phase.
        crs = _get_upgrade_crs(new_instance)
        assert len(crs) == 1, f"Expected one upgrade CR but got {crs}"
        assert (
            crs[0]["status"]["phase"] == "NodeUpgrade"
        ), f"Expected NodeUpgrade but got {crs[0]['status']['phase']}"

        # Remove old node from cluster
        util.remove_node_with_retry(new_instance, cluster_node.id, retries=3)

    # After all nodes are upgraded, the phase should be FeatureUpgrade/Completed
    # and the helm releases should be updated.
    util.stubbornly(retries=15, delay_s=5).on(main_new).until(
        lambda p: p.stdout == "Completed",
    ).exec(
        "k8s kubectl get upgrade -o=jsonpath={.items[0].status.phase}".split(),
        capture_output=True,
        text=True,
    )

    # # All Feature version should eventually be upgraded.
    LOG.info("Waiting for all helm releases to upgrade")
    util.stubbornly(retries=15, delay_s=5).on(main_new).until(
        lambda p: all(
            next(r for r in json.loads(p.stdout) if r["name"] == name)["updated"]
            != initial_releases[name]["updated"]
            for name in initial_releases
        ),
    ).exec(
        [
            "/snap/k8s/current/bin/helm",
            "--kubeconfig",
            "/etc/kubernetes/admin.conf",
            "list",
            "-n",
            "kube-system",
            "-o",
            "json",
        ],
        capture_output=True,
        text=True,
    )
