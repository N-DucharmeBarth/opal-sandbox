# PR A notes (#356, #358)

* Base: upstream/dev b69f483b. Head: ed97863a. Four commits: 120033aa (#356), e06565e6 (#358), and the spec tests 37c3c047 (#356) and ed97863a (#358).
* No objective changes.

## #356

* `opal_model()` evaluates the two recruitment priors straight after `sigma_r`, before `get_initial_numbers()` and `do_dynamics()`.
* RTMB's `simulate()` ignores the map: with `rdev_y` random and some deviations fixed by the map, it drew new values for the fixed ones. This is fixed. `.opal_obj_make_runtime()` passes the fixed deviations (`.opal_fixed_deviations()`, index and value) as `fixed_deviations` in the runtime's data. `get_recruitment_prior()` has a new optional argument `fixed`. It is used only when `rdev` is RTMB's `simref` class, so only inside `simulate()`. The tape has no new branch and the stored object is unchanged.
* Known limits, both in the help page of `opal_build()`:
  * random deviations that share a map level are drawn separately, not as one value;
  * models built directly with `RTMB::MakeADFun(cmb(opal_model, data))` do not pass the fixed deviations, so those are redrawn there.
* Under `simulate()` RTMB reports the density of a drawn vector as 0, so `lp_rec` is 0 there.

Compared with b69f483b (same seed):

| check | result |
| --- | --- |
| opakapaka: fixed-effect `simulate()`, objective, gradient | identical |
| opakapaka, `rdev_y` random: Laplace and joint objective at the start | identical |
| opakapaka, `rdev_y` random: fitted objective | 1878.66766611709 on both |
| io_yft: fixed-effect `simulate()` and objective | identical |
| `simulate()` with `rdev_y`, `init_rdev_a` or both random (opakapaka) | errors on base, runs now |
| `simulate()` of the fitted random-effect opakapaka model, with and without `par` | errors on base, runs now |
| `simulate()` with io_yft `rdev_y` random (256 deviations, sd 0.573, sigma_R 0.6; built directly with `MakeADFun`) | errors on base, runs now |

`opal_rtmb()` on io_yft with random `rdev_y` was killed for lack of memory, on base and on this branch, while other jobs were running. That is why it was checked with a direct build.

The optional self-test was not added: one random-effect opakapaka fit took about 50 s.

## #358

* The default stays 0 (`design-accepted.md`). `opal_check()` (fit scope) gives a message of class `opal_init_bias_adj_default` when initial deviations are estimated and the vector is absent. It says nothing when the vector is there, when the map fixes every deviation, or when there are none. `passes` and the metrics are unchanged.
* The dropped default change and its findings are in `notes-358.md` (branch `tmp-358-default`).

## Verification

* New tests: `test-simulate-random-effects.R` (27 expectations) and one test in `test-initial-devs.R` (16 in the file), plus the spec tests (`test-reconciliation.md`). On the base code all three simulation tests error, and 4 expectations of the #358 test fail. Without the fixed-deviation data, 5 expectations of the map test fail.
* Full suite: 13763 passed, 0 failed, 0 errors, 21 skipped (the existing extended, benchmark, self-test and installed-package tests), 41 warnings.
* `R CMD check --no-manual --ignore-vignettes` with tests: tests and examples OK, 1 WARNING, 2 NOTEs. The warning was mine: `sigma_r` had lost its `@param` line in `get_recruitment_prior()`.
* The suite and that check ran on 691e04c4. 4fd4e8c5 differs from it only by that `@param` line in `R/recruitment.R` and its Rd file. On 4fd4e8c5: check without tests gives 0 errors, 0 warnings, 2 NOTEs (the base has the same 2: `.renvignore`, `head`/`tail`); the touched test files, `test-recruitment.R` and `test-golden-opaka.R` pass (154 expectations).

* After that only tests and a sentence in `?opal_build` changed. The full suite and the check were not run again on ed97863a. The four touched test files pass there: 27, 16, 16 and 17 expectations.

## Test memory

| file | peak before | peak after | time before | time after |
| --- | --- | --- | --- | --- |
| `test-simulate-random-effects.R` | 5.1 GB (orchestrator's figure) | 1.09 GB | 77 s (in the full suite) | 14.5 s |
| `test-spec-356-simulate-random-effects.R` | 1.91 GB | 1.06 GB | 39 s | 36 s |

* Peaks are the process maximum (VmHWM), one file per process; loading the package takes 0.4 GB.
* The cost is the tape of the random-effect Hessian in the start check of `opal_rtmb()`: about 16 MB per free deviation for opakapaka, 0.1 GB for io_yft.
* Opakapaka with every deviation free is now built directly with `MakeADFun()`, which does not tape it. The `opal_rtmb()` path is tested with 15 `rdev_y` and 5 `init_rdev_a` free. That test now also covers a partly fixed `init_rdev_a`.
* The io_yft spec test has 2 free deviations instead of 8 (changed in the spec commit).

## Review fixes (`tmp-356-review-fixes`, 10fbe6a4, on ed97863a)

* Two commits: d714be80 (#356), 10fbe6a4 (#358). The PR branch has not moved.
* S2: `rebuild_opal_object()` passes `fixed_deviations`. The new test fails without it. The stored data has no new field, the joint objective and gradient are identical to the original object's, and the marginal ones are equal within 1e-12 and 1e-8.
* S3, N1, N2: limits added to "Simulation" in `?opal_build`. No behaviour change.
* N3: the message also names `initial_bias_adjustment` (`dev/CONFIG-SPEC.md`, lines 1094 and 2194).
* N4: one opakapaka model with all 75 `rdev_y` free through `opal_rtmb()` peaks at 1.97 GB, so it was left out of the tests.
* N5: objective and gradient are compared separately. The gradient tolerance is 1e-4 relative (2e-8 absolute), because the value is near zero and depends on the inner solve.
* Touched files: 35, 17, 17 and 17 expectations pass; `test-opal-fit.R` (47, 2 warnings) and `test-assessment-tools.R` (76) pass. Check without tests: 0 errors, 0 warnings, 2 NOTEs. `git merge-tree` is clean with the four open branches.

## Gemini fixes (`tmp-356-gemini-fixes`, 7204ac15, on dev 0163d856)

* Two commits on the rebased branch: ba35b5c7 (#356), 7204ac15 (#358). The PR branch has not moved.
* All findings reproduced: S1 (first deviation -0.376 from the caller's object, 0.3 rebuilt), S2 (SDs 0.1 and 0.5 used instead of 0.5 and 2), S3 (`parameter_values()` errors), N1, N2, and three messages from three starts. Each new test failed before its fix.
* S3: `initial_state(deviations = TRUE)` is used only as the source of the `initial_bias_adjustment` rows, which are bound to `cfg$parameters`. Map (with shared levels), random blocks, bounds and phases are identical afterwards; `par_sel` moves by 2e-16 because the edited configuration is converted again. The commands are given only when the object was built from a configuration.
* N1: whether the block is simulated is recorded before the prior, which fills it.
* `opal_multistart()`: a handler of its own collects the message; it is given after the last start, and not at all with `check = FALSE`.
* Question 2: `dev/CONFIG-SPEC.md` has no gap list. "gap U5" etc. refer to a separate review; section 10 is "Open questions" and section 9 the setup messages. Left alone.
* Question 4: factor checked by simulation with `get_recruitment()` and `get_initial_numbers()` at b = 0, 0.4 and 1.
* `git merge-tree` is clean with 347-setup-start-messages (ad91297e), 357-raw-inputs-osa-include and the local tmp-357-gemini-fixes (both a4654576), 359-bias-adjustment (c6fe6d5f).

## Fix check 2 (`tmp-356-gemini-fixes`, ac57e5b5)

* G1: the five import hashes leave out row names; hashes with row names (0.2.3) still match. CONFIG-SPEC 8.3 says so.
* Why recomputed compositions differ (not fixed): `lf_n_int` is `floor(lf_n + 0.5)`. The import stores `count = obs * n * var_adjust`; summing and dividing again moves `n` by about 1e-15, so an effective n that is a half-integer can round the other way. In io_yft 15 of 1114 samples differ, all with n = 4.5 (4 becomes 5; the "25 %" is the mean over the samples that differ). It is the exception in CONFIG-SPEC 8.5. It does not come from switching `lf_switch` by hand: the stored `lf_n_int` agrees with the stored `lf_n`, and data prepared by `prep_lf_data()` as Dirichlet-multinomial differ too. CONFIG-SPEC 8.3's "the recomputed inputs are the same model" is therefore not true for the Dirichlet-multinomial. Reproduction with whole-number counts (3 fish, variance adjustment 1.2, n = 2.5: 80 or 82 of 82 samples differ):

```r
suppressMessages(devtools::load_all("/home/user/opal-a", quiet=TRUE)); Q<-function(e) suppressWarnings(suppressMessages(e))
# whole-number counts, opakapaka, half-integer effective n, many var_adjust
i<-opaka_quickstart_inputs(); d<-i$data; set.seed(1); r<-c()
f<-d$lf_fishery; for(target in c(4.5,13.5,2.5)) for(a in c(10/9,10/3,1/0.9,1/0.7,1/0.3,2,1.2)){ N<-round(target*a); adj<-N/target
 cnt<-t(rmultinom(length(f),N,rep(1,d$n_len))); storage.mode(cnt)<-"double"; colnames(cnt)<-as.character(d$len_lower)
 w<-data.frame(fishery=f,year=d$lf_year,month=1L,ts=d$lf_year,cnt,check.names=FALSE)
 p<-Q(prep_lf_data(d,w,lf_switch="dirichlet_multinomial",lf_minbin=d$lf_minbin,lf_maxbin=d$lf_maxbin,lf_var_adjust=rep(adj,d$n_fishery),lf_addtocomp=d$lf_addtocomp))
 c<-Q(opal_from_legacy(p,list(first_year=1949,dt=1),i$parameters,i$map)); cc<-c$data$compositions$count; c$legacy<-NULL; b<-Q(.opal_adapter(c))$data
 cat(sprintf("N %d adj %.4f n %.17g differ %d of %d; imported counts whole: %s\n",N,adj,p$lf_n[1],sum(b$lf_n_int!=p$lf_n_int),length(f),all(cc==round(cc))))}
```

## Conflicts

`git merge-tree` of the head is clean with 337-followup (05256d34), 347-setup-start-messages (c32965f4) and 350-attach-retry (f8adf92b).

## Open questions

* `tests/testthat/_test-times.csv` has no rows for the three new files. They come from the PR's `test-times` artifact.
* Should random deviations that share a map level be drawn as one value? The objective counts each one, so this is a separate change.
