# 0001. Adopted from Hatchery

Date: 2026-12-03
Status: accepted

Hatchery base: 173bf9cf7e792f09e6fb416835f2d8c529836957
Mechanism: Hatchery ADR 0016 (update by patch over the base-owned set) and, for an adoption, ADR 0004.

## Context

Before adoption the project was a running Java batch job on branch `master`, with its own history
and its own practice: a `CLAUDE.md` of about 150 lines holding rules, facts and procedure
together; a plain-text map and conventions file `docs/README.txt`; reference docs as `.txt`; a
defect queue under `docs/active/findings/`; an ideas directory that nothing drained; eight
procedure cards under `docs/skills/` exposed through pointer files in `.claude/commands/`; no
`.claude/settings.json`, no agents, no git hooks. The licence was GPL-3 as `COPYING.txt`, with no
SPDX headers.

The practice was adopted rather than the project decanted anew because the project has history
worth keeping. The owner's direction (2026-12-02): take the full Hatchery process, replacing what
was here, and move to the file structure Hatchery uses, over several commits.

## Decision

- Base-owned files taken from the base: the set in `.claude/hooks/ownership.json`
  (`node .claude/hooks/ownership.js --check` lists tracked paths the map leaves unclassified); the
  policy file and `settings.local.json` stay the project's.
- Policy (`.claude/hooks/policy.json`, the owner's numbers): HOLD at 75 on the 5-hour meter and 75
  on the weekly meter, no STOP; `usage.pool` kept, since the account switcher is on this machine;
  commits from the `runner`, pushes from the `pusher`, the main session exempt, as the base has it.
  `privacy.identities` holds the owner's git identity, also set repo-local.
- Git hooks: the project had none (no `core.hooksPath`, only `.sample` files), so `git.hooksPath`
  and `core.hooksPath` are `.claude/hooks/git`. Nothing chained, nothing declined.
- Merged: `.claude/settings.json` taken whole from the base (the project had none, so no project
  hook entries exist to keep); `.gitignore` gained the `.claude/settings.local.json` line.
  `CLAUDE.md` written from the template. Project rules moved to: `## Project rules` (the two
  checks, the dead package, the commit-message rule for machine paths); `.claude/rules/java.md`
  (code style, editing and line endings, scoped to `src/`); `docs/reference/program.md` (what the
  program is, its paths outside the checkout, its data sources). `AGENTS.md` now points at the
  agreement.
- Added: `docs/HANDOFF.md`, `docs/README.md`, `docs/design/README.md`, and the READMEs of
  `docs/operator/`, `docs/findings/`, `docs/reference/`, `docs/design/proposals/` and
  `docs/design/decisions/`. `docs/ideas/README.md` was replaced by the base's. One handoff file,
  not the split shape: one session works a checkout at a time (the owner, 2026-12-03).
- Replaced sections: none. Three project rules contradicted the agreement and the owner chose the
  base for each (2026-12-03):
  - `git.md`: "only commit when explicitly asked" gives way to small commits as work lands.
  - `one-review.md`: the main session reviewing the diff gives way to one independent `reviewer`
    read, with the coordinator reading the report.
  - `git.md`: a card's invocation as standing authority to push gives way to a fresh `pusher` per
    push with the owner's request quoted.
- Removed in the adoption commit, each superseded by a base skill or agent of the same job: the
  cards `commit`, `pull`, `push-one`, `push-all` and `review-working-tree`, with their pointers.
- Left in place for later commits, listed in the handoff's Next: the defect files under
  `docs/active/findings/` (to become ideas of `kind: bug`), the ideas without frontmatter, the
  `.txt` reference docs, `docs/README.txt`, `scripts/check-doc-paths.ps1`, and the cards
  `review-oldest-java`, `resolve-finding` and `resolve-all-findings`, which still name the removed
  cards and the old commit and push authority and are not to be run until rewritten.
- License: adopted the base's `LICENSE` and `LICENSES/` (GPL-3.0-or-later) and kept Hatchery ADR
  0001; `COPYING.txt`, the same GPL-3 text under another name, was deleted. SPDX headers: new
  files only; the retrofit is `docs/ideas/2026-12-03-spdx-headers-on-existing-source.md`.
- Docs over the 300-line threshold: no Markdown file of the project's. `docs/README.txt` is over
  it and is not Markdown, so no check reads it; the owner's decision is to rework and split it,
  which the conversion does.

## Departures

A living table: one row per base-owned path the project edits and per agreement section it
replaces. The project wins on a rowed path until Hatchery has the change; then base wins and the
row goes. Carry-back is `carry-back/<slug> at <sha7>` once sent (`carry-back` skill), the Hatchery
commit that took the change, `none: <reason>`, or an idea file in this project for a request with
no diff (ADR 0019).

| Path | Reason | Carry-back |
|---|---|---|

`.claude/rules/java.md`, `.claude/rules/reference-docs.md` and the skill
`.claude/skills/review-oldest-file/` are the project's own files under base-owned directories: the
base ships no file at those paths, so no update patches them and they need no row.

## Consequences

Updates use `update-from-hatchery`: the patch from the base line above to `hatchery/main` over the
base-owned set, three-way; a conflict on a rowed path keeps the project text, any other is base
wins. Costs and follow-ups specific to this project:

- Until the conversion lands, two doc systems sit side by side and the old one loses any
  disagreement (`docs/README.md` says so in its map).
- The project has no tests, so the reviewer's read and a real run are the whole of verification;
  the agreement's debug-interface section is met by the program being a command-line batch job.
- The adoption procedure says to move nothing and to add a skeleton file only where the project
  lacks it. Removing the five superseded cards and replacing the project's `docs/ideas/README.md`
  with the base's in the same commit went beyond it on the owner's instruction.
- `git.push.branches` is `master` and `carry-back/*`: the project's rule that history stays linear
  on one branch carries over, with the one exception the `carry-back` skill needs.
