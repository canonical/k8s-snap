#
# Copyright 2026 Canonical, Ltd.
#
import json
import os
from pathlib import Path

DIR = Path(__file__).absolute().parent

# The following defaults are used to define how long to wait for a condition to be met.
DEFAULT_WAIT_RETRIES = int(os.getenv("TEST_DEFAULT_WAIT_RETRIES") or 120)
DEFAULT_WAIT_DELAY_S = int(os.getenv("TEST_DEFAULT_WAIT_DELAY_S") or 5)

COMMON_ETC_DIR = "/var/snap/k8s/common/etc"
MANIFESTS_DIR = DIR / ".." / ".." / "templates"
CLOUD_INIT_DIR = MANIFESTS_DIR / "cloud-init"

# BGP_DIR contains the load balancer BGP annotations used by the BGP tests.
BGP_DIR = MANIFESTS_DIR / "bgp"

# GPU_DIR contains manifests and bootstrap configs used by the GPU tests.
GPU_DIR = MANIFESTS_DIR / "gpu"

# ETCD_DIR contains all templates required to setup an etcd database.
ETCD_DIR = MANIFESTS_DIR / "etcd"

# ETCD_URL is the url from which the etcd binaries should be downloaded.
ETCD_URL = os.getenv("ETCD_URL") or "https://github.com/etcd-io/etcd/releases/download"

# ETCD_VERSION is the version of etcd to use.
ETCD_VERSION = os.getenv("ETCD_VERSION") or "v3.4.34"

# REGISTRY_DIR contains all templates required to setup an registry mirror.
REGISTRY_DIR = MANIFESTS_DIR / "registry"

# REGISTRY_URL is the url from which the registry binary should be downloaded.
REGISTRY_URL = (
    os.getenv("REGISTRY_URL")
    or "https://github.com/distribution/distribution/releases/download"
)

# REGISTRY_VERSION is the version of registry to use.
REGISTRY_VERSION = os.getenv("REGISTRY_VERSION") or "v2.8.3"

# FLAVOR is the flavor of the snap to use.
FLAVOR = os.getenv("TEST_FLAVOR") or "classic"

# SNAP is the absolute path to the snap against which we run the integration tests.
SNAP = os.getenv("TEST_SNAP")

# SNAP_NAME is the name of the snap under test.
SNAP_NAME = os.getenv("TEST_SNAP_NAME") or "k8s"

# SNAPD_SNAP is a local snapd snap file to install (unasserted) before the snap under test.
SNAPD_SNAP = os.getenv("TEST_SNAPD_SNAP") or ""

# SUBSTRATE is the substrate to use for running the integration tests.
# One of 'lxd' (default), 'juju', 'multipass', or 'bare_metal'.
SUBSTRATE = os.getenv("TEST_SUBSTRATE") or "lxd"

# UBUNTU_CORE is set when the test nodes run Ubuntu Core, i.e. Multipass VMs
# launched from a Core image such as `core:core24`.
UBUNTU_CORE = SUBSTRATE == "multipass" and (
    os.getenv("TEST_MULTIPASS_IMAGE") or ""
).startswith("core")

# BARE_METAL_SSH_HOST is the hostname or IP of the target machine
# when using the 'bare_metal' substrate.
BARE_METAL_SSH_HOST = os.getenv("TEST_BARE_METAL_SSH_HOST") or ""

# BARE_METAL_SSH_USER is the SSH user for the bare_metal substrate.
BARE_METAL_SSH_USER = os.getenv("TEST_BARE_METAL_SSH_USER") or "ubuntu"

# REQUIRE_GPU makes the GPU tests fail instead of skip when the host has no
# usable GPU. Set it in CI jobs that run on dedicated GPU hardware.
REQUIRE_GPU = (os.getenv("TEST_REQUIRE_GPU") or "") == "1"

# REQUIRE_FIPS fails instance setup unless kernel FIPS and a FIPS core22 snap are active.
REQUIRE_FIPS = (os.getenv("TEST_REQUIRE_FIPS") or "") == "1"

# CONTAINERD_BASE_DIR relocates containerd files (needed when a system-wide
# containerd is already installed at the default path, e.g. on non-provision arm64 IGX devices).
CONTAINERD_BASE_DIR = os.getenv("TEST_CONTAINERD_BASE_DIR") or ""

# SKIP_CLEANUP can be used to prevent machines to be automatically destroyed
# after the tests complete.
SKIP_CLEANUP = (os.getenv("TEST_SKIP_CLEANUP") or "") == "1"

# Note that when using containers, this will override the host configuration.
CORE_DUMP_PATTERN = (os.getenv("TEST_CORE_DUMP_PATTERN")) or r"core-%e.%p.%h"
# /var/crash does not exist and cannot be created on the read-only Ubuntu Core rootfs.
CORE_DUMP_DIR = (os.getenv("TEST_CORE_DUMP_DIR")) or (
    "/var/lib/systemd/coredump" if UBUNTU_CORE else "/var/crash"
)

# INSPECTION_REPORTS_DIR is the directory where inspection reports are stored.
# If empty, no reports are generated.
INSPECTION_REPORTS_DIR = os.getenv("TEST_INSPECTION_REPORTS_DIR")

# LXD_PROFILE_NAME is the profile name to use for LXD containers.
LXD_PROFILE_NAME = os.getenv("TEST_LXD_PROFILE_NAME") or "k8s-integration"

# LXD_PROFILE is the profile to use for LXD containers.
LXD_PROFILE = (
    os.getenv("TEST_LXD_PROFILE")
    or (DIR / ".." / ".." / "lxd-profile.yaml").read_text()
)

# LXD_DUALSTACK_NETWORK is the network to use for LXD containers with dualstack configured.
LXD_DUALSTACK_NETWORK = os.getenv("TEST_LXD_DUALSTACK_NETWORK") or "dualstack-br0"

# LXD_FAN_PROFILE_NAME is the profile name to use for LXD containers with fan networking configured.
LXD_FAN_PROFILE_NAME = os.getenv("TEST_LXD_FAN_PROFILE_NAME") or "k8s-integration-fan"

# LXD_FAN_PROFILE is the profile to use for LXD containers with fan networking configured.
LXD_FAN_PROFILE = (
    os.getenv("TEST_LXD_FAN_PROFILE")
    or (DIR / ".." / ".." / "lxd-fan-profile.yaml").read_text()
)

# LXD_DUALSTACK_PROFILE_NAME is the profile name to use for LXD containers with dualstack configured.
LXD_DUALSTACK_PROFILE_NAME = (
    os.getenv("TEST_LXD_DUALSTACK_PROFILE_NAME") or "k8s-integration-dualstack"
)

# LXD_DUALSTACK_PROFILE is the profile to use for LXD containers with dualstack configured.
LXD_DUALSTACK_PROFILE = (
    os.getenv("TEST_LXD_DUALSTACK_PROFILE")
    or (DIR / ".." / ".." / "lxd-dualstack-profile.yaml").read_text()
)

# LXD_IPV6_NETWORK is the network to use for LXD containers with ipv6-only configured.
LXD_IPV6_NETWORK = os.getenv("TEST_LXD_IPV6_NETWORK") or "ipv6-br0"

# LXD_IPV6_PROFILE_NAME is the profile name to use for LXD containers with ipv6-only configured.
LXD_IPV6_PROFILE_NAME = (
    os.getenv("TEST_LXD_IPV6_PROFILE_NAME") or "k8s-integration-ipv6"
)

# LXD_IPV6_PROFILE is the profile to use for LXD containers with ipv6-only configured.
LXD_IPV6_PROFILE = (
    os.getenv("TEST_LXD_IPV6_PROFILE")
    or (DIR / ".." / ".." / "lxd-ipv6-profile.yaml").read_text()
)

# LXD_JUMBO_NETWORK is the network with MTU set to 9000 to be used in LXD containers.
LXD_JUMBO_NETWORK = os.getenv("TEST_LXD_JUMBO_NETWORK") or "jumbo-br0"

# LXD_JUMBO_PROFILE_NAME is the profile name to use for LXD containers attached to a network with MTU set to 9000.
LXD_JUMBO_PROFILE_NAME = (
    os.getenv("TEST_LXD_JUMBO_PROFILE_NAME") or "k8s-integration-jumbo"
)

# LXD_JUMBO_PROFILE is the profile to use for LXD containers attached to a network with MTU set to 9000.
LXD_JUMBO_PROFILE = (
    os.getenv("TEST_LXD_JUMBO_PROFILE")
    or (DIR / ".." / ".." / "lxd-jumbo-profile.yaml").read_text()
)

# LXD_DUAL_NIC_NETWORK is an optional network to be used in LXD containers with dual NIC.
LXD_DUAL_NIC_NETWORK = os.getenv("TEST_LXD_DUAL_NIC_NETWORK") or "dual-nic-br0"

# LXD_DUAL_NIC_PROFILE_NAME is the profile name to use for LXD containers with dual NIC setup.
LXD_DUAL_NIC_PROFILE_NAME = (
    os.getenv("TEST_LXD_DUAL_NIC_PROFILE_NAME") or "k8s-integration-dual-nic"
)

# LXD_DUAL_NIC_PROFILE is the profile to use for LXD containers with dual NIC setup.
LXD_DUAL_NIC_PROFILE = (
    os.getenv("TEST_LXD_DUAL_NIC_PROFILE")
    or (DIR / ".." / ".." / "lxd-dual-nic-profile.yaml").read_text()
)

# LXD_IMAGE is the image to use for LXD containers.
LXD_IMAGE = os.getenv("TEST_LXD_IMAGE") or "ubuntu:22.04"

# LXD_SIDELOAD_IMAGES_DIR is an optional directory with OCI images from the host
# that will be mounted at /var/snap/k8s/common/images on the LXD containers.
LXD_SIDELOAD_IMAGES_DIR = os.getenv("TEST_LXD_SIDELOAD_IMAGES_DIR") or ""

# MULTIPASS_IMAGE is the image to use for Multipass VMs.
MULTIPASS_IMAGE = os.getenv("TEST_MULTIPASS_IMAGE") or "22.04"

# MULTIPASS_CPUS is the number of cpus for Multipass VMs.
MULTIPASS_CPUS = os.getenv("TEST_MULTIPASS_CPUS") or "2"

# MULTIPASS_MEMORY is the memory for Multipass VMs.
MULTIPASS_MEMORY = os.getenv("TEST_MULTIPASS_MEMORY") or "4G"

# MULTIPASS_DISK is the disk size for Multipass VMs.
MULTIPASS_DISK = os.getenv("TEST_MULTIPASS_DISK") or "20G"

# MULTIPASS_CLOUD_INIT is the cloud-init script to use for Multipass VMs.
# It is the file name in the CLOUD_INIT_DIR directory.
# Environment variables will be replaced before the file is used.
MULTIPASS_CLOUD_INIT = os.getenv("TEST_MULTIPASS_CLOUD_INIT") or ""

# MULTIPASS_REBOOT_AFTER_CLOUD_INIT restarts Multipass VMs after cloud-init completes.
MULTIPASS_REBOOT_AFTER_CLOUD_INIT = (
    os.getenv("TEST_MULTIPASS_REBOOT_AFTER_CLOUD_INIT") or ""
) == "1"

# JUJU_MODEL is the Juju model to use.
JUJU_MODEL = os.getenv("TEST_JUJU_MODEL")

# JUJU_CONTROLLER is the Juju controller to use.
JUJU_CONTROLLER = os.getenv("TEST_JUJU_CONTROLLER")

# JUJU_CONSTRAINTS is the constraints to use when creating Juju machines.
JUJU_CONSTRAINTS = os.getenv("TEST_JUJU_CONSTRAINTS", "mem=4G cores=2 root-disk=20G")

# JUJU_BASE is the base OS to use when creating Juju machines.
JUJU_BASE = os.getenv("TEST_JUJU_BASE") or "ubuntu@22.04"

# JUJU_MACHINES is a list of existing Juju machines to use.
JUJU_MACHINES = os.getenv("TEST_JUJU_MACHINES") or ""

# A list of space-separated channels for which the upgrade tests should be run in sequential order.
# First entry is the bootstrap channel. Afterwards, upgrades are done in order.
# Alternatively, use 'recent <num> <flavour>' to get the latest <num> channels for <flavour>.
# If a channel includes an '@' symbol, the part after '@' is treated as the snap revision
VERSION_UPGRADE_CHANNELS = (
    os.environ.get("TEST_VERSION_UPGRADE_CHANNELS", "").strip().split()
)

# The minimum Kubernetes release to upgrade from (e.g. "1.31")
# Only relevant when using 'recent' in VERSION_UPGRADE_CHANNELS.
VERSION_UPGRADE_MIN_RELEASE = os.environ.get("TEST_VERSION_UPGRADE_MIN_RELEASE")

# Same usage as VERSION_UPGRADE_MIN_RELEASE but for downgrades.
VERSION_DOWNGRADE_CHANNELS = (
    os.environ.get("TEST_VERSION_DOWNGRADE_CHANNELS", "").strip().split()
)

# A list of space-separated channels for which the strict interface tests should be run in sequential order.
# Alternatively, use 'recent <num> strict' to get the latest <num> channels for strict.
STRICT_INTERFACE_CHANNELS = (
    os.environ.get("TEST_STRICT_INTERFACE_CHANNELS", "").strip().split()
)

# Cache and preload base snaps to avoid fetching them for every test instance.
# Older releases (1.32, 1.33) require core20 while current releases use core22.
PRELOAD_SNAPS = (os.getenv("TEST_PRELOAD_SNAPS") or "1") == "1"

# Cache and preload k8s snaps downloaded from store on host across test instances.
CACHE_SNAPS = (os.getenv("TEST_CACHE_SNAPS") or "1") == "1"

# Preloaded snaps accept optional name=channel specs (e.g. core22=fips-updates/stable).
DEFAULT_PRELOADED_SNAPS = ["snapd", "core20", "core22"]
PRELOADED_SNAPS = (
    os.getenv("TEST_PRELOADED_SNAPS", "").strip().split() or DEFAULT_PRELOADED_SNAPS
)

# Setup a local image mirror to reduce the number of image pulls. The mirror
# will be configured to run in a session scoped harness instance (e.g. LXD container)
USE_LOCAL_MIRROR = (os.getenv("TEST_USE_LOCAL_MIRROR") or "1") == "1"

DEFAULT_MIRROR_LIST = [
    {"name": "ghcr.io", "port": 5000, "remote": "https://ghcr.io"},
    {"name": "docker.io", "port": 5001, "remote": "https://registry-1.docker.io"},
]

# Local mirror configuration.
MIRROR_LIST = json.loads(os.getenv("TEST_MIRROR_LIST", "{}")) or DEFAULT_MIRROR_LIST

# The GitHub ref_name.
GH_REF = os.getenv("TEST_GH_REF")

# The GitHub base_ref.
GH_BASE_REF = os.getenv("TEST_GH_BASE_REF")

# SONOBUOY_VERSION is the version of sonobuoy to use for CNCF conformance tests.
SONOBUOY_VERSION = os.getenv("TEST_SONOBUOY_VERSION") or "v0.57.3"
