# Fit outputs by name and in table units

## What this changes

For a model built from a configuration, the fit now reads back in the configuration's names and units. Objects without that record (0.2.0 objects, data lists, the bundled fits) keep their engine names.

This builds on the form registry (#297): the age slot names are in the registry's slot tables, so **merge #297 first**.

* **`opal_estimates()`** returns one row per estimate of every parameter block, not only selectivity: the keys of `cfg$parameters`, a label, the value and standard error in table units (`se_method` `"delta"` or `"direct"`), `effect` (random effects are predictions), `shared`, `at_bound`, `origin` and the engine name. Code that assumed only selectivity rows should filter on `parameter == "selectivity"`. `B0` has the unit mass units times count units while spawning output is mature biomass, else none. `year` is the model year, as `parameter_values(years =)` takes it.
* **Arguments that do not belong to the fit are errors.** A `cfg` with other fleets, indices, catchability periods, ages, model steps, calendar or units, and an `sdreport` of other estimates or random-effect modes. A computed `sdreport` is made at the fit's own estimates, also after other evaluations of the objective.
* **Bounds:** `metrics$at_bounds` gains `label`; warnings and the progress line read `label (engine name)`, and give the bound in table units, then the engine's value. `summary()` and `opal_compare(parameters = TRUE)` name every parameter.
* **OSA** datasets are `CPUE <index>`, `LF <fleet>`, `WF <fleet>`, with calendar `year` (the one the step ends in), `season` and `time`; the time plot is against calendar years, with panels in index and fleet order.
* **`plot_composition()`** names panels by fleet and time; `fishery =` takes fleet ids or labels, and an unknown or ambiguous one is an error. A label that two fleets share gets the id added. A number that is not a fleet's is an error. On objects without the record only numbers work: `fishery = "1"`, accepted before, is now an error.
* **`opal_catchability()`** adds `index_name` and `fishery_name`.
* **Age selectivity** slots are `a50`, `a95_minus_a50`, `ascending_a50`, ... in summaries, messages, outputs and help; `parameter_values()` and `priors()` accept these and still the `l50` names.

The names are derived on demand (`R/opal-names.R`). The fit's record gains the catchability version of each index, non-default version names, the unit of `B0` and each parameter block's `origin` (run-length encoded). Two internal helpers with no caller were removed, with the tests that only called them. CONFIG-SPEC 5.12a and section 9 are updated, and the message-catalogue test now requires a section 9 row for every id the code raises, and code for every id in the tables except a listed set of later stages.

## Checks and sources

**Checked** on Linux with R 4.6.2, on #297's head e52c3cc4 (on `dev` b2fa93c0). The head is 66c2f94a.

* **At the head 66c2f94a:** the 14 test files that the last commit can affect (form registry, selectivity units, outputs by name, the `spec-348` files, setup catalogue, configured plots with the extended tests, verbs): 1,949 checks passed, 0 failed, 0 skipped. That commit names the outputs of a form with fewer than six slots, which no form of opal has yet; its test fails without the fix.

Everything below ran at eadefefc, one commit earlier, and was not repeated:

* **Full test suite with the extended tests** (`OPAL_EXTENDED_TESTS=true`, `NOT_CRAN=true`; 123 files): 16,385 checks passed, 0 failed, 0 errors, 13 skipped, 44 warnings. The skips are the benchmark (run separately, below), the two Opakapaka self-tests, which have their own switch, one test that needs an installed package, and nine that need the opal 0.2.1 library.
* **Reference tests against opal 0.2.1:** run again with the library installed, 332 checks passed, 0 skipped.
* **R CMD check** (no vignettes, no manual; the suggested package `quarto` was not installed): 0 errors, 0 warnings, 2 NOTEs, neither from this change (hidden files `.git` and `.renvignore`; `head` and `tail` not imported). Its tests: 14,923 passed, 0 failed, 207 skipped (those skipped on CRAN).
* **Memory, 25 cases** (all but `io_yft_fit_evals`), against `dev` b2fa93c0: all 158 gated metrics pass the committed baseline, on `dev` and here. Fit counts and tape sizes are the same as `dev`. Allocation is 1.000 to 1.020 times `dev` (`opaka_setup` the highest) and structural sizes 1.000 to 1.032 times (`opaka_build`). Peak memory in one run of each was 0.82 to 1.33 times `dev`. The three IO YFT cases that were higher were repeated four times, also at #297's head, with the same allocation in all three versions (medians in MiB, `dev` / #297 / here; committed baseline): `io_yft_build` 144 / 166 / 166 (177) and `io_yft_fn` 178 / 195 / 189 (187), so the increase comes with #297; `io_yft_legacy` 190 / 202 / 234 (253), where the runs here ranged from 215 to 254 and the cause was not found. Timing was not gated here; pull request CI does that.

**Not run:** macOS, Windows, the PDF manual and the vignettes at this head. `tests/testthat/_test-times.csv` has no rows for the new test files yet; they come from the `test-times` artifact of this pull request.

**Tests.** `helper-spec-348.R` and the `test-spec-348-*.R` files were written from the specification by a separate author, without reading the code (their own commit; the review fixes correct one unit and one expected error). Changes to existing assertions: `test-selectivity-units.R` (`a95` wording, the columns of `opal_estimates()`, selectivity rows filtered, `B0` named in bounds output) and one in `test-plots-configured.R` (a shared fleet label gets the id added).

**Sources.** No new method.

NEWS entry:

* Fit outputs of a model built from a configuration use its names and units (#348). `opal_estimates()` returns every estimate (not only selectivity) with table units, delta-method standard errors, origin and an at-bound flag; random effects are marked as predictions. Bound warnings, `summary()`, `opal_compare()`, OSA tables and plots, `plot_composition()` (which now selects fleets by name) and `opal_catchability()` name parameters, fleets, indices and calendar years.
* Age-based selectivity slots are named `a50` and `a95_minus_a50` (and `ascending_a50`, ...). The length names are still accepted as input.

Closes #348

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

No estimate, objective, gradient, stored value or contract changes; only names, units of reported values, checks and plots.

## Checklist

- [x] `devtools::check()` passes locally (run as `R CMD check`, without vignettes and manual)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no model output changed)
- [x] Backward compatibility considered, and any breaking change documented (selectivity-only rows, `fishery = "1"`)
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JGz4jrjsPqpcS9JmR
