# Estimates by name, data weights, comparisons and start values on the new engine (part of #301)

## What this changes

Fourth step of #301 (part B3). For a model set up with `opal_setup(cfg, engine = "event_walk")`, four more functions work: `opal_estimates()`, `opal_data_weights()`, `opal_compare()` and `init_from()`. The default stays `engine = "0.2.0"`, and its results are the same as before to the last bit.

* **Names.** Estimates are named from the configuration (`cpue:catchability`, `longline:l50`, `recruitment_deviation[2003]`), with the same labels, values, standard errors, bounds and flags as 0.2.0 gives for the same model. With partitions or several versions of a curve, every estimate still has a name of its own. The engine's own names (`rdev_y`) are in one table of the code. When #361 renames one, neither a stored fit nor a script has to change.
* `opal_estimates(fit)` and `opal_data_weights(fit)` need no `cfg`, because such a fit holds its configuration. A `cfg` that is not the fit's is an error (`opal_config_mismatch`) that names the tables that differ.
* **`opal_compare()`** compares fits of both engines. The table names the engine, and the printed table lists the rules and forms that differ. The objectives are compared (`delta`) only when they are made of the same data, weights and priors. Otherwise `delta` is `NA` and a message names the terms that differ. `what = "objective"` is new and shows the seven terms of the objective. With `parameters = TRUE`, estimates are matched by name, and those that only one fit has are named.
* **`init_from()`** takes a fit of either engine into a configuration for either. The values of a fit of the new engine go to the rows of the same name, so the configuration can have other years, fleets or versions. What cannot be carried over is said. The bias adjustment is left as it is, with a message where the fit's is another (#373).

Estimates at a bound now have their configuration name in warnings and checks on both engines, with the engine's name beside it. `get_bounds()` only gets a runtime and keeps the engine's names.

`dev/CONFIG-SPEC.md` describes all this, marked *(proposed)*.

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`; the first replaces the entry on `engine` of the part before:

> - `opal_setup()` has an argument `engine`. With `engine = "event_walk"` the model runs on opal's new engine. Such a model can be built, fitted (also in phases and with random effects), checked, diagnosed, reported, updated, saved and read, its estimates and data weights shown, compared with other fits and used for start values; functions that do not work on it yet say so. The default is unchanged (#301).
> - `opal_compare()` compares fits of both engines, and `what = "objective"` shows the terms of the objective of each fit (#301).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

With the default engine, the results and messages of the four functions are identical to the base of this branch for Opakapaka, `opal_baseline` and a small model with each composition distribution. One warning is gone: `opal_data_weights()` no longer passes on a tibble's warning about a missing column for an index table without a column `index`.

New engine against 0.2.0, legacy preset, fits with Newton steps, estimates matched by name:

| Model | Estimates | Difference of the objective | Largest difference of an estimate (engine scale) |
|---|---|---|---|
| `opal_baseline` | 294 | 1e-12 | 2e-14 |
| `wcpo_bet`, bundled inputs | 270 | 1e-10 | 1e-11 |
| Opakapaka | 127 | 2e-12 | 2e-15 |
| `io_yft` | 310 | 9e-12 | 6e-15 |

Standard errors, data weights and start values are equal within 1e-9.

## What could go wrong

* `delta` between the default and the legacy preset leaves out two small differences: the rule of the penalty where the penalty is 0 in both fits, and where a composition constant of at most 1e-7 is added. The second changes the objective by up to 6e-5 in the models tried.
* A vector that the engine renames is recognised in a stored fit by its order and length. If two vectors of the same length were renamed and swapped in one version, their names would be mixed up.
* `init_from()` from a new-engine fit does not take over bias adjustments, so the objective at the new start can differ from the fit's. A message says so.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (below)
- [x] Backward compatibility considered, and any breaking change documented (objects and files of contract v6 work as before)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

The whole suite with `NOT_CRAN=true`: 193 files, 51,435 expectations passed, none failed, 44 tests skipped (extended tests, or no library of opal 0.2.1). The extended tests of the eight files this change touches or affects, and the comparison with opal 0.2.1 for all its models, were run too: none failed or skipped.

The specification tests `test-spec-301-estimates.R` pass unchanged, and "two indices have each their own q and bounds" in `test-spec-301-order.R` is the original again.

New: `test-names-v7.R`, `test-compare-v7.R` and `test-names-models-v7.R` (whole fits of the four bundled models on both engines; three of them are extended tests). Names are also worked out from the table by a second function, and standard errors from a Hessian by differences. Of 47 mistakes made on purpose, 42 were noticed at first. Four more are noticed after additions to the tests. The last one changes nothing today, because no parameter has both a target and a version.

Changed tests: `test-opal-gate.R` used `opal_compare()` as its example of a refused function and now uses `plot_cpue()`, with the same expectations. One line of `test-values-v7.R` expects the label of an estimate at its bound, not only the engine's name. Two slow tests of `test-object-v7.R` read fewer samples and keep repeated results; no expectation changed. Nine mistakes made on purpose in the messages they check give the same number of failures with the old and the new form of both tests.

Test-time rationale: `test-names-v7.R` (about 25 s), `test-compare-v7.R` (about 45 s) and `test-names-models-v7.R` (about 20 s, one model) are new; most of their time is building models for both engines. The two shortened tests of `test-object-v7.R` take 40 s instead of 108 s on the same machine, with three processes running. The table of test times has the rows of CI run 52696246912, from before this change.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Gqj1Egw1SmvZ8DR8H
