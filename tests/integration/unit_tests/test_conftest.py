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
