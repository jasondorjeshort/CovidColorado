---
verified: 2026-12-03
source: observed
---

# The program: what it is, how it runs, what it expects

## What it is

A single-author Java program that draws COVID charts. It downloads the CDC's national wastewater
dataset, normalizes roughly 2,500 treatment plants against a national baseline, pulls SARS-CoV-2
lineage counts from cov-spectrum's LAPIS API, and renders JFreeChart PNGs to a folder on the
owner's machine. No server, no database, no UI: a batch job that runs a few minutes and writes
images.

It has had two lives and one is running. The entry point is
`src/main/java/colorado/CovidColorado.java`, whose `main` builds a `src/main/java/nwss/Nwss.java`
and calls `read()` then `build()`. Everything reached from there (the `nwss`, `sewage`, `variants`,
`charts`, `covid`, `myjfreechart` and `library` packages) is the live program. The rest of the `colorado`
package is the first life, Colorado case data by infection date: kept, unreachable, and described
by the root `README.md`, which is not maintained.

## Build, run, validate

- `./gradlew compileJava -q`: the only cheap check. It proves well-formed Java and nothing about
  what the program computes.
- `./gradlew run`: the real check. About 4 minutes, needs network. A change to ingestion or chart
  building is validated by running it and reading what it printed and drew.
- There are no tests, no formatter check and no linter.

## Paths it expects outside the checkout

[no-check: runtime paths on the owner's machine, none of them in the tree]
All hardcoded, written here with `~` for the owner's home directory:

- Chart output: `~\Downloads\CovidCoCharts`, `TOP_FOLDER` in `src/main/java/charts/Charts.java`.
  Everything is written under its `full` subfolder.
- Download cache: `CovidBackend` under the system temp directory, created by a static block in
  `src/main/java/nwss/Nwss.java`. The CDC CSV and the LAPIS JSON live there with staleness
  windows of 4 hours and 24 hours, so a run within four hours of the last one downloads no data;
  it still pulls `pango-designation`.
- `pango-designation` checkout: `~\Downloads\pango-designation`, `GIT_LOCATION` in the same file.
  Every run does a `git pull` there. Its `alias_key.json` and `lineages.csv` are read directly.
- IrfanView: `C:\Program Files\IrfanView\i_view64.exe`, `IRFANVIEW` in
  `src/main/java/library/OpenImage.java`. A run ends by opening the charts it queued in one
  thumbnail window, through a list it writes to the download cache as `open-charts.txt`. Without
  IrfanView the charts are still written and the launch prints a stack trace.
- Optional hand-exported cov-spectrum CSVs in `~\Downloads`, named in
  `src/main/java/variants/Voc.java`: a fallback for the GISAID-backed data the open LAPIS endpoint
  does not carry. A run without them is normal.

Nothing in the tree tells the next run that one of these moved, which is why a change to any of
them is stated exactly in the commit message.

## Data sources

- CDC wastewater, dataset `j9g8-acpt`, fetched as CSV from data.cdc.gov. The predecessor datasets
  were archived in September 2025; the columns have moved before and will again.
- cov-spectrum LAPIS, the open GenBank-backed endpoint, in `src/main/java/variants/Lapis.java`.
  Thinner than the GISAID pages, hence the CSV fallback above.
- `pango-designation`, for the lineage alias tree and the designated-lineage list.
