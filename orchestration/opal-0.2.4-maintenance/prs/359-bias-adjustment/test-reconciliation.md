# Test reconciliation: #359 and #368 (PR C)

* Code tested: `359-bias-adjustment` at a5401d4a.
* Spec tests: `tmp-359-spec-tests` 4806832e (38 for #359, 13 for #368), written without the code, with the five rulings.
* For the PR: `tmp-359-reconcile` 255c6fbb, a5401d4a plus one commit.

## Runs

* Spec tests unchanged at a5401d4a: all 38 of #359 pass. 2 of 13 of #368 fail (bug 1).
* After tightening and additions: #359 29 of 29 pass. #368 7 of 10 pass, 3 fail (bugs 1 and 2).
* The worker's kept tests and `test-opal-setup-catalogue.R` pass.
* Full suite and `R CMD check` not run.

| File | Tests | Time (s) | Peak memory (GB) |
| --- | --- | --- | --- |
| `test-spec-359-ramp.R` | 7 | 33 | 0.93 |
| `test-spec-359-bias-adjust.R` | 9 | 70 | 0.94 |
| `test-spec-359-refits.R` | 2 | 43 | 0.89 |
| `test-spec-359-messages.R` | 11 | 48 | 1.13 |
| `test-spec-368-composition-no-catch.R` | 10 | 62 | 0.91 |
| `test-bias-adjustment.R` (worker) | 10 | 37 | 0.84 |
| `test-composition-no-catch.R` (worker) | 5 | 14 | 0.65 |

## Bugs (tests kept failing; no R code changed)

1. **#368 counts samples from the wrong fields.** `.opal_compositions_without_catch()` reads `lf_n` / `lf_n_int` (and `wf_`). The likelihood uses `lf_n_fi` / `lf_n_int_fi`; `R/model.R:309-311` splits the flat fields only when the lists are absent. The design says a sample is counted if the engine uses it.
   * Opakapaka with `catch_obs_ysf[10, 1, 1] <- 0` and `lf_n_fi[["1"]][10] <- 0`: the objective changes (67693.32 to 67652.31), so the sample is out, but it is still warned about.
   * The other way round, `lf_n[10] <- 0` leaves the objective as it was (67693.32), and the warning disappears.
   * `lf_year` / `lf_fishery` against `lf_year_fi` / `lf_fishery_f` are read the same way (from the code; not run).
   * Tests: "only samples the engine uses are counted", "a Dirichlet-multinomial sample with integer size 0 is not counted".
2. **#368 warning repeats in `opal_bias_adjust()`.** Each refit goes through `opal_fit()` on an object not built from a setup. One call with `max_refits = 3, tolerance = 0` on the data above (fitted with `newton_steps = 5`) warns 3 times; with the current default, up to 5. The brief says each warning once per call. The design names only `opal_fit()` and `opal_multistart()`, so whether it should warn at all there is not stated; the test asks for at most once. Test: "opal_bias_adjust() warns at most once per call".

## Changes to the spec tests

* The comparisons with first-fit b (within 0.1) are now exact (1e-8), with `max_refits = 1`.
* Every call that fits passes `max_refits`, except the refusals of `start` and `form` in the worker's test, which stop before any fit.
* New (#359): `max_refits` and `tolerance` (stop at the tolerance; stop at `max_refits` with a message; two refits equal two calls of one; `n_refits`, `max_change`, `tolerance_met`), and invalid values.
* New (#368): an object whose data were replaced after `opal_setup()` warns; `opal_bias_adjust()` warns at most once.
* Fixtures moved to `helper-spec-359.R`; the `opal_bias_adjust()` tests are in two new files to keep each near 1 minute.
* The io_yft MCMC case still stops at the warning, so it does not check "once". The opakapaka random-effect case integrates three deviations.

## Changes to the worker's tests

7 weaker duplicates removed: 6 in `test-bias-adjustment.R`, 1 in `test-composition-no-catch.R`. In `test-opal-setup-catalogue.R`, `setup_bias_adjustment` now points to `test-spec-359-messages.R`. The removed refit-loop test relied on the default of `max_refits` (`n_refits > 1` without passing it).

## #359: every test of both sets

| Set | Test | Class | In PR |
| --- | --- | --- | --- |
| spec | `methot_taylor_ramp()` gives b_y from the inverse Hessian | duplicate of W1 (`se_a` is checked in the at-bound test) | no |
| spec | least-squares ramp in model steps | new, passing | yes |
| spec | estimated sigma_R used as fitted | new, passing | yes |
| spec | fixed deviations get b = 0 and no SE | new, passing; stronger than W3 | yes |
| spec | shared map level | new, passing | yes |
| spec | `b_a`, `se_a` NULL without initial deviations | new, passing | yes |
| spec | parameter at a bound left out of the Hessian | new, passing; with the next, stronger than W11 | yes |
| spec | deviation at a bound in `at_bound` (plus `note`) | new, passing; stronger than W11 | yes |
| spec | provenance has `at_bound` | new, passing | yes |
| spec | stores b_y or the ramp, and refits | new, passing (now exact) | yes |
| spec | default form is values | duplicate of W4 | no |
| spec | provenance | new, passing (adds `n_refits`, `tolerance_met`) | yes |
| spec | `max_change` compares like with like | new, passing | yes |
| spec | fixed initial deviations leave `init_bias_adj_a` | new, passing (now exact) | yes |
| spec | drops draws, keeps setup record, passes `...` | new, passing | yes |
| spec | multistart fit can be adjusted | new, passing (now exact) | yes |
| spec | not a fitted `opal_obj` | duplicate of W7 | no |
| spec | `start` and unknown `form` | duplicate of W7 | no |
| spec | random effects refused | duplicate of W8 | no |
| spec | no estimated deviations refused | new, passing; both exports and initial ones mapped | yes |
| spec | Hessian not positive definite (real, both exports) | new, passing; stronger than W10 (mocked) | yes |
| spec | unconverged fit refused | duplicate of W9 | no |
| spec, new | loop stops at `tolerance` or `max_refits` | new, passing; stronger than W6 | yes |
| spec, new | invalid `max_refits` or `tolerance` | new, passing; stronger than W6 | yes |
| spec | random-effect fit warns once, values unchanged | new, passing (partly W13) | yes |
| spec | random-effect fit silent with b = 1 | duplicate of W13 | no |
| spec | fixed deviation does not count | duplicate of W14 | no |
| spec | integrated initial deviations without the vector | duplicate of W15 | no |
| spec | penalised initial deviations in a random-effect fit | new, passing | yes |
| spec | penalised fit does not warn | duplicate of W13 | no |
| spec | multistart warns once | duplicate of W13 | no |
| spec | `opal_mcmc()` warns once (three cases) | new, passing; stronger than W16 | yes |
| spec | `opal_mcmc()` silent cases | new, passing; stronger than W16 | yes |
| spec | random-effect opakapaka fit | new, passing | yes |
| spec | `opal_mcmc()` on the opakapaka ramp | new, passing | yes |
| spec | `opal_mcmc()` on the io_yft ramp | new, passing | yes |
| spec | setup message: once, names, values unchanged | new, passing; stronger than W12 | yes |
| spec | setup message for initial deviations alone | new, passing | yes |
| spec | setup silent cases | new, passing; stronger than W12 | yes |
| spec | configured fit does not repeat the message | new, passing | yes |
| worker W1 | b_y from the inverse Hessian | duplicate, stronger | already there |
| worker W2 | ramp fit recovers a known ramp | no spec counterpart (internal function) | already there |
| worker W3 | fixed deviation b = 0 | removed, weaker | no |
| worker W4 | values, refit, record, save and read | partly overlaps spec; unique parts (save and read, second call) | already there |
| worker W5 | `"ramp"` and phases | no spec counterpart for phases | already there |
| worker W6 | refits until settled | removed, weaker; relied on the default | no |
| worker W7 | argument errors | duplicate, stronger | already there |
| worker W8 | random or no deviations refused | duplicate, stronger (random part) | already there |
| worker W9 | unconverged fit | duplicate, stronger | already there |
| worker W10 | non-positive-definite Hessian, mocked | removed, weaker | no |
| worker W11 | parameters at bounds | removed, weaker | no |
| worker W12 | setup message | removed, weaker | no |
| worker W13 | random-effect warnings and multistart | duplicate, stronger | already there |
| worker W14 | fixed deviation does not count | duplicate, stronger | already there |
| worker W15 | initial deviations without the vector, note muffled | duplicate, stronger | already there |
| worker W16 | `opal_mcmc()` warns once | removed, weaker | no |

## #368: every test of both sets

| Set | Test | Class | In PR |
| --- | --- | --- | --- |
| spec | data-list fit warns once | duplicate of C1 | no |
| spec | fleet without any catch | duplicate of C3 | no |
| spec | negative cell; total not positive | new, passing (partly C2) | yes |
| spec | samples before `first_yr_catch` | duplicate of C5 | no |
| spec | several seasons | new, passing | yes |
| spec | only samples the engine uses | **failing: bug 1**; stronger than C4 | yes |
| spec | Dirichlet-multinomial integer size 0 | **failing: bug 1** | yes |
| spec | length and weight in one warning | new, passing | yes |
| spec | multistart warns once | duplicate of C1 | no |
| spec | `opal_mcmc()` does not raise it | new, passing | yes |
| spec | bundled io_yft | new, passing | yes |
| spec | `opal_setup()`: ids and calendar steps | new, passing (quarterly; partly C6) | yes |
| spec | `opal_setup()` silent | duplicate of C3 and C6 | no |
| spec, new | data replaced after setup | new, passing | yes |
| spec, new | `opal_bias_adjust()` at most once | **failing: bug 2** | yes |
| worker C1 | data-list fit and multistart | duplicate, stronger | already there |
| worker C2 | negative cell, flat prediction | no spec counterpart for the flat prediction | already there |
| worker C3 | catch everywhere, index-only fleet | duplicate, stronger | already there |
| worker C4 | removed fleet not warned | removed, weaker | no |
| worker C5 | before `first_yr_catch` | duplicate, stronger | already there |
| worker C6 | `opal_setup()` warns once | duplicate in part; annual labels | already there |

## Counts

| | #359 | #368 |
| --- | --- | --- |
| Spec tests written (with those added here) | 40 | 15 |
| Failed on the worker's branch (bugs) | 0 | 3 tests, 2 bugs |
| New and passing (kept) | 29 | 7 |
| Duplicates (dropped) | 11 | 5 |
| Disagreements | 0 | 0 |
| Worker tests removed | 6 | 1 |

## Open

* Bug 2: should the refits of `opal_bias_adjust()` warn at all (once, or not)?
* The `max_refits` default (user). The code has 5.
