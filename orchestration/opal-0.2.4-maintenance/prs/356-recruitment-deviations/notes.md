# PR A notes (#356, #358)

* Base: upstream/dev b69f483b. Head: 4fd4e8c5. Two commits: e1bfe9d8 (#356), 4fd4e8c5 (#358).
* No objective changes.

## #356

* `opal_model()` evaluates the two recruitment priors straight after `sigma_r`, before `get_initial_numbers()` and `do_dynamics()`.
* RTMB's `simulate()` ignores the map: with `rdev_y` random and some deviations fixed by the map, it drew new values for the fixed ones. This is fixed. `.opal_obj_make_runtime()` passes the fixed deviations (`.opal_fixed_deviations()`, index and value) as `fixed_deviations` in the runtime's data. `get_recruitment_prior()` has a new optional argument `fixed`. It is used only when `rdev` is RTMB's `simref` class, so only inside `simulate()`. The tape has no new branch and the stored object is unchanged.
* Known limits, the first in the help page of `opal_build()`:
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

* New tests: `test-simulate-random-effects.R` (24 expectations) and one test in `test-initial-devs.R` (16 in the file). On the base code both simulation tests that need the reordering error, and 4 expectations of the #358 test fail. Without the fixed-deviation data, 3 expectations of the map test fail.
* Full suite: 13763 passed, 0 failed, 0 errors, 21 skipped (the existing extended, benchmark, self-test and installed-package tests), 41 warnings.
* `R CMD check --no-manual --ignore-vignettes` with tests: tests and examples OK, 1 WARNING, 2 NOTEs. The warning was mine: `sigma_r` had lost its `@param` line in `get_recruitment_prior()`.
* The suite and that check ran on 691e04c4. The head differs from it only by that `@param` line in `R/recruitment.R` and its Rd file. On the head: check without tests gives 0 errors, 0 warnings, 2 NOTEs (the base has the same 2: `.renvignore`, `head`/`tail`); the touched test files, `test-recruitment.R` and `test-golden-opaka.R` pass (154 expectations).

## Conflicts

`git merge-tree` of the head is clean with 337-followup (76106542), 347-setup-start-messages (c32965f4) and 350-attach-retry (f8adf92b).

## Open questions

* `tests/testthat/_test-times.csv` has no row for the new file. It comes from the PR's `test-times` artifact.
* Should random deviations that share a map level be drawn as one value? The objective counts each one, so this is a separate change.
