# Profiles, grid and MCMC as one pull request: notes

The three were built and reviewed apart (`../301-starts-profile/`, `../301-grid/`, `../301-mcmc/`, each with notes, reviews and rulings) and are merged on `tmp-301-mcmc`.

## Gemini's reviews of the three (rulings at the end of each `triage.md`)

All rulings are done, each with a test, but one part:

* **MCMC 9, second half, not followed.** It proposes `labels$position` in `.opal_tempered_terms()`. That column numbers the estimates, `priors$position` the elements of the vector. With a fixed or shared deviation the warning would name another year. A test has that case now.

Choices made where the ruling left room, all *(proposed)*:

| Point | Choice |
|---|---|
| MCMC 4 | `cores` without a value: `chains`, at most 4, as many as before |
| MCMC 5 | New error `mcmc_laplace_effects`, both engines. With the default metric a model without random effects ran before as if `laplace` were `FALSE`; it stops now |
| MCMC design 1 | Within 1% of the two tolerances of the check |
| Profile B1 | A value given as the printed bound appears in the results as the bound itself, for example 350.123456 for 350.12 |
| Grid 3, 12 | In the key no control is the default control, and `verbose` is left out. Nothing else in the keys changes |
| Grid 4 | Checked before the first scenario on the new engine only; on 0.2.0's a wrong argument is still the error of each row |

New files of tests, to stay below 60 s each: `test-profile-points-v7.R`, `test-mcmc-laplace-v7.R`, `helper-profile-v7.R`.

## The rename (4baf5353) merged

One conflict, in a test. The migration of former names now covers a fixed list of elements, and that branch did not know `pinned`: a stored point kept `rdev_y` there and read as another model. Its engine names are renamed too, its labels not (`.opal_obj_migrate()`).

**Verified at 7fedaf73:** whole suite 215 files, 55,104 passed, 0 failed, 42 skipped; extended tests of ten files 3,367 passed, 0 failed; `R CMD check` without vignettes and tests: the same 2 notes. Later commits only add a test and move two; those files were run again.
**Mistakes on purpose on the last fixes:** 20, all noticed, one after an addition (the results of a profile show the bound that is held).

## Last points of the two reviewers (f45de1b1, the head of the pull request)

* The warning of a failed check of draws names the chains' reasons (`.opal_mcmc_failed_text()`), on both engines.
* `start` in `fit_args`: error `grid_start` when it is for no scenario, a message when it is not for all, before the first fit.
* An object with former names in a grid or in `opal_compare()` is named by its member (`.opal_name_member()`).
* Draft: the list for today's engine completed from review A's table.
* Not done, review B's nits 4 and 5: nothing says that checkpoints of another version of the engine's code were passed over (the draft does), and the warning on penalised deviations still advises `opal_bias_adjust()`, which waits for #361.

**Verified at f45de1b1:** the 56 files that can be affected, 6,390 passed, 0 failed; `R CMD check` without vignettes and tests: the same 2 notes. The last whole suite and the extended tests are those of 7fedaf73.

## CI of pull 441: parallel chains without the package future (branch `tmp-301-c-fixes`, from f45de1b1)

**Cause.** StanEstimators starts parallel chains with callr and future, which it only suggests. opal had neither future in `DESCRIPTION` nor in `renv.lock`, so CI does not have it. SparseNUTS hides the text of StanEstimators ("you must install the `callr` and `future` packages"). So every `opal_mcmc()` with `cores` above 1 failed there, the default call too, on both engines. Hiding future here gives the same failures on the same lines (33, 34, 36, for both runs).
**Why it was not seen.** The sandbox's R environment installs future for its own scripts. `R CMD check` was run here without tests.
**A false trail.** "User-specified initialization failed", twice before the failure in the log, is from the file before, `test-mcmc-laplace-v7.R`, which makes a bound on one side fail on purpose, once for each engine.

* Error `mcmc_parallel_packages` before sampling, both engines: names the package, the command, and `cores = 1`.
* future in Suggests and, with globals, listenv and parallelly, in `renv.lock` *(proposed)*. In Imports it would come with opal, for 4 more packages that only parallel chains need.
* `mcmc_chains_failed` says what went wrong in the process: the first error of the density there, or that it is not finite at the start, or what the process wrote before it ended.

**Copilot's four comments on 441**

| | |
|---|---|
| Outputs of a model with random effects only have no SEs | True, fixed: SEs from the covariance of the random effects, tested against the model by hand |
| A printed bound that is rounded inwards (350.13 for 350.126) is not the bound | As it is. 350.13 is an allowed value, so it is held and shown as given. The specification said it less exactly; corrected, with a test |
| A later member that cannot be read ends `opal_grid_mcmc()` | True, fixed: a warning with its name, the earlier draws are kept |
| A member whose sampler failed counts as sampled | True, fixed. It only decided whether a later error stops |

**The reviewer's check of 681d39b7** (`../301-mcmc/review.md`, 49e5992): nothing blocking. Done after it:

* T1: a test for each of the five breaks that no test noticed. Made again on purpose, all five fail a test now. The one on the gradient needed a second commit: RTMB keeps one function behind the density and its gradient, so the test first broke both.
* N1: every reason is cut at 300 characters. N2: "It gave no reason." when a process ends without a word.
* N3, for `OPEN-ITEMS.md`, older, both engines, any `cores`: when the density fails from some point inside a chain on, `opal_mcmc()` stops with "Stored MCMC samples must be a finite numeric iteration-chain-variable array", without the cause.

**Verified at the head of `tmp-301-c-fixes`:** all files on MCMC of the new engine, none failed; `R CMD check` without vignettes and tests: the same 2 notes. The 56 affected files were run at 681d39b7 (6,420 passed, 0 failed, 6 skipped).
**Imports in place of Suggests:** one commit on top, local only. The error `mcmc_parallel_packages`, its row and its test go; `R CMD check` with the processes test: the same 2 notes, 35 passed. If it is chosen, the section on the failed check, the line in the list for 0.2.0 and the last NEWS entry of the draft change.

**CI at c2c22bf1:** the lockfile restores and the chains in processes run; one test failed on all legs, "parallel chains need the opal that is loaded". It empties the libraries down to `.Library`. In CI the packages are not in there, in the sandbox they are, so only in CI the new check of the packages came first.

* `opal_mcmc()` checks the loaded opal first, then the packages (45db912d).
* Behind it: the test went on with the emptied libraries, where testthat did not find waldo. It gives them back now (0d78cec3).
* Reproduced here with a site profile (`R_PROFILE`) that sets `.Library` to links to the base and recommended packages only, the others in a second library. Both faults show there.

**Verified in that layout:** whole suite with the code of 45db912d, 215 files, 55,174 passed, 42 skipped, 1 error, the one of 0d78cec3; that file at 0d78cec3: 48 passed. No other test leans on `.Library`. With the Imports commit on top: the 8 files on MCMC, grid and gate pass.
