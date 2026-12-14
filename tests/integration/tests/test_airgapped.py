#
# Copyright 2025 Canonical, Ltd.
#
import time
from typing import List

import pytest
from test_util import config, harness
from test_util import registry as reg
from test_util import tags, util


def setup_proxy(proxy: harness.Instance):
    """Installs and configures Squid proxy on the given instance."""
    util.stubbornly(retries=5, delay_s=10).on(proxy).exec(
        "apt update".split(), timeout=60 * 5
    )
    util.stubbornly(retries=5, delay_s=10).on(proxy).exec(
        "apt install squid --yes".split(), timeout=60 * 5
    )
    proxy.exec("echo 'http_access allow all' >> /etc/squid/conf.d/allow.conf".split())
    time.sleep(1)
    proxy.exec("systemctl restart squid.service".split())


def configure_proxy_env(
    instance: harness.Instance, proxy_ip: str, extra_no_proxy: str = ""
):
    """Sets proxy environment variables on the instance."""
    no_proxy = (
        f"localhost,127.0.0.1,{extra_no_proxy}"
        if extra_no_proxy
        else "localhost,127.0.0.1"
    )
    proxy_settings = f"""
http_proxy="http://{proxy_ip}:3128"
https_proxy="http://{proxy_ip}:3128"
no_proxy="{no_proxy}"
HTTP_PROXY="http://{proxy_ip}:3128"
HTTPS_PROXY="http://{proxy_ip}:3128"
NO_PROXY="{no_proxy}"
"""
    instance.exec("tee /etc/environment".split(), input=proxy_settings.encode())


def restrict_network(instance: harness.Instance, allow_ports: List[int] = []):
    """Blocks all outgoing traffic except for allowed ports."""
    instance.exec("iptables -A OUTPUT -p tcp --dport 443 -j REJECT".split())
    instance.exec("iptables -A OUTPUT -p tcp --dport 80 -j REJECT".split())
    for port in allow_ports:
        instance.exec(f"iptables -A OUTPUT -p tcp --dport {port} -j ACCEPT".split())
    instance.exec(
        "iptables -A OUTPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT".split()
    )


def setup_containerd_proxy(instance: harness.Instance, proxy_ip: str):
    """Configures containerd to use the proxy."""
    config = f"""
[Service]
Environment="HTTPS_PROXY=http://{proxy_ip}:3128"
Environment="HTTP_PROXY=http://{proxy_ip}:3128"
Environment="NO_PROXY=10.1.0.0/16,10.152.183.0/24,192.168.0.0/16,127.0.0.1,172.16.0.0/12"
"""
    instance.exec("mkdir -p /etc/systemd/system/snap.k8s.containerd.service.d/".split())
    instance.exec(
        "tee /etc/systemd/system/snap.k8s.containerd.service.d/http-proxy.conf".split(),
        input=config.encode(),
    )


@pytest.mark.node_count(2)
@pytest.mark.no_setup()
@pytest.mark.tags(tags.NIGHTLY, tags.PROMOTE_STABLE)
@pytest.mark.skipif(
    config.SUBSTRATE == "multipass", reason="runner size too small on multipass"
)
def test_airgapped_with_proxy(instances: List[harness.Instance]):
    proxy, instance = instances
    proxy_ip = util.get_default_ip(proxy)
    instance_ip = util.get_default_ip(instance)

    setup_proxy(proxy)
    configure_proxy_env(instance, proxy_ip, instance_ip)
    restrict_network(instance, allow_ports=[3128])

    # Verify connectivity without the proxy is blocked.
    assert (
        instance.exec(
            ["curl", "-I", "-4", "--noproxy", "*", "https://www.google.com"],
            check=False,
            capture_output=True,
        ).returncode
        == 7
    )

    # Export the proxy settings and verify connectivity through proxy.
    # This is required because the proxy settings are not available to the Python
    # subprocess shell that runs the connectivity test.
    instance.exec(
        [
            "export",
            "$(cat /etc/environment | xargs)",
            "&&",
            "curl",
            "-I",
            "-4",
            "https://www.google.com",
        ]
    )

    # Install and configure Kubernetes snap
    util.setup_k8s_snap(instance)
    setup_containerd_proxy(instance, proxy_ip)
    instance.exec("sudo k8s bootstrap".split())
    util.wait_until_k8s_ready(instance, [instance])


@pytest.mark.node_count(2)
@pytest.mark.no_setup()
@pytest.mark.tags(tags.NIGHTLY, tags.PROMOTE_STABLE)
@pytest.mark.skipif(
    config.SUBSTRATE == "multipass", reason="runner size too small on multipass"
)
def test_airgapped_with_image_mirror(
    h: harness.Harness,
    instances: List[harness.Instance],
    function_scoped_registry: reg.Registry,
):
    proxy, instance = instances
    proxy_ip = util.get_default_ip(proxy)
    registry = function_scoped_registry
    registry_ip = util.get_default_ip(registry.instance)

    setup_proxy(proxy)
    configure_proxy_env(registry.instance, proxy_ip, registry_ip)
    restrict_network(registry.instance, allow_ports=[3128])

    # Verify connectivity without the proxy is blocked.
    assert (
        registry.exec(
            ["curl", "-I", "-4", "--noproxy", "*", "https://www.google.com"],
            check=False,
            capture_output=True,
        ).returncode
        == 7
    )
    # Verify connectivity through the proxy.
    registry.exec(
        [
            "export",
            "$(cat /etc/environment | xargs)",
            "&&",
            "curl",
            "-I",
            "-4",
            "https://www.google.com",
        ]
    )

    setup_containerd_proxy(registry.instance, proxy_ip)
    registry.exec("sudo k8s bootstrap".split())

    # Mirror images into the standalone local registry.
    out = registry.exec(["k8s", "list-images"], capture_output=True, text=True)
    images = out.stdout.splitlines()
    platform = f"linux/{registry.instance.arch}"
    mirror_ports = {mirror.name: mirror.port for mirror in registry.mirrors}
    proxy_url = f"http://{proxy_ip}:3128"
    no_proxy = f"localhost,127.0.0.1,{registry_ip}"
    proxy_env = [
        "env",
        f"http_proxy={proxy_url}",
        f"https_proxy={proxy_url}",
        f"HTTP_PROXY={proxy_url}",
        f"HTTPS_PROXY={proxy_url}",
        f"no_proxy={no_proxy}",
        f"NO_PROXY={no_proxy}",
    ]
    no_proxy_env = [
        "env",
        "-u",
        "http_proxy",
        "-u",
        "https_proxy",
        "-u",
        "HTTP_PROXY",
        "-u",
        "HTTPS_PROXY",
    ]

    for image in (line.strip() for line in images if line.strip()):
        assert "/" in image, f"Image {image!r} is missing a registry host prefix"
        host, link = image.split("/", 1)
        assert (
            host in mirror_ports
        ), f"No local mirror configured for image registry {host!r} ({image})"
        tag = f"{registry_ip}:{mirror_ports[host]}/{link}"
        util.stubbornly(retries=5, delay_s=10).on(registry.instance).exec(
            [
                *proxy_env,
                "/snap/k8s/current/bin/ctr",
                "images",
                "pull",
                "--platform",
                platform,
                image,
            ],
            timeout=300,
        )
        registry.exec(
            ["/snap/k8s/current/bin/ctr", "images", "tag", "--force", image, tag],
            capture_output=True,
        )
        # Push only the selected platform manifest rather than an incomplete index.
        util.stubbornly(retries=3, delay_s=5).on(registry.instance).exec(
            [
                *no_proxy_env,
                "/snap/k8s/current/bin/ctr",
                "images",
                "push",
                "--local",
                "--plain-http",
                "--platform",
                platform,
                tag,
            ],
            timeout=300,
        )

    # Simulate airgap by cutting off proxy
    registry.exec("iptables -D OUTPUT -p tcp --dport 3128 -j ACCEPT".split())
    registry.exec("iptables -A OUTPUT -p tcp --dport 3128 -j REJECT".split())
    assert (
        registry.exec(
            "curl -I -4 https://www.google.com".split(),
            check=False,
            capture_output=True,
        ).returncode
        == 7
    )

    restrict_network(instance, allow_ports=list(mirror_ports.values()))
    util.setup_k8s_snap(instance)
    registry.apply_configuration(instance)
    instance.exec("sudo k8s bootstrap".split())
    util.wait_until_k8s_ready(instance, [instance])
