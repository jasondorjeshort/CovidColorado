# Handoff

Coordinator state. Subagents follow their brief, not this file.
Updated: 2026-12-04 by coder

## Now

- Hatchery base `173bf9c`: sizes warn and never refuse (base ADR 0030). The adoption and the doc
  conversion are done; git log has their history. Not pushed until `git status -sb` says so.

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
