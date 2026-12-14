#
# Copyright 2026 Canonical, Ltd.
#
from unittest.mock import MagicMock, patch

import pytest
import yaml
from test_util import config
from test_util.registry import Registry


def _written_registry_configs(mock_instance: MagicMock) -> dict:
    configs = {}
    for call in mock_instance.exec.call_args_list:
        cmd = call.args[0]
        if (
            len(cmd) == 2
            and cmd[0] == "dd"
            and cmd[1].startswith("of=/etc/distribution/")
        ):
            name = cmd[1].removeprefix("of=/etc/distribution/").removesuffix(".yaml")
            configs[name] = yaml.safe_load(call.kwargs["input"].decode())
    return configs


def _make_harness() -> tuple[MagicMock, MagicMock]:
    mock_instance = MagicMock()
    mock_instance.arch = "amd64"
    mock_instance.id = "k8s-integration-1-abc123-registry"
    mock_harness = MagicMock()
    mock_harness.new_instance.return_value = mock_instance
    return mock_harness, mock_instance


@patch("test_util.registry.util.setup_k8s_snap")
@patch("test_util.registry.util.preload_snaps")
@patch("test_util.registry.util.get_default_ip", return_value="10.0.0.2")
@patch("test_util.registry.util.stubbornly")
def test_registry_proxy_mode_writes_proxy_section(
    _mock_stubbornly, _mock_ip, _mock_preload, _mock_setup
):
    mock_harness, mock_instance = _make_harness()
    mirrors = [
        {
            "name": "ghcr.io",
            "port": 5000,
            "remote": "https://ghcr.io",
            "username": "bot",
            "password": "secret",
        },
        {"name": "docker.io", "port": 5001, "remote": "https://registry-1.docker.io"},
    ]

    with patch.object(config, "MIRROR_LIST", mirrors):
        Registry(mock_harness)

    configs = _written_registry_configs(mock_instance)
    assert set(configs) == {"ghcr.io", "docker.io"}
    assert configs["ghcr.io"]["proxy"] == {
        "remoteurl": "https://ghcr.io",
        "username": "bot",
        "password": "secret",
    }
    assert configs["docker.io"]["proxy"] == {
        "remoteurl": "https://registry-1.docker.io",
        "username": None,
        "password": None,
    }


@patch("test_util.registry.util.setup_k8s_snap")
@patch("test_util.registry.util.preload_snaps")
@patch("test_util.registry.util.get_default_ip", return_value="10.0.0.2")
@patch("test_util.registry.util.stubbornly")
def test_registry_standalone_mode_omits_proxy_section(
    _mock_stubbornly, _mock_ip, _mock_preload, _mock_setup
):
    mock_harness, mock_instance = _make_harness()
    mirrors = [
        {
            "name": "ghcr.io",
            "port": 5000,
            "remote": "https://ghcr.io",
            "username": "bot",
            "password": "secret",
        },
        {"name": "custom.local", "port": 5002},
    ]

    with patch.object(config, "MIRROR_LIST", mirrors):
        reg = Registry(mock_harness, proxy=False)

    assert all(m.remote is None for m in reg.mirrors)
    configs = _written_registry_configs(mock_instance)
    assert set(configs) == {"ghcr.io", "custom.local"}
    for cfg in configs.values():
        assert "proxy" not in cfg
        assert cfg["http"]["addr"].startswith(":")


@patch("test_util.registry.util.setup_k8s_snap")
@patch("test_util.registry.util.preload_snaps")
@patch("test_util.registry.util.get_default_ip", return_value="10.0.0.2")
@patch("test_util.registry.util.stubbornly")
def test_registry_proxy_mode_requires_remote_field(
    _mock_stubbornly, _mock_ip, _mock_preload, _mock_setup
):
    mock_harness, _ = _make_harness()
    with (
        patch.object(config, "MIRROR_LIST", [{"name": "ghcr.io", "port": 5000}]),
        pytest.raises(Exception, match="Missing field: remote"),
    ):
        Registry(mock_harness, proxy=True)


@patch("test_util.registry.util.setup_k8s_snap")
@patch("test_util.registry.util.preload_snaps")
@patch("test_util.registry.util.get_default_ip", return_value="10.0.0.2")
@patch("test_util.registry.util.stubbornly")
def test_registry_proxy_mode_rejects_empty_remote_field(
    _mock_stubbornly, _mock_ip, _mock_preload, _mock_setup
):
    mock_harness, _ = _make_harness()
    with (
        patch.object(
            config, "MIRROR_LIST", [{"name": "ghcr.io", "port": 5000, "remote": ""}]
        ),
        pytest.raises(Exception, match="Missing field: remote"),
    ):
        Registry(mock_harness, proxy=True)


@patch("test_util.registry.util.stubbornly")
def test_registry_cleans_up_instance_on_init_failure(mock_stubbornly):
    mock_harness, mock_instance = _make_harness()
    mock_stubbornly.return_value.on.return_value.exec.side_effect = RuntimeError(
        "download failed"
    )
    mirrors = [{"name": "ghcr.io", "port": 5000, "remote": "https://ghcr.io"}]

    with (
        patch.object(config, "MIRROR_LIST", mirrors),
        pytest.raises(RuntimeError, match="download failed"),
    ):
        Registry(mock_harness, proxy=False)

    mock_harness.delete_instance.assert_called_once_with(mock_instance.id)
