#
# Copyright 2026 Canonical, Ltd.
#
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import MagicMock, patch

import conftest
import pytest
from _pytest.outcomes import Failed
from test_util import config, tags

TESTS_DIR = Path(conftest.__file__).resolve().parent


def _fake_item(rel_path: str, tag: str = tags.PULL_REQUEST) -> SimpleNamespace:
    mark = SimpleNamespace(args=(tag,))
    return SimpleNamespace(
        path=TESTS_DIR / rel_path,
        nodeid=rel_path + "::test_example",
        iter_markers=lambda name: [mark] if name == "tags" else [],
    )


def test_pytest_itemcollected_rejects_tests_under_test_util():
    item = _fake_item("test_util/test_example.py")

    with pytest.raises(Failed, match="unit_tests"):
        conftest.pytest_itemcollected(item)


def test_pytest_itemcollected_allows_tagged_e2e_test():
    item = _fake_item("test_smoke.py")

    conftest.pytest_itemcollected(item)


def test_function_scoped_registry_collects_report_before_cleanup():
    events = []
    mock_harness = MagicMock()
    mock_registry = MagicMock()
    mock_registry.instance = SimpleNamespace(id="reg-1")
    mock_registry.cleanup.side_effect = lambda: events.append("cleanup")

    def fake_report(h, instance_id):
        events.append(("report", h, instance_id))

    with (
        patch.object(conftest, "Registry", return_value=mock_registry) as mock_cls,
        patch.object(conftest, "_generate_inspection_report", side_effect=fake_report),
        patch.object(config, "SKIP_CLEANUP", False),
        patch.object(config, "INSPECTION_REPORTS_DIR", "/tmp/reports"),
    ):
        gen = conftest.function_scoped_registry.__wrapped__(mock_harness)
        yielded = next(gen)
        assert yielded is mock_registry
        with pytest.raises(StopIteration):
            next(gen)

    mock_cls.assert_called_once_with(mock_harness, proxy=False)
    assert events == [("report", mock_harness, "reg-1"), "cleanup"]


def test_function_scoped_registry_honors_skip_cleanup():
    mock_harness = MagicMock()
    mock_registry = MagicMock()
    mock_registry.instance = SimpleNamespace(id="reg-1")

    with (
        patch.object(conftest, "Registry", return_value=mock_registry),
        patch.object(conftest, "_generate_inspection_report") as mock_report,
        patch.object(config, "SKIP_CLEANUP", True),
        patch.object(config, "INSPECTION_REPORTS_DIR", "/tmp/reports"),
    ):
        gen = conftest.function_scoped_registry.__wrapped__(mock_harness)
        next(gen)
        with pytest.raises(StopIteration):
            next(gen)

    mock_report.assert_not_called()
    mock_registry.cleanup.assert_not_called()


def test_function_scoped_registry_cleans_up_when_report_raises():
    mock_harness = MagicMock()
    mock_registry = MagicMock()
    mock_registry.instance = SimpleNamespace(id="reg-1")

    with (
        patch.object(conftest, "Registry", return_value=mock_registry),
        patch.object(
            conftest, "_generate_inspection_report", side_effect=OSError("disk full")
        ),
        patch.object(config, "SKIP_CLEANUP", False),
        patch.object(config, "INSPECTION_REPORTS_DIR", "/tmp/reports"),
    ):
        gen = conftest.function_scoped_registry.__wrapped__(mock_harness)
        next(gen)
        with pytest.raises(OSError, match="disk full"):
            next(gen)

    mock_registry.cleanup.assert_called_once()


def test_function_scoped_registry_skips_report_when_dir_unset():
    mock_harness = MagicMock()
    mock_registry = MagicMock()
    mock_registry.instance = SimpleNamespace(id="reg-1")

    with (
        patch.object(conftest, "Registry", return_value=mock_registry),
        patch.object(conftest, "_generate_inspection_report") as mock_report,
        patch.object(config, "SKIP_CLEANUP", False),
        patch.object(config, "INSPECTION_REPORTS_DIR", None),
    ):
        gen = conftest.function_scoped_registry.__wrapped__(mock_harness)
        next(gen)
        with pytest.raises(StopIteration):
            next(gen)

    mock_report.assert_not_called()
    mock_registry.cleanup.assert_called_once()


def _drive_instances_fixture(
    mock_harness: MagicMock,
    mock_request: MagicMock,
    *,
    node_count: int = 1,
    no_setup: bool = False,
    disable_k8s_bootstrapping: bool = True,
    containerd_cfgdir: str = "/etc/containerd",
):
    gen = conftest.instances.__wrapped__(
        h=mock_harness,
        node_count=node_count,
        disable_k8s_bootstrapping=disable_k8s_bootstrapping,
        required_ports=[],
        no_setup=no_setup,
        containerd_cfgdir=containerd_cfgdir,
        bootstrap_config=None,
        request=mock_request,
        network_type="IPv4",
    )
    yielded = next(gen)
    with pytest.raises(StopIteration):
        next(gen)
    return yielded


def test_instances_skips_session_registry_when_no_setup():
    mock_harness = MagicMock()
    mock_instance = MagicMock(id="node-1")
    mock_harness.new_instance.return_value = mock_instance
    mock_harness.instances = {"node-1"}
    mock_request = MagicMock()

    with (
        patch.object(config, "USE_LOCAL_MIRROR", True),
        patch.object(config, "SKIP_CLEANUP", True),
        patch.object(conftest.util, "preload_snaps"),
        patch.object(conftest.util, "ensure_fips_instance"),
    ):
        _drive_instances_fixture(mock_harness, mock_request, no_setup=True)

    mock_request.getfixturevalue.assert_not_called()


def test_instances_skips_session_registry_when_mirror_disabled():
    mock_harness = MagicMock()
    mock_instance = MagicMock(id="node-1")
    mock_harness.new_instance.return_value = mock_instance
    mock_harness.instances = {"node-1"}
    mock_request = MagicMock()

    with (
        patch.object(config, "USE_LOCAL_MIRROR", False),
        patch.object(config, "SKIP_CLEANUP", True),
        patch.object(conftest.util, "preload_snaps"),
        patch.object(conftest.util, "ensure_fips_instance"),
        patch.object(conftest.util, "setup_k8s_snap"),
        patch.object(conftest.util, "setup_core_dumps"),
    ):
        _drive_instances_fixture(mock_harness, mock_request, no_setup=False)

    mock_request.getfixturevalue.assert_not_called()


def test_instances_resolves_session_registry_once_before_creating_nodes():
    events = []
    nodes = [MagicMock(id="node-1"), MagicMock(id="node-2")]
    mock_harness = MagicMock()
    mock_harness.instances = {"node-1", "node-2"}

    def fake_new_instance(**_kwargs):
        inst = nodes[len([e for e in events if e[0] == "new_instance"])]
        events.append(("new_instance", inst.id))
        return inst

    mock_harness.new_instance.side_effect = fake_new_instance
    mock_registry = MagicMock()
    mock_registry.apply_configuration.side_effect = lambda inst, cfgdir: events.append(
        ("apply", inst.id, cfgdir)
    )
    mock_request = MagicMock()

    def fake_getfixturevalue(name):
        events.append(("getfixturevalue", name))
        return mock_registry

    mock_request.getfixturevalue.side_effect = fake_getfixturevalue

    with (
        patch.object(config, "USE_LOCAL_MIRROR", True),
        patch.object(config, "SKIP_CLEANUP", True),
        patch.object(conftest.util, "preload_snaps"),
        patch.object(conftest.util, "ensure_fips_instance"),
        patch.object(conftest.util, "setup_k8s_snap"),
        patch.object(conftest.util, "setup_core_dumps"),
    ):
        _drive_instances_fixture(
            mock_harness,
            mock_request,
            node_count=2,
            no_setup=False,
            containerd_cfgdir="/custom/containerd",
        )

    assert events == [
        ("getfixturevalue", "registry"),
        ("new_instance", "node-1"),
        ("apply", "node-1", "/custom/containerd"),
        ("new_instance", "node-2"),
        ("apply", "node-2", "/custom/containerd"),
    ]
