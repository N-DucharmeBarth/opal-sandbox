# Fit, check and report a model on the new engine (part of #301)

## What this changes

Third step of #301 (part B2). A model set up with `opal_setup(cfg, engine = "event_walk")` can now be fitted, in phases and with random effects, checked, diagnosed and reported. The default stays `engine = "0.2.0"`, and nothing changes there. This branch stands on the one with the curves by partition, which has to be merged first.

* These functions now work on an object of the new engine: `opal_fit()`, `opal_attach_fit()`, `opal_phases()`, `opal_phase_records()`, `opal_check()`, `opal_diagnose()`, `opal_report()`, `opal_derived()`, `get_bounds()` and `check_estimability()`. The old form `opal_fit(data, obj, opt)` still refuses such a model, because its result has the class of 0.2.0.
* All numbers that a function says about a model come from one numeric pass of the engine (`R/opal-values-v7.R`). `opal_report()` gives numbers at age by step, age and partition, with tables that say which fleet and year each catch, harvest rate and cap belongs to. The names are not those of 0.2.0, and can still change until #303 and #311.
* `opal_check()` and `opal_diagnose()` have the same rules, names and tolerances on both engines, in one place in the code. They read every partition and every version of the biology and selectivity in use, not only the first.
* New warning `opal_fit_catch_not_taken`: when a fit does not take all of the catch in the data, it names the fleet, the year and the percentage, for the worst five. 0.2.0 could take more fish than there were and pass its check; the new engine cannot, so such a fit now fails `catch_reconstruction`.
* Models with random effects always use TMB's compression of the Hessian (#411). It changes no result. The user's settings of TMB and RTMB are as before after a fit, also one that fails or is interrupted.
* The warnings on a bias adjustment below 1, on initial deviations without one, on a weight of 0 that leaves an estimate free, and on estimates at a bound also work on the new engine. They name the configuration, not the data list.

`TMB` moves into `Imports`; RTMB needs it already and it is in `renv.lock`. `dev/ENGINE-SPEC.md` and `dev/CONFIG-SPEC.md` say all this, with *(proposed)* where you have not decided. Two sentences of the specification are corrected: elements that a phase holds keep the constants and priors of the fit, as in 0.2.0 (R9).

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`; the first replaces the entry on `engine` of the part before:

> - `opal_setup()` has an argument `engine`. With `engine = "event_walk"` the model runs on opal's new engine. Such a model can be built, fitted (also in phases and with random effects), checked, diagnosed, reported, updated, saved and read; functions that do not work on it yet say so. The default is unchanged (#301).
> - A fit on the new engine warns when the model does not take all of the catch, and names the fleet, the year and the percentage (`opal_fit_catch_not_taken`, #301).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

With the default engine, fits, checks, diagnoses, reports, attached fits, and the messages and errors of wrong calls are identical to the base of this branch for Opakapaka, the same with random recruitment, and `io_yft`.

New engine against 0.2.0, legacy preset, fits with Newton steps:

| Model | Difference of the objective | Largest difference of an estimate, in standard errors | Largest relative difference of a standard error |
|---|---|---|---|
| Opakapaka | 2e-12 | 2e-14 | 6e-13 |
| `io_yft` | 9e-12 | 1e-13 | 1e-12 |
| `opal_baseline` | 1e-12 | 3e-14 | 2e-11 |
| Opakapaka, random recruitment | 6e-10 | 2e-4 | 5e-5 |
| North Pacific swordfish (sandbox case study) | 0 | 5e-14 | 7e-13 |

Both engines pass and fail the same checks on these models. `wcpo_bet` does not converge on either engine; where each stops, both have the same objective. EPO bigeye, a case study, has two minima. The new engine ends in the better one (6169.82) and 0.2.0 in the other (6180.92). Both engines agree at both, and differ in the order of the parameters, which the optimiser depends on.

With the default preset the engines are not expected to agree, because the new engine has rules that 0.2.0 has not, above all that selectivity at length keeps its curve within an age (#417). A small made-up model differs by 0.23 in the objective and up to 1.9 standard errors in an estimate. With the legacy rules the new engine gives the value of 0.2.0.

A whole fit, four runs of each engine in turn: Opakapaka 1.4 s against 2.1 s, `io_yft` 17 s against 77 s, Opakapaka with random recruitment 79 s against 81 s. The last needs 0.7 GB of memory instead of 3.5 GB.

What could go wrong: with the default engine little, because its results are identical. On the new engine, a fit of a model with several minima can end in another one than 0.2.0, as above. The number of names in `opal_report()` that change later is not known, so scripts should not rely on them yet. Memory of a model with random effects depends on TMB's compression; a tape that a user makes again with `retape()` does not have it.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (`test-opal-gate.R` and one line of `test-object-v7.R`: functions that now work are no longer expected to refuse)
- [x] Backward compatibility considered, and any breaking change documented (objects and files of contract v6 work as before)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

Whole suite with `NOT_CRAN=true`: 50,894 checks in 189 files, 39 tests skipped (extended tests, tests that need opal 0.2.1, and one that needs #303). All pass but those named below. The 18 files of extended tests and the new file, run with `OPAL_EXTENDED_TESTS=true`, pass; 9 of their tests are skipped here and run in CI (opal 0.2.1 is not installed). On R 4.5.3 the test files of the new engine give the same results as on 4.6.2.

The files `test-spec-301-*.R` were written from the specification before the code. Six expectations in three tests fail and one test stops, and are left as they are:

* a fixed deviation that is not 0 (2): the test assumes a bias adjustment of 0, but `parameter_values()` sets 1 with such a value and says so (#359);
* a catch that is just cut by the cap (3): near the cap the smooth penalty is already over its tolerance, on 0.2.0 too, and the test's cap leaves out the 1e-6 in the harvest rate;
* `makeadfun_args` changed after a fit (1): the test expects `x$fit` to be `NULL`; an object without a fit has a list of empty elements there;
* two indices (stops): it calls `opal_estimates()`, which comes with part B3.

CI stays red until these four are settled; the last needs part B3 or has to wait for it.

`test-values-v7.R` is new. It holds, among others, both engines at the same fit and the same checks, checks on models with partitions and late versions, each message, the settings of TMB after an error and an interruption, and the check of stored engine inputs before every fit. 67 mistakes were made on purpose. The tests noticed 66; for the other a test was added.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
