# Profile plots by component of the objective and by fleet

## What this changes

`plot_opal_profile()` shows which data, penalties or priors determine a parameter, and which of them disagree.

```r
fit <- opal_profile(fit, "B0", c(3000, 4000, 5000, 6000, 7000))
plot_opal_profile(fit)                                  # the whole objective
plot_opal_profile(fit, type = "components")             # one line for each component
plot_opal_profile(fit, type = "fleets")                 # a panel for each, one line for each fleet or index
plot_opal_profile(fit, type = "fleets", component = "length_composition")
```

* In the new plots each line is the change from its own lowest value, the total or the sum of a panel is thick, and a vertical line marks the estimate. A value that could not be fitted is a gap, a point that failed its checks a cross. Many lines differ in colour, line type and point.
* **Lines join the points** in every type, also in the default plot, which had points only. `line = FALSE` gives that plot back. The lines are straight.
* In `"fleets"` each panel has its own axis, which the caption says; `"components"` compares their size.
* `min_fraction` (0.01) leaves out lines that change by less than that share of the largest change of a single line in their panel. The caption names them. What does not change at all, such as the prior of a fixed parameter, is left out without a word.
* In a model with random effects the components do not add up to the objective. The difference is a line of its own.
* **The numbers.** A profile of the new engine has a new table, `opal_derived(x, "profile")$fleets`: the objective of each value by component and `target` (index, fleet, or parameter of a prior), with the weights. What has a weight of 0 has no row. The rows add up to `components`. It adds about 1% to a stored profile; an older one gets it from its points. The help says which table is which, with an example that puts the terms side by side.
* `opal_profile()` of a parameter that is fixed names `opal_grid()` as the way to compare values, with a call to copy.
* `type = "components"` works on both engines, `"fleets"` on the new one (`opal_setup(engine = "event_walk")`).

The idea of both plots is r4ss's (`SSplotProfile()`, `PinerPlot()`; Taylor et al. 2021). The help credits it. The code is opal's own.

### NEWS entries

Go under `# opal 0.2.9002 (development version)`:

> - `plot_opal_profile()` can show a profile by component of the objective (`type = "components"`) and, on the new engine, by fleet, index and prior within each component (`type = "fleets"`), like the plots `SSplotProfile()` and `PinerPlot()` of the package r4ss. The profile has the terms by fleet in the table `fleets`.
> - `plot_opal_profile()` joins the points of a profile by lines. `line = FALSE` leaves the lines out.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

* The plots show the terms of the penalised objective. A component whose lowest value is far from the estimate is a sign of conflict, not a test of it.
* With more than about ten fleets the small lines lie on each other. A larger `min_fraction` or `component =` helps.
* The default plot looks different from before: it has a line between the points and a vertical one at the estimate.
* The default plot has the change from the fit, the new ones the change from each line's lowest value.

`vignettes/assessment-tools.qmd` has the plot by component.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, with all examples, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

The whole suite with `NOT_CRAN=true` and opal installed: 220 files, 56,302 expectations passed, none failed, 42 tests skipped (extended tests, self-tests and benchmarks, or no library of opal 0.2.1). The extended test of names on the four bundled models was run too (59 expectations, none failed). The article `assessment-tools.qmd` renders. After that only the look of the plots changed (axis, titles, crosses), and the four test files concerned were run again.

New: `test-profile-plots.R` (about 20 s): the parts against their component, `opal_data_weights()`, the report and a prior by hand; weights; the lines of both plots against the tables; gaps, failed points, lines that are left out, labels, random effects, both engines and both forms of names. All 38 mistakes made on purpose are noticed, two only after changes to the tests.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HY68tBcj9J14nytev
