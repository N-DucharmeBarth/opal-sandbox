# Profile plots by component and by fleet: notes

Branch `profile-plot-components` from `301-parameter-names` 0464cfb6, on the fork as `tmp-profile-plot-components`. `brief.md` is the task.

## What was done

* **`R/opal-profile-plots.R`** (new): the terms, the lines and `plot_opal_profile()`, which moved there from `opal-sensitivity.R`.
* **Table `fleets`** of a profile on the new engine: `value`, `component`, `target`, `objective`, weighted. Indices and compositions come from
  the code of `opal_data_weights()` (`.opal_weigh_v7()`), which also gives the components, from one numeric pass; before, `opal_report()` made that pass. Priors
  are summed by parameter.
* **`type = "total"`** is the plot as it was, now with a line. **`"components"`** works on both engines. **`"fleets"`** on the new one; on
  0.2.0's an error that names `"components"`.
* An older profile gets the table from its stored points.

## Choices to look at *(proposed)*

1. **`min_fraction` is a share of the largest change of a single line in the panel**, not of the total as in r4ss: fleets that pull against each other can leave a flat sum, and
   then a share of the sum would leave nothing out. The caption names all that is left out.
2. **Random effects.** The components are those at the estimated random effects and do not add up to the objective, in which these are integrated out. The
   difference is the line "Integration of random effects".
3. **Lines** (the option decided by the project lead, 2027-01-01): `line = TRUE` in all three types, on by default *(proposed)*; straight, broken at a value that was not fitted.
4. **The default plot** keeps the change from the fit, the two new ones have the change from each line's lowest value, as r4ss. The help says so.
5. A sum is not drawn where a panel has one line only.

## Measured

| Model | Values | Fleets to components, largest difference | Components to objective | Rows of `fleets` | Bytes | Whole stored profile |
|---|---|---|---|---|---|---|
| Opakapaka | 9 | 7e-13 | 9e-13 | 117 | 5,848 | 817,536 |
| io_yft | 5 | 4e-12 | 1e-11 | 145 | 7,784 | 764,176 |
| opal_baseline | 3 | 9e-13 | 5e-12 | 54 | 4,168 | 488,280 |
| wcpo_bet, bundled inputs, `log_B0` = 15 (one index) | 3 | 1e-10 | 1e-10 | 27 | 2,640 | 391,888 |

About 1% of a profile. Opakapaka from 3,000 to 7,000 gives the numbers of the brief: at 3,000 the deviations of recruitment rise by 13.7. The index changes by at most 1.1 of 19, 6%, so it shows at the default fraction of 1%.

The pictures (`<model>-components.png`, `<model>-fleets.png`) were looked at. Changed after that: distant colours for neighbours among many
lines, line types from four lines on, fleets in the order of the configuration, numbers without exponents, room between panels.

## Sources

r4ss 1.56.0: the help of `PinerPlot()` and `SSplotProfile()` was read for the idea, not the code. Its citation is that of `citation("r4ss")`; authors, title, volume, pages
and DOI of Wang et al. (2014) are from Crossref. r4ss's help says that the name "Piner Plot" comes from the CAPAM selectivity workshop of 2013 and that Kevin
Piner is not the originator of the idea, so the help here says "often called".

## Checks

Whole suite on 566fb743 with opal installed, one process per file, counted from testthat's results: 217 files, 55,642 passed, 1 failed, 42 skipped. The
failure was the test in `test-opal-gate.R` that looks for readers of `$engine`: a local copy of `.opal_parameter_spec`. 2da0cf2e reads the table itself (one
statement, same result); `test-opal-gate.R` (377) and `test-profile-plots.R` (153) pass on it, so 55,643 in all. Extended `test-names-models-v7.R` 59 passed.
`R CMD check` on 566fb743 (no manual, vignettes or tests; all examples) 0 errors, 0 warnings, the 2 known notes. `assessment-tools.qmd` rendered, its new figure looked at.
15 mistakes on purpose, all noticed at first.

## The review of 2da0cf2e

| Finding | Done |
|---|---|
| A1 | One fitted value: each plot has its points, and the caption of the new ones says that nothing changes. Sums are no longer dropped with their fleets |
| A2 | Tests for the vertical line of a deviation, the fraction by panel and the thick line |
| N1 | The caption names only what changes and is left out; the help says so |
| N2 | With `min_fraction = 0` nothing that changes is left out, so the sentence is not there |
| N3 | A fleet or index labelled "Sum" becomes "Sum (<fleet>)" |
| N4 | From four lines on they differ in colour, line type (4) and point (5), which come back together after 20 lines only. In `io_yft` fleets 01 and 07, and 05 and 14, differ in both. Crosses for failed checks are explained in the caption in place of a legend |
| N5 | No messages of ggplot2 with one value or a gap |
| N6 | The panel stays, with its sum |

9 more mistakes on purpose: 8 noticed at first, one (a flat sum of fleets that cancel each other) after an addition to the tests.

**Checks on 98267f20** (frozen for Gemini): whole suite with opal installed, counted from testthat's results: 217 files, 55,685 passed, 0 failed, 42 skipped.
Extended `test-names-models-v7.R` 59 passed. `R CMD check` (no manual, vignettes or tests; all examples) 0 errors, 0 warnings, the 2 known notes. `assessment-tools.qmd` renders.

## Gemini's review of 98267f20

dev 09672bb7 and the follow-ups 91d7a850 (opal pull 450) are merged, without conflicts.

| Finding | Done |
|---|---|
| B1 | Commas from 1,000 on; smaller numbers as ggplot2 writes them |
| B2, B3 | A table that is absent stays NULL in both forms of names, also for an older profile |
| B4 | Crosses in the legend where no point passed; no warning |
| S1 | No row for an index or a composition with weight 0. `.opal_weigh_v7()` gives the weight with each term for that; `opal_data_weights()` itself is unchanged |
| S2 | Components that are 0 everywhere have no line; a sum goes where only one line of its panel changes; "Only one value was fitted" and "Nothing changes ..." are two sentences |
| S3 | Type and point go by the place of the colour in the sequence, so lines with close colours always differ in both; tested for 1 to 50 lines |
| S4 | The vertical line is tested with the second catchability, by both names, and the order of the fleets in a plot where the first one is left out of a panel |
| N1 to N4 | Done; the labels of the fleets are those of `.opal_plot_fleet_labels()` |
| Questions 1, 2, 4 | Internal names of priors in the internal table; the share of the largest single line; the estimate in the total view, on both engines |

14 more mistakes on purpose: 13 noticed at first, one (commas in the plot) after the test was changed.

**From the usability review (finding 14):** the error for a fixed parameter points to `opal_grid()`, with a call that a test runs where the parameter has one value
(10% less than it is, inside the bounds), and in words otherwise. The y axis of the two new plots is "Change in objective (negative log-likelihood, priors and
penalties)"; the total had "Change in penalised objective" already. The x axis has the unit wherever `opal_estimates()` has one: "B0 (t)" in a model with opal's default
fecundity. In the bundled models fecundity was given, so spawning output is not known to be biomass and B0 has no unit, there as here.

**Checks on 7dc80c91**, pushed as `tmp-profile-plot-components` and `profile-plot-components`: whole suite with opal installed, counted from testthat's results: 220 files,
56,302 passed, 0 failed, 42 skipped. Extended `test-names-models-v7.R` 59 passed. `R CMD check` (no manual, vignettes or tests; all examples) 0 errors, 0 warnings, the 2
known notes. `assessment-tools.qmd` renders. No conflict with dev 09672bb7 or the follow-ups 91d7a850, which are both in it.

## The check of 7dc80c91, head d8937e57

F1: the total has the x axis of the other two. F2: the y title is "Change in objective", and the caption says what the objective is. F3: crosses are larger and on white, so they
show on the thick line. F4: gone. Files concerned run again: `test-profile-plots.R` 541, `test-profile-v7.R` 358, `test-profile-points-v7.R` 97, `test-assessment-tools.R` 76, 0 failed
or skipped. The whole suite and `R CMD check` were not repeated: only `R/opal-profile-plots.R` and its test changed.

## dev ad188e19 merged (448, 449, 450), head 4cf2b606

One conflict, in `.opal_weigh_v7()` of `R/opal-data-weights.R`: dev's argument `vulnerable_unfished` and the column `lambda` of this branch, both kept. A test more: the parts add up
with `catchability_unit` "uncentred" and hyperstability. Whole suite with opal installed, counted from testthat's results: 222 files, 56,778 passed, 0 failed, 42 skipped. Extended
`test-names-models-v7.R` 59 passed. `R CMD check`: 0 errors, 0 warnings, the 2 known notes. `assessment-tools.qmd` renders.

## Copilot on opal pull 454 (4cf2b606), fixed on `tmp-plots-next`

True: with one prior, on a fixed parameter (legacy preset, `prior_mapped_only = FALSE`), `type = "fleets", component = "prior"` drew it as a flat line. Now only sums stay where nothing
changes, and without a sum the plot has the values and the estimate alone, with the subtitle "Nothing changes between the values that were fitted." Tested, 2 mistakes on purpose
noticed; `test-profile-plots.R` 552 and `test-profile-points-v7.R` 97 pass. The whole suite was not repeated.

## `tmp-usability-next` 455f21a5 merged into `tmp-plots-next`, head 57dae767

One conflict, in the messages of `dev/CONFIG-SPEC.md`: `profile_parameter` is this branch's row, `names_argument` the other's. Whole suite with opal installed, counted from testthat's
results: 236 files, 58,651 passed, 0 failed, 42 skipped. Extended `test-names-models-v7.R` 59 passed. `R CMD check`: 0 errors, 0 warnings, the 2 known notes. `assessment-tools.qmd`
renders. `profile-plot-components` is still at 4cf2b606.
