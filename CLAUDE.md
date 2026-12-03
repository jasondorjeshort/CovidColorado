# CovidColorado working agreement

Adopted from Hatchery; provenance and departures: `docs/design/decisions/0001-adopt-hatchery.md`.
Where work stands right now (coordinator state; subagents follow their brief, not this):

@docs/HANDOFF.md

## Phase

Built and running: a single-author Java batch job that draws COVID wastewater and lineage charts.
Work is maintenance: the bugs and ideas queued in `docs/ideas/`.

Branch: master

@.claude/agreement/this-agreement.md
@.claude/agreement/where-things-live.md
@.claude/agreement/delegation.md
@.claude/agreement/debug-interface.md
@.claude/agreement/major-decisions.md
@.claude/agreement/usage-gating.md
@.claude/agreement/model-routing.md
@.claude/agreement/one-review.md
@.claude/agreement/git.md
@.claude/agreement/licensing.md

## Project rules

Test command: `./gradlew compileJava -q`
- That proves well-formed Java only; there are no tests. The real check is `./gradlew run` (about
  4 minutes, needs network), then reading what it printed and drew. A change to ingestion or chart
  building needs it; say which check a change got.
- What the program is, the paths it expects outside the checkout, its data sources:
  `docs/reference/program.md`. Read it before touching code.
- Live code is what `main` in `src/main/java/colorado/CovidColorado.java` reaches. The rest of that
  package is dead: do not extend it, and do not delete it unasked.
- A change to a path the program expects on this machine says so, exactly, in the commit message.
- Java style loads from `.claude/rules/java.md` when source is touched.
- Change any file with the Edit and Write tools, never `sed`, `awk` or a heredoc, and never
  reformat a file to settle its line endings. History on `master` stays linear: no other branch but a `carry-back/` one.
