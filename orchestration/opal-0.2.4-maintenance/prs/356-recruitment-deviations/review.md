# Pre-PR review: 356-recruitment-deviations (#356, #358)

Head ed97863a, base upstream/dev b69f483b. R 4.6.2, RTMB 2.0. 2026-12-22.

**Counts: 0 blocking for the PR to dev, 3 should-fix, 5 nits.** S1 stops the 0.2.4 release if the commits are cherry-picked as they are; it does not affect dev.

Pass 1 was done before the PR's tests and notes were read, except that a wide `grep` in the first step showed some test lines.

## Should-fix

### S1. On `main` the cherry-picked #358 makes `opal_check()` fail (verified)

`R/lambdas.R:139` calls `.opal_inform()`, which only dev has (`R/conditions.R`). The four commits cherry-pick onto `upstream/main` (898a3853) without a conflict, so nothing warns about it. The call is outside `opal_check()`'s `tryCatch()`, so the check stops, as does `opal_fit()` with its default `check = TRUE`, for every model with estimated initial deviations and no vector.

Cherry-picked package installed in a private library, four touched test files run against it:

```
exists(".opal_inform", asNamespace("opal"))   #> FALSE
[ FAIL 2 | WARN 0 | SKIP 0 | PASS 64 ]
Error ('test-initial-devs.R:61:5') in `.opal_inform("init_bias_adj_default", ...)`
Error ('test-spec-358-init-bias-adj.R:139:3') in `.opal_inform("init_bias_adj_default", ...)`
```

Fix: in the release-only commit, add the small condition helpers to main, or signal the classed message in place, as main does for the class of `.opal_abort()` in `R/opal-validation.R:207`. Record it in the release plan now. The #356 commit has no dev-only dependency: both simulate test files pass on main.

### S2. `rebuild_opal_object()` still redraws deviations the map fixes (verified)

`R/opal-fit.R:1014-1024` is the second place where opal builds a runtime with `x$random`, and it does not pass `fixed_deviations`. The help text and the PR text limit the problem to models "built directly with `RTMB::MakeADFun()`", and the proposed NEWS says fixed deviations keep their values. Neither holds here: this is an exported opal function that has the map.

```r
# opakapaka, rdev_y random, rdev_y[1:10] fixed by the map; x is the fitted opal_obj
set.seed(1); opal_rtmb(x)$simulate()$rdev_y[1:12]
#>  0.134 0.022 0.394 0.199 -0.169 0.308 0.216 -0.078 -0.074 0.167 -0.326 0.095   (kept)
raw  <- RTMB::MakeADFun(cmb(opal_model, inp$data), p, map = m, random = "rdev_y", silent = TRUE)
fit2 <- opal_fit(inp$data, raw, x$fit$opt)
set.seed(1); rebuild_opal_object(fit2, silent = TRUE)$simulate()$rdev_y[1:12]
#> -0.326 0.095 -0.435 0.830 0.171 -0.427 0.253 0.384 0.299 -0.159 0.786 0.203   (all redrawn)
```

Fix: set `data$fixed_deviations <- .opal_fixed_deviations(x$map, x$parameters, x$random)` there as well, with a test. Or name the function in the documented limit and in NEWS.

### S3. With a recruitment lambda other than 1, the draws do not follow the model's density, and nothing says so (verified)

`R/recruitment.R:27,29`, `R/model.R:247-249`. The objective weights the prior by `lambdas$rec` (`lambdas$init_rec`), so the density of a deviation has SD `sigma_r / sqrt(lambda)`. `simulate()` draws with `sigma_r`.

```
lambdas$rec = 0.25, sigma_r = 0.52, 300 simulations of 75 deviations
sd drawn 0.522    sd implied by the density 1.040
```

The SD is too small by a factor of 2 at lambda 0.25 and 1.41 at 0.5. At lambda 0 the density is flat and `simulate()` still draws with `sigma_r`.

`opal_osa()` already warns for random-effect models with any lambda other than 1; `simulate()` and `?opal_build` say nothing. This is an unstated approximation under the binding principle. Drawing from the untempered prior may well be the intended behaviour, so the least fix is one sentence in the "Simulation" section with the size: lambdas are not applied, for the deviations or for the observations. The project lead can decide whether it should also warn.

## Nits

* **N1. A prior in `data$priors` on a random deviation block still makes `simulate()` fail (verified).** `evaluate_priors()` passes the already drawn block to a second `dnorm()`. With `priors$rdev_y = list(type = "normal", par1 = 0, par2 = 0.3, index = ...)` the result is `A simulation can only be assigned to once!`; the same for `init_rdev_a`. It fails rather than drawing something wrong, and no bundled model has such a prior. Add it to the documented limits.
* **N2. `penalty` terms are part of the objective but not of the simulation (from the code).** The draws ignore `lp_penalty`, so a simulated low-recruitment series can be one the penalties would exclude. This is usual for simulation. The sentence for S3 can cover it.
* **N3. The message names only the engine's field.** Users of the new configuration know it as `initial_bias_adjustment`. `initial_state(deviations = )` always writes that row (as 1), so only data lists and hand-edited configurations reach the message.
* **N4. `test-reconciliation.md` is out of date after the memory cut.** It describes the tests at 4fd4e8c5. It drops the spec test "opakapaka random `rdev_y` simulates" as a duplicate of worker test A, but A now builds with `MakeADFun()`. `opal_rtmb()` on opakapaka is tested only with 15 + 5 free deviations, while the issue's acceptance asks for `random = "rdev_y"` through `opal_rtmb()`. I ran that case with all 75 free and it works, so this is a coverage note. The io_yft figures (32 s, 2 GB) are also old.
* **N5. The gradient reference in `test-spec-356` is loose.** `expect_equal(c(objective, sum(abs(gradient))), c(-1.1576, 0.000234523), tolerance = 1e-6)` is relative to the sum of both, so the gradient may change by about 0.5% unnoticed. Compare the two separately.

## Design questions

None. No new hard-coded dimension, and the tape has no new branch.

## Entry paths

| Path | #356 `simulate()` | #358 message |
| --- | --- | --- |
| `opal_obj()` + `opal_rtmb()`, unfitted | run: all free, partly fixed, all fixed, both blocks | PR tests |
| fitted `opal_obj` | run: fixed values kept | PR tests |
| `opal_from_legacy()` + `opal_setup()` | run: 6 of 75 free, the other 69 kept | same data field; not run |
| object saved with `saveRDS()` or `opal_save()` and read back, unfitted | run: works | not run |
| `opal_update()` | PR test | PR test (vector removed) |
| `rebuild_opal_object()` | **redraws fixed deviations (S2)** | does not call `opal_check()` |
| `opal_from_fit()` | not run; gives an `opal_obj`, so the first row applies | not run |
| new configuration verbs, `init_from()` | not run; same runtime builder | the verb writes the vector, so silent |
| opal_baseline | run: 3 free, others kept | no initial deviations |
| io_yft | PR test, 2 free | fixed by the map, so silent |
| wcpo_bet | not run: my direct use of the bundled data stopped earlier (`len_lower` not found, a data-preparation step I left out) | no initial deviations |
| sandbox converters | read only: `ss3-convert.R` and `mfcl-convert.R` handle `init_rdev_a` | not run |

## Caller sweep

| Changed item | Readers and writers | Verdict |
| --- | --- | --- |
| `get_recruitment_prior(fixed = )` | `R/model.R:247,249`; `opal_globals()` | not affected: default `NULL`, function already in the globals list |
| `fixed_deviations` in runtime data | `R/opal-object.R:481` (writer), `R/model.R:246` | not affected: stored objects and `opal_data` do not hold it |
| runtime builders | `opal-object.R:482` | done |
| | `opal-fit.R:1024` `rebuild_opal_object()` | **missed (S2)** |
| | `opal-phases.R:308`, `opal-mcmc.R:115` | not affected: built without random effects |
| | `example-assessment.R:47` | not affected: no random effects |
| order of the priors in `opal_model()` | `lp_rec`, `lp_init_rec` used in the objective and `REPORT()` | not affected: values identical; under `simulate()` `lp_rec` is 0 (RTMB) |
| `evaluate_priors()` | `R/model.R` | second density on a drawn block fails (N1) |
| `lambdas$rec`, `lambdas$init_rec` | `.opal_weight_likelihood()`, `.opal_osa_warn_lambdas()` | not applied in `simulate()` (S3) |
| OSA | `R/opal-residuals.R` | not affected: deviations are AD values there, not `simref`; the `fixed` branch is not reached |
| `.opal_inform()` | `R/conditions.R` | dev only (S1) |
| absent `init_bias_adj_a` | `R/dynamics.R:145`, `?get_initial_numbers` | still 0, documented |
| `opal_check()` | `opal_fit(check = TRUE)`, vignettes | the message also appears after a fit; `scope = "mcmc"` is silent, as documented |

## Is the simulated distribution the model's?

Yes with lambdas of 1. Opakapaka with CPUE only (compositions off, no priors), 35 of 75 `rdev_y` free:

* **Marginal score.** Data simulated at known parameters, model rebuilt on each data set, gradient of the marginal likelihood averaged. Expected value 0, except for `log_sigma_r`, where the fixed deviations add a constant 49.56. With 150 data sets: `log_B0` z = -1.07; `log_sigma_r` 48.66 against 49.56 (z about -1.5); `log_cpue_q` z = 0.72 and -2.16. The first set of 60 gave z = 0.03, about -2.1, 1.68 and -1.13. The values near 2 were followed up with the next check.
* **Direct check, 2000 simulations, two seeds.** Mean square of the standardised CPUE residuals about the simulated predictions 1.005 and 1.002; mean square of the standardised deviations 1.005 and 1.000; no correlation between neighbouring deviations or between deviations and residuals. Two of the 14 z values exceed 2 in size (-2.89, 2.13), neither for the same quantity in the other seed.
* **OSA.** `RTMB::oneStepPredict()` with the settings `opal_osa()` uses, on 6 simulated CPUE series of 12: 72 residuals, mean 0.02, SD 0.999, KS p = 0.84. `opal_osa()` on a fitted random-effect model gives results identical to base.
* Not covered: OSA of compositions with random effects. An `opal_osa()` run on the full opakapaka model was stopped after 11 minutes.

## Objective, gradient and fixed-effect simulation

`identical()` to base for opakapaka: fixed-effect objective, gradient, report and `simulate()`; random-effect fitted parameters, objective and gradient.

## Pass 2

**Would an existing test have caught it?** S1: yes, but only when run on main. S2, S3, N1: no.

**Mutations** (four touched files, 16 tests, all pass unmutated):

| Mutation | Tests that fail |
| --- | --- |
| priors moved back after the dynamics | 6 |
| `fixed_deviations` not passed | 1 |
| message removed | 2 |
| absent vector means 1 | 7 |
| message also when the map fixes every deviation | 1 |

**Test reconciliation.** The kept spec tests match the files (5 for #356, 6 for #358). The dropped duplicates are covered by the worker's tests, apart from N4. No skipped or weakened assertion found beyond N5.

**Notes and pr-draft.** "Objectives unchanged" and "fixed values kept" hold for `opal_rtmb()`. The pr-draft and NEWS need S2 and S3. The counts in the pr-draft should be replaced with those below. The notes' 13763 "passed" is higher than my PASS count although tests were added since; I did not find out why (my total with warnings and skips is 13803).

**Runs at ed97863a**

| Run | Result |
| --- | --- |
| full suite (`NOT_CRAN=true`, `OPAL_SOURCE_ROOT` set, installed package) | 0 failed, 13738 passed, 45 warnings, 20 skipped; 1307 tests |
| `R CMD check --no-manual --ignore-vignettes`, `_R_CHECK_FORCE_SUGGESTS_=false` | 0 errors, 0 warnings, 2 NOTEs (`.renvignore`; `head`/`tail`) |
| tests within the check | 0 failed, 13154 passed, 41 warnings, 61 skipped |
| `devtools::test()` of the touched files, fresh copy, no variables set by me | 0 failed, 76 passed, 0 skipped |

Regenerating `man/` and `NAMESPACE` with roxygen2 gives no difference.

`git merge-tree` is clean with 337-followup, 347-setup-start-messages, 350-attach-retry and 357-raw-inputs-osa-include. Not checked: Windows or macOS.

Scripts and logs: `/tmp/claude-0/s/191430816612/scratchpad/rev356/` (`scripts/c1.R` to `c6.R`, `mut.sh`, `suite.log`, `chk/check.log`).

## Fix check

2026-12-22. `git diff ed97863a..10fbe6a4` (d714be80, 10fbe6a4), against `review-triage.md`. **Clean: 0 blocking, 0 should-fix, 1 optional nit.**

| Finding | Result |
| --- | --- |
| S1 | Release only, as ruled; `release/port-notes.md` has it. The two fix commits also cherry-pick onto main without a conflict, and main still needs the `.opal_inform()` replacement. I did not run main's tests with them |
| S2 | Fixed, see below |
| S3, N1, N2 | The new "Simulation" text is correct and complete, see below |
| N3 | Fixed: the message names `initial_bias_adjustment` and a test checks it |
| N4 | `test-reconciliation.md` states the real coverage. The run it cites is mine: `opal_rtmb()` with all 75 `rdev_y` free, at ed97863a |
| N5 | Fixed, and tight enough, see below |

**S2, `rebuild_opal_object()`.**

* My reproduction (opakapaka, 10 of 75 `rdev_y` fixed): the 10 fixed values are kept and the 65 free ones are drawn. On ed97863a the fixed ones were redrawn. The stored data do not have the field.
* Objective and gradient are `identical()` to ed97863a for this fit, for the small model with and without random effects, and for the bundled `opaka_quickstart_fit.rds`, the only stored `opal_fit` in the package or its tests.
* A random-effect fit with a truly empty map rebuilds and simulates. `.opal_fixed_deviations()` accepts an empty or `NULL` map and an empty or `NULL` `random`.
* Fits altered so that `map` or `random` is `NULL`, absent or emptied are refused by the validation, with the same error on both heads. Nothing that rebuilt before now fails.
* Mutation: with the new line removed, only the new test fails (1 expectation).

**S3, N1, N2, the help text.** The SD formula and the factor of one half at lambda 0.25 are right. A prior on a random block fails for all four prior types, also with a prior lambda of 0. Observations are drawn before the `cpue`, `lf` and `wf` lambdas are applied. Regenerating `man/` and `NAMESPACE` gives no difference.

* **Optional nit:** "With `lambdas$rec` below 1" also holds above 1, where the draws are too wide. "Other than 1" would cover both.

**N5, the gradient tolerance.** 1e-4 relative is about 2.3e-8 absolute. Restarting the inner solve from perturbed points moves the gradient by at most 4e-10 relative, so there is ample room. Relative changes for a small change in the model:

| Change | Objective (tolerance 1e-6) | Gradient (tolerance 1e-4) |
| --- | --- | --- |
| first CPUE value x (1 + 1e-5) | 4e-7, missed | 2.2e-3, caught |
| `log_sigma_r` + 1e-3 | 8e-8, missed | 1.9e-4, caught |
| `log_sigma_r` + 1e-5 | 8e-10, missed | 1.9e-6, missed |

The gradient is the more sensitive of the two, and it catches changes far smaller than a real one. The noise figure is from this machine only.

**`pr-draft.md` and NEWS.** The statements about the code hold at 10fbe6a4, including the limits, the extension to `rebuild_opal_object()` and the suite and check counts at ed97863a. The 86 expectations are confirmed. I did not repeat the author's runs of `test-assessment-tools.R`, the check without tests, or the io_yft objective comparison with `dev`.

**Tests at 10fbe6a4** (installed package, `NOT_CRAN=true`): 0 failed, 0 errors, 0 skipped.

| File | Expectations |
| --- | --- |
| `test-initial-devs.R` | 17 |
| `test-simulate-random-effects.R` | 35 |
| `test-spec-356-simulate-random-effects.R` | 17 |
| `test-spec-358-init-bias-adj.R` | 17 |
| `test-opal-fit.R` (not touched, covers the changed function) | 47, 2 warnings |

The full suite and `R CMD check` were not run, as agreed. Scripts: `f1.R` and `f2.R` in the scripts folder named above.
