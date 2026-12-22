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

## Fix check 2 (Gemini)

2026-12-22. `tmp-356-gemini-fixes`, 7204ac15 on upstream/dev 0163d856, against `gemini-triage.md`. **Not clean: 0 blocking, 1 should-fix, 2 nits.** Everything else is fixed.

### Should-fix

**G1. The commands in the message can change the composition data, and so the objective, of an imported model (verified).** `R/lambdas.R:149-157`.

`rows` keeps its own row names, so `rbind(cfg$parameters, rows)` turns the row names of the whole table from integer to character. `.opal_legacy_hash_derived()` (`R/opal-legacy.R:798`) hashes the length-weight rows together with their row names. It no longer matches, so `opal_setup()` takes the compositions as changed since import and recomputes them.

io_yft imported with `opal_from_legacy()`, initial deviations free, Dirichlet-multinomial (`lf_switch = 3`), message sequence with `values` all 0, which should change nothing:

```
before                                 35078.4449
after the printed commands             35136.9041   "Parameters and compositions changed since import: ..."
same, rownames(cfg$parameters) <- NULL 35078.4449   "Parameters changed since import: ..."
only the row names changed             35136.9041
```

That is 58.5 units. `lf_n_int` differs by 25% (mean relative difference). With the multinomial (`lf_switch = 1`) the same fields change but the objective does not. The author's test uses opakapaka and does not compare the objective or the composition data.

Fix, one of:

* add `rownames(cfg$parameters) <- NULL` to the commands (checked above);
* drop row names in `.opal_legacy_hash_derived()`. That is the root cause, and any `rbind()` by a user meets it, but it is older than this PR;
* give the shorter command below, which avoids it.

Add an objective comparison on such a model to the test.

### Nits

* **G2. One case that worked now fails.** If the `data` given to the legacy `opal_fit(data, obj, opt)` are not those `obj` was built with, and the map fixes random deviations, `opal_fit_object()`, `opal_fit_report()` and `update_opal_fit()` used the caller's object on 0163d856. They now stop with `Rebuilt objective (0.75) differs from saved objective (-0.62)`. Tested with CPUE values multiplied by 1.3. Such a fit was already unusable once saved, evicted from the cache or converted with `opal_from_fit()`, and the error is clear, so I would accept it. It does break the "nothing may fail" rule as stated.
* **G3. The sequence is long; one line does the same.** See S3 below.

### S1: the runtime cache

* Gemini's reproduction gives 0.3 for the first, the fresh and the cached use.
* `opal_fit_object()`, `opal_fit_report()` and `update_opal_fit()` are the functions that read the cache. All work on such a fit. The first use pays for one rebuild; later uses are cached again. For a large random-effect model that means one more evaluation, and a second runtime in memory while the caller's is still held.
* A fit without fixed random deviations keeps the caller's object, as before.
* An object built with an extra `MakeADFun()` argument (`inner.control`) that `opal_fit()` was not told of still works. I found no failure other than G2.

### S2

Gemini's case now draws with `sigma_r[2:3]`: -0.313 and 0.367, equal to `rnorm(2) * c(0.5, 2)` with the same seed.

### S3: the sequence

Run as printed, from configurations in which it fires: opakapaka with all deviations free; opakapaka with random, shared and fixed deviations; quarterly io_yft.

* Map, random blocks, bounds and phases are identical and the parameters equal. The vector is 1 after the third command and `values` after the fourth.
* The objective equals that of the original inputs with the vector added, for the three (multinomial) models. It does not for the Dirichlet-multinomial import (G1).
* Can a user follow it? Yes: the commands are complete, and `cfg` and `values` are explained. But it is ten lines printed at the end of every fit check.
* A shorter form works on the object the user already has, then refit:

  ```r
  x <- opal_update(x, data = replace(x$data, "init_bias_adj_a", list(values)))
  ```

  Checked on a fitted small model (message gone, map and bounds identical) and on the Dirichlet-multinomial io_yft model (objective 35078.4449 with zeros). It needs no `opal_setup()` and does not meet G1. Two costs: `cfg` itself is not changed, and the object loses its setup record (`configuration$setup`), which plots and fit outputs use.

### N1, N2, N3

* `identical()` to 0163d856 for opakapaka with no random block, `rdev_y`, `init_rdev_a` and both: joint objective, joint gradient and `report()`. Fixed-effect `simulate()` and `.Random.seed` after it are identical too.
* `simulate()` has no duplicated name for any of the four, nor with `init_rdev_a` random but fixed entirely, nor without that block. `init_rdev_a` is always there once.
* `.opal_fixed_deviations()` gives `NULL` when there is none. `man/` and `NAMESPACE` regenerate without a difference.

### `opal_multistart()`

The message comes once for: three good starts; one start failing, first or second; `verbose = 2`; the #355 retry message on every start; and every start failing after the message was given. It comes zero times when every start fails before the check, or with `check = FALSE`. A `summarise` function that calls `opal_check()` itself still prints it per start, which is the user's own call.

### Bias adjustment sentence

Correct. 400 simulations of opakapaka, both blocks random, `sigma_r` = 0.6:

| `b` | recruitment / curve | initial numbers / equilibrium | formula |
| --- | --- | --- | --- |
| 0 | 1.204 (SE 0.004) | 1.191 (SE 0.006) | 1.197 |
| 1 | 1.001 (SE 0.004) | 1.003 (SE 0.005) | 1 |

### Rebase

`git range-diff` marks all seven commits up to bc545787 as unchanged (`=`). The two new commits are the only addition.

### `pr-draft.md` and NEWS

The statements about the code hold at 7204ac15, with one exception: that the commands "leave the deviations as they are" is true but incomplete until G1 is fixed. The expectation counts I could check agree. I did not repeat `test-assessment-tools.R` or the check without tests.

### Mutations

Each fix reverted fails at least one test: S1 1, S2 1, N1 1, N2 2, multistart 1, configuration commands 1.

### Tests at 7204ac15

Installed package, `NOT_CRAN=true`: 0 failed, 0 errors, 0 skipped.

| File | Expectations |
| --- | --- |
| `test-initial-devs.R` | 27 |
| `test-multistart.R` | 73 |
| `test-simulate-random-effects.R` | 48 |
| `test-spec-356-simulate-random-effects.R` | 17 |
| `test-spec-358-init-bias-adj.R` | 17 |
| `test-opal-fit.R` (not touched) | 47, 2 warnings |

The full suite was left to the coordinator. Scripts: `g1.R` to `g11.R` in the scripts folder named above.

## Fix check 3 (G1)

2026-12-22. `7204ac15..4bbf3e9a` (ac57e5b5, 4bbf3e9a). **Clean: 0 blocking, 0 should-fix, 1 nit.** G1 is fixed for every configuration imported with this version.

### 1. The reproduction

io_yft import, `lf_switch = 3`, initial deviations free, all commands run as printed, `values` all 0: 35078.4448993 before and after. `opal_setup()` now names only the parameters as changed since import.

### 2. Real changes are still found

* On io_yft, for each of the five hashes, I edited a value, added a row, removed a row and swapped two rows, with the row names reset after the last two. All 20 are found, both against a new record and against one written by 0163d856. Changing row names alone is not a change for a new record.
* Wider comparison: four imports (io_yft, opakapaka, wcpo_bet, opal_baseline). In each of the twelve configuration and data tables that has rows, I edited every column in up to 40 rows, and removed, added and reversed rows. That gives 42045 comparisons of the hash with and without row names. No edit, removal or reordering was found only with row names. The cases found only with row names are all added rows outside the rows that the entry hashes, where `rbind()` renamed the rows that it does.
* Accepting either hash hides nothing. Both cover the same tables, columns and row order; the older one also covers row names, so a match with it is the stricter one. No changed entry was accepted in the 42045 comparisons.

### 3. Records written by 0163d856

The four imports were saved with 0163d856 and opened here. `opal_setup()` reports nothing recomputed, and its inputs are `identical()` to those 0163d856 gave.

### 4. Texts

* CONFIG-SPEC 8.3: the half-integer exception is right. I get 15 of 1114 sample sizes and 15 of 43446 cells of `lf_obs_ints` differing, by at most 1. This also corrects my G1 text: the 25% there was the mean relative difference of the samples that differ, not of all samples.
* `main` has no `opal_from_legacy()`, so "no release has the import" and the missing NEWS entry are right.
* The `pr-draft.md` paragraph on row names and its G2 sentence are right, apart from the nit.

**Nit, G4: an old record still has G1 (verified).** `dev/CONFIG-SPEC.md:2302-2304`, `R/opal-legacy.R:786-790`, and "Hashes that earlier `dev` versions recorded still match" in `pr-draft.md`. An old hash matches only while the row names are unchanged too. The same io_yft configuration, saved by 0163d856, gives 35136.9041 after the printed commands, with the message that parameters and compositions were recomputed. The record does not say which row names it had, so I see no simple repair. It affects only configurations saved by `dev` versions, and importing again avoids it. Suggested: add "while the row names are unchanged" to the two texts.

Not repeated: the test files listed as already run, the full suite and the check. Scripts: `h0.R`, `h1.R`, `h2.R` in the scripts folder named above.
