---
paths:
  - "src/**"
---

# Java conventions for this project

- Tabs, as the existing source uses.
- Javadoc on classes and on non-obvious public behaviour.
- Implementation comments carry rationale and traps, and above all why a constant is the number it
  is: the thresholds and windows that shape the charts are the part a reader cannot re-derive.
- Do not narrate control flow. Remove or correct a stale comment; never work around it.
- Change files with the Read, Edit and Write tools, never `sed`, `awk` or a shell heredoc: those
  rewrite a whole file to make a two-line change.
- Line endings in the tree are mixed and git normalizes them on commit. Never reformat a file to
  settle its endings: that is a whole-file diff bought for nothing.
- New source files start with `// SPDX-License-Identifier: GPL-3.0-or-later`.
