# Documentation diagrams

The diagrams in the docs follow Canonical's diagram visual language and are
drawn with the [Diagram Generator](https://github.com/canonical/diagram-generator).
Each diagram has two files here:

- `<name>.yaml` is the source. Edit this one.
- `<name>.svg` is what the docs show. It's generated, so don't edit it by hand.

## Changing a diagram

You need a local clone of the Diagram Generator (Node 22 or 24) and
[uv](https://docs.astral.sh/uv/):

```
git clone https://github.com/canonical/diagram-generator ~/src/diagram-generator
npm --prefix ~/src/diagram-generator ci
```

Edit the YAML, then render it again from this directory:

```
uv run render.py --generator ~/src/diagram-generator system-context
```

Leave out the name to render every diagram. You can also set `DG_ROOT` instead
of passing `--generator`. The script exports the SVG with the generator and
embeds the Ubuntu Sans glyphs the diagram uses, because a browser doesn't load
page fonts for an SVG shown through an `<img>` tag.

The generator's `DIAGRAM.md` and `docs/authoring-invariants.md` explain the
YAML. Most of the layout (spacing, padding, colours) is derived from the frame
roles, so set `level` and `variant` and leave the numbers alone. Its preview
app (`npm run preview` in the clone) is handy for trying out layouts, and
coding agents do a decent job when pointed at the generator's `AGENTS.md`.

## Adding a diagram

Put the new `<name>.yaml` here, render it, and reference the SVG from the page:

````
```{figure} /assets/diagrams/<name>.svg
:alt: What the diagram shows

Caption
```
````

Commit both files.
