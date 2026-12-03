---
date: 2026-12-03
kind: chore
---

# The existing Java source carries no SPDX headers

The licensing section of the agreement asks that every source file start with
`SPDX-License-Identifier: GPL-3.0-or-later`. No file under `src/main/java/` has one: the adoption
of Hatchery (ADR 0001) put the rule on new files only and left the retrofit for later.

What it would take: one comment line at the top of each tracked `.java` file, in a commit of its
own so the whole-tree diff is not mixed with a real change. `build.gradle` and the scripts under
`scripts/` are the other candidates.

## Open

- The dead part of the `colorado` package: headers there too, or leave it untouched.
