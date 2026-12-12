#!/usr/bin/env python3

import json
import os
import re
import subprocess
import sys
from pathlib import Path
from typing import Optional

import yaml

DIR = Path(__file__).absolute().parent
BUILD_DIRECTORY = DIR / ".build"
COMMIT_SHA_RE = re.compile(r"^[0-9a-f]{40}$")

# List of tools used to build or bundled in the snap
TOOLS = {
    "go": ["go", "version"],
    "gcc": ["gcc", "--version"],
}

# Retrieve list of components we care about from the snapcraft.yaml file
with open(DIR / ".." / "snap" / "snapcraft.yaml") as fin:
    COMPONENTS = yaml.safe_load(fin)["parts"]["bom"]["after"]


def _get_part_build_dir() -> Optional[Path]:
    for env_var in ("CRAFT_PART_BUILD", "SNAPCRAFT_PART_BUILD"):
        value = os.getenv(env_var)
        if value and Path(value).exists():
            return Path(value)
    return None


def _get_component_build_dir(
    component: str, part_build: Optional[Path] = None
) -> Path:
    if part_build is not None:
        return part_build.resolve().parent.parent / component / "build"
    return BUILD_DIRECTORY


def _parse_output(*args, **kwargs):
    return subprocess.check_output(*args, **kwargs).decode().strip()


def _read_file(path: Path) -> str:
    return path.read_text().strip()


def _get_component_revision(
    component: str, patch_count: int, part_build: Optional[Path] = None
) -> str:
    component_build_dir = _get_component_build_dir(component, part_build)
    revision_file = component_build_dir / f"{component}.revision"
    if revision_file.is_file():
        revision = _read_file(revision_file)
    else:
        revision = _parse_output(
            ["git", "rev-parse", f"HEAD~{patch_count}"],
            cwd=component_build_dir / component,
        )

    if not COMMIT_SHA_RE.fullmatch(revision):
        raise ValueError(
            f"Invalid commit SHA recorded for {component}: {revision!r}"
        )
    return revision


def generate_bom(part_build: Optional[Path] = None) -> dict:
    if part_build is None:
        part_build = _get_part_build_dir()

    bom = {
        "k8s": {
            "version": _parse_output(["git", "rev-parse", "--abbrev-ref", "HEAD"]),
            "revision": _parse_output(["git", "rev-parse", "HEAD"]),
        },
        "tools": {},
        "components": {},
    }

    for tool_name, version_cmd in TOOLS.items():
        bom["tools"][tool_name] = _parse_output(version_cmd).split("\n")

    for component in COMPONENTS:
        component_dir = DIR / "components" / component
        version = _read_file(component_dir / "version")
        patches = _parse_output(
            [sys.executable, DIR / "print-patches-for.py", component, version]
        )
        clean_patches = []
        if patches:
            clean_patches = [
                p[p.find("build-scripts/") :] for p in patches.split("\n")
            ]

        bom["components"][component] = {
            "repository": _read_file(component_dir / "repository"),
            "version": version,
            "revision": _get_component_revision(
                component, len(clean_patches), part_build
            ),
            "patches": clean_patches,
        }

    return bom


if __name__ == "__main__":
    print(json.dumps(generate_bom(), indent=2))
