---
verified: 2026-09-09
source: observed
---

# Chart building

Covers the code in `src/main/java/charts/` and `src/main/java/myjfreechart/`.

JFreeChart, PNGs, one folder tree on one machine. The interesting parts are the axis bounds, which
exist because of specific failures, and the naming rule, which is what lets charts be added without
registering them anywhere.

## Entry points

`src/main/java/nwss/Nwss.java` `build()` calls `src/main/java/charts/ChartSewage.java` `mkdirs()`,
then queues every chart onto an async pool: `createSewage` for each plant, county, state, region and
the nation, and `buildVocSewageCharts` for each lineage set. Nothing else in the program draws.

The charts worth looking at (the conditions at the `openImage` calls in
`src/main/java/charts/ChartSewage.java` decide which, today the national and Colorado ones) are
queued in `src/main/java/library/OpenImage.java` as they are saved, and the `open()` at the end of
`build()` shows them all in one IrfanView thumbnail window once the pool has drained. One window at
the end replaced one window per chart as it was saved, which meant up to eleven windows mid-run, and
which eleven depended on thread timing.

## The naming rule

Every sewage chart is built from a `sewage.Abstract` and named after it, by that object's
`getChartFilename()`. A new kind of aggregate needs no registration anywhere in `charts/`: implement
the four abstract naming methods and it charts itself. That is why there is no list of chart types
to keep up to date, here or in the code.

The filename may contain a subdirectory (a plant's is under `plants`, a county's under `counties` and
then its state) and nothing creates those at save time. `src/main/java/charts/Charts.java`
`saveBufferedImageAsPNG` mkdir's only the folder it was handed, and mkdir is not recursive. So the
directory tree is made up front by `mkdirs()`, which for the same reason must create `TOP_FOLDER`
before `FULL_FOLDER` before the folders under it, and by `reportState()`, which makes one directory
per state under `counties`. A new nested filename that nobody added to `mkdirs()` fails at save
time, not at startup.

`createSewage` draws one recent chart and five all-time ones at increasing smoothing windows. A
smoothed point is the mean of the normalized readings in its trailing window over the days of that
window that have one, and a window with no reading gets no point
(`src/main/java/sewage/Abstract.java` `makeTimeSeries`). So a plant sampling twice a week is drawn at
its own level rather than at two sevenths of it, a gap wider than the window is spanned by a
straight segment rather than dropping the line off the bottom, and a smoothed line ends where its
data does, leaving the same empty space on the right that a recent chart's x-axis shows.

It catches `Throwable`, logs the series name, and rethrows: with a few thousand charts on a thread
pool, an unlabelled stack trace does not tell you which series was bad. The catch is that wide on
purpose: the failure it exists for is the tick-allocation `OutOfMemoryError` below, which is an
`Error` and not a `RuntimeException`. Rethrowing labels the failure and does not stop the run: the
code pool prints and drops an `Exception`, and an `Error` comes back through `ASync`'s wait
(`src/main/java/library/ASync.java`) as an `ExecutionException` that is printed and dropped too. The
series loses only those of its six charts not yet drawn.

## Axis bounds, and why

Sewage charts use a logarithmic y-axis floored at 0.01 and capped at `1E6`. The cap is not cosmetic.
A fit extrapolated far enough overflows `exp()` to infinity, and JFreeChart's `LogarithmicAxis`
counts its ticks by casting log10 of each bound to an int, so an infinite top becomes
`Integer.MAX_VALUE` decades of ten ticks each, allocated until the heap runs out; a finite range,
however wide, costs ten ticks a decade. The lineage absolute charts start at 0.01 whatever the data
and set no cap, so the guard there is on the data instead: `VocSewage` `addAbsolute`
(`src/main/java/variants/VocSewage.java`) drops a lineage point that is not finite before it can
reach the axis, and both `getCollectiveFit` overloads skip an overflowing term, which covers the
summed and strain lines.

The relative lineage charts use `src/main/java/myjfreechart/LogitAxis.java` with a peak of 100,
because that is the axis on which competing lineage shares are readable. A logit axis cannot
represent 0 or 100, so `VocSewage` `addRelative` drops any point at or beyond either end: a lone
lineage on a thin day is genuinely 100%, and a runaway extrapolation is genuinely off the scale, and
both would otherwise take the whole chart down.

A recent chart's x-axis runs to wall-clock now, not to the last day of data, and starts 180 days
back or at the last inflection, whichever is earlier. This is a deliberate way of showing
staleness: data that stopped arriving shows up as empty space on the right. That is how the CDC's
archiving of the old datasets was noticed. Its y-axis is not narrowed with it: the range axis is
sized to the whole series when it is set on the plot, before the x-axis is narrowed, and a
domain-axis change does not resize it.

## Lineage charts

Three shapes, from one `VocSewage`: absolute (log axis, sewage times prevalence), relative (logit
axis, share of the total), and a cumulative bar chart. The first two are drawn several ways (with
and without fits and legends, and grouped by strain instead of by lineage) and the cumulative one by
strain and by lineage. The absolute chart, with fit and legend, is then drawn once more for each
lineage alone, one PNG each, under the `variants` folder.

Those per-lineage files are named for the sewage series, the lineage, and the `Voc`'s id. The
sewage name is what keeps the national and Colorado charts apart: `src/main/java/nwss/Nwss.java`
hands the same `Voc` object to both `VocSewage`s, so `vocId` is identical for the two and never
separated them: `vocSewage.sewage.getName()` is the part of the name that differs. The id separates
one `Voc` from another within a run, which is the LAPIS pull from any hand-exported cov-spectrum
CSV.
