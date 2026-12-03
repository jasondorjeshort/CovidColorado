---
name: review-oldest-java
description: Select CovidColorado's least-recently-touched tracked Java file that the review ledger does not yet list, and give it one focused maintenance review (correctness, stale contracts, Javadoc and comments), committed with its ledger line. Use for spare-time codebase review, when asked to review the oldest Java file, or with a path to review that file instead of the queue head.
---

# Review Oldest Java

Use repository age as a queue for one focused maintenance pass. The goal is to bring an overlooked
file up to current standards, not to reward age with comments that merely restate the code.

The coordinator runs this skill: it selects the file, briefs the `coder` for the pass (`brief`
skill), has the `reviewer` read the result, and has the `runner` commit it (`commit` skill).
Nothing here pushes; a push is the owner's request to a fresh `pusher`, as for any other work.

## Select the file

Run from the repository root (a read-only Git query, not a build):

```powershell
powershell -NoProfile -File .claude/skills/review-oldest-java/scripts/find-oldest-java.ps1
```

The first row is the target. The script considers Java paths tracked in Git's index and defines a
path's last touch as the commit with the greatest committer timestamp that names its current path,
so a rename counts as a touch. The oldest last touch wins; path order breaks ties. A tracked file
with no commit yet is reported separately and is not a candidate.

A path named in the ledger, `.claude/skills/review-oldest-java/reviewed.txt`, leaves the queue
permanently. This is one pass over every file, not a rotation: a file that has had its pass is
done, and no later commit to it puts it back. The ledger is an exclusion list, and the queue is
whatever is left in Git-touch order, oldest first.

Nothing compares the ledger date against anything, and that is deliberate. Ordering on the later of
"was committed" and "was reviewed" is what a repeating queue would need, and it costs more than it
buys: the date is a day and Git's timestamp is an instant, so a pass committed after 18:00 in a
UTC-6 zone lands in the next UTC day and its own commit voids the line it had just written. The
date on each line is history, not a key.

Dead ledger lines (an untracked path, or a second line for a path already recorded) are reported as
sweepable and change nothing. A path is untracked once its file is deleted or renamed, which is the
only way an entry stops meaning anything.

When the last unreviewed file is gone the selector says so and returns no rows. That is the end of
this pass over the tree, not a signal to start again. A different kind of review later wants its
own skill and its own ledger rather than a second lap through this one.

After a handful of old helpers under `src/main/java/library/`, the queue runs into a large block of
`src/main/java/colorado/` files that share one commit date and are therefore ordered by path alone.
That package is the program's first life (Colorado case data by infection date) and nothing on the
live path reaches it, so it is both the oldest code in the tree and the least worth improving.
Review such a file as archaeology: read it, say what it was for and that it is unreachable, and
write the ledger line. Do not modernize dead code, and do not delete the package from a review
pass: that is a decision the owner makes once, not something a maintenance pass arrives at one file
at a time. A pass that turns up a reason the package should go records it as an idea, not an edit.
`src/main/java/colorado/CovidColorado.java` sits in that block and is the exception: it is the
program's `main`, so it gets a real review.

A path given as an argument replaces the selector's choice, so
`/review-oldest-java src/main/java/sewage/Abstract.java` reviews that file and not the queue head.
Age is a good proxy for "nobody has looked at this lately" and a blind one: it cannot see that a
file matters. The argument is how a person supplies what age cannot, and with a dead package
occupying much of the queue it is how most useful passes here will start. Nothing after selection
changes (same bound, same validation, same ledger line, same commit), so a named pass costs the
queue exactly the one file it names.

Three arguments are refused rather than obeyed. A path that is not a tracked Java file is a typo,
not an instruction. A path already in the ledger has had its pass, and this skill does not do second
ones; say so and stop. A dirty path is the conflict described below, reported the same way.

Do not name a file that is under active work. The ledger is an exclusion list, so a pass does not
review that file early, it retires it permanently, at the moment it is changing most and a review
of it is worth least. Age order already defers whatever every commit touches; leave that working.
The argument is for the opposite kind of file: quiet, live, and more load-bearing than its
quietness suggests.

The selector's Status column shows whether the target carries staged or unstaged work; check
`git status --short -- <path>` again before briefing if time has passed. A dirty target is a
blocker: do not overwrite it, and do not quietly choose a different definition of "oldest". Report
the conflict, name the next clean row so a person can pass it as the argument, and stop.

Note `git rev-parse HEAD` at selection, and put the selected path, full commit hash, date and
subject in the coder's brief and later in the commit message, so the queue decision is
reproducible. A named pass records the path and that it was named, which is the whole of its
selection reasoning. A tree that does not compile on arrival is also a stop: report it and change
nothing; it is not this pass's mess to commit around.

## Brief the coder

The brief names the target, the HEAD noted at selection, this skill's two sections below (Review
the file, and Validate and write the ledger line) as the procedure, and the report wanted: what was
read, what was found and changed, what was declined and why, every idea file written, the
validation run and what it printed, the ledger line, and `git status --short`. The coder does not
commit.

## Review the file

Read `CLAUDE.md`, `docs/HANDOFF.md`, and from `docs/reference/README.md` only the one or two docs
that own the selected subsystem. Read the whole selected file, its history, and its principal
callers or implementations. For a small interface or facade the contract may live mostly in those
related types; review enough of them to document the selected file truthfully. Where the file leans
on a library's contract (the order a CSV parser hands back records, what a null return means, which
exception says what), read the library's source rather than recalling it; Gradle's cache keeps the
sources jar beside the binary.

Look for correctness problems and stale contracts before documentation gaps. In this repository
also look for:

- A behaviour, invariant or entry point that the owning `docs/reference/` file describes and the
  code no longer matches, or a touched method whose Javadoc no longer describes it.
- A commented-out line or a `System.exit` left behind from narrowing a run down to one chart.
- Whether the file is live. Nothing on the `src/main/java/nwss/Nwss.java` path reaches the rest of
  `src/main/java/colorado/`, so an apparent fix there is archaeology or a mistake about which half
  of the program is running.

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
reading the code, such as a run that reproduced it. An improvement the code is not wrong
for lacking becomes an idea of `kind: feature`, `chore` or `question`. The pass writes no block on
it; the `triage` skill does that. Name the anchor in path form and the commit the file was read at.

A doc that describes a behaviour the code was built to have and does not deliver is not a stale
doc. The rule that the code wins is for a doc the code moved out from under; a mechanism present in
the code that cannot fire (a counter nothing can increment, a branch the wiring excludes) is a
defect in the code, and the doc is the record of what it was for. Record it as a bug and leave the
doc saying what was meant, rather than editing the intent down to match the accident.

The opposite also happens: something looks wrong and on reading turns out to be deliberate, or
constrained by something invisible from where the reader stands. Write the reason at the site, as a
comment or Javadoc line. Otherwise the next review reads the same code and reaches the same wrong
conclusion.

A contract that is claimed and not pinned usually cannot be closed here. Nothing can hold a claim
still without tests; what a pass can do is make the claim and its reasoning visible at the site, in
a Javadoc line or a comment that says what the caller must guarantee and why. Where the claim looks
wrong rather than merely unpinned, that is a bug idea. Do not stand up a test harness from inside a
maintenance pass; adding one is its own decision.

Concluding that a file needs nothing is a supported result. Age selects the quiet corners of the
tree, and some of what surfaces is quiet because it is finished, some (most of
`src/main/java/colorado/`) because it is dead. Reach that verdict the same way as any other, by
reading the file, its history, its callers and the docs that own it, and defend it in the report:
what was checked and why nothing was warranted. An unexplained no-op and a review padded out to
justify itself are the same failure pointed in opposite directions.

Bring touched code up to `.claude/rules/java.md`:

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
change still takes it, since a malformed one is a compile error like any other. A change to what the
program computes or draws needs `./gradlew run` and a reading of what it printed and drew; say which
check the pass got. A pass that touched no Java (a no-op, or one whose only product is an idea file)
needs neither beyond the post-edit hook's path check on what it wrote.

Every pass ends by appending its line to the ledger: the ISO date, a space, and the reviewed path.
That includes a pass that found nothing and one whose only product is an idea file. The line
records that the review happened, which is what takes the file out of the queue.

The queue advances the moment the line is written: the selector reads the ledger from the working
tree, not from `HEAD`. So the line is written last, after validation, and a pass that dies between
writing it and committing has retired a file with no commit to say why. The selector warns when the
ledger is dirty for exactly that reason; treat the warning as the previous pass's unfinished commit
to complete, not as a queue to skip past. Never edit code merely to advance the queue: an honest
no-op line is the supported way past a file that needs nothing.

A pass that deletes its target writes no line. A deleted file leaves the queue by ceasing to exist,
and a line naming a path Git no longer tracks is reported as sweepable the moment it is written.
The commit that removed the file is the better record: it says what was read and why the file went.

## Review and commit

The `reviewer` reads the pass's diff (code, docs, idea files and the ledger line) as the one
independent read; fixes go back to the coder by the review file's path, as the agreement has it.
A pass the review drops reverts its ledger line with the rest of its diff, so the file returns to
the queue.
Before briefing the runner, compare the current `HEAD` with the one noted at selection. If it
moved, check whether an intervening commit touched the target or its direct documentation; if one
did, have the coder re-read the file and its diff against the new base, and rerun the selector,
before anything is staged.

The `runner` commits the pass through the `commit` skill, as one commit: what the pass changed, the
idea files it wrote, and its ledger line together. Do not split the ledger line, or documentation
paired with a change, into a commit of its own. For a no-op the commit is the ledger line alone,
and its message carries the verdict: what was read and why it warranted no change. A no-op whose
reasoning exists nowhere is indistinguishable later from a pass that skipped the work.

The coordinator's report gives the age evidence (or, for a named pass, the path and that the queue
was overridden), what the review found and changed, the validation, the ledger line, the commit
hash, and each idea file written. When the pass declined a fix, say what and why: the idea file
records the problem, but the judgement that left it there is recoverable from nothing else.
