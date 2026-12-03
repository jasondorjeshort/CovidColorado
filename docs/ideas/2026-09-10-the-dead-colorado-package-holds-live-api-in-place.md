---
date: 2026-09-10
kind: chore
---

# Deleting the dead colorado package would free the live API it pins in place

**Deleting the dead `src/main/java/colorado/` package, and the live members only it
uses, would leave the live files describing only what the live program does.**
Everything in `src/main/java/colorado/` except the entry point in
`src/main/java/colorado/CovidColorado.java`, plus the members of live files that only that
package calls.

The file-by-file review passes of 2026-09-10 traced every file in `colorado/`
back to `CovidColorado.old()`, which nothing calls, and found the dead code
pinning live API as it goes:

- `src/main/java/library/ASync.java`: `submit` is called only by `src/main/java/colorado/AbstractChart.java`,
  and `getExecutions` only by `src/main/java/colorado/ChartMaker.java`.
- `src/main/java/charts/Charts.java`: `setDelay`, `useMedian`, `valueDesc`, `value` and
  `getTodayMarker` have no callers outside `colorado/`; `getIncompleteMarker`
  and `ratio` have no callers at all.
- `src/main/java/covid/CalendarUtils.java`: `YEAR` is used only in `colorado/`, and
  `dayToJavaDate` only there and in `getTodayMarker` above.
- `src/main/java/charts/Chart.java`: only `colorado/` constructs one. `src/main/java/nwss/Nwss.java` and
  `src/main/java/charts/ChartSewage.java` name it only as the type argument of
  `ASync<Chart>`, and would take `ASync<Void>` just as well.

Each of those is documented, reviewed and kept compiling for code that never
runs. What it would take: move `main` out of `src/main/java/colorado/CovidColorado.java`
into a live package and update `build.gradle`'s `mainClass`, delete the rest
of `colorado/` along with the members above and `src/main/java/charts/Chart.java`, and
compile. The root `README.md`, which describes the first life, would want a
line saying the code for it now lives only in history.

Not a defect: the dead code runs nothing and computes nothing wrong.
`CLAUDE.md` keeps the package deliberately, and deleting it is the
maintainer's decision to make once, not something a maintenance pass arrives
at.
