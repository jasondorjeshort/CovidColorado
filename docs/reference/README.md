# Reference

Durable facts the project depends on: how a tool behaves, what an API accepts, what an environment
provides. One topic per file, named by topic (`git-credentials.md`, `android-sdk.md`), never by date.
Each file starts with frontmatter `verified: YYYY-MM-DD` and `source: <url or "observed">`, then
facts, commands that work, and gotchas. 300 lines is where the writer asks what the doc is made of; over it, `[length: <reason>]` (`.claude/rules/docs.md`, ADR 0023).

A fact gets here by being promoted from a finding (`finding` skill) or written directly when it is
already certain. When a fact turns out to be wrong, fix it and bump `verified:`; do not append history.

The three `.txt` files predate the adoption of Hatchery and keep their own plain-text header
(`Verified:` and `Code:` lines) until they are converted.

| File | Topic | Verified |
|---|---|---|
| `program.md` | What the program is, how to build, run and validate it, the paths it expects outside the checkout, its data sources. | 2026-12-03 |
| `wastewater.txt` | Wastewater intake and the national baseline: the CDC dataset, per-plant normalization, the spike cap, the baseline loop, aggregation weights. | 2026-09-09 |
| `lineages.txt` | Lineage data: the LAPIS and CSV pipelines, the LAPIS constants, the inclusive-count invariant, the merge loop, where a fit starts. | 2026-09-09 |
| `charts.txt` | Chart building: a sewage chart is named by the object it is built from, the up-front directory tree, the axis bounds. | 2026-09-09 |
