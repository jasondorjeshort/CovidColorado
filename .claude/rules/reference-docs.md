---
paths: ["docs/reference/**"]
---

# This project's reference docs

What `.claude/rules/docs.md` does not already say, for `docs/reference/` here.

- The code wins over a doc, and the data wins over the code. Most of this program is arithmetic on
  files it did not write: a CDC wastewater export whose columns have moved under it before, and a
  LAPIS API that returns whatever it has. A claim about the shape of either is a claim about
  somebody else's file, so it says where it came from (the dataset page, an observed download, an
  API response) and when, and is expected to age faster than anything said about the Java.
- What earns a place, in priority order:
  1. Rationale: why it is this way, what was rejected, what looks like a bug and is deliberate.
     Here that is mostly the constants, such as why a lineage under twenty sequences is folded
     into its parent or why the LAPIS window lags ten days. A number in the source is a fact; why
     it is that number is not.
  2. Invariants and contracts: what a caller must already hold, what a method promises about
     nulls, "never do X". State them exactly; when they rot they are dangerous, not just wrong.
  3. Entry points: the one or two doors into a subsystem, named in path form
     (`src/main/java/nwss/Nwss.java`, not "the downloader").
  Inventories are cut: not "the charts are X, Y and Z" but "every chart is built from a
  `sewage.Abstract` and named after it, which is why adding one takes no registration step".
- One doc per subsystem. Prefer a section in an existing doc to a new file; a new doc is earned by
  a subsystem with no home, not by an existing doc being long. If it is long, cut it.
- `verified:` is the date someone read the doc against the code and found it true. Bump it for that
  reading, and for a stale fact fixed against the code. A typo fix, a move, a split or a retitle
  does not earn it.
- Never change code to match a doc without checking that the doc was ever true.
