# Handoff

Coordinator state. Subagents follow their brief, not this file.
Updated: 2026-12-03 by main session

## Now

- Hatchery adopted at base `6007288` (ADR 0001) and the pre-adoption docs converted to its layout:
  defects are `kind: bug` files in `docs/ideas/`, reference docs are Markdown, the old map, cards
  and path checker are gone, and `review-oldest-file` is a project skill.
- No code changed beyond doc paths in comments. The owner asked for the push of this work
  (2026-12-03); `git status -sb` says whether it landed.

## Next

1. Triage `docs/ideas/` (`triage` skill): every file there is untriaged.
2. A `review-oldest-file` pass when there is spare time; its selector names the queue head.
3. Build the triaged `kind: bug` ideas oldest first, one `coder` brief each; a change to what is
   computed needs a real run, not only the compile.
4. A reference doc for the shared helpers under `src/main/java/library/`, the one subsystem
   without one.
5. Re-verify the converted reference docs against the code and bump `verified:`; they were
   reformatted, not re-read.

## Waiting on user

- Restart Claude Code so the status line and every hook load from the adopted files.

## Open findings

none
