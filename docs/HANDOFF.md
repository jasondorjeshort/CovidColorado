# Handoff

Coordinator state. Subagents follow their brief, not this file.
Updated: 2026-12-03 by main session

## Now

- Adopting Hatchery at base `6007288` (ADR 0001). The practice files, licence, `CLAUDE.md` and the
  docs skeleton are in; the pre-adoption docs are still in their old places and shapes.
- The three cards left in `docs/skills/` name deleted cards and the old commit and push authority.
  Do not run them until they are rewritten.

## Next

1. Convert the 12 defect files in `docs/active/findings/` to `docs/ideas/` files of `kind: bug`,
   and give the 4 existing ideas frontmatter; then replace the old `docs/ideas/README.md` with the
   base's and delete `docs/active/`.
2. Convert `docs/reference/*.txt` to Markdown with `verified:` and `source:` frontmatter.
3. Fold what is still wanted from `docs/README.txt` into `docs/README.md` and `.claude/rules/`,
   then delete it and `scripts/check-doc-paths.ps1` (the post-edit hook checks paths now).
4. Rewrite `review-oldest-java`, `resolve-finding` and `resolve-all-findings` to commit through the
   runner and push through the pusher; decide where a project's own skills live.
5. Triage `docs/ideas/` (`triage` skill).
6. Current program work: the converted `kind: bug` ideas, oldest first.

## Waiting on user

- Restart Claude Code so the status line and skills load from the adopted files.
- Whether the oldest-first review ledger (`docs/skills/review-oldest-java/reviewed.txt`) survives.

## Open findings

none
