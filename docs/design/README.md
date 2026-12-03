# Design

What we build and why. The program predates this layout, so there are no `00`-`06` design docs:
how each subsystem works today is in `../reference/`. A proposed change that does not exist yet
goes in `proposals/`; a decision goes in `decisions/`.

| Path | Purpose |
|------|---------|
| `proposals/` | Draft proposals for major choices; each gets a critic pass before becoming an ADR |
| `decisions/` | Architecture decision records (ADRs), one per decision |

Major choices (language, toolkit, API, storage, protocol, build system, core dependencies) follow
the proposal, critic, ADR process in `CLAUDE.md`. Technical choices are settled by agents; what
humans see and touch (the charts) is settled with the owner.

Decisions so far (this tree's own, in `decisions/`; Hatchery's records, the practice this tree inherits, are indexed in [`../hatchery/decisions/README.md`](../hatchery/decisions/README.md)):

- [`0001-adopt-hatchery.md`](decisions/0001-adopt-hatchery.md): adopted the Hatchery practice; carries the base line and the departure table.

The rest of `docs/` (handoff, ideas, reference, findings) is mapped in [`../README.md`](../README.md).
