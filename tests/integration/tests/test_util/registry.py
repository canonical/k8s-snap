#
# Copyright 2025 Canonical, Ltd.
#
import logging
import os
import subprocess
from pathlib import Path
from string import Template
from typing import List, Optional

from test_util import config, harness, util

LOG = logging.getLogger(__name__)


class Mirror:
    def __init__(
        self,
        name: str,
        port: int,
        remote: Optional[str] = None,
        username: Optional[str] = None,
        password: Optional[str] = None,
    ):
        """
        Initialize the Mirror object.

        Args:
            name (str): The name of the mirror.
            port (int): The port of the mirror.
            remote (str, optional): The remote URL of the upstream registry.
                When omitted, the registry runs in standalone writable mode.
            username (str, optional): Authentication username.
            password (str, optional): Authentication password.
        """
        self.name = name
        self.port = port
        self.remote = remote
        self.username = username
        self.password = password


class Registry:

    def __init__(self, h: harness.Harness, proxy: bool = True):
        """
        Initialize the Registry object.

        Args:
            h (Harness): The test harness object.
            proxy (bool): Configure mirrors as pull-through proxy caches when
                True, or standalone writable registries when False.
        """
        self.registry_url = config.REGISTRY_URL
        self.registry_version = config.REGISTRY_VERSION
        self.harness: harness.Harness = h
        self.proxy = proxy
        self._mirrors: List[Mirror] = self.get_configured_mirrors()
        self.instance: Optional[harness.Instance] = self.harness.new_instance(
            name_suffix="-registry"
        )

        try:
            arch = self.instance.arch
            tarball = f"registry_{self.registry_version[1:]}_linux_{arch}.tar.gz"
            archive_path = f"/tmp/registry_{self.registry_version}_linux_{arch}.tar.gz"
            util.stubbornly(retries=5, delay_s=10).on(self.instance).exec(
                [
                    "curl",
                    "-L",
                    "--fail",
                    f"{self.registry_url}/{self.registry_version}/{tarball}",
                    "-o",
                    archive_path,
                ]
            )

            self.instance.exec(
                [
                    "tar",
                    "xzvf",
                    archive_path,
                    "-C",
                    "/bin/",
                    "registry",
                ],
            )

            self._ip = util.get_default_ip(self.instance)

            self.add_mirrors()

            # Setup the k8s snap on the instance.
            # Default to latest/edge/classic channel as this version is only needed to collect logs.
            # This would fail if the `TEST_SNAP` environment variable is not set which however has
            # valid use cases, e.g. in the promotion scenarios.
            util.preload_snaps(self.instance)
            util.setup_k8s_snap(
                self.instance, Path("/"), config.SNAP or "latest/edge/classic"
            )
        except Exception:
            self.cleanup()
            raise

    def get_configured_mirrors(self) -> List[Mirror]:
        mirrors: List[Mirror] = []
        required_fields = ["name", "port", "remote"] if self.proxy else ["name", "port"]
        for mirror_dict in config.MIRROR_LIST:
            for field in required_fields:
                if not mirror_dict.get(field):
                    raise Exception(
                        f"Invalid 'TEST_MIRROR_LIST' configuration. Missing field: {field}"
                    )

            mirror = Mirror(
                mirror_dict["name"],
                mirror_dict["port"],
                mirror_dict["remote"] if self.proxy else None,
                mirror_dict.get("username") if self.proxy else None,
                mirror_dict.get("password") if self.proxy else None,
            )
            mirrors.append(mirror)
        return mirrors

    def add_mirrors(self):
        for mirror in self._mirrors:
            self.add_mirror(mirror)

    def add_mirror(self, mirror: Mirror):
        substitutes = {
            "NAME": mirror.name,
            "PORT": mirror.port,
        }

        self.instance.exec(["mkdir", "-p", "/etc/distribution"])
        self.instance.exec(["mkdir", "-p", f"/var/lib/registry/{mirror.name}"])

        with open(
            config.REGISTRY_DIR / "registry-config.yaml", "r"
        ) as registry_template:
            config_content = Template(registry_template.read()).substitute(substitutes)
            if mirror.remote:
                config_content += (
                    f"proxy:\n"
                    f"  remoteurl: {mirror.remote}\n"
                    f"  username: {mirror.username or ''}\n"
                    f"  password: {mirror.password or ''}\n"
                )
            self.instance.exec(
                ["dd", f"of=/etc/distribution/{mirror.name}.yaml"],
                sensitive_kwargs=True,
                input=str.encode(config_content),
            )

        with open(config.REGISTRY_DIR / "registry.service", "r") as registry_template:
            src = Template(registry_template.read())
            self.instance.exec(
                ["dd", f"of=/etc/systemd/system/registry-{mirror.name}.service"],
                sensitive_kwargs=True,
                input=str.encode(src.substitute(substitutes)),
            )

        self.instance.exec(["systemctl", "daemon-reload"])
        self.instance.exec(["systemctl", "enable", f"registry-{mirror.name}.service"])
        self.instance.exec(["systemctl", "start", f"registry-{mirror.name}.service"])

    @property
    def mirrors(self) -> List[Mirror]:
        """
        Get the list of mirrors in the registry.

        Returns:
            List[Mirror]: The list of mirrors.
        """
        return self._mirrors

    @property
    def ip(self) -> str:
        """
        Get the IP address of the registry.

        Returns:
            str: The IP address of the registry.
        """
        return self._ip

    def exec(self, command: List[str], **kwargs) -> subprocess.CompletedProcess:
        """
        Execute a command on the registry instance.

        Args:
            command (List[str]): The command to execute
            **kwargs: Additional keyword arguments to pass to the exec
        """
        return self.instance.exec(command, **kwargs)

    # Configure the specified instance to use this registry mirror.
    def apply_configuration(self, instance, containerd_basedir="/etc/containerd"):
        for mirror in self.mirrors:
            substitutes = {
                "IP": self.ip,
                "PORT": mirror.port,
            }

            mirror_dir = os.path.join(containerd_basedir, "hosts.d", mirror.name)
            instance.exec(["mkdir", "-p", mirror_dir])

            with open(config.REGISTRY_DIR / "hosts.toml", "r") as registry_template:
                src = Template(registry_template.read())
                instance.exec(
                    [
                        "dd",
                        f"of={mirror_dir}/hosts.toml",
                    ],
                    input=str.encode(src.substitute(substitutes)),
                )

    def cleanup(self):
        if self.instance:
            LOG.info("Cleaning up registry instance: %s", self.instance.id)
            self.harness.delete_instance(self.instance.id)
            self.instance = None
        else:
            LOG.info("Registry instance already cleaned up.")
