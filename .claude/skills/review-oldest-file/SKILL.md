---
name: review-oldest-file
description: Select the tracked source file whose last review is most out of date (the most lines changed since its review, or since it was added if never reviewed; every hand-written source file the program or its build reads, whatever its language) and give it one focused maintenance review (correctness, stale contracts, Javadoc and comments), with a coder doing the pass, a reviewer reading it and the runner committing it with its ledger line. Use for spare-time codebase review, when asked to review the oldest or most out-of-date file, or with a path to review that file instead of the queue head.
---

# Review Oldest File

Use the review ledger and Git history as a queue for one focused maintenance pass. The goal is to
bring a file up to current standards after the commits that changed it, not to reward it with
comments that merely restate the code. "Oldest" means the most out-of-date review, not the oldest
Git touch.

## Roles

- The coordinator (main session) runs the selector, briefs the `coder` (`brief` skill), has the
  `reviewer` read the result, and has the `runner` commit it (`commit` skill). It does not review
  the file itself and does not write the fix.
- The `coder` reads the file, fixes what is in scope, writes idea files and the ledger line, and
  does not commit.
- The `reviewer` gives the one independent read of the pass's diff.
- The `runner` commits the pass, ledger line included, as one commit.

Nothing in this skill pushes, and invoking it grants no authority to commit or push beyond what
the agreement already gives: a push is the owner's request to a fresh `pusher`, as for any work.

## Select the file

Run from the repository root (a read-only Git query, not a build):

```powershell
powershell -NoProfile -File .claude/skills/review-oldest-file/scripts/find-oldest-file.ps1
```

Note `git rev-parse HEAD` and `git status --short` at the same time and put both in the brief: the
tree may carry unrelated work, and the pass's commit must not sweep it in.

The first row is the target; the rows below it are the queue behind it, and the summary line is
the queue's size. A tracked file with no commit yet is reported separately and is not a candidate.

**What is in the queue.** Every tracked file of hand-written source that the program or its build
reads, whatever its language: the Java, the Gradle build file, and any script added outside the
excluded trees. Out: the practice's own files (`.claude/`, this skill included, and `docs/`),
which other skills and reviews own; generated files such as the Gradle wrapper; IDE metadata;
licence texts; and resources that are data the program reads rather than code. The script's
`$sourcePathSpecs` variable is the one place that set is spelled out; a change to it updates this paragraph in
the same commit.

**The measure.** The ledger, `reviewed.txt` beside this file, records each review. Rows are
ordered by the Since column, most first, with the older last touch breaking ties (so of two equal
files the quieter comes first) and path order after that. Since is how much of the file changed
since anyone read it as a whole: the lines added and deleted by every commit after its last review,
or by every commit ever for a file never reviewed. The Commits column beside it is how many commits
did the changing, which tells a one-commit reformat from fifteen real changes. A file with no line
changed since its review is up to date and not a candidate; the next commit that changes a line
in it puts it back.
This is a rotation, not one pass: a path appears in the ledger once per review, and the latest
line counts.

A touch is a commit that names a path's current path. History does not follow a rename: a renamed
file re-enters as never reviewed, its whole length counted by the rename commit.

**The review instant is not the date on the line.** The selector blames the ledger, and the
committer timestamp of the commit that wrote each line is what a file's commits are compared
against, strictly after it, so the pass's own commit, which touches the file it reviewed, is not
counted against itself. The date is history for a reader: a day in someone's timezone is not an
instant, and comparing it against Git's timestamps would let a pass committed in the evening void
its own line. Because blame dates each line by the commit that last wrote it, a committed line is
never moved, sorted or rewritten.

**Dead ledger lines**, naming a path Git no longer tracks, are reported as sweepable with their
line numbers and change nothing about selection. The pass deletes each line the warning names in
the same commit as its own ledger line, so the brief carries the warning. An earlier line for a
path reviewed again is not dead: it is the record of that earlier pass, and it stays.

When the queue is empty the selector says so. That is the queue caught up, not finished.

**Work in flight.** The queue puts the most-changed files first, and that includes files current
work is changing. A review of one of those reads a half-finished state and is made stale by the
next commit. Before accepting the top row, read `docs/HANDOFF.md` and the row's commits since its
review; if they belong to work still in flight (an idea being built, an unpushed series still
growing), take the next row instead and say which row was passed over and why.

**A path argument** replaces the selector's choice: `/review-oldest-file src/main/java/sewage/Abstract.java`
reviews that file and not the queue head, and the selector run with the same path prints that
file's row (Rank 0 when it is up to date). Lines changed since review are a good proxy for "nobody
has read this as a whole lately" and a blind one: it cannot see that a quiet file matters, and a
file nothing commits to never comes up again. The argument is how a person supplies what the count
cannot, and naming an up-to-date file is allowed for that reason. Nothing after selection changes
(same bound, same validation, same ledger line, same commit). Two arguments are refused rather than
obeyed: a path that is not a tracked file in the queue's set (the selector throws on it) is a typo,
and a dirty path is the conflict below.

**A dirty target** (the Status column, rechecked with `git status --short -- <path>` before
briefing if time has passed) is a blocker: do not overwrite it, and do not quietly choose a
different ordering. Report the conflict, name the next clean row so a person can pass it as the
argument, and stop. A tree that does not compile on arrival is also a stop: report it and change
nothing; it is not this pass's mess to commit around.

Record the selected path, its Since, Commits and Reviewed columns, and the full hash, date and
subject of its last touch, in the brief and later in the commit message, so the queue decision is
reproducible. A named pass records the path and that it was named.

**The dirty-ledger warning.** The selector blames `reviewed.txt` in the working tree, and an
uncommitted line blames to the current time, which no commit is after: the queue advances the
moment a line is written. So the line is written last, after validation, and a pass that dies
between writing it and committing has retired a file with no commit to say why. Treat the warning
as the previous pass's unfinished commit to complete or back out, not as a queue to skip past.
Never edit code merely to advance the queue: an honest no-op is the supported way past a file that
needs nothing.

## The dead colorado package

`src/main/java/colorado/` is the program's first life (Colorado case data by infection date), and
nothing on the live path reaches it except `src/main/java/colorado/CovidColorado.java`, which holds
`main` and gets a real review (`docs/reference/program.md`). The rest stays in the queue: it
returns only when a commit touches it, and a commit to dead code is worth a look. Review such a
file as archaeology: read it, say what it was for and that it is unreachable, check whether the
commit that brought it back was a mistake about which half of the program is running, and write
the ledger line. Do not modernize dead code, and do not delete the package from a review pass:
that is a decision the owner makes once, not something a maintenance pass arrives at one file at a
time. A pass that turns up a reason the package should go adds it to the existing idea
(`docs/ideas/2026-09-10-the-dead-colorado-package-holds-live-api-in-place.md`), not an edit.

## Brief the coder

The brief is all the coder knows beyond the tree. It carries: the selected path, whether the queue
or an argument chose it, the selector's row and the HEAD and status noted at selection; the
dead-ledger warning when there was one; a second file when the pair is obvious (see below);
this skill's Review the file and Validate and write the ledger line sections as the procedure;
that the coder does not commit; and the report wanted: what was read and how the read was bounded,
what was found, changed and declined and why, every idea file written, the validation run and what
it printed (quoted), the ledger lines, and `git status --short`. Do not put the coordinator's own
reading of the file in the brief: a brief that says what to find makes the read the coordinator's.

## Review the file

Read `CLAUDE.md`, `docs/HANDOFF.md`, and from `docs/reference/README.md` only the one or two docs
that own the selected subsystem. Read the whole selected file, its history, and its principal
callers or implementations.

The object of review is the file as it stands, not the commits that put it in the queue. Each of
those was reviewed when it landed; what nobody has read is the file they add up to. The commits
since the last review are the index into it: where a contract most likely moved, and where a
comment, Javadoc or doc most likely still describes the old one. For a file too large to read
whole, read the regions those commits changed, each with enough surroundings to judge it, and say
in the report that the read was bounded that way. For a small interface or facade the contract may
live mostly in related types; read enough of them to document the selected file truthfully. Where
the file leans on a library's contract (the order a CSV parser hands back records, what a null
return means, which exception says what), read the library's source rather than recalling it;
Gradle's cache keeps the sources jar beside the binary.

A pass may take a second file when the first cannot be judged without reading the second whole,
such as the collaborator a class was extracted into and still leans on. A file read for context
does not become a second file by being read. Both files are then read whole, held to every rule
below, and get a ledger line each. Two is the bound.

Look for correctness problems and stale contracts before documentation gaps. In this repository
also look for:

- A behaviour, invariant or entry point that the owning `docs/reference/` file describes and the
  code no longer matches, or a touched method whose Javadoc no longer describes it.
- A commented-out line or a `System.exit` left behind from narrowing a run down to one chart.
- Whether the file is live. Nothing on the `src/main/java/nwss/Nwss.java` path reaches the rest of
  `src/main/java/colorado/`, so an apparent fix there is archaeology or a mistake about which half
  of the program is running.
- For the Gradle build file: the comment above a task or setting is its Javadoc, and
  `docs/reference/program.md`, Build, run, validate, is the contract it serves. For a script: its
  header block is its Javadoc, and the sentence that tells someone to run it is its contract.

Apply small, well-supported fixes that stay within the selected file and its direct documentation.
Confidence has to scale with reach: a comment, a Javadoc line or a rename local to one method lands
on a careful reading, while anything that changes what the program computes, stores or draws lands
only when a run of the program covers it. There is no test suite, so a change whose effect a run
cannot show is one this pass should not make. Decide this before a diff exists; a fix already
written and then doubted is backed out and recorded instead. Leaving a doubtful fix in the tree for
someone to notice is not an option: it reads as an unfinished pass, and it blocks the queue.

What the pass does not fix is recorded, never left in a report alone. A defect (the code is wrong
today, however small) becomes a `docs/ideas/YYYY-MM-DD-<slug>.md` file with frontmatter `date` and
`kind: bug`, in the format of `docs/ideas/README.md`, which also says how to check for an existing
file first. In this project a defect a review traced to a line still goes to `docs/ideas/` as
`kind: bug` (ADR 0001 of this tree); `docs/findings/` is for an investigation with evidence beyond
reading the code, such as a run that reproduced it. An improvement the code is not wrong for
lacking becomes an idea of `kind: feature`, `chore` or `question`. The pass writes no `Plan:` or
`Question:` block; the `triage` skill does that. Name the anchor in path form and the commit the
file was read at.

A doc that describes a behaviour the code was built to have and does not deliver is not a stale
doc. The rule that the code wins is for a doc the code moved out from under; a mechanism present in
the code that cannot fire (a counter nothing can increment, a branch the wiring excludes) is a
defect in the code, and the doc is the record of what it was for. Record it as a bug and leave the
doc saying what was meant, rather than editing the intent down to match the accident.

The opposite also happens: something looks wrong and on reading turns out to be deliberate, or
constrained by something invisible from where the reader stands. Write the reason at the site, as a
comment or Javadoc line, so the next review does not reach the same wrong conclusion.

A contract that is claimed and not pinned usually cannot be closed here. Nothing can hold a claim
still without tests; what a pass can do is make the claim and its reasoning visible at the site, in
a Javadoc line or a comment that says what the caller must guarantee and why. Where the claim looks
wrong rather than merely unpinned, that is a bug idea. Do not stand up a test harness from inside a
maintenance pass; adding one is its own decision.

Concluding that a file needs nothing is a supported result. A file back for a second pass changed
under commits that were each reviewed as they landed, and may need nothing more; a dead file may
need nothing at all. Reach that verdict the same way as any other, by reading the file, its
history, its callers and the docs that own it, and defend it in the report: what was checked and
why nothing was warranted. An unexplained no-op and a review padded out to justify itself are the
same failure pointed in opposite directions.

Bring touched code up to `.claude/rules/java.md` (for a non-Java file, the same rules with its own
vocabulary):

- Class or interface Javadoc that explains its role and important contracts.
- Non-obvious public, protected and package-facing behaviour documented: inputs, outputs, failures,
  null handling, threading, ownership.
- Implementation comments for rationale, invariants and traps that names and Javadoc cannot carry,
  and above all for why a constant is the number it is: the constants that shape the charts are
  the part a reader cannot re-derive.
- Stale comments removed or corrected; no narration of declarations or control flow.
- No absence written that has not been counted: "nothing else does this" does work for every later
  reader, so it is worth the enumeration before it is worth the sentence.

Update the owning `docs/reference/` file only when the pass changes or discovers a stale documented
behaviour, invariant or entry point. Do not expand the pass into documenting every related class
because the selected type has many implementations.

## Validate and write the ledger line

`./gradlew compileJava -q` is the cheap check and the only automated one; a Javadoc or comment
change still takes it, since a malformed one is a compile error like any other, and so does a
change to the Gradle build file, which that command reads. A change to what the program computes or
draws, or to its dependencies or run configuration, needs `./gradlew run` and a reading of what it
printed and drew; say which check the pass got. A script's check is running it. A pass that touched
nothing the build or a run reads (a no-op, or one whose only product is an idea file) needs neither
beyond the post-edit hook's path check on what it wrote.

Every pass ends by appending its line to the ledger, one per file reviewed: the ISO date, a space,
and the reviewed path. That includes a pass that found nothing and one whose only product is an
idea file. The same edit deletes any dead lines the selector named. Append only: never move or
rewrite a committed line.

A pass that deletes its target writes no line. A deleted file leaves the queue by ceasing to exist,
and the commit that removed it is the better record: it says what was read and why the file went.

## Review and commit

The `reviewer` reads the pass's diff (code, docs, idea files and the ledger line) as the one
independent read. The claims most worth naming in its brief: every path touched is the target, its
direct documentation, an idea file or the ledger, and each was clean at selection; each claim the
diff rests on, a new comment or Javadoc included, is true of the code at the site; validation was
run as the report says; and a no-op holds against the regions the since-review commits changed.
Fixes go back to the coder by the review file's path, as the agreement has it.

A pass the review drops reverts its ledger line with the rest of its diff, so the file returns to
the queue: the coder backs out its edits and deletes the files it created, and the coordinator
checks `git status --short` against the status noted at selection. Report it as a stop with what
went wrong, so a person can name the next row or run the pass again.

Before briefing the runner, compare the current `HEAD` with the one noted at selection. If it
moved, check whether an intervening commit touched the target or its direct documentation; if one
did, have the coder re-read the file and its diff against the new base, and rerun the selector,
before anything is staged.

The `runner` commits the pass through the `commit` skill, as one commit: what the pass changed, the
idea files it wrote, and its ledger line together. Do not split the ledger line, or documentation
paired with a change, into a commit of its own. For a no-op the commit is the ledger line alone,
and its message carries the verdict: what was read and why it warranted no change. A no-op whose
reasoning exists nowhere is indistinguishable later from a pass that skipped the work.

## Report

The coordinator's report gives the selection evidence (or, for a named pass, the path and that the
queue was overridden, and any row passed over as work in flight), the second file and why when one
was taken, what the review found and changed, the validation, the ledger lines, the commit hash,
each idea file written, and which model ran each role. When the pass declined a fix, say what and
why: the idea file records the problem, but the judgement that left it there is recoverable from
nothing else.
