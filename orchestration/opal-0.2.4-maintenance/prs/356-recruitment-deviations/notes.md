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

## Conflicts

`git merge-tree` of the head is clean with 337-followup (05256d34), 347-setup-start-messages (c32965f4) and 350-attach-retry (f8adf92b).

## Open questions

* `tests/testthat/_test-times.csv` has no rows for the three new files. They come from the PR's `test-times` artifact.
* Should random deviations that share a map level be drawn as one value? The objective counts each one, so this is a separate change.
