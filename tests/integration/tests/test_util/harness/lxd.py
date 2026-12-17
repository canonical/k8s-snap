#
# Copyright 2026 Canonical, Ltd.
#
import logging
import os
import shlex
import subprocess
from pathlib import Path
from typing import List
from urllib.parse import quote

from test_util import config
from test_util.harness import Harness, HarnessError, Instance
from test_util.util import run, stubbornly

LOG = logging.getLogger(__name__)


class LXDHarness(Harness):
    """A Harness that creates an LXD container for each instance."""

    name = "lxd"

    def next_id(self) -> int:
        self._next_id += 1
        return self._next_id

    def __init__(self):
        super(LXDHarness, self).__init__()

        self._next_id = 0

        self.profile = config.LXD_PROFILE_NAME
        self.dualstack_profile = None
        self.sideload_images_dir = config.LXD_SIDELOAD_IMAGES_DIR
        self.image = config.LXD_IMAGE
        self.instances = set()

        self._configure_profile(self.profile, config.LXD_PROFILE)

        self.fan_profile = config.LXD_FAN_PROFILE_NAME
        self._configure_profile(self.fan_profile, config.LXD_FAN_PROFILE)

        self._configure_network(
            config.LXD_DUALSTACK_NETWORK,
            "ipv4.address=auto",
            "ipv6.address=auto",
            "ipv4.nat=true",
            "ipv6.nat=true",
        )
        self.dualstack_profile = config.LXD_DUALSTACK_PROFILE_NAME
        self._configure_profile(
            self.dualstack_profile,
            config.LXD_DUALSTACK_PROFILE.replace(
                "LXD_DUALSTACK_NETWORK", config.LXD_DUALSTACK_NETWORK
            ),
        )

        self._configure_network(
            config.LXD_IPV6_NETWORK,
            "ipv4.address=none",
            "ipv6.address=auto",
            "ipv4.nat=false",
            "ipv6.nat=true",
        )
        self.ipv6_profile = config.LXD_IPV6_PROFILE_NAME
        self._configure_profile(
            self.ipv6_profile,
            config.LXD_IPV6_PROFILE.replace(
                "LXD_IPV6_NETWORK", config.LXD_IPV6_NETWORK
            ),
        )

        self._configure_network(
            config.LXD_JUMBO_NETWORK,
            "ipv4.address=auto",
            "ipv6.address=auto",
            "ipv4.nat=true",
            "ipv6.nat=true",
            "bridge.mtu=9000",
        )
        self.jumbo_profile = config.LXD_JUMBO_PROFILE_NAME
        self._configure_profile(
            self.jumbo_profile,
            config.LXD_JUMBO_PROFILE.replace(
                "LXD_JUMBO_NETWORK", config.LXD_JUMBO_NETWORK
            ),
        )

        self._configure_network(
            config.LXD_DUAL_NIC_NETWORK,
            "ipv4.address=auto",
            "ipv4.nat=true",
        )
        self.dual_nic_profile = config.LXD_DUAL_NIC_PROFILE_NAME
        self._configure_profile(
            self.dual_nic_profile,
            config.LXD_DUAL_NIC_PROFILE.replace(
                "LXD_DUAL_NIC_NETWORK", config.LXD_DUAL_NIC_NETWORK
            ),
        )

        self.image = self._localize_image(self.image)
        LOG.debug(
            "Configured LXD substrate (profile %s, image %s)", self.profile, self.image
        )

    def new_instance(
        self, network_type: str = "IPv4", name_suffix: str = ""
    ) -> Instance:
        instance_id = (
            f"k8s-integration-{self.next_id()}-{os.urandom(3).hex()}{name_suffix}"
        )

        LOG.debug("Creating instance %s with image %s", instance_id, self.image)
        launch_lxd_command = [
            "lxc",
            "launch",
            self.image,
            instance_id,
            "-p",
            "default",
            "-p",
            self.profile,
        ]

        valid_types = ["ipv4", "dualstack", "ipv6", "jumbo", "dualnic", "fan"]
        if network_type.lower() not in valid_types:
            raise HarnessError(
                f"unknown network type {network_type}, need to be one of {', '.join(valid_types)}"
            )

        if network_type.lower() == "dualstack":
            if not self.dualstack_profile:
                raise ValueError(
                    "LXD `dualstack_profile` must be set for network_type=dualstack"
                )
            launch_lxd_command.extend(["-p", self.dualstack_profile])

        if network_type.lower() == "ipv6":
            launch_lxd_command.extend(["-p", self.ipv6_profile])

        if network_type.lower() == "jumbo":
            launch_lxd_command.extend(["-p", self.jumbo_profile])

        if network_type.lower() == "dualnic":
            launch_lxd_command.extend(["-p", self.dual_nic_profile])

        if network_type.lower() == "fan":
            launch_lxd_command.extend(["-p", self.fan_profile])

        try:
            self._launch_instance(instance_id, launch_lxd_command)
            self.instances.add(instance_id)

            if self.sideload_images_dir:
                stubbornly(retries=3, delay_s=1).exec(
                    [
                        "lxc",
                        "config",
                        "device",
                        "add",
                        instance_id,
                        "k8s-e2e-images",
                        "disk",
                        f"source={self.sideload_images_dir}",
                        "path=/mnt/images",
                        "readonly=true",
                    ]
                )

                self.exec(
                    instance_id,
                    ["mkdir", "-p", "/var/snap/k8s/common"],
                )
                self.exec(
                    instance_id,
                    ["cp", "-rv", "/mnt/images", "/var/snap/k8s/common/images"],
                )
        except subprocess.CalledProcessError as e:
            raise HarnessError(f"Failed to create LXD container {instance_id}") from e

        instance = Instance(self, instance_id)
        stubbornly(retries=3, delay_s=5).on(instance).exec(
            ["snap", "wait", "system", "seed.loaded"]
        )
        return instance

    def _launch_instance(self, instance_id: str, launch_lxd_command: list) -> None:
        cleanup_failed = False

        def _cleanup_before_retry(retry_state) -> None:
            nonlocal cleanup_failed
            if retry_state.attempt_number > 1:
                try:
                    self._delete_instance_if_exists(instance_id)
                except Exception:
                    cleanup_failed = True
                    raise

        try:
            stubbornly(
                retries=3,
                delay_s=1,
                reraise=True,
                before=_cleanup_before_retry,
            ).exec(launch_lxd_command, timeout=600)
        except Exception:
            if not cleanup_failed:
                try:
                    self._delete_instance_if_exists(instance_id)
                except Exception:
                    LOG.warning(
                        "Failed to clean up partial LXD container %s.", instance_id
                    )
            raise

    def _localize_image(self, image: str) -> str:
        """Copy a remote image into the local store and return the local reference.

        Resolving a remote alias at launch time fetches the image stream from
        cloud-images.ubuntu.com on every launch, so a runner with flaky DNS
        kills the whole session. Pre-pulling the image once makes every launch
        talk only to the local LXD store.
        """
        if ":" not in image or image.startswith("local:"):
            return image
        remote, _, alias = image.partition(":")
        # Namespace the alias by source remote so ubuntu:26.04 and
        # ubuntu-daily:26.04 never share one local image.
        local_alias = f"{remote}-{alias}"
        if self._local_image_alias_exists(local_alias):
            LOG.debug("Reusing local image %s for %s", local_alias, image)
            return f"local:{local_alias}"
        stubbornly(retries=5, delay_s=10, reraise=True).exec(
            ["lxc", "image", "copy", image, "local:", "--alias", local_alias],
            timeout=600,
        )
        return f"local:{local_alias}"

    def _local_image_alias_exists(self, alias: str) -> bool:
        """Check the local image store for an image with this alias."""
        # Any query failure counts as absent; a broken daemon aborts init
        # earlier, during profile setup on the same daemon.
        try:
            run(
                ["lxc", "query", f"/1.0/images/aliases/{quote(alias, safe='')}"],
                capture_output=True,
                timeout=60,
            )
        except subprocess.CalledProcessError:
            LOG.debug("No local image for alias %s yet", alias)
            return False
        return True

    def _delete_instance_if_exists(self, instance_id: str) -> None:
        try:
            run(
                ["lxc", "rm", instance_id, "--force"],
                capture_output=True,
                text=True,
                timeout=60 * 5,
            )
        except subprocess.CalledProcessError as e:
            stderr = (
                e.stderr.decode(errors="replace")
                if isinstance(e.stderr, bytes)
                else (e.stderr or "")
            )
            stdout = (
                e.stdout.decode(errors="replace")
                if isinstance(e.stdout, bytes)
                else (e.stdout or "")
            )
            if "not found" not in f"{stderr}\n{stdout}".lower():
                raise

    def _configure_profile(self, profile_name: str, profile_config: str):
        LOG.debug("Checking for LXD profile %s", profile_name)
        try:
            run(["lxc", "profile", "show", profile_name])
        except subprocess.CalledProcessError:
            try:
                LOG.debug("Creating LXD profile %s", profile_name)
                run(["lxc", "profile", "create", profile_name])

            except subprocess.CalledProcessError as e:
                raise HarnessError(
                    f"Failed to create LXD profile {profile_name}"
                ) from e

        try:
            LOG.debug("Configuring LXD profile %s", profile_name)
            run(
                ["lxc", "profile", "edit", profile_name],
                input=profile_config.encode(),
            )
        except subprocess.CalledProcessError as e:
            raise HarnessError(f"Failed to configure LXD profile {profile_name}") from e

    def _configure_network(self, network_name: str, *network_args: str):
        LOG.debug("Checking for LXD network %s", network_name)
        try:
            run(["lxc", "network", "show", network_name])
        except subprocess.CalledProcessError:
            try:
                LOG.debug("Creating LXD network %s", network_name)
                run(["lxc", "network", "create", network_name, *network_args])

            except subprocess.CalledProcessError as e:
                raise HarnessError(
                    f"Failed to create LXD network {network_name}"
                ) from e

    def send_file(self, instance_id: str, source: str, destination: str):
        if instance_id not in self.instances:
            raise HarnessError(f"unknown instance {instance_id}")

        if not Path(destination).is_absolute():
            raise HarnessError(f"path {destination} must be absolute")

        LOG.debug(
            "Copying file %s to instance %s at %s", source, instance_id, destination
        )
        try:
            self.exec(
                instance_id,
                ["mkdir", "-m=0777", "-p", Path(destination).parent.as_posix()],
                capture_output=True,
            )
            stubbornly(retries=3, delay_s=2).exec(
                ["lxc", "file", "push", source, f"{instance_id}{destination}"],
                capture_output=True,
            )
        except subprocess.CalledProcessError as e:
            LOG.error("command {e.cmd} failed")
            LOG.error(f"  {e.returncode=}")
            LOG.error(f"  {e.stdout.decode()=}")
            LOG.error(f"  {e.stderr.decode()=}")
            raise HarnessError("failed to push file") from e

    def pull_file(self, instance_id: str, source: str, destination: str):
        if instance_id not in self.instances:
            raise HarnessError(f"unknown instance {instance_id}")

        if not Path(source).is_absolute():
            raise HarnessError(f"path {source} must be absolute")

        LOG.debug(
            "Copying file %s from instance %s to %s", source, instance_id, destination
        )
        try:
            run(
                ["lxc", "file", "pull", f"{instance_id}{source}", destination],
                stdout=subprocess.DEVNULL,
            )
        except subprocess.CalledProcessError as e:
            raise HarnessError("lxc file pull command failed") from e

    def exec(self, instance_id: str, command: list, **kwargs):
        if instance_id not in self.instances:
            raise HarnessError(f"unknown instance {instance_id}")

        LOG.debug("Execute command %s in instance %s", command, instance_id)

        if ">" in " ".join(command) or "&&" in " ".join(command):
            command_str = " ".join(command)
        else:
            command_str = shlex.join(command)

        return run(
            ["lxc", "exec", instance_id, "--", "bash", "-c", command_str],
            **kwargs,
        )

    def restart_instance(self, instance_id):
        if instance_id not in self.instances:
            raise HarnessError(f"unknown instance {instance_id}")

        try:
            run(["lxc", "restart", instance_id, "--force"], timeout=60 * 5)
        except subprocess.CalledProcessError as e:
            raise HarnessError(f"failed to restart instance {instance_id}") from e

    def open_ports(self, instance_id: str, ports: List[int]):
        # Note(Ben): We don't use a firewall in LXD containers, so this is a no-op for now.
        pass

    def delete_instance(self, instance_id: str):
        if instance_id not in self.instances:
            raise HarnessError(f"unknown instance {instance_id}")

        try:
            # There are cases where the instance is not deleted properly and this command is stuck.
            # A timeout prevents this.
            # TODO(ben): This is a workaround for an issue that arises because of our use of
            # privileged containers. We eventually move away from this (not supported >24.10)
            # which should also fix this issue and make this timeout unnecessary.
            run(["lxc", "rm", instance_id, "--force"], timeout=60 * 5)
        except subprocess.CalledProcessError as e:
            raise HarnessError(f"failed to delete instance {instance_id}") from e
        except subprocess.TimeoutExpired:
            LOG.warning("LXC container removal timed out.")
            pass

        self.instances.discard(instance_id)

    def log_environment_info(self):
        """Log any relevant environment information before and after each test.
        This allows us to identify leaked resources.
        """
        try:
            LOG.info("LXC containers:")
            result = run(["lxc", "list"], capture_output=True)
            LOG.info("\n%s", result.stdout.decode().strip())

            LOG.info("Disk usage:")
            result = run(["df", "-h"], capture_output=True)
            LOG.info("\n%s", result.stdout.decode().strip())

            if config.INSPECTION_REPORTS_DIR and os.path.exists(
                config.INSPECTION_REPORTS_DIR
            ):
                LOG.info("Inspection report size:")
                result = run(
                    ["du", "-sh", config.INSPECTION_REPORTS_DIR], capture_output=True
                )
                LOG.info("\n%s", result.stdout.decode().strip())
        except Exception:
            # Suppress any (unlikely) error.
            LOG.exception("Failed to obtain environment info")

    def cleanup(self):
        for instance_id in self.instances.copy():
            self.delete_instance(instance_id)
