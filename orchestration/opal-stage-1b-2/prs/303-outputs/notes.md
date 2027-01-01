# #303: notes of the worker

Branch `303-outputs`, on the fork as `tmp-303-outputs`; base `upstream/dev` a04317d4.

## Where things are

| File | What |
|---|---|
| `R/engine-outputs.R` | the table as the engine reads it, the values, `ADREPORT()` |
| `R/opal-outputs.R` | checks of the table, the kept Hessian and its mark, the table of results, `opal_update(outputs = )` |
| `R/engine-walk.R` | `keep_outputs`: numbers by step, and recruits, spawning output and index quantity by partition |
| `tests/testthat/test-outputs-v7.R`, `test-outputs-v7-fits.R`, `helper-outputs-v7.R` | tests; expected values from a walk in plain R that calls no engine function |

## Correction of my design message

I wrote that `ADREPORT()` on the objective's tape changes nothing to the last bit. That is wrong. I had
compared only at the starting values. RTMB leaves some unused operations on the tape (about 90 of
915,000 on `io_yft` with the default rows), and a gradient at another point changed by 3e-16 of itself. So the
reported quantities are now left out until the runtime is made (`.opal_objective_for_reports()`); only
the tape of `RTMB::sdreport()` has them. The tape's operations are now those of `dev`, and a test on `io_yft`
holds it.

## Checked

* **Standard errors, own calculation** (finite-difference Jacobian and the covariance; with random effects
  the joint Hessian too). Small model, 47 values, penalised and random deviations: within 1e-10.
  Opakapaka with 119 random deviations, 531 values: within 7e-10. Four partitions that differ, all
  rows: test tolerance 1e-6.
* **0.2.0 engine**, Opakapaka, legacy preset: default rows, recruitment, numbers, ages 2 to 5 and an index
  against a tape of 0.2.0's own numbers at age: values within 1e-9, standard errors within 1e-6.
* **After a fit or from the start**: the same, penalised and random.
* **Bits**: see the pull request draft.
* **Whole suite** (`NOT_CRAN=true`, one process per file): 197 files, 52,642 checks, no failure, 40 skipped, 38
  warnings, which `dev` gives too. Most files ran on d76855c2; those started on an earlier commit were run
  again on it. The only commit after it splits the new test file in two (34 and 41 s) and moves a line in the
  catalogue test; these were run again. One error on the way: a test replaces `.opal_engine()` with a function
  of two arguments; the code now needs no third one.
* **Extended tests** of `test-engine-equality.R`, `test-engine-objective.R`, `test-values-v7.R`: 756 checks, no failure.
* **`R CMD check`** without tests and vignettes on d76855c2: 2 notes, `.renvignore` and `head`/`tail` in
  older functions. The example of `opal_update()` in `\donttest` was run by hand.
* **26 mistakes on purpose**, each noticed by the new tests: age limit; depletion by partition over the total B0;
  cache without the outputs; a parameter at a bound; distance from the optimum; dynamic depletion; recruits
  a step late; the 1e-6 of the index; order of partitions; Hessian 1% off; draws dropped; changed objective
  accepted; every fit calculating outputs; ages in steps; standard error of a known value; no check in
  `opal_update()`; year label; unit; Hessian on 0.2.0's engine; unfished equilibrium 0.1% off; outputs on the
  objective's tape (twice, for two versions); a runtime that never reports; outputs that reach the objective; a Hessian of
  another fit, in the reader and in `opal_estimates()`. 23 ran on 6c2af688, 3 on the code of d76855c2.
* **Fits saved by `dev`** (Opakapaka; small model with random deviations): read, updated, equal to a new fit.

## Costs (one run each; first two columns before other work was running)

| Model | Parameters | `sdreport()`, default rows, Hessian given | of it fixed | Hessian | File before, after |
|---|---|---|---|---|---|
| Opakapaka | 127 | 0.39 s | 0.37 s | 0.2 s | 0.08, 0.19 MB |
| `io_yft` | 310 | 4.6 s, 1,028 values | 2.6 s | 6 s | 0.37, 1.06 MB |
| `opal_baseline` | 294 | 8.0 s, 1,076 values | 4.9 s | 23 s | 6.2, 6.8 MB |
| `wcpo_bet` | 270 | not run | | | Hessian 0.56 MB in memory |

Timed again on the final code: `io_yft` 2.8 s without a reported value, 5.3 s with the default rows, 6.5 s with
all six quantities (1,542 values); `opal_baseline` 5.5, 8.9 and 11.2 s (1,614 values).

`opal_check()` made this Hessian before too, so a checked fit pays nothing new for it. All measured at the starting values.

## After the review (2026-12-31)

All of the rulings in `triage.md`: `by_partition` is in the key of `outputs`; the kept Hessian has a hash of its content and
the engine's checksum in its key; `opal_update(outputs = )` accepts an object whose table (and nothing else) was changed by
hand; `sdreport()` as a way for users is left out of the texts; three tests for S5; N1 to N5; `max_distance` in
`.opal_fixed_covariance()`; the empty table is the first rows of a full one; `objective` and `method` left out of the
record (its comment says how the Hessian is made, for #314). Nine more mistakes on purpose, all noticed: the
three of S5, the key, the content, the engine's checksum, the table changed by hand, the order of the rows, a bound under
`max_distance = Inf`.

Whole suite once on d2559143 (`NOT_CRAN=true`, one process per file): 198 files, 52,672 checks, no failure, 40 skipped,
38 warnings; by file in `study/suite-counts.csv`. `R CMD check` without tests and vignettes on d2559143: the same 2 notes. These replace
the counts above. The extended tests were not run again: the engine's files did not change after them.

## After Gemini's review (2026-12-31)

**The fault it found (B1).** Two rows of `outputs` with one name overwrote each other in `ADREPORT()`, and the standard
errors of what followed landed on other rows. Names were made with `format()`, so ages that differ beyond 7 digits, or
less with `options(digits = )`, were enough. Now names do not depend on options, no two rows share one, and a number of
standard errors other than that of the rows gives none, with a message.

The other rulings: the kept Hessian is keyed by the engine's code and the stored identity of model and fit (no second
hash of the tables: the identity is there already); no standard errors after a check that ended in an error, and a message when
all are NaN; total and by partition together refused with one partition, and `"all"` refused as the name of one of several;
`opal_derived()` finds a table of another object; one message for a row of stage 3; a `data.table` is stored as a data frame;
help on the unit; NA for depletion of a partition that does not spawn; recruits by the step in which they
enter, 0 where none do; column `units`; `opal_estimates()` leaves out the reported quantities. `opal_update(outputs = )` checks
only the new table: 0.04 s on `io_yft`, 0.9 s by the review before.

`dev` 925b6f48 is merged. Messages name parameters by the configuration, `B0 (log_B0)`, and the text on the distance is one
function for both. **Not cut:** `opal_estimates()` still calculates `held` and `distance` itself. The 0.2.0 engine and an
`sdreport` that the user gives need that code, so reading the record too would add lines; it can go with #309.

Twelve more mistakes on purpose. Eleven noticed at once; ages rounded in the names was not, because unique
names already keep the values right, and got a test of its own.

The whole suite on 4c9fc8d7 had 8 failures in `test-opal-setup.R` and `test-opal-setup-fuzz.R`: the rule on a partition named
`"all"` also fired when the one default partition was listed twice. Fixed in the code; the tests are unchanged.

Whole suite once on a2588be9 (`NOT_CRAN=true`, one process per file): 203 files, 53,802 checks, no failure, 43 skipped,
45 warnings; by file in `study/suite-counts.csv`. Extended tests of the three engine files: no failure. `R CMD check` without tests and
vignettes: the same 2 notes. These replace all counts above. The comparison with `dev` 925b6f48 (objective, gradient, inputs and two
fits, the same to the last bit) was on 4c9fc8d7; since then only the rule on the name of a partition changed.

## For the merges

* `tmp-301-rdev-est`: only the tests name `rdev_y` here (`helper-outputs-v7.R`, both test files).
* `tmp-301-starts-profile`: multistart has to leave the outputs out; a stored profile point takes `outputs_id` from the fit.

## New decisions *(proposed)*

R5, R6, R25, R44, R45 and R62 (new) in ENGINE-SPEC; `by_partition` in the key of `outputs`; that a caller of the covariance also stops beyond 0.01 standard errors unless it gives `max_distance`; 5.11 and nine messages in CONFIG-SPEC: columns of the results, `units`;
when `opal_fit()` calculates them; depletion by partition; NA for a value that is 0 or that nothing
moves; ages only for `numbers`; `vulnerable_biomass` in the unit of the index; a message above 1000 values.
