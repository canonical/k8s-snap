#!/usr/bin/env python3

USAGE = "Generate an SBOM for Canonical Kubernetes"

DESCRIPTION = """
The resulting SBOM includes a 'manifest.json' with all top-level dependencies,
as well as detailed reference for all transitive dependencies. We try to
automate much of the sbom generation as much as possible by parsing the source
directory.
"""

import argparse
import json
import logging
import sys
import tarfile
import tempfile
from pathlib import Path

import util
import yaml

logging.basicConfig(level=logging.INFO)

LOG = logging.getLogger(__name__)

DIR = Path(__file__).absolute().parent

SNAPCRAFT_YAML = yaml.safe_load(util.read_file(DIR / "../../snap/snapcraft.yaml"))

# FIXME: This information should not be hardcoded here
CILIUM_ROCK_REPO = "https://github.com/canonical/cilium-rocks"
CILIUM_ROCK_TAG = "main"
CILIUM_VERSION = "1.20.0"
COREDNS_ROCK_REPO = "https://github.com/canonical/coredns-rock"
COREDNS_ROCK_TAG = "main"
COREDNS_VERSION = "1.11.3"
METRICS_SERVER_ROCK_REPO = "https://github.com/canonical/metrics-server-rock"
METRICS_SERVER_ROCK_TAG = "main"
METRICS_SERVER_VERSION = "0.7.2"
RAWFILE_LOCALPV_ROCK_REPO = "https://github.com/canonical/rawfile-localpv-rock"
RAWFILE_LOCALPV_ROCK_TAG = "main"
RAWFILE_LOCALPV_VERSION = "0.16.0"
SNAPCRAFT_C_COMPONENTS = ["libmnl", "libnftnl", "iptables"]
SNAPCRAFT_GO_COMPONENTS = [
    "runc",
    "containerd",
    "cni",
    "etcd",
    "helm",
    "kubernetes",
    "k8sd",
]


def c_components_from_snapcraft(manifest, extra_files):
    for component in SNAPCRAFT_C_COMPONENTS:
        LOG.info("Generating SBOM info for C component %s", component)
        manifest["snap"]["external"][component] = {
            "language": "c",
            "source": {
                "type": "file",
                "url": SNAPCRAFT_YAML["parts"][component]["source"],
            },
        }


def go_components(manifest, extra_files):
    for component in SNAPCRAFT_GO_COMPONENTS:
        LOG.info("Generating SBOM info for Go component %s", component)
        repo_url = util.read_file(DIR / "../components" / component / "repository")
        repo_tag = util.read_file(DIR / "../components" / component / "version")

        go_mod_name = f"{component}/go.mod"
        go_sum_name = f"{component}/go.sum"

        with util.git_repo(repo_url, repo_tag) as dir:
            repo_commit = util.parse_output(["git", "rev-parse", "HEAD"], cwd=dir)
            extra_files[go_mod_name] = util.read_file(Path(dir) / "go.mod")
            extra_files[go_sum_name] = util.read_file(Path(dir) / "go.sum")

        manifest["snap"]["external"][component] = {
            "language": "go",
            "details": [go_sum_name, go_mod_name],
            "source": {
                "type": "git",
                "repo": repo_url,
                "tag": repo_tag,
                "revision": repo_commit,
            },
        }


def rock_cilium(manifest, extra_files):
    LOG.info("Generating SBOM info for Cilium rocks")

    with util.git_repo(CILIUM_ROCK_REPO, CILIUM_ROCK_TAG) as d:
        rock_repo_commit = util.parse_output(["git", "rev-parse", "HEAD"], cwd=d)
        rockcraft = (d / f"{CILIUM_VERSION}/cilium/rockcraft.yaml").read_text()
        operator_rockcraft = (
            d / f"{CILIUM_VERSION}/cilium-operator-generic/rockcraft.yaml"
        ).read_text()

        extra_files[f"cilium/{CILIUM_VERSION}/rockcraft.yaml"] = rockcraft
        extra_files[f"cilium-operator-generic/{CILIUM_VERSION}/rockcraft.yaml"] = (
            operator_rockcraft
        )

        rockcraft_yaml = yaml.safe_load(rockcraft)
        repo_url = rockcraft_yaml["parts"]["cilium"]["source"]
        repo_tag = rockcraft_yaml["parts"]["cilium"]["source-tag"]

    with util.git_repo(repo_url, repo_tag) as dir:
        repo_commit = util.parse_output(["git", "rev-parse", "HEAD"], cwd=dir)
        extra_files["cilium/go.mod"] = util.read_file(dir / "go.mod")
        extra_files["cilium/go.sum"] = util.read_file(dir / "go.sum")

        extra_files["cilium-operator-generic/go.mod"] = util.read_file(dir / "go.mod")
        extra_files["cilium-operator-generic/go.sum"] = util.read_file(dir / "go.sum")

    # NOTE: this silently assumes that cilium and cilium-operator-generic rocks are in sync
    manifest["rocks"]["cilium"] = {
        "rock-source": {
            "type": "git",
            "repo": CILIUM_ROCK_REPO,
            "tag": CILIUM_ROCK_TAG,
            "revision": rock_repo_commit,
        },
        "language": "go",
        "details": [
            f"cilium/{CILIUM_VERSION}/rockcraft.yaml",
            "cilium/go.mod",
            "cilium/go.sum",
            f"cilium-operator-generic/{CILIUM_VERSION}/rockcraft.yaml",
            "cilium-operator-generic/go.mod",
            "cilium-operator-generic/go.sum",
        ],
        "source": {
            "type": "git",
            "repo": repo_url,
            "tag": repo_tag,
            "revision": repo_commit,
        },
    }


def rock_coredns(manifest, extra_files):
    LOG.info("Generating SBOM info for CoreDNS rock")

    with util.git_repo(COREDNS_ROCK_REPO, COREDNS_ROCK_TAG) as d:
        rock_repo_commit = util.parse_output(["git", "rev-parse", "HEAD"], cwd=d)
        # TODO(ben): This should not be hard coded.
        rockcraft = (d / f"{COREDNS_VERSION}/rockcraft.yaml").read_text()

        extra_files[f"coredns/{COREDNS_VERSION}/rockcraft.yaml"] = rockcraft

        rockcraft_yaml = yaml.safe_load(rockcraft)
        repo_url = rockcraft_yaml["parts"]["coredns"]["source"]
        repo_tag = rockcraft_yaml["parts"]["coredns"]["source-tag"]

    with util.git_repo(repo_url, repo_tag) as dir:
        repo_commit = util.parse_output(["git", "rev-parse", "HEAD"], cwd=dir)
        extra_files["coredns/go.mod"] = util.read_file(dir / "go.mod")
        extra_files["coredns/go.sum"] = util.read_file(dir / "go.sum")

    manifest["rocks"]["coredns"] = {
        "rock-source": {
            "type": "git",
            "repo": COREDNS_ROCK_REPO,
            "tag": COREDNS_ROCK_TAG,
            "revision": rock_repo_commit,
        },
        "language": "go",
        "details": [
            f"coredns/{COREDNS_VERSION}/rockcraft.yaml",
            "coredns/go.mod",
            "coredns/go.sum",
        ],
        "source": {
            "type": "git",
            "repo": repo_url,
            "tag": repo_tag,
            "revision": repo_commit,
        },
    }


def rock_metrics_server(manifest, extra_files):
    LOG.info("Generating SBOM info for metrics-server rock")

    with util.git_repo(METRICS_SERVER_ROCK_REPO, METRICS_SERVER_ROCK_TAG) as d:
        rock_repo_commit = util.parse_output(["git", "rev-parse", "HEAD"], cwd=d)
        # TODO(ben): This should not be hard coded.
        rockcraft = (d / f"{METRICS_SERVER_VERSION}/rockcraft.yaml").read_text()

        extra_files[f"metrics-server/{METRICS_SERVER_VERSION}/rockcraft.yaml"] = (
            rockcraft
        )

        rockcraft_yaml = yaml.safe_load(rockcraft)
        repo_url = rockcraft_yaml["parts"]["metrics-server"]["source"]
        repo_tag = rockcraft_yaml["parts"]["metrics-server"]["source-tag"]

    with util.git_repo(repo_url, repo_tag) as dir:
        repo_commit = util.parse_output(["git", "rev-parse", "HEAD"], cwd=dir)
        extra_files["metrics-server/go.mod"] = util.read_file(dir / "go.mod")
        extra_files["metrics-server/go.sum"] = util.read_file(dir / "go.sum")

    manifest["rocks"]["metrics-server"] = {
        "rock-source": {
            "type": "git",
            "repo": METRICS_SERVER_ROCK_REPO,
            "tag": METRICS_SERVER_ROCK_TAG,
            "revision": rock_repo_commit,
        },
        "language": "go",
        "details": [
            f"metrics-server/{METRICS_SERVER_VERSION}/rockcraft.yaml",
            "metrics-server/go.mod",
            "metrics-server/go.sum",
        ],
        "source": {
            "type": "git",
            "repo": repo_url,
            "tag": repo_tag,
            "revision": repo_commit,
        },
    }


def rock_rawfile_localpv(manifest, extra_files):
    LOG.info("Generating SBOM info for rawfile-localpv rock")

    with util.git_repo(RAWFILE_LOCALPV_ROCK_REPO, RAWFILE_LOCALPV_ROCK_TAG) as d:
        rock_repo_commit = util.parse_output(["git", "rev-parse", "HEAD"], cwd=d)
        # TODO(ben): This should not be hard coded.
        rockcraft = (d / f"{RAWFILE_LOCALPV_VERSION}/rockcraft.yaml").read_text()
        requirements = (d / f"{RAWFILE_LOCALPV_VERSION}/requirements.txt").read_text()

        extra_files[f"rawfile-localpv/{RAWFILE_LOCALPV_VERSION}/rockcraft.yaml"] = (
            rockcraft
        )
        extra_files[f"rawfile-localpv/{RAWFILE_LOCALPV_VERSION}/requirements.txt"] = (
            requirements
        )

        rockcraft_yaml = yaml.safe_load(rockcraft)
        repo_url = rockcraft_yaml["parts"]["rawfile"]["source"]
        repo_tag = rockcraft_yaml["parts"]["rawfile"]["source-tag"]

    with util.git_repo(repo_url, repo_tag) as dir:
        repo_commit = util.parse_output(["git", "rev-parse", "HEAD"], cwd=dir)

    manifest["rocks"]["rawfile-localpv"] = {
        "rock-source": {
            "type": "git",
            "repo": RAWFILE_LOCALPV_ROCK_REPO,
            "tag": RAWFILE_LOCALPV_ROCK_TAG,
            "revision": rock_repo_commit,
        },
        "language": "python",
        "details": [
            f"rawfile-localpv/{RAWFILE_LOCALPV_VERSION}/rockcraft.yaml",
            f"rawfile-localpv/{RAWFILE_LOCALPV_VERSION}/requirements.txt",
        ],
        "source": {
            "type": "git",
            "repo": repo_url,
            "tag": repo_tag,
            "revision": repo_commit,
        },
    }


def generate_sbom(output):
    manifest = {
        "snap": {
            "k8s-snap": {},
            "external": {},
        },
        "rocks": {},
    }
    extra_files = {}

    c_components_from_snapcraft(manifest, extra_files)
    go_components(manifest, extra_files)
    rock_cilium(manifest, extra_files)
    rock_coredns(manifest, extra_files)
    rock_rawfile_localpv(manifest, extra_files)
    rock_metrics_server(manifest, extra_files)

    # TODO(neoaggelos): enable these after we build metrics-server and CSI rocks
    # rock_csi(manifest, extra_files)

    files = {"manifest.json": json.dumps(manifest, indent=4), **extra_files}
    LOG.info("Creating archive %s", output)
    tar = tarfile.open(output, "w:gz")
    with tempfile.TemporaryDirectory() as tmpdir:
        for name, contents in files.items():
            LOG.info("Adding %s to the archive", name)
            file = Path(tmpdir) / "sbom" / name
            file.parent.mkdir(parents=True, exist_ok=True)
            file.write_text(contents)
            tar.add(file, f"sbom/{name}")

    tar.close()

    LOG.info("Generated SBOM can be found at %s", output)


def main():
    parser = argparse.ArgumentParser(
        "generate-sbom.py", usage=USAGE, description=DESCRIPTION
    )
    parser.add_argument(
        "output", help="Path to save the sbom", default="k8s-sbom.tar.gz"
    )
    args = parser.parse_args(sys.argv[1:])

    return generate_sbom(args.output)


if __name__ == "__main__":
    main()
