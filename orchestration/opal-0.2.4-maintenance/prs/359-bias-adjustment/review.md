# Pre-PR review: `359-bias-adjustment` (#359, #368)

Head aba5b31d, base `upstream/dev` b69f483b. R 4.6.2, private library built from `git archive` of the head. Scripts and logs: `/tmp/rev359/` (temporary). Nothing was pushed or committed.

**0 blocking, 3 should-fix, 5 nits, 2 design questions.** The method is right and the measured numbers reproduce. The fit paths that exist today keep their values. The main problem is that the new function does not iterate when called with its defaults.

For the 0.2.4 cherry-pick there is one trap that would be blocking there: without `R/conditions.R` the new warnings become fit errors (last section).

## Should-fix

### S1. With default arguments `opal_bias_adjust()` stops after one refit, unsettled, and returns a fit that fails its check
`R/bias-adjustment.R:246-257` (loop), `:383` (signature), `:354-358` (help), `:376-381` (example). **Verified** on opakapaka and io-yft.

A refit uses `opal_fit()`'s default `newton_steps = 0`. `nlminb()` then ends with a gradient just above 1e-3. `.opal_bias_compute(strict = FALSE)` returns NULL, `max_change` is NA and the loop ends. Neither `max_refits = 5` nor `tolerance` has any effect.

The package's own help example:
```r
f <- opal_read(system.file("extdata", "opaka_quickstart_fit.rds", package = "opal"))
a <- opal_bias_adjust(f)
#> W The fit check failed; results are retained.
#> M ... has not settled within `tolerance` = 0.001 after 1 refits (max_change NA: the last refit has no valid standard errors).
a$fit$diagnostics$bias_adjustment[c("n_refits", "max_change")]   # 1, NA
```

| first fit (b = 1, `newton_steps = 5`) | call | refits | `max_change` | check | B0 |
| --- | --- | --- | --- | --- | --- |
| opakapaka | defaults | 1 | NA | fails | 4460.543 |
| opakapaka | `newton_steps = 5L` | 3 | 0.0003 | passes | 4463.098 |
| io-yft issue model | defaults | 1 | NA | fails | 2,276,664 |
| io-yft issue model | `max_refits = 1, newton_steps = 5L` | 1 | 0.022 | not printed | 2,276,658 |

* The error in B0 is small (-0.06%, -0.02%), but the user gets a failed check, and the default the PR argues for does not happen.
* The help ("on those, three refits reach `tolerance = 1e-3`") and `pr-draft.md` ("This is why the default iterates") are true only with `newton_steps`. Neither says so.
* No test would catch it: every test that refits passes `newton_steps` 3 or 5.
* The same happens when the first fit passed a looser `check_args = list(gradient_tolerance = 0.05)`: that tolerance is used for the first fit but not for the refits (1 refit, NA). Passing `check_args` again gives 2 refits, 0.0009.

Fix: polish the refits by default (for example `newton_steps = 5L` unless `...` gives it; these fits have no random effects, so it always applies), and carry the first fit's tolerance over. Add a test with no `newton_steps`, and state the setting next to the measured numbers.

### S2. `opal_setup()` says "bias adjustment of 1" for a correct ramp whose plateau is 1
`R/bias-adjustment.R:442` (`any(... >= 1)`). **Verified.**

```r
i <- opaka_quickstart_inputs()
cfg <- opal_from_legacy(i$data, list(first_year = 1949, dt = 1), i$parameters, i$map)
r <- get_bias_adj_vector(1:75, TRUE, c(-5, 20, 60, 75), 1)      # 1 in 41 of 75 steps, mean 0.79
opal_setup(parameter_values(cfg, "recruitment_bias_adjustment", init = r))
#> M opal_setup_bias_adjustment: The recruitment deviations are penalised fixed effects with a bias adjustment of 1: such a fit overstates unfished biomass (B0). ...
```
An SS3 ramp with `max_bias_adj = 1` is a valid Methot-Taylor ramp, so the user is told that a correct set-up overstates B0. Not tested: the silent case uses the bundled ramp (maximum 0.869).

Fix: `length(free) && any(free) && all(values[free] >= 1)`, or give the count and drop the claim when only some are 1. Add a ramp with maximum 1 to the silent test, and update the CONFIG-SPEC row.

### S3. With a recruitment lambda other than 1 the formula is wrong, by 4-5% of B0, and nothing says so
`R/bias-adjustment.R:160`; help `:281-285`. Size **verified**; the correction is my derivation.

`b = 1 - SE^2/sigma_R^2` assumes the penalty is N(0, sigma_R^2). With `lambdas$rec` or `lambdas$init_rec` = L the penalty is L/sigma_R^2. A deviation without data then has SE^2 = sigma_R^2/L, so L = 2 gives b = 0.5 where it should be 0, and L = 0.5 clips weakly informed years to 0. For true variability sigma_R^2 and s = SE^2/sigma_R^2, treating each year on its own, the variance of the estimated deviation gives b = (1 - L s)(1 + (1 - L) s). That is the usual formula at L = 1.

| opakapaka, L on `rec` and `init_rec` | b_y in the last step (no data) | B0, `opal_bias_adjust()` | B0, corrected b, settled | difference |
| --- | --- | --- | --- | --- |
| 0.5 | 0 | 4334 | 4524 | -4.2% |
| 1 | 0 | 4463.1 | 4463.1 | 0 |
| 2 | 0.5 | 4612 | 4390 | +5.0% |

This is far larger than the approximations the PR does state (0.02-0.18%). The `sigma_R` it reports is then not the SD of the prior in use.

Fix, one of: a classed error or warning in both new exports when either lambda is not 1 (they are new, so nothing that works today is refused), or the corrected formula. At the least, state it with its size in the help and the PR text. The same holds for an extra prior on `rdev_y` in `data$priors` (**plausible**, not run).

## Nits

* **N1. A deviation at a bound can make the loop cycle.** `:144`, `:160`. **Verified**, opakapaka with `rdev_y[20]` bounded at half its estimate: b for that step alternates 0, 0.400, 0, 0.400 as the deviation reaches and leaves its bound. `max_change` stays 0.40 and B0 alternates 4461.4 / 4463.6, so the result depends on whether `max_refits` is odd or even. b = 0 is a decision; the cycle is not documented. The message appears but does not name the cause. Fix: a sentence in the help, or keep b = 0 once a deviation has been at its bound.
* **N2. `max_refits = 1` hides an invalid refit.** `:424`. **Verified**: `max_change` NA gives no message with `max_refits = 1`; with `check = FALSE` nothing at all would be said (from the code). Give the message whenever `max_change` is NA.
* **N3. Shared map levels: "not exact" without a size.** `:283-285`. The binding principle asks for the size. The pair-wise case I ran (opakapaka, B0 4861 to 4683) shows only that it runs; the error is not measured.
* **N4. Two lines no test covers.** Mutations that survive: removing `se[point$held] <- NA_real_` (a *weakly* active deviation at a bound), and `start = NULL` for the refit instead of the last optimum.
* **N5. pr-draft figures.** `test-bias-adjustment.R` is listed with 51 expectations: 49 pass, and 2 warnings make up the rest. The suite and check counts are of the earlier version; use those below.

## Design questions (not blocking)

* D1. `init_bias_adj_a` gets per-age values under both forms, where SS3 extends the ramp back over the initial ages. This is in the design and notes, and the help states it. Worth a line in the PR text for SS3 users comparing the two.
* D2. The fleet and step wording for a data list is by number only (`fleet 10 ... step 125`). A data list has no names, so nothing to do now; stage 1b could use the calendar.

## Entry paths

| Entry path | #359 | #368 | Result |
| --- | --- | --- | --- |
| New configuration (`opal_config(io_yft_obs)`) | message once | 69 of 1,241, fleet ids and calendar steps | as designed |
| `opal_from_legacy()` then `opal_setup()` | silent on opakapaka; S2 with a ramp of maximum 1 | warns once; the fit does not repeat it | S2 |
| `init_from()` | not run | not run | same `opal_setup()` route |
| `opal_read()` of a stored fit (written by 0.1.5) | works | no samples listed | S1 |
| `opal_save()` / `opal_read()` of an adjusted fit | record kept | - | clean |
| `opal_from_fit()` | not run | not run | gives an ordinary `opal_obj` |
| opakapaka, `io_yft_data`, `wcpo_bet_data` | ramp warned about under `random` | 0 / 69 of 1,114 / 0 | clean |
| `opal_baseline` | through the suite only | through the suite only | clean |
| Phased object | phases kept, validation record current, B0 4463.098 | - | clean |
| Sandbox converters | not run | not run | they give data lists: such fits will warn |

## Caller sweep

| Changed item | Readers and writers | Verdict |
| --- | --- | --- |
| `opal_fit()` object path | `opal_multistart()`, `opal_bias_adjust()`, users | same values; validation errors unchanged for an empty object, NULL data, unknown lambda and a bad `n_passes` |
| `opal_fit(data, obj, opt)` | `opal_attach_fit()` internals, `update_opal_fit()`, `opal_from_fit()` | not affected: the wrapper is only on the `opal_obj` branch |
| `opal_multistart()` | `opal_compare()` reads its table | warns once; `table$warning` keeps the other warnings and omits the two new classes |
| `opal_mcmc()` | `opal-sensitivity.R:208` | the sensitivity grid warns once per model |
| `.opal_kkt_active()` | `opal_check()`, `.opal_bias_point()` | same expression as before |
| `data$bias_adj_y`, `init_bias_adj_a` | `model.R`, `dynamics.R`, `config-parameters.R`, `opal-legacy.R` | defaults used by the warning (1 and 0) match the engine |
| `x$configuration$setup` | `plot-meta.R`, `opal_update()`, `.opal_warn_fit_start()` | kept by the refit; it holds plot tables only, which stay valid |
| `fit$diagnostics$bias_adjustment` | the new function only | not part of the identity, so the check record stays current |
| `opal_init_bias_adj_default` | raised nowhere at this head | the muffle does nothing until PR A merges |

## Checked and found clean

* **b_y against an independent calculation** (`sqrt(diag(solve(he)))`): largest difference 7e-16 for steps and 9e-16 for initial ages on opakapaka, 1e-14 on io-yft. `sdreport()` SEs agree to 2e-4. With a reordered, shared and partly fixed map: 4e-16.
* **Fixed point**: my own loop on opakapaka gives B0 4463.1088; the package at `tolerance = 1e-7` gives the same.
* **Ramp**: the same shape as SS3's five-parameter definition. 150 random starts found no better fit (rmse 0.09033646 for both).
* **Estimated sigma_R** (0.211): used as fitted, settles in 2 refits. The model has one sigma_R for both blocks, so they cannot differ.
* **Hessian**: the full objective (priors, penalties, lambdas), without strongly active parameters.
* **`.opal_composition_samples()`**: about 35 altered data lists (missing or NULL fields, wrong types, short lists, steps out of range, factors, names). It stopped with an error on 4 and gave a stray recycling warning on 1 (step 0); the engine fails on all 5 too. No case where the check fails and the fit would run.
* **Once per call**: `composition_no_catch` was counted once in `opal_fit()`, `opal_multistart()` and `opal_bias_adjust()` (2 refits).
* **Advice in `bias_adjust_below_one`**: the `parameter_values()` route sets both vectors to 1.
* **Where warnings should not appear**: package examples pass in the check. All eight articles in `vignettes/` set `warning: false`.
* With `options(warn = 2)`, or a `tryCatch(warning = )` around the fit, a fit that only now warns will stop. That holds for any new warning.

### Reproduced numbers

| Case | Worker | Review |
| --- | --- | --- |
| opakapaka, b = 1 | 4740.5 | 4740.475 |
| 1 / 2 / 3 refits, `"values"` | 4460.5 / 4463.26 / 4463.10 | 4460.545 / 4463.258 / 4463.098 |
| `max_change` | 0.061 / 0.0041 / 0.0003 | 0.0606 / 0.0041 / 0.0003 |
| `"ramp"`, settled | 4459.13 (3) | 4459.128 (3) |
| io-yft issue model, first fit, then one refit | 2,459,750, 2,276,658 (0.022) | 2,459,750.1, 2,276,658.3 (0.0219) |
| `io_yft_data` C2, first fit | 4,418,609 | 4,418,609 |

Not reproduced: the settled io-yft values, the C2 refits and the io-yft ramp values. All of these use `newton_steps` 3 or 5 (S1).

### Tests

* **Full suite** (`devtools::test()`, fresh clone, no environment variables): 1,347 tests, 13,962 expectations pass, 0 fail, 0 errors, 21 skips, 37 warnings.
* **R CMD check** with tests, no other variables: 0 errors, 0 warnings, 2 notes (`.renvignore`; existing `head`/`tail`). Tests: 13,219 pass, 0 fail, 89 skips (47 of them "On CRAN").
* **R CMD check** with `NOT_CRAN=true` and `OPAL_SOURCE_ROOT`, as in CI: 0 errors, 0 warnings, 2 notes. Tests: 13,919 pass, 0 fail, 24 skips.
* **Would the tests catch the findings?** S1 no, S2 no, S3 no, N1 no.
* **Mutations**: 12 run. Caught: warn-once in `opal_bias_adjust()`, absent `init_bias_adj_a` as 0, the active-parameter rule, the formula, the not-converged refusal, `_n_int_fi`, `first_yr_catch`, lambda 0, `>= 1` to `> 1`. Survived: the two in N4. The `any` to `all` mutant failed only through `all(logical(0))` on fixed deviations, so S2's case is untested.
* **`test-reconciliation.md`**: its test counts per file match (`test-composition-no-catch.R` now has 6, one added by the fix round), bugs 1 and 2 are fixed, and each fix has a test that fails without it.

## What depends on dev, for the 0.2.4 cherry-pick

Tried on `upstream/main` 898a3853: a516c532 picked with conflicts, then the two new R files taken from the head, installed and run.

**Trap:** `R/` installs without `R/conditions.R`, and then models that fit on 0.2.3 today fail:
```
fit with a sample without catch : simpleError could not find function ".opal_warn"
opal_mcmc() with a ramp         : simpleError could not find function ".opal_warn"
```

| Item | On main | Needed |
| --- | --- | --- |
| `.opal_abort()`, `.opal_warn()`, `.opal_inform()`, `.opal_enumerate()`, `.opal_condition()` (`R/conditions.R`) | absent; main builds one classed error by hand in `.opal_validate_catch_observations()` | bring `R/conditions.R` |
| `.opal_kkt_active()` | new in this PR; its call in `opal_check()` conflicts (`R/opal-lifecycle.R`) | keep both the definition and the call |
| `R/opal-setup.R`, its two diagnostics entries | absent (modify/delete conflict) | drop |
| `.opal_setup_message_bias_adjustment()` | never called | drop |
| `fleets` and `calendar` arguments of `.opal_warn_compositions_without_catch()` | only `opal_setup()` passes them | harmless |
| `x$configuration$setup` | always NULL, so every fit is checked | correct as it is |
| Text of `bias_adjust_below_one` | names `parameter_values()` and `opal_setup()`, which main lacks | shorten to the `opal_update()` route |
| Text of `composition_no_catch` | no dev function named | none |
| `NAMESPACE` | conflicts; the dev side also exports `init_from`, `initial_state`, `move` | add only the two new exports |
| `man/` | conflicts in `opal_build.Rd`; `opal_catchability.Rd` and `opal_estimates.Rd` do not exist there; the family links name dev-only pages | regenerate with roxygen |
| `dev/CONFIG-SPEC.md`, `test-opal-setup-catalogue.R` | absent | drop |
| NEWS | the second and third entries name `opal_setup()` | reword |
| 9 of 55 new tests | use `setup_legacy_config()`, `opal_setup()`, `opal_config()` or `parameter_values()` | drop or rewrite: 4 in `test-spec-359-messages.R`, 3 in `test-spec-368-composition-no-catch.R`, 1 in `test-spec-359-bias-adjust.R`, 1 in `test-composition-no-catch.R` |

Present on main and working: `%||%`, `.opal_kkt_held()`, `.opal_kkt_gradient()`, `.opal_hessian_pd()`, `.opal_validation_current()`, `.opal_obj_seal()`, `.opal_fit_empty()`, `get_lambdas()`, `get_bias_adj_vector(TRUE)`, `opal_multistart()`, `newton_steps`. With `R/conditions.R` added, the other 46 tests pass there (254 expectations). Main's own suite was not run with the pick.

## Not done

* The sandbox case-study converters, `init_from()` and `opal_from_fit()` were not run with the new code.
* A real `opal_mcmc()` run with the new warning: only a stub sampler here, and the suite's short runs.
* Windows and macOS: nothing in the change touches paths or encodings.
* No earlier review of this PR exists in the folder, so all findings are new.

# Fix check

`git diff aba5b31d..5ed4c82c` (`tmp-359-review-fixes`), against `review-triage.md`. Private library built from 5ed4c82c; scripts in `/tmp/rev359/f2/`. Nothing was pushed.

**Clean: 0 blocking, 0 should-fix, 4 nits.** S1 to S3 and N1 to N4 are fixed as ruled. N5 is fixed except for one row (F1).

## Fixes

| Finding | Verdict | Evidence |
| --- | --- | --- |
| S1 | fixed | table below |
| S2 | fixed | The ramp with maximum 1 is silent. b = 1 throughout, and b = 1 on the initial deviations only, still give the message |
| S3 | fixed as ruled (refusal) | A prior on `rdev_y` is refused; the new tests cover both lambdas and both blocks. `rec = 1`, `rec = 1L` with another lambda at 0.5, `rec = NULL`, `lambdas = NULL`, `priors = NULL` and `list()` are accepted. A vector for `rec` is refused earlier, by `opal_update()` |
| N1 | fixed | The help describes the alternation |
| N2 | fixed | Message for `max_change` NA with `max_refits = 1`, also with `check = FALSE` (new test) |
| N3 | fixed, number confirmed | Pairs on opakapaka: 4,682.69 from the package, 4,598.49 with the corrected formula at L = 2 (settled to 1e-10), so 1.83%. b differs by up to 0.285 |
| N4 | fixed | The weakly active mutant now fails 1 test |

### S1: calls without `newton_steps` unless shown

| Case | Refits | `max_change` | Check | B0 |
| --- | --- | --- | --- | --- |
| help example | 2 | 0.0009 | passes | 4,463.13 |
| opakapaka from b = 1, `"values"` | 3 | 0.0003 | passes | 4,463.10 |
| opakapaka from b = 1, `"ramp"` | 3 | 0.0003 | passes | 4,459.13 |
| io-yft issue model, `"values"` | 3 | 0.0003 | passes | 2,277,165 |
| io-yft issue model, `"ramp"` | not printed | 0.0004 | not printed | 2,273,400 |
| `newton_steps = 0L` given | 1 | NA, with the message | fails | 4,460.54 |
| `check_args` with another setting, NULL, or a NULL tolerance | 3 | 0.0003 | passes at 1e-3 | 4,463.10 |
| `check_args` with tolerance 1e-6 | 3 | 0.0003 | passes at 1e-6 | 4,463.10 |
| `check = FALSE` | 3 | 0.0003 | none, as asked | 4,463.10 |
| first fit accepted at 0.05 | 3 | 0.0003 | passes at 0.05 | 4,463.10 |
| the same with `check = FALSE, newton_steps = 0L` | 3 | 0.0004 | none | 4,463.10 |
| first fit not checked | 3 | 0.0003 | passes at 1e-3 | 4,463.10 |

An invalid `check_args` (not a named list, or a negative tolerance) still gives `opal_check()`'s own error. This run also reproduces the settled io-yft values, which the first review had not.

### S3: does it refuse ordinary models?

No case found.
* `get_priors()` never puts a prior on `rdev_y` or `init_rdev_a`. Neither do `opal_config()`, `opal_from_legacy()`, `io_yft_data`, `opaka_data`, `wcpo_bet_data`, `opal_baseline_data` or the three stored `opal_obj` fits in `extdata`. None sets the two lambdas.
* `shared/ss3-to-opal`, `shared/mfcl-to-opal` and `shared/extractors` do not set them either (read, not run). The EPO bigeye, swordfish and blue shark scripts set `prior = 0`, which is accepted.
* The one sandbox study affected is swpo-alb (scripts 05 to 09), with `lambdas$init_rec = 0` for unpenalised initial deviations, as in MFCL. Those fits use `MakeADFun()` directly, so they cannot be given to these functions today. As an `opal_obj` with estimated initial deviations they would be refused, which is the ruling; see F3 for the advice in the error.

## Nits

* **F1. pr-draft: `test-bias-adjustment.R` has 49 passing expectations, not 51.** `nb` is 51, of which 2 are the `nlminb` warnings. The row says "51 (2 ... besides)". The other eight rows match.
* **F2. A prior with no weight is refused.** `R/bias-adjustment.R:108`, `:118`. **Verified**: a prior on `rdev_y` with its own `lambda = 0`, or with `data$lambdas$prior = 0`, is refused although it adds nothing to the objective. Only a prior the user wrote on the deviations gets there. Fix: skip priors when `lambdas$prior` or the prior's own lambda is 0, or leave it; the error names the prior to remove.
* **F3. "Use a lambda of 1" is not advice for every refused model.** From the text. With `init_rec = 0` on purpose (MFCL style), a lambda of 1 is a different model. Suggested wording: "These functions do not support this model; a lambda of 1 and no prior on the deviations would be needed."
* **F4. No test that a tolerance in `check_args` wins over the first fit's.** The code is right (table above), but the mutant that ignores the user's value passes all tests.

## Text against the code

* **Help pages**: every statement and number checked holds, including "three refits", -0.06%, -0.02%, -0.09%, -0.17% and 1.8%.
* **`pr-draft.md`**: holds, except F1. "7 failures, 1 error" of the new file against aba5b31d is confirmed, and so is `git merge-tree` without conflicts for the five branches at the listed commits. The C2 column beyond the first fit is still the worker's own. The suite count can now be updated to the one below; the check count is still from aba5b31d.
* **NEWS** and the CONFIG-SPEC rows: hold.
* **For the 0.2.4 cherry-pick**: the fixes add no new dev-only function. `test-bias-adjustment-defaults.R` has one test that needs dev (`setup_legacy_config()`, `opal_setup()`), so 10 of the new tests now do, not 9.

## Tests at 5ed4c82c

* **Full suite** (`devtools::test()`, fresh clone, no environment variables): 1,354 tests, 13,986 expectations pass, 0 fail, 0 errors, 21 skips, 37 warnings. That is the aba5b31d count plus the 24 new expectations.
* **Touched files**, within that run: `test-bias-adjustment-defaults.R` 24, `test-bias-adjustment.R` 49 (and 2 warnings), `test-spec-359-ramp.R` 55, `-bias-adjust.R` 71, `-refits.R` 28, `-messages.R` 37, `test-spec-368-composition-no-catch.R` 31, `test-composition-no-catch.R` 22, `test-opal-setup-catalogue.R` 12. No failures or skips.
* **Mutations of the fixes**: 10 run, 9 caught. The survivor is F4.
* R CMD check was not repeated, as agreed.

# Fix check 2 (Gemini): 83a30aec on dev 0163d856

**Verdict: no blocking finding, 1 should-fix, 6 nits.** The rule for b is right and the code follows it. Not judged: the default of `max_refits`; whether fits with shared deviations are refused.

## Findings

* **G1, should-fix. The setup message still advises a call that is refused, when another parameter is random.** `R/bias-adjustment.R:603-606` tests only whether the deviation block itself is random; `.opal_bias_check_fit()` (`:88-93`) refuses any estimated random effect. **Verified** end to end: opakapaka configuration, b = 1, `random = TRUE` on one `catchability` row, with a lognormal prior. `opal_setup()` says "After opal_fit(), opal_bias_adjust() refits ..."; the fit runs; `opal_bias_adjust()` stops with `bias_adjust_random` ('log_cpue_q'). `selectivity` and `B0` rows give the message too. The comment at `:602` and pr-draft ("nothing is said where `opal_bias_adjust()` would refuse the fit") are therefore not true. Fix: put the random condition in one helper used by both (any `x$random` parameter with estimated elements).
* **G2, nit. CONFIG-SPEC was not updated.** `dev/CONFIG-SPEC.md` has no row for the new `bias_adjust_fixed` message. The `setup_bias_adjustment` row (2534) does not say when it is silent, the `bias_adjust_argument` row (2636) does not name `check_args$gradient_tolerance`, and the `bias_adjust_hessian` row (2641) does not say that a Hessian that cannot be evaluated or factorised counts.
* **G3, nit. The documented sequence fails without initial deviations.** `?opal_bias_adjust` (`R/bias-adjustment.R:499-506`). **Verified**: with `initial_state(cfg, deviations = FALSE)`, the `initial_bias_adjustment` line stops with `opal_verb_unknown_parameter`. Fix: "leave this line out when the model has no initial deviations".
* **G4, nit. Other bad `check_args` now fail only after all refits.** `R/bias-adjustment.R:313-326`. **Verified**: `check_args = list(foo = 1)` or `list(max_rhat = -1)` errors after the 3 refits, before it was after the first; on io-yft that is about 9 minutes of lost fitting rather than 3. The comment at `:311` promises otherwise. Fix: check the names against `formals(opal_check)` and the thresholds before the first refit.
* **G5, nit. An earlier refit that fails only another criterion of `opal_check()` is not reported.** `:336-355`. An unconverged gradient or a bad Hessian stops the loop, so that refit is the last and is checked and reported (verified). A refit with a good gradient but, for example, a non-zero optimiser code goes on, and is silent if a later refit passes (verified by setting the code of refit 1 to 1: no warning; with a check per refit it warned). The returned fit is checked itself, so no result is wrong. Fix: a sentence in the help, or warn on a non-zero code.
* **G6, nit. `verbose >= 1` says "check not run (check = FALSE)" for the last refit too, and then the check runs.** Known to the worker (`notes.md`), but it reads as the opposite of what happens.
* **G7, nit. Two changed spec tests became weak.** On the small model every estimated b is 0 (at most 3e-12), so "a multistart fit can be adjusted" and the `bias_adj_y` line of "fixed initial deviations ..." (`test-spec-359-bias-adjust.R`) compare 0 with 0; on opakapaka they compared real values. No fault is hidden (checked on opakapaka below). Fix: a small fixture with informative data, or the cached opakapaka fit for the multistart test. Also, no test covers the clamp to the upper bound (the mutant survives; the code is right).
* Wording: the message can read "1 initial deviations".

## 1. The statistics of b (S1)

**The rule is right.** The engine computes `rec = curve * exp(rdev - b sigma_R^2 / 2)`.
* Fixed at 0: with b = 1 the recruitment is `exp(-0.18) = 0.835` of the curve at sigma_R 0.6, with b = 0 exactly the curve (both measured). It is also the limit of the estimated rule: a deviation without information goes to 0 with SE = sigma_R, so b goes to 0.
* Fixed elsewhere: value and b act only through `rdev - b sigma_R^2 / 2`, so keeping b keeps the multiplier. This is exact with sigma_R fixed. With sigma_R estimated the multiplier moves with it, as it does without `opal_bias_adjust()`.
* The -15% on Gemini's fixture is reproduced: B0 2,025,243 to 1,715,553.

**The code follows it.** Own calculation: SEs from a finite-difference Hessian of the gradient, not from package code. Opakapaka with steps 3 and 10 fixed at 0, 20 and 40 fixed at 0.4 and -0.3, two initial ages fixed (one at 0, one at 0.2), supplied b vectors, and the map levels in reverse order:

| | Largest difference from `methot_taylor_ramp()` |
| --- | --- |
| `b_y` | 1.1e-9 |
| `b_a` | 2.6e-8 |

* Both forms settle in 3 refits (`max_change` 3.0e-4, recomputed from the result). Recruitment over the curve is 1 at the steps fixed at 0, and 1.4172 and 0.6860 at the others, as expected from the supplied b.
* Nothing estimated in `rdev_y`: 0 at the zeros, the supplied b elsewhere, no ramp, both forms.
* Vector `sigma_r`: the engine cannot fit one (`log_sigma_r` of length 2: "number of items to replace is not a multiple of replacement length"), so using the first element hides nothing.

## 2. One check, on the last refit (Q3)

Compared with a version that checks every refit, on opakapaka: `"values"`, `"ramp"`, and three runs with starved optimisers (final check failing; stopping after refit 1 with `max_change` NA). Fit, record, data, validation, estimability and identity are identical (tolerance 0, without times and time stamps). `stop_on_failure = TRUE` still stops. Exceptions: G4, G5, G6.

## 3. B1, B2, B3, N3 to N6

* **B1**: Gemini's input fits, also through `opal_multistart()`.
* **B3**: a wrong `n_passes`, `start`, `check_args` or `control` is an error before any warning; `opal_multistart()` warns once. The two unbuilt-object cases pass as tests.
* **N3**: refits from 1e-10 outside a lower or an upper bound. **N4**: the classed error at once. **N5**: a NaN Hessian and an error in `he()` both give NULL, so the classed error. **N6**: only list fields of its own are still read with `$`.
* **B2 is sound.** The gradient at the bound is about -2e-5 on my fit, against rounding error of 1e-14 at the optimum, so its sign does not depend on the platform. The other SEs move by 3e-7 (relative) against the tolerance of 1e-4, and would move by 2.6e-3 if the parameter were wrongly dropped, so the test still catches that. 1e-6 is a good size, and larger is not safer: another parameter's gradient grows to 2.2e-4 at 1e-6 and to 2.2e-3 at Gemini's 1e-5, above the convergence tolerance.

## 4. Message and refusal (S2)

They agree for lambda `rec`, lambda `init_rec`, a prior on either block, and a lambda on a block that is fixed (message kept, no refusal). They do not agree for G1. Silence when an estimated block is random is right: b = 1 is correct for that block, and the call would be refused even when the other block is penalised.

## 5. The counts of #368 (S3, N2)

Right in every case tried. Against an independent count: io_yft 69 of 1,114; opakapaka with two steps emptied 2 of 82; the same with a weight copy 4 of 164; only lengths affected 1 of 163. A small model with catch spread over 4 season columns and `n_season` 1, 2, 3, 4, 6 and absent lists the right samples. The engine's prediction is flat (1/15) where catch lies only in an unused season column.

## 6. Changed spec tests

Each change follows from the rule or from design ("once per call"). None hides a fault; see G7 for two that lost power.

## 7. Text

`pr-draft.md`, NEWS and the help hold, except G1 to G3. The test counts in the draft match mine, file by file.

## 8. Rebase

`git range-diff`: commits 3 to 6 identical, 1 and 2 differ in context only. The added and removed lines of b69f483b..c6fe6d5f and 0163d856..c6c02462 are the same.

## Tests

* The 12 files on #359, #368 and the setup catalogue: 425 pass, 0 fail, 0 skips, 0 warnings. Full suite and R CMD check not run.
* **Mutations**: 18 run, 17 caught (the rule in three places, the fixed-deviation message, the map index, one check and no check, the clamp, N4, N5, S2 in three places, S3, N2, B1, B3). The survivor is the upper clamp (G7).

# Fix check 3: 8f0ec052 (G1 to G7)

**Verdict: clean.** G1 to G7 are fixed. One new nit, on wording.

* **H1, nit. "`opal_check()` would refuse" is not exact for the two biological tolerances.** `dev/CONFIG-SPEC.md` (`bias_adjust_argument` row), pr-draft and the comment at `R/bias-adjustment.R:317`. With `penalty_tolerance = -1`, `opal_check()` does not stop: it returns a failed check with a warning. `opal_bias_adjust()` stops before the first refit. The stricter behaviour is sensible and the function is new, so nothing that worked is refused. No change needed.

| Point | Result |
| --- | --- |
| G1 | The random `catchability` reproduction gives no setup message now; nor do random `selectivity` or `B0`. The message still comes for penalised models with both blocks, with only recruitment or only initial deviations estimated, and with a lambda on a fixed block |
| G2 | The CONFIG-SPEC rows match the code, except H1 |
| G3 | The help says to leave out the `initial_bias_adjustment` line |
| G4 | See below. Unknown names and invalid values stop before the first refit |
| G5 | The help sentence is right |
| G6 | `verbose = 1`: "done in ..." without "check not run"; with `check = FALSE` it still says so, on every refit |
| G7 | Both moved tests use opakapaka and require a b above 0.5. The mutant without the upper clamp now fails a test |

**`check_args` against 83a30aec.** The same calls on both builds: `opal_check()` and `opal_fit(check_args = )` with 24 argument sets each (short, ambiguous and unknown names, NA, NULL, Inf, text, vectors, negative and zero values, `stop_on_failure`), three more `opal_fit()` calls (a vector, NULL, and an unknown name with `check = FALSE`) and 9 calls of `opal_diagnose()`. Every result, warning, message and error is identical. In `opal_bias_adjust()`, short names such as `grad` failed at 83a30aec and now work as in `opal_check()`.

**Estimates.** On opakapaka from b = 1, `methot_taylor_ramp()` and the parameters, objective, b vectors, B0 (4,463.098 with `"values"`, 4,459.128 with `"ramp"`), record and validation are identical to 83a30aec (no tolerance; times left out).

**Tests at 8f0ec052**: the 12 related files and 7 neighbouring ones that use the changed code pass, 0 failures. The counts in pr-draft match mine for all 12. Full suite and R CMD check not run.

# Fix check 4: one refit, shared deviations, rebase (5272f824 on dev 3c0a5322)

**Verdict: no blocking finding, 2 should-fix (texts on shared deviations), 2 nits.** The code does what the user decided. S5 corrects a number that came from my own first review.

## Findings

* **S4, should-fix. "Integrated or sampled deviations need 1" is wrong for shared deviations.** `R/bias-adjustment.R:731` (`bias_adjust_below_one`), `:100` (`bias_adjust_random`), `:456-457` (help of `methot_taylor_ramp()`), the comment at `:709`, and the matching CONFIG-SPEC rows. The worker is right: they need 1/m. **Verified**: the small model with `rdev_y` random, map `c(1, 1)` and the correct b of 0.5 is warned, and told to set 1; with the wrong b of 1 nothing is said. Derivation, wording and size are in "Question 4".
* **S5, should-fix. "1.8% too high" depends on an assumption that no text gives, and it disagrees with 1/m.** `R/bias-adjustment.R:149` (error), `:428-435` (help), the `bias_adjust_shared` row of CONFIG-SPEC, pr-draft. The figure compares with `(1 - 2s)(1 - s)`, which I derived for true deviations with SD sigma_R while the prior miscounts them. Under the model's own prior, SD sigma_R/sqrt(m), as in S4, the adjustment is `1/m - s` (`s = SE^2 / sigma_R^2`). The settled B0 on opakapaka in pairs:

  | b | B0 | Formula `1 - s` is higher by |
  | --- | --- | --- |
  | `1 - s` | 4,682.7 | |
  | `(1 - 2s)(1 - s)` | 4,598.5 | 1.8% |
  | `1/m - s` | 4,409.6 | 6.2% |

  Refusing is right under both. Smallest fix: "B0 came out 2 to 6% too high, depending on whether sigma_R or sigma_R/sqrt(2) is taken as the SD of the deviations", or no number in the error message and this sentence in the help. "Set the adjustment yourself" could name `1/m - SE^2 / sigma_R^2`.
* **H2, nit.** `tests/testthat/test-spec-359-refits.R:2` says that the default is tested in `test-bias-adjustment-defaults.R`; it is in `test-bias-adjustment-one-refit.R`.
* **H3, nit.** pr-draft, Verification: "Head: fdf7c1e6, on `dev` 0163d856" and "not yet rebased on it" are out of date, and so is the conflict it describes.

## 1. One refit

On opakapaka from b = 1:

| Case | Message | Result |
| --- | --- | --- |
| default, `"values"` | `bias_adjust_approximate`, 0.061 | B0 4,460.5, same fit as `max_refits = 1` |
| default, `"ramp"` | the same with `form = "ramp"` in the call to copy, 0.06 | B0 4,456.8, same fit as `max_refits = 1` |
| settled fit, both forms; or `tolerance = 0.1` | none | |
| `max_change` NA, `max_refits` 1 or 5 | `bias_adjust_tolerance` and the failed check | stops after 1 refit |
| `max_refits = 2`, short of the tolerance | `bias_adjust_tolerance`, 0.00407 | |

`max_refits = 5` gives the parameters, objective, b vectors, record and validation of the old default at 8f0ec052 exactly, for both forms. The help example is as pr-draft says (4,499.07; 4,462.66 after one refit; 4,463.13 after two).

## 2. The refusal

`bias_adjust_shared` from both functions for steps in pairs, two initial ages, both blocks (both named), and one shared pair among 40 fixed steps. Fixed elements do not count: 40 fixed and 35 separate steps are accepted. With a random shared block `bias_adjust_random` comes first (its text: S4). `opal_setup()` is silent (tests, both blocks).

## 3. The ruling

**I agree** that `methot_taylor_ramp()` should refuse. Its only product is b, which would be wrong by a large amount: for well-informed pairs it gives about 1, where the model's own prior asks for about 0.5. A warning would leave those values ready to be copied into the data. The standard errors are still available from the fit (`opal_estimates()`).

## 4. Question 4: b for a shared deviation that is integrated or sampled

**Yes, 1/m, and it follows from how the engine counts the prior.**
* `get_recruitment_prior()` (`R/recruitment.R:11`) sums `dnorm(rdev, 0, sigma_r)` over the whole vector, and `opal_model()` (`R/model.R:279`, `:281`) passes `rdev_y` and `init_rdev_a` after the map has expanded them. A deviation in m places adds `m d^2 / (2 sigma_R^2)`: N(0, sigma_R^2 / m).
* Mean recruitment equals the curve when `b sigma_R^2 / 2` is half the variance of that prior, so b = 1/m. By the same argument a recruitment lambda L gives 1/(L m). If the engine counted a shared deviation once, b would be 1 again.

Measured with `opal_model()` on opakapaka (sigma_R 0.52): the mean of recruitment over the curve, weighted by the engine's own reported prior:

| m | lambda | b | Prior SD / sigma_R | Mean recruitment / curve |
| --- | --- | --- | --- | --- |
| 1 | 1 | 1 | 1 | 1.000 |
| 2 | 1 | 1 | 0.707 | 0.935 |
| 2 | 1 | 0.5 | 0.707 | 1.000 |
| 4 | 1 | 1 | 0.5 | 0.904 |
| 4 | 1 | 0.25 | 0.5 | 1.000 |
| 1 | 2 | 1 | 0.707 | 0.935 |
| 1 | 2 | 0.5 | 0.707 | 1.000 |

So b = 1 puts mean recruitment 6.5% too low for pairs at sigma_R 0.52 (8.6% at 0.6). A simulation with 4 million draws confirms 1/m for integrated deviations and `1/m - s` for penalised ones, at three levels of information, when the true deviations follow the model's prior. If their true SD is sigma_R, the integrated value lies between 1/m and 1, depending on the data.

**Smallest correct wording.** Message: "Integrated or sampled deviations need 1 (1/m for one that m steps or initial ages share)", and "with those values" for "with those vectors all 1". The same bracket goes into `bias_adjust_random` and the help. The help can add that this is with a recruitment lambda of 1. Better, but optional: compare b with 1/m instead of 1 in `.opal_warn_bias_below_one()`, so that a correct 1/m is not warned about.

**Bundled models**: none shares a deviation. Checked: `io_yft_map`, `opal_baseline_map`, `opaka_quickstart_inputs()`, `opal_example_inputs()`, the configurations of opakapaka, io_yft and wcpo_bet, and the stored fits in `extdata` that carry a map (`assessment_example`, `io_yft_age_sf_fit`, `opaka_quickstart_fit`). The other `extdata` files hold no map at top level. `recruitment(deviations = "per_year")` does not run on this engine yet. Sharing now needs a user's own map or the `share` column.

## 5. Rebase

The added and removed lines of 0163d856..fdf7c1e6 and 3c0a5322..5272f824 are the same, except that the `.opal_diagnose_tolerances()` extraction is gone from this branch. dev's version has the same rules and is the one used. The other differences in `git range-diff` are context.

## 6 and 7. Texts and credit

* Help, CONFIG-SPEC, pr-draft and NEWS match the code, except S4, S5, H2 and H3.
* The two changed spec tests follow from the decisions: one expects the refusal, the other also checks which message a single short refit gives.
* Credit is complete: Methot and Taylor (2011) for the formula, SS3 (Methot and Wetzel 2013) for the ramp, and `r4ss::SS_fitbiasramp()` for the fitting step, in the code comment, both help pages and pr-draft.

## Tests at 5272f824

15 files: 502 pass, 0 fail, 0 skips. The counts match pr-draft. Full suite and R CMD check not run.

# Fix check 5: S4, S5, H2, H3 (7a2cf362)

**Verdict: clean, with 3 nits.** S4, S5, H2 and H3 are fixed.

* **H4, nit. `init = )` in the `bias_adjust_below_one` message is not clear as printed** (`R/bias-adjustment.R:747`). It looks like a complete call. Copied, it stops with "parameter_values(): `...` must be at least one of init, lower, upper, estimate or phase" (verified). Nearly every user needs 1, and the message no longer shows a call for that. Suggested: `parameter_values(cfg, "recruitment_bias_adjustment", init = 1)`, followed by "(for shared deviations, one value per step)". A vector of 75 values works (verified).
* **H5, nit. A rounded 1/3 is warned about.** With m = 3 and b = 0.3333 the check (`:737`, tolerance 1e-8) reports 75 of 75. A tolerance of 1e-3 for shared deviations would avoid it. It can stay.
* **H6, nit. pr-draft, Verification:** "Full test suite at 5272f824 (one commit before the head):" has no result yet.

**1. m is right.** 300 random maps, each with about 30% of the steps fixed, 20 groups and shuffled levels, half with `sampled = TRUE`: b = 1/m gives no warning, three values lowered by 0.01 give "3 of n", b = 1 gives none. Without a map m is 1; with every step fixed there is no warning. My reproduction (map `c(1, 1)`, b = 0.5) gives no warning in `opal_fit()` or `opal_mcmc()` (stub sampler), b = 0.4 warns in both, and b = 1 is silent, as the help says.

**2. Texts.** Both B0 figures have the right assumption: 6.2% (4,682.7 against 4,409.6) under the model's own prior, and 1.8% if the true SD is sigma_R. This holds in the help and in pr-draft. The error message and CONFIG-SPEC now give no figure. No text says "need 1" without the exception or gives 1.8% alone (searched `R/`, `man/`, `dev/`, `NEWS.md`, the bias tests and pr-draft). NEWS says "below 1" without naming the exception, which is short but true.

**Tests**: `test-bias-adjustment-shared.R` 23, `test-spec-359-messages.R` 37, `test-spec-359-refits.R` 38, no failures. Nothing else run.
