# Group and Order Documentation

Date: 2026-12-26

Status: Accepted.

## Context

The developer requested decision records in MissingSig and ExDoc generation
organized in the same way as EndOfLifeDate. The existing configuration included
only the README and license pages.

## Decision

Discover Markdown documents recursively under `docs/` and include them in
ExDoc. Group pages as Overview, Design Decisions, Research, and Issues.
Keep the README and `LICENSE.md` in Overview.

Order numbered decision and issue records by their zero-padded filename
numbers. Add the number to each page's display title while preserving the
filename and generated page identifier. Place an issue-recording policy before
numbered issue records if that policy exists.

Register research notes in creation order in `research_order` in `mix.exs`
when they are added. Ignore listed paths that are absent. Discover other
Markdown pages as a fallback; unregistered research notes appear after
registered notes in filename order. Register each new research note to preserve
chronological navigation.

Generate groups when they contain pages; do not create empty research or issue
documents merely to populate navigation. Preserve the existing KaTeX integration.

## Options and Consequences

| Option | Assessment |
| --- | --- |
| Keep a flat list ordered by filename | Requires little configuration, but makes the development sequence harder to follow. Not selected. |
| Use the grouped, ordered approach already adopted in EndOfLifeDate | Gives the projects consistent navigation and keeps numbered decisions easy to locate. Requires maintaining research order and document titles. Selected. |

Run `mix docs --warnings-as-errors` to check document generation and references.
Generated pages expose the decisions for review; successful generation does
not itself validate the decisions or verify an inference implementation.
