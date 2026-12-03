# Handoff

Coordinator state. Subagents follow their brief, not this file.
Updated: 2026-12-03 by main session

## Now

- Hatchery adopted at base `6007288` (ADR 0001) and the pre-adoption docs converted to its layout:
  defects are `kind: bug` files in `docs/ideas/`, reference docs are Markdown, the old map, cards
  and path checker are gone, and `review-oldest-java` is a project skill.
- Nothing is pushed. No code changed beyond doc paths in comments.

## Next

1. Push on the owner's request (fresh `pusher`).
2. Triage `docs/ideas/` (`triage` skill): every file there is untriaged.
3. Build the triaged `kind: bug` ideas oldest first, one `coder` brief each; a change to what is
   computed needs a real run, not only the compile.
4. A reference doc for the shared helpers under `src/main/java/library/`, the one subsystem
   without one.
5. Re-verify the converted reference docs against the code and bump `verified:`; they were
   reformatted, not re-read.

## Waiting on user

- Restart Claude Code so the status line and every hook load from the adopted files.
- The push.
- The `review-oldest-java` ledger lists every tracked Java file, and the skill refuses a path
  already listed, so it acts only on files committed from now on. Start a second round (clear the
  ledger), or leave it?

## Open findings

none
