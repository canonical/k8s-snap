# /// script
# requires-python = ">=3.10"
# dependencies = ["fonttools>=4.50", "brotli>=1.1"]
# ///
"""Render the documentation diagrams from their Diagram Generator sources.

Each ``<name>.yaml`` in this directory is exported to ``<name>.svg`` with the
Canonical Diagram Generator, then a subset of Ubuntu Sans is embedded so the
SVG keeps its brand typography when Sphinx shows it through an ``<img>`` tag,
where page fonts are not available.

Usage::

    uv run render.py --generator ~/src/diagram-generator [NAME ...]
"""

import argparse
import base64
import io
import os
import re
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

HERE = Path(__file__).resolve().parent
FONT = Path("assets") / "UbuntuSans[wdth,wght].ttf"
SVG_OPEN = re.compile(r"<svg\b[^>]*>")


def export(generator: Path, sources: list[Path], out: Path) -> None:
    dg = generator / "packages" / "layout-engine" / "bin" / "dg.mjs"
    cmd = ["node", str(dg), "export", *map(str, sources)]
    cmd += ["--format", "svg", "--strict", "--quiet", "--out", str(out)]
    subprocess.run(cmd, check=True)


def generator_revision(generator: Path) -> str:
    result = subprocess.run(
        ["git", "-C", str(generator), "rev-parse", "--short=12", "HEAD"],
        check=False,
        capture_output=True,
        text=True,
    )
    return result.stdout.strip() if result.returncode == 0 else "unknown"


def used_text(svg: str) -> str:
    root = ET.fromstring(svg)
    chars = {" "}
    for element in root.iter():
        if element.tag.rsplit("}", 1)[-1] == "text":
            chars.update("".join(element.itertext()))
    return "".join(sorted(chars))


def font_face(font_path: Path, text: str) -> str:
    font = TTFont(font_path)
    options = subset.Options()
    options.layout_features = ["*"]
    subsetter = subset.Subsetter(options)
    subsetter.populate(text=text)
    subsetter.subset(font)
    # The generator renders regular (400) and semibold (600) at normal width.
    font = instancer.instantiateVariableFont(font, {"wdth": 100, "wght": (400, 600)})
    buffer = io.BytesIO()
    font.flavor = "woff2"
    font.save(buffer)
    data = base64.b64encode(buffer.getvalue()).decode("ascii")
    return (
        "@font-face{font-family:'Ubuntu Sans';font-style:normal;"
        "font-weight:400 600;"
        f"src:url(data:font/woff2;base64,{data}) format('woff2')}}"
    )


def embed_font(svg: str, font_path: Path, comment: str) -> str:
    style = f"<defs><style>{font_face(font_path, used_text(svg))}</style></defs>"
    match = SVG_OPEN.search(svg)
    if match is None:
        raise ValueError("no <svg> element")
    head, tail = svg[: match.end()], svg[match.end() :]
    head = head.replace("<svg", f"<!-- {comment} -->\n<svg", 1)
    return head + style + tail


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--generator",
        type=Path,
        default=os.environ.get("DG_ROOT"),
        help="path to a canonical/diagram-generator clone (default: $DG_ROOT)",
    )
    parser.add_argument("names", nargs="*", help="diagram names (default: all)")
    args = parser.parse_args()
    if args.generator is None:
        parser.error("pass --generator or set DG_ROOT")

    generator = args.generator.expanduser().resolve()
    names = args.names or sorted(p.stem for p in HERE.glob("*.yaml"))
    sources = [HERE / f"{name}.yaml" for name in names]
    missing = [str(p) for p in sources if not p.is_file()]
    if missing:
        parser.error(f"no such diagram source: {', '.join(missing)}")

    revision = generator_revision(generator)
    with tempfile.TemporaryDirectory() as tmp:
        export(generator, sources, Path(tmp))
        for source in sources:
            svg = (Path(tmp) / f"{source.stem}.svg").read_text(encoding="utf-8")
            comment = (
                f"Generated from {source.name} by render.py with "
                f"canonical/diagram-generator {revision}. Do not edit."
            )
            target = HERE / f"{source.stem}.svg"
            target.write_text(embed_font(svg, generator / FONT, comment), encoding="utf-8")
            print(f"wrote {target}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
