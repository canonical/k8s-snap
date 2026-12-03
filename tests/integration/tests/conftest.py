#
# Copyright 2026 Canonical, Ltd.
#
import logging
from pathlib import Path
from typing import Dict, Generator, List, Optional, Set, Union

import pytest
from pytest_subunit import SubunitTerminalReporter
from test_util import config, harness, tags, util
from test_util.etcd import EtcdCluster
from test_util.registry import Registry

LOG = logging.getLogger(__name__)

pytest_plugins = ("pytest_tagging",)


_TEST_UTIL_DIR = Path(__file__).resolve().parent / "test_util"


def pytest_itemcollected(item):
    """Reject unit tests under test_util/ and require at least one test tag."""
    if Path(item.path).resolve().is_relative_to(_TEST_UTIL_DIR):
        pytest.fail(
            f"The test {item.nodeid} lives under tests/test_util/, which runs across "
            "every e2e matrix cell. Move unit tests to tests/integration/unit_tests/ "
            "(executed via `tox -e unit`)."
        )

    # Check for tags in the pytest.mark attributes
    marked_tags = [mark for mark in item.iter_markers(name="tags")]
    if not marked_tags or not any(tag.args[0] in tags.TEST_TAGS for tag in marked_tags):
        pytest.fail(
            f"The test {item.nodeid} does not have one of the test level tags."
            f"Please add at least one test tag using @pytest.mark.tags ({tags.TEST_TAGS})."
        )


@pytest.hookimpl(tryfirst=True, hookwrapper=True)
def pytest_runtest_makereport(item, call):
    outcome = yield
    rep = outcome.get_result()
    setattr(item, f"rep_{rep.when}", rep)


def _harness_clean(h: harness.Harness):
    "Clean up created instances within the test harness."

    if config.SKIP_CLEANUP:
        LOG.warning(
            "Skipping harness cleanup. "
            "It is your job now to clean up cloud resources"
        )
    else:
        LOG.debug("Cleanup")
        h.cleanup()


def _generate_inspection_report(h: harness.Harness, instance_id: str):
    LOG.debug("Generating inspection report for %s", instance_id)

    try:
        inspection_path = Path(config.INSPECTION_REPORTS_DIR)
        report_remote = "/inspection-report.tar.gz"
        inspect_cmd = [
            "/snap/k8s/current/k8s/scripts/inspect.sh",
            "--all-namespaces",
            "--core-dump-dir",
            config.CORE_DUMP_DIR,
        ]
        if config.FLAVOR == "strict":
            # The confined k8s CLI can only write the report below a home directory.
            report_remote = "/home/ubuntu/inspection-report.tar.gz"
            inspect_cmd = [
                "sh",
                "-c",
                f"cd /home/ubuntu; {' '.join(inspect_cmd)} {report_remote}",
            ]
        else:
            inspect_cmd.append(report_remote)
        result = h.exec(
            instance_id,
            inspect_cmd,
            capture_output=True,
            text=True,
            check=False,
        )

        (inspection_path / instance_id).mkdir(parents=True, exist_ok=True)
        report_log = inspection_path / instance_id / "inspection_report_logs.txt"
        with report_log.open("w") as f:
            f.write("stdout:\n")
            f.write(result.stdout)
            f.write("stderr:\n")
            f.write(result.stderr)

        h.pull_file(
            instance_id,
            report_remote,
            (inspection_path / instance_id / "inspection_report.tar.gz").as_posix(),
        )
    except harness.HarnessError as e:
        LOG.warning("Failed to pull inspection report: %s", e)


@pytest.fixture(scope="session", autouse=True)
def validate_test_config():
    """Validate the configuration before running tests."""
    if config.SNAP:
        assert Path(config.SNAP).exists(), f"Snap path {config.SNAP} does not exist."


@pytest.fixture(scope="session")
def h() -> harness.Harness:
    LOG.debug("Create harness for %s", config.SUBSTRATE)
    if config.SUBSTRATE == "lxd":
        h = harness.LXDHarness()
    elif config.SUBSTRATE == "multipass":
        h = harness.MultipassHarness()
    elif config.SUBSTRATE == "juju":
        h = harness.JujuHarness()
    elif config.SUBSTRATE == "bare_metal":
        h = harness.BareMetalHarness()
    else:
        raise harness.HarnessError(
            "TEST_SUBSTRATE must be one of: lxd, multipass, juju, bare_metal"
        )

    yield h

    if config.INSPECTION_REPORTS_DIR:
        for instance_id in h.instances:
            LOG.debug("Generating inspection reports for session instances")
            _generate_inspection_report(h, instance_id)

    _harness_clean(h)


@pytest.fixture(autouse=True)
def log_environment_info(h: harness.Harness):
    """Log any relevant environment information before and after each test.
    This allows us to identify leaked resources.
    """
    LOG.info("Environment info before test:")
    h.log_environment_info()
    yield
    LOG.info("Environment info after test:")
    h.log_environment_info()


@pytest.fixture(scope="session")
def registry(h: harness.Harness) -> Optional[Registry]:
    if config.USE_LOCAL_MIRROR:
        yield Registry(h)
    else:
        LOG.info("Local registry mirror disabled!")
        yield None


@pytest.fixture(scope="function")
def function_scoped_registry(
    h: harness.Harness,
) -> Generator[Registry, None, None]:
    registry = Registry(h, proxy=False)
    yield registry

    if config.SKIP_CLEANUP:
        LOG.warning("Skipping clean-up of registry instance, delete it on your own")
        return

    try:
        if config.INSPECTION_REPORTS_DIR and registry.instance:
            LOG.debug("Generating inspection report for function-scoped registry")
            _generate_inspection_report(h, registry.instance.id)
    finally:
        registry.cleanup()


@pytest.fixture(scope="session", autouse=True)
def snapd_preload() -> None:
    util.download_preloaded_snaps()


def pytest_addoption(parser):
    parser.addoption(
        "--subunit-path",
        dest="subunit",
        default=None,
        help="Stream subunit results to the specified file.",
    )


@pytest.hookimpl(trylast=True)
def pytest_configure(config):
    config.addinivalue_line(
        "markers",
        "bootstrap_config: Provide a custom bootstrap config to the bootstrapping node.\n"
        "disable_k8s_bootstrapping: By default, the first k8s node is bootstrapped. This marker disables that.\n"
        "required_ports: Specify ports that need to be open on the instances for the test to run. \
            Only required for additional ports. k8s-snap default ports are expected to be open.\n"
        "no_setup: No setup steps (pushing snap, bootstrapping etc.) are performed on any node for this test.\n"
        "containerd_cfgdir: The instance containerd config directory, defaults to /etc/containerd."
        "network_type: Specify network type to use for the infrastructure (IPv4, Dualstack or IPv6).\n"
        "etcd_count: Mark a test to specify how many etcd instance nodes need to be created (None by default)\n"
        "node_count: Mark a test to specify how many instance nodes need to be created\n",
    )

    if config.option.subunit:
        # Get the standard terminal reporter plugin and replace it with ours.
        standard_reporter = config.pluginmanager.getplugin("terminalreporter")
        if not standard_reporter:
            raise Exception("Unable to retrieve 'terminalreporter' pytest plugin.")
        subunit_reporter = SubunitTerminalReporter(
            standard_reporter, config.option.subunit
        )
        config.pluginmanager.unregister(standard_reporter)
        config.pluginmanager.register(subunit_reporter, "terminalreporter")


@pytest.fixture(scope="function")
def node_count(request) -> int:
    node_count_marker = request.node.get_closest_marker("node_count")
    if not node_count_marker:
        return 1
    node_count_arg, *_ = node_count_marker.args
    return int(node_count_arg)


@pytest.fixture(scope="function")
def disable_k8s_bootstrapping(request) -> bool:
    return bool(request.node.get_closest_marker("disable_k8s_bootstrapping"))


@pytest.fixture(scope="function")
def required_ports(request) -> List[int]:
    return (
        list(request.node.get_closest_marker("required_ports").args)
        if request.node.get_closest_marker("required_ports")
        else []
    )


@pytest.fixture(scope="function")
def no_setup(request) -> bool:
    return bool(request.node.get_closest_marker("no_setup"))


@pytest.fixture(scope="function")
def bootstrap_config(request) -> Union[str, None]:
    bootstrap_config_marker = request.node.get_closest_marker("bootstrap_config")
    if not bootstrap_config_marker:
        return None
    config, *_ = bootstrap_config_marker.args
    return config


@pytest.fixture(scope="function")
def network_type(request) -> Union[str, None]:
    bootstrap_config_marker = request.node.get_closest_marker("network_type")
    if not bootstrap_config_marker:
        return "IPv4"
    network_type, *_ = bootstrap_config_marker.args
    return network_type


@pytest.fixture(scope="function")
def containerd_cfgdir(request) -> str:
    marker = request.node.get_closest_marker("containerd_cfgdir")
    if not marker:
        if config.FLAVOR == "strict":
            return "/var/snap/k8s/common/etc/containerd"
        return "/etc/containerd"
    cfgdir, *_ = marker.args
    return cfgdir


@pytest.fixture(scope="function")
def instances(
    h: harness.Harness,
    node_count: int,
    disable_k8s_bootstrapping: bool,
    required_ports: List[int],
    no_setup: bool,
    containerd_cfgdir: str,
    bootstrap_config: Union[str, None],
    request,
    network_type: str,
) -> Generator[List[harness.Instance], None, None]:
    """Construct instances for a cluster.

    Bootstrap and setup networking on the first instance, if `disable_k8s_bootstrapping` marker is not set.
    """
    if node_count <= 0:
        pytest.xfail("Test requested 0 or fewer instances, skip this test.")

    registry: Optional[Registry] = (
        request.getfixturevalue("registry")
        if not no_setup and config.USE_LOCAL_MIRROR
        else None
    )

    LOG.info(f"Creating {node_count} instances")
    instances: List[harness.Instance] = []
    strict = config.FLAVOR == "strict"
    host_denial_baseline = (
        set(util.prepare_host_apparmor_denials()) if strict else set()
    )
    instance_denial_baselines: Dict[str, Set[str]] = {}
    for _ in range(node_count):
        # Create <node_count> instances and setup the k8s snap in each.
        instance = h.new_instance(network_type=network_type)
        instances.append(instance)
        if strict:
            instance_denial_baselines[instance.id] = set(
                util.prepare_instance_apparmor_denials(instance)
            )
        util.preload_snaps(instance)
        util.ensure_fips_instance(instance)

        h.open_ports(
            instance.id,
            required_ports,
        )

        if not no_setup:
            if config.INSPECTION_REPORTS_DIR:
                util.setup_core_dumps(instance)
            util.setup_k8s_snap(instance)

            if registry:
                registry.apply_configuration(instance, containerd_cfgdir)

    if not disable_k8s_bootstrapping and not no_setup:
        first_node, *_ = instances

        if bootstrap_config:
            first_node.exec(
                ["k8s", "bootstrap", "--file", "-"],
                input=str.encode(bootstrap_config),
            )
        else:
            first_node.exec(["k8s", "bootstrap"])

    yield instances

    if config.SKIP_CLEANUP:
        LOG.warning("Skipping clean-up of instances, delete them on your own")
        return

    denials: List[str] = []

    # Collect all the reports before initiating the cleanup so that we won't
    # affect the state of the observed cluster.
    if config.INSPECTION_REPORTS_DIR:
        for instance in instances:
            LOG.debug("Generating inspection reports for test instances")
            _generate_inspection_report(h, instance.id)

    LOG.info("Environment info before cleanup:")
    h.log_environment_info()

    # Cleanup after each test.
    # We cannot execute _harness_clean() here as this would also
    # remove session scoped instances. The harness ensures that everything is cleaned up
    # at the end of the test session.
    for instance in instances:
        if instance.id not in h.instances:
            LOG.debug("Instance %s already deleted, skipping", instance.id)
            continue

        try:
            util.remove_k8s_snap(instance, retries=10)
        except Exception as e:
            LOG.warning(
                "Failed to cleanly remove k8s snap during teardown on %s: %s",
                instance.id,
                e,
                exc_info=True,
            )
        finally:
            if strict:
                baseline = instance_denial_baselines.get(instance.id, set())
                denials.extend(
                    line
                    for line in util.collect_instance_apparmor_denials(instance)
                    if line not in baseline
                )
            instance.delete()

    # A failed test already reports its own error; only fail passing tests on denials.
    if strict:
        host_denials = [
            line
            for line in util.collect_host_apparmor_denials()
            if line not in host_denial_baseline
        ]
        new_denials = sorted(set(denials + host_denials))
        if getattr(request.node, "rep_call", None) and request.node.rep_call.passed:
            assert not new_denials, "AppArmor denials detected:\n" + "\n".join(
                new_denials
            )
        elif new_denials:
            LOG.warning(
                "AppArmor denials during failed test:\n%s", "\n".join(new_denials)
            )


@pytest.fixture(scope="function")
def etcd_count(request) -> int:
    etcd_count_marker = request.node.get_closest_marker("etcd_count")
    if not etcd_count_marker:
        return 0
    etcd_count_arg, *_ = etcd_count_marker.args
    return int(etcd_count_arg)


@pytest.fixture(scope="function")
def etcd_cluster(
    h: harness.Harness, etcd_count: int
) -> Generator[EtcdCluster, None, None]:
    """Construct etcd instances for a cluster."""
    LOG.info(f"Creating {etcd_count} etcd instances")

    cluster = EtcdCluster(h, initial_node_count=etcd_count)

    yield cluster

    LOG.info(f"Cleaning up {etcd_count} etcd instances")
    cluster.cleanup()
