# Triage of the Gemini review of #348 (a2352e67), top-level orchestrator, 2026-12-23

No estimate, objective or fit is wrong; the findings are about names, checks, plots and tests.
B1, B2 (1 and 3) and B3 were reproduced on a2352e67 by the orchestrator. Rulings continue the numbers of `design-accepted.md`.

| Finding | Ruling |
| --- | --- |
| B1 wrong age of `growth_k_multiplier` | **32.** Accept. Take the ages from `x$data$k_mult_ages` (what the engine used), drop `k_mult_index` from the record; if the lengths differ, keep engine names. A `cfg` with other multiplier ages is `estimates_config` |
| B2 a `cfg` that is not the fit's is accepted | **33.** Accept, in this form. (a) Catchability split: with a record, compare `index_versions`; always, every (index, `ts`) pair of the fit's `cpue_data` must exist in the `cfg`'s (a subset, so that a fit with observations removed still takes its configuration). (b) Ages: `n_age` and `min_age` of the `cfg` are required and always compared. This also refuses a `cfg` without biology; no further check that the `cfg` can run. (c) Number of indices as proposed. (d) With a record: `first_year`, `year_start_month`, `length_units`, `mass_units`, `count_units` always compared, when the record holds them |
| B3 `plot_composition()` stops on double years | **34.** Accept: `step = as.integer(year_index)` |
| S1 duplicate fleet labels | **35.** Accept: only the duplicated labels become `label (id)`; if that is still not unique, ids as now. The unknown-fleet message lists ids and labels |
| S2 numeric `fishery` | **36.** Accept: empty, non-whole, missing or out-of-range numbers are `composition_argument`, for legacy models too. A valid fleet without included samples keeps today's message |
| S3 fallback index in `.opal_sel_label_bounds()` | Accept: remove the fallback |
| S4 outdated help | Accept, all three |
| S5 slow and weak tests | **37.** Accept. Attach the cached `io_yft` optimum; refits on `spec348_config()` or Opakapaka; the two files together under 60 s here. Every assertion stays, on the smaller model where it moves; list any that cannot. Catch the second warning. `test-spec-348-arguments.R`: expect the error (ruling 31, nit 1). `_test-times.csv` is updated from CI later, not now |
| S6 `sdreport` checks and state | **38.** Accept. Check the lengths also with no fixed effects; check `par.random` against the fit's modes (`fit$fit$last_par_best`), same error. Start from `fit$fit$last_par_best` when the fit holds it, and restore `last.par`, `last.par1`, `last.par2`, `last.par.ok`, `last.par.best`, `value.best` (those that exist) |
| N1 third strip line | Accept: facet by fleet and time; add the row only when one fleet and time has several samples. Legacy plots unchanged |
| N2 `NaN` standard errors | Accept: `NA` |
| N3 active versions for the unit of `B0` | Accept |
| N4 catalogue test | Accept: also the classes given to `warningCondition()`, `errorCondition()`, `messageCondition()`; and every id in the spec's tables occurs in `R/`, except a listed set of later-stage ids |
| Question 1, bound on the engine scale | **39.** For a named parameter the warning shows the bound in table units, the ones `parameter_values()` takes, then the engine value; `metrics$at_bounds` keeps its columns and values |
| Question 2, the record | No change. #301 stores the tables in the fit and retires the record |
| Question 3, vignette | With #320 (in `OPEN-ITEMS.md`) |
