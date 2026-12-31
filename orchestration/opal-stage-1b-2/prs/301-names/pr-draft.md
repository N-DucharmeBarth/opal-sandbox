# Estimates by name, data weights, comparisons and start values on the new engine (part of #301)

## What this changes

Fourth step of #301 (part B3). For a model set up with `opal_setup(cfg, engine = "event_walk")`, four more functions work: `opal_estimates()`, `opal_data_weights()`, `opal_compare()` and `init_from()`. The default stays `engine = "0.2.0"`, and its results are the same as before to the last bit, except for start values that `init_from()` put in the wrong row (below).

* **Names.** Estimates are named from the configuration (`cpue:catchability`, `longline:l50`, `recruitment_deviation[2003]`), with the same labels, values, standard errors, bounds and flags as 0.2.0 gives for the same model. With partitions or several versions of a curve, every estimate still has a name of its own. The engine's own names (`rdev_y`) are in one table of the code. When #361 renames one, a line in a second table keeps stored fits readable, and no script has to change.
* `opal_estimates(fit)` and `opal_data_weights(fit)` need no `cfg`, because such a fit holds its configuration. A `cfg` that is not the fit's is an error (`opal_config_mismatch`) that names the tables that differ.
* **`opal_compare()`** compares fits of both engines. The table names the engine, and the printed table lists the rules and forms that differ. The difference of the objectives (`delta`) follows a rule decided by the project lead, 2026-12-30. It is `NA`, with the reason, where the fits have other observations, another distribution or constant for them, or other random effects. It is given with a note where weights, sample sizes, SDs, priors, the number of deviations, the rule of the penalty, catches, a fixed `sigma_r` or bias adjustments differ. Otherwise it is given without a note. `what = "objective"` is new and shows the seven terms of the objective. With `parameters = TRUE`, estimates are matched by name. Those that only one fit has, or that have another unit in each (such as B0 in biomass against B0 as spawning output), are left out and named.
* **`init_from()`** takes a fit of either engine into a configuration for either. The values of a fit of the new engine go to the rows of the same name, so the configuration can have other years, fleets or versions. What cannot be carried over is said. So `init_from()` comes first, and `vary()` or `form()` after it: a version or another selectivity form that the configuration already has keeps its `init`. The bias adjustment is left as it is, with a message where the fit's is another (#373).
* **`init_from()` with the default engine** changes in four ways. When the configuration has other fleets, years or length bins than the fit, or has them in another order, values now go by name instead of by position. So they no longer reach what the fit does not have: an added index, a version added before the call, or another selectivity form keeps its `init`, and a message names it (before, it got the value at its position). And a message (`opal_init_from_fixed`) names the fixed values of the configuration that the fit replaces, such as a steepness, with the call that sets them back. The values themselves were replaced before too. Last, a fit whose configuration has another unit of length, mass or numbers is an error (`opal_init_from_units`): its values used to be written as they were, so 335 mm became 335 cm. The message gives the calls of `setting()` for the units of the fit.

Estimates at a bound now have their configuration name in warnings and checks on both engines, with the engine's name beside it. `get_bounds()` only gets a runtime and keeps the engine's names.

`dev/CONFIG-SPEC.md` describes all this, marked *(proposed)*.

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`; the first replaces the entry on `engine` of the part before:

> - `opal_setup()` has an argument `engine`. With `engine = "event_walk"` the model runs on opal's new engine. Such a model can be built, fitted (also in phases and with random effects), checked, diagnosed, reported, updated, saved and read, its estimates and data weights shown, compared with other fits and used for start values; functions that do not work on it yet say so. The default is unchanged (#301).
> - `opal_compare()` compares fits of both engines, and `what = "objective"` shows the terms of the objective of each fit. With a fit of the new engine, `delta` is `NA` where the observations, their distribution or the random effects differ, and has a note where weights, priors or fixed inputs differ. Other edges of the bins count as other observations, and so does another rule for fish outside them (`tails`) where it leaves some out (#301).
> - `init_from()` places the values of a fitted model by name when the configuration has other fleets, years or length bins than the fit, or has them in another order. Before, they went by position, to the wrong fleet or year, or stopped with an error. An index, a version or a selectivity form that the fit does not have keeps its `init`; to carry values over, call `init_from()` first and then `vary()` or `form()`. Check start values made in this way. It also names the fixed values that it replaces, and stops when the fit has another unit of length, mass or numbers (#301).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

Start values from `init_from()` change where the rows of the configuration are not those of the fit (above). A model started from them has the same objective function, but starts elsewhere.

With the default engine, the results and messages of the four functions are identical to the base of this branch, apart from the new message of `init_from()`, for Opakapaka, `opal_baseline` and a small model with each composition distribution. One warning is gone: `opal_data_weights()` no longer passes on a tibble's warning about a missing column for an index table without a column `index`.

New engine against 0.2.0, legacy preset, fits with Newton steps, estimates matched by name:

| Model | Estimates | Difference of the objective | Largest difference of an estimate (engine scale) |
|---|---|---|---|
| `opal_baseline` | 294 | 1e-12 | 2e-14 |
| `wcpo_bet`, bundled inputs | 270 | 1e-10 | 1e-11 |
| Opakapaka | 127 | 2e-12 | 2e-15 |
| `io_yft` | 310 | 9e-12 | 6e-15 |

Standard errors, data weights and start values are equal within 1e-9.

## What could go wrong

* With compositions there is no `delta` between the default and the legacy preset: the two add the small constant to the proportions and to the numbers. The message names the term.
* With a note, `delta` is not only a difference in fit. The message and the column `differs` say so and name what differs.
* The Dirichlet-multinomial of 0.2.0 and of the legacy preset only has whole fish. At another sample size, observations that differ by no more than this rounding count as the same, so a note is given instead of `NA`. The note then says that the observations may differ too: at a quarter of the sample size, up to 5 of 100 fish moved to other bins can be hidden by it.
* A script that relied on `init_from()` placing the values of one fleet in another by position gets other start values. So does one that adds versions of catchability before the call: both used to start at the fitted value, now they keep their `init`. Call `init_from()` first.
* A script that takes start values from a fit in other units now stops. Nothing is converted, because the length-weight relationship, catchability and the spread of priors would have to be converted too.
* `init_from()` from a new-engine fit does not take over bias adjustments, so the objective at the new start can differ from the fit's. A message says so.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (below)
- [x] Backward compatibility considered, and any breaking change documented (objects and files of contract v6 work as before)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

The whole suite with `NOT_CRAN=true`: 200 files, 53,201 expectations passed, none failed, on the commit before the last one (the last only changes how `opal_compare()` reads an older data list; the test files that use it were run again), 44 tests skipped (extended tests, or no library of opal 0.2.1). The extended tests of the eight files this change touches or affects, and the comparison with opal 0.2.1 for all its models, were run too: none failed or skipped.

The specification tests `test-spec-301-estimates.R` pass unchanged, and "two indices have each their own q and bounds" in `test-spec-301-order.R` is the original again.

New: `test-names-v7.R`, `test-compare-v7.R` and `test-names-models-v7.R` (whole fits of the four bundled models on both engines; three of them are extended tests). Names are also worked out from the table by a second function, and standard errors from a Hessian by differences. Of 150 mistakes made on purpose in the code, 140 were noticed at first and nine more after additions to the tests. The last one changes nothing today, because no parameter has both a target and a version.

Changed tests: `test-opal-gate.R` used `opal_compare()` as its example of a refused function and now uses `plot_cpue()`, with the same expectations. One line of `test-values-v7.R` expects the label of an estimate at its bound, not only the engine's name. Two slow tests of `test-object-v7.R` read fewer samples and keep repeated results; no expectation changed. Nine mistakes made on purpose in the messages they check give the same number of failures with the old and the new form of both tests.

Test-time rationale: `test-names-v7.R` (about 30 s), `test-compare-v7.R` (about 70 s) and `test-names-models-v7.R` (about 20 s, one model) are new; most of their time is building models for both engines. The two shortened tests of `test-object-v7.R` take 40 s instead of 108 s on the same machine, with three processes running. The table of test times has the rows of CI run 52696246912, from before this change.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Gqj1Egw1SmvZ8DR8H
