# Notes: usability fixes

Branch `usability-fixes` (fork: `tmp-usability-fixes`), on `dev` 09672bb7 with 91d7a850 (pull 450) merged. Numbers as in `brief.md`.

* **1:** the text comes from what the check stored. The advice is left out beside another failure and after Newton steps.
* **2:** methods for `plot()`, `fitted()` and `residuals()`; they are not in `.opal_engine_functions`, which lists exported functions. They also stop on 0.2.0's engine (`opal_no_method`), where they never gave anything.
* **3:** one message more: `random = TRUE` for a parameter that is fixed (`verb_random_fixed`). Some deviations random and others not is refused by `opal_setup()`, as before.
* **4:** the result is the same as with `opal_update(x, outputs = )`; not stored, since `opal_derived()` returns the table only.
* **5:** with `engine = "event_walk"` in the advice when 0.2.0's engine cannot run the configuration.
* **7:** only the default table is shortened; columns that were asked for with `what =`, or by subsetting, are all printed.
* **9:** small, since each estimate is converted alone. The default of the table changes its unit, hence `names = "internal"`, as for a profile. Both are stored.
* **11:** the text points to `opal_parameter_names()` without `cfg`: with it the function sets the model up, which fails for a configuration that is not complete.
* New ids *(proposed)*: `profile_gradient`, `outputs_calculated`, `no_method`, `object_steps`, `obj_saved_file`, `verb_random_fixed`.
* **Tests changed:** `test-outputs-v7-fits.R` (the error is now a calculation) and `test-mcmc-draws-v7.R` (the mean on the engine's scale is under `names = "internal"`). New: `test-usability-v7.R`, 13 s.

## The last steps of a fit (own commit 09540d43)

* As ruled; nothing in the code spoke against it. The gradient that is judged is that of the check (`max_gradient_kkt`), so one more gradient for each fit.
* **The record** is the one of `newton_steps`, with `automatic` and the two gradients. Steps that the user asked for have no `automatic`, and no line in `print()`. `opal_compare()` counts both in its column `newton_steps`.
* **Several fits:** a profile and `opal_multistart()` give one message for all; a grid one for each scenario, after its name.
* **Grid checkpoints:** the key has the rule, so that a default fit from before is not reused.
* **`opal_bias_adjust()`** has a `5L` of its own for refits without random effects. It refuses the new engine today, so I left it. When #361 opens it, that line (`R/bias-adjustment.R`, `args$newton_steps <- 5L`) should be for 0.2.0's engine only.

## From the article's findings (commit c5ff23b7)

* **Theta:** the advice comes at the default bound (8103) or a higher one only. Below a bound that the user set lower, a wider one can help, and the usual text stays.
* **Engine 0.2.0:** "another model" is said under the default preset, or when the preset is not known; "takes only the default rows of cfg$outputs" only when there are others.
* Not done: number 8 (a selectivity without data: needs a rule for what counts as data), 10 and 12. Numbers 6, 7 and 9 are covered.

## Checks (head c109e983, pushed as `tmp-usability-fixes`)

* **Whole suite** on 65be47d4: 221 files, 56,184 checks, 42 skipped, 4 failures in 2 files, both from the new default: `test-spec-338-docs.R` asserted
  `newton_steps = 0L`, and `test-profile-v7.R` needs a fit that stops short (now with `newton_steps = 0L`). Repaired in c109e983 (tests and README only)
  and these files run again: 0 failures. The library was the same as the head's code before and after.
* **Other tests that follow the change:** `test-profile-points-v7.R` (a loose profile asks for no steps; two tables made by hand got the columns that a
  real one has) and `test-followups-v7.R` (the old form of a stored posterior is made in the test).
* **`R CMD check`** of 65be47d4 without vignettes and tests: 0 errors, 0 warnings, 2 known notes. Extended tests and vignettes not run.
* **Mistakes on purpose:** 35, of which 32 noticed by the two new test files. Of the other three, two have a test since (advice beside another failure, key
  of a grid's checkpoints), and the message of `opal_derived(fit, "outputs")` is tested in `test-outputs-v7-fits.R`.
* **Time of the suite**, sum over files: 5,897 s before the last steps, 4,980 s after. Not a fair comparison: other runs used the machine during the
  first one. It shows no large cost.

## After the user's second pass and the code review

Commits d61ea71f, b8f7534f (merge of `301-import` d74459b3 and of the README that the fork's check had built), 15d2a3f9, 0999d0e9. All rulings of `triage.md`.

* **Steps as asked:** the line in `print()` is for the new engine only, as the record of 0.2.0's fits stays as it was.
* **Random effects that are no deviations:** `verb_random_prior` and `setup_random_density` *(proposed)*. The refusal is in `opal_setup()`, because the prior can be given
  after the verb. Catchability, `B0` and the others with a default prior are allowed, with the message. Not under the legacy preset.
* **Limit of iterations or evaluations:** found by the text of `nlminb()`, "limit reached". A profile whose fits stop there says so too.
* **Finding 5:** a wrong `gradient_tolerance` is now an error before the fit, also with `check = FALSE`.
* **Time in the message** of a fit only; that of a profile, a grid or several starts has none.
* **Extended tests** of d61ea71f: the 19 files with such tests, 0 failures. **Articles** rendered with d61ea71f and `tmp-new-engine-article` 2c109aa7: `new-engine`,
  `moving-to-new-engine`, `quickstart`, `phased-estimation`, `opakapaka-fit-review`, `assessment-tools`, all without an error. That branch and this one meet in the
  help of `summary()` (`R/opal-object.R`): take the text of this branch.

## Compositions in prepared form only (own commit e38500bc)

* **Which models:** none of the four bundled ones; each list with a composition likelihood has `lf_obs_in` and, for `opal_baseline`, `wf_obs_in`. The bundled `wcpo_bet`
  has raw tables, which `get_data()` prepares with them. The state needs a data list in which the field was left out.
* **The way back:** the prepared counts are (p + c) / (1 + K c) x n, so p comes back to rounding. Empty bins stay empty. Fish outside the size range stay in
  the end bins, where the engine has them, and the message names these fleets.
* **Checked:** Opakapaka and `opal_baseline` without the field (and without all that follows from the rest): tables, sample sizes and the new engine's observations as
  with it, to 1e-9. A small model with a size range, bins of its own, a cap and each of the three distributions: both engines have the objective of the full list.
* **Stops** when only whole numbers of fish are left, a field is missing, the fields do not fit together, or the constant does not match. Where the model does not use the
  compositions (`lf_switch` 0), a message says that they are left out.
* New ids *(proposed)*: `legacy_compositions_restored`, `legacy_compositions_lost`.

**Checks of 0999d0e9:** whole suite 222 files, 56,402 checks, 0 failures, 42 skipped; the library was the same as the head's code. `R CMD check` of e38500bc without vignettes and
tests: 0 errors, 0 warnings, 2 known notes.

**Error on spawning output (Copilot on pull 448), commit 32670706:** it names the columns of the biology of the initial state, no longer of all biologies. Test in
`test-engine-walk.R` with two biologies that are given in different ways.

## With `dev` ad188e19 (pulls 448 to 450), head 984f5dd0

* **Conflict** only in the table of decisions of `dev/ENGINE-SPEC.md`: the rows of both stay.
* **Whole suite** of 99e065fd: 224 files, 56,819 checks, 42 skipped, 1 error: `test-catchability-unit.R` (#302) integrates catchability out without a prior, which my new check
  refused. #302 wants that (flat prior on the logarithm, later the default with random effects), so 984f5dd0 exempts catchability, with its own message and help. That file and four others
  run again: 0 failures. The suite was not run again for this change.
* **`R CMD check`** of 99e065fd: 0 errors, 0 warnings, 2 known notes. The extended tests and the articles were run on d61ea71f, before the review's fixes and this merge.

## After the last check

* **Sizes on half a fish (A):** the reviewer's tolerance in `.opal_integerize_composition()`. Test: Opakapaka with odd numbers of fish halved by `lf_var_adjust`, constant 1e-3,
  Dirichlet-multinomial: counts and objective of the list, from the full and the restored list.
* **Bundled models as shipped:** records and observations `identical()` before and after, on both engines (`wcpo_bet` on the new one).
* **One limit:** Indian Ocean yellowfin stores some sizes as 4.4999999999999991, which its own list rounds to 4 and the new engine to 5. If one switches this model to the
  Dirichlet-multinomial, the new engine has 8,949 fish against 8,933 of the list (8,948 before this fix). As shipped it has the multinomial, where nothing is rounded.
* **Nits:** sums of `obs_flat` that are not the sample sizes stop the import; with the weight of all priors at 0 the message gives the call for the weight.

## Copilot on pull 453 (on `tmp-usability-next`, not yet in the pull request)

* **Message for several fits:** true. It counted fits in which no step was possible as if steps had been taken. Now it gives both numbers.
* **Tolerance of 1e-10:** true, 1000000.49995 became 1000001. Now 8 units of the last digit. In 40,000 random samples, prepared and worked out again, 5,237 sizes on a half ended below it
  without a tolerance, by at most 1.4 such units, and none with the new one.

## `tmp-usability-next`: with `tmp-361-next` 41211c3b

* **Conflicts:** `R/opal-setup.R` (the checks of phase "values") and the table of verbs in `dev/CONFIG-SPEC.md`; both sides are kept.
* **Refits of the bias adjustment:** `.opal_bias_refit_args()` gives five Newton steps to the engine of 0.2.0 only. On the new one `opal_bias_adjust()` and `opal_tune_sigma_r()` take the last steps
  as `opal_fit()` does, with one message for all refits. Opakapaka, against five steps always: `B0` 4463.1263 and 4463.1327, `sigma_r` 0.46349783 and 0.46349789.
* **Test changed:** `test-bias-adjustment-v7-fits.R` (#373) compares the engines to 1e-8 and 1e-5. It now asks both for `newton_steps = 5`; by default refits of the new engine end anywhere
  below the limit of the gradient, and agree to about 1e-5. The tolerances are as they were.
* **Checks:** whole suite of d8ffa8ea: 235 files, 58,178 checks, 4 failures, all in that test, which passes since. `R CMD check` of d8ffa8ea: 0 errors, 0 warnings, 2 known notes. Extended tests not run.

## Pull 453 on GitHub's older R: `test-newton-last-steps-v7.R:42`

* **Cause:** the test, not the code. Newton steps end once the gradient is below 1e-8: here at 1e-14, elsewhere anywhere below. The test then fitted again from there and expected no step.
  The first iterations of `nlminb()` do not know the curvature (eigenvalues of the Hessian 2.8 to 259), and from a gradient of 1e-10 to 1e-8 they can end as high as 4e-7, which
  `nlminb()` accepts as converged. So one step was taken, as it should be, and the print said so.
* **Reproduced** by ending the steps at 3e-9 in random directions: the old test fails in 3 of 6 cases with the message from GitHub, the new one in none. Where the steps ended on that
  machine is inferred, not seen.
* **Now:** the second fit gets no iteration of `nlminb()` (`iter.max = 0`), so it stays at the same parameters, and the test checks that.
* **The other tests of the last steps** rest on gradients of 0.03 or more against the limit of 0.001. With noise of about 1e-13 in the objective and gradient (8 seeds, and 3 each for the
  usability and bias adjustment files) all pass. A default fit from near the optimum ends at most at 1.6e-4 (2,400 starts).

## `tmp-all-open` 624fa32a: all open pull requests together

* `312-osa` 32078bb4 (with 453 at 2e7a778b) + 455 (7948b35f) + 457 (25e26dbf) + 458 (bb31cce5) + 456 (20e31f0e). Only 456 conflicts: the list of what `summary()` returns in `R/opal-object.R`, where
  453 added `max_gradient` and `newton` and 456 `off_grid`. All are in the list; `man/summary.opal_obj.Rd` is from roxygen.
* **Checks:** whole suite 244 files, 59,655 checks, 0 failures, 42 skipped; `R CMD check` without vignettes and tests: 0 errors, 0 warnings, 2 known notes. No test or text needed a change.
  Extended tests and articles not run.
