# Fit, check and report a model on the new engine (part of #301)

## What this changes

Third step of #301 (part B2). A model set up with `opal_setup(cfg, engine = "event_walk")` can now be fitted, in phases and with random effects, checked, diagnosed and reported. The default stays `engine = "0.2.0"`, and nothing changes there. It builds on the curves by partition (#431), which are in `dev`.

* These functions now work on an object of the new engine: `opal_fit()`, `opal_attach_fit()`, `opal_phases()`, `opal_phase_records()`, `opal_check()`, `opal_diagnose()`, `opal_report()`, `opal_derived()`, `get_bounds()` and `check_estimability()`. The old form `opal_fit(data, obj, opt)` still refuses such a model, because its result has the class of 0.2.0.
* All numbers that a function says about a model come from one numeric pass of the engine (`R/opal-values-v7.R`). `opal_report()` gives numbers at age by step, age and partition, with tables that say which fleet and year each catch, harvest rate and cap belongs to. The names are not those of 0.2.0, and can still change until #303 and #311.
* `opal_check()` and `opal_diagnose()` have the same rules, names and tolerances on both engines, in one place in the code. They read every partition and every version of the biology and selectivity in use, not only the first.
* New warning `opal_fit_catch_not_taken`: when a fit does not take all of the catch in the data, it names the fleet, the year and the percentage, for the worst five. 0.2.0 could take more fish than there were and pass its check; the new engine cannot, so such a fit now fails `catch_reconstruction`.
* Models with random effects always use TMB's compression of the Hessian (#411). It changes no result. The user's settings of TMB and RTMB are as before after a fit, also one that fails or is interrupted.
* A model with nothing to estimate stops `opal_fit()` and `opal_attach_fit()` with an error in plain words (`opal_fit_nothing_estimated`), not one of `nlminb()`.
* `get_bounds()` and `check_bounds()` give an empty table for a model without fixed effects, and `check_estimability()` an error in plain words (`opal_estimability_nothing_estimated`).
* `opal_attach_fit()` uses the same check functions on both engines.
* The warning on a weight of 0 and the error on random effects in an early phase now give a call that can be copied, also on the default engine.
* The warning on a weight of 0 was false for a parameter that several indices or fleets share when one of them has a weight. It is corrected on both engines; no result changes. On the default engine it was also missing where the sharing fleet is multinomial, which has no dispersion, or the index table is empty.
* The warnings on a bias adjustment below 1, on initial deviations without one, on a weight of 0 that leaves an estimate free, and on estimates at a bound also work on the new engine. They name the configuration, not the data list.

`TMB` moves into `Imports`; RTMB needs it already and it is in `renv.lock`. `dev/ENGINE-SPEC.md` and `dev/CONFIG-SPEC.md` say all this, with *(proposed)* where you have not decided. Two sentences of the specification are corrected: elements that a phase holds keep the constants and priors of the fit, as in 0.2.0 (R9).

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`; the first replaces the entry on `engine` of the part before:

> - `opal_setup()` has an argument `engine`. With `engine = "event_walk"` the model runs on opal's new engine. Such a model can be built, fitted (also in phases and with random effects), checked, diagnosed, reported, updated, saved and read; functions that do not work on it yet say so. The default is unchanged (#301).
> - A fit on the new engine warns when the model does not take all of the catch, and names the fleet, the year and the percentage (`opal_fit_catch_not_taken`, #301).
> - The warning that a likelihood weight of 0 leaves a parameter unidentified no longer appears when another index or fleet with a weight shares that parameter, on either engine (#301).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

With the default engine, fits, checks, diagnoses, reports, attached fits, and the messages and errors of wrong calls are identical to the base of this branch (apart from the two texts named above) for Opakapaka, the same with random recruitment, and `io_yft`.

New engine against 0.2.0, legacy preset, fits with Newton steps:

| Model | Difference of the objective | Largest difference of an estimate, in standard errors | Largest relative difference of a standard error |
|---|---|---|---|
| Opakapaka | 2e-12 | 2e-14 | 6e-13 |
| `io_yft` | 9e-12 | 1e-13 | 1e-12 |
| `opal_baseline` | 1e-12 | 3e-14 | 2e-11 |
| Opakapaka, random recruitment | 6e-10 | 2e-4 | 5e-5 |
| `wcpo_bet`, bundled inputs | 1e-10 | 7e-12 | 1e-11 |
| North Pacific swordfish (sandbox case study) | 0 | 5e-14 | 7e-13 |

Both engines pass and fail the same checks on these models. `wcpo_bet` with the inputs bundled in opal converges on both and is in the table; from its bundled start only the new engine can fit it, because 0.2.0 stops where the catches exceed the stock, so both start at `log_B0` = 15 there. With the inputs of the tests, which add length compositions, `wcpo_bet` converges on neither engine; where each stops, both have the same objective. EPO bigeye, a case study, does not converge fully on either: the new engine stops at 6169.82 and 0.2.0 at 6180.92. Both engines agree at both points. The surface has a flat valley at 6169.8 and sharp places, with selectivity parameters at their bounds, where an optimiser can stall. Where a fit stops depends on rounding, which the order of the parameters and the engine both change.

With the default preset the engines are not expected to agree, because the new engine has rules that 0.2.0 has not, above all that selectivity at length keeps its curve within an age (#417). A small made-up model differs by 0.23 in the objective and up to 1.9 standard errors in an estimate. With the legacy rules the new engine gives the value of 0.2.0.

A whole fit, four runs of each engine in turn: Opakapaka 1.4 s against 2.1 s, `io_yft` 17 s against 77 s, Opakapaka with random recruitment 79 s against 81 s. The last needs 0.7 GB of memory instead of 3.5 GB.

What could go wrong: with the default engine little, because its results are identical. On the new engine, a fit of a model that does not converge well can stop at another point than with 0.2.0, as above. The number of names in `opal_report()` that change later is not known, so scripts should not rely on them yet. Memory of a model with random effects depends on TMB's compression; a tape that a user makes again with `retape()` does not have it.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (`test-opal-gate.R` and one line of `test-object-v7.R`: functions that now work are no longer expected to refuse; `test-lambdas.R`: the longer text of a warning)
- [x] Backward compatibility considered, and any breaking change documented (objects and files of contract v6 work as before)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

Test-time rationale: `test-values-v7.R` (63 s) is new and compares fits on both engines; its slowest cases are extended tests. `test-object-v7.R` (89 s against a stored 57 s) is not slower through this pull request: side by side on one machine it takes 90 s with it and 92 s without it, so the stored time is out of date.

Whole suite with `NOT_CRAN=true` and opal 0.2.1 installed: 51,113 checks in 189 files, 0 failures, 0 errors, 33 tests skipped. After it came one small correction of the warning on a weight of 0 with its test, and tests: 24 files near it were run again (6,112 checks, 0 failures), not the whole suite. The 18 files of extended tests and the new file passed with `OPAL_EXTENDED_TESTS=true` before the last two rounds of corrections, and `lambdas`, `opal-phases` and the new file again after them, with the comparisons of the default engine with opal 0.2.1. The test files of the new engine also passed on R 4.5.3, before the last small corrections.

`test-attach-random-start.R` replaced the old `opal_fit(data, obj, opt)` to simulate a failed attachment. It now replaces the check that both engines call, and notices the same mistakes, test by test, as before.

The files `test-spec-301-*.R` were written from the specification before the code. Four of their tests had a wrong premise and are corrected, each with a comment that says why. Tolerances written as absolute are now absolute (`expect_within()`):

* a fixed deviation that is not 0: `parameter_values()` gives it a bias adjustment of 1 (#359), not 0; both cases are tested now;
* a catch just cut by the cap: near the cap the smooth penalty is already over its tolerance, on 0.2.0 too, so two checks fail and not one;
* `makeadfun_args` changed after a fit: an object without a fit has a list of empty elements in `x$fit`, not `NULL`;
* two indices: it reads the fitted values; the names come with `opal_estimates()` in part B3.

`test-values-v7.R` is new. It holds, among others, both engines at the same fit and the same checks, checks on models with partitions and late versions, each message, the settings of TMB after an error and an interruption, and the check of stored engine inputs before every fit. 67 mistakes were made on purpose at first. The tests noticed 66; for the other a test was added. The reviews found more that no test noticed, which now have tests, and 40 mistakes for the fixes after them are noticed but for one that only costs memory. A further review found faults in advice, checks and error texts, none of which changed a result of a fit; they are corrected, and 27 more mistakes on purpose for these fixes are all noticed.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
