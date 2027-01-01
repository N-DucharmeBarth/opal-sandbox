# The MCMC check in line with good practice: notes

Branch `tmp-mcmc-check-standards` on the fork, from 0d78cec3 (pull request 441). Design agreed with the orchestrator before building (six points, all in the draft).

* **Code:** new file `R/opal-mcmc-check.R` (limits, quantities, texts, summary). `.opal_check_draws()` gives `biology` and `quantities` from one pass: the diagnosis of a draw also returns what it judged, `pass`.
* **Reference:** Monnahan, C.C. 2024. Fisheries Research 275: 107024, doi 10.1016/j.fishres.2024.107024 (found at Crossref).
* **Texts:** an effective sample size is rounded down and R-hat up, so that a warning never says "400, below 400".
* **An infinite value has a rank,** so the posterior package gives it a finite R-hat. The check sets the numbers of such a series to NA, which fails.
* **The posterior package warns "The ESS has been capped"** for a few draws that alternate. Seen in one test with very few draws; left as it is.
* **The two engines** give the same numbers for the same draws but for rounding: R-hat folds the draws at their median, and the two in the middle are equally far from it. The test allows 2e-3.
* **Other uses of `min_ess`:** `opal_mcmc()`, `opal_attach_mcmc()` and `opal_grid_mcmc()` through `check_args`; `opal_bias_adjust()` only validates it, since it checks fits. `vignettes/assessment-tools.qmd` checks the bundled draws and prints the summary: it shows the new lines. It was not rendered here.

**Review** (`review.md`, c8b0b96 on `claude/opal-301-c3-review-a`) and the rulings on it, all done:

* F1: `.opal_draws_pass()` decides from the stored numbers whether the earlier draws pass the limits of the new run. Without quantities in them, or with other tolerances of biology, the draws are judged again. New warning `mcmc_draws_chosen` *(proposed)*, a second one after that of the check, also for an unchecked run.
* Q1: the sentence in DESIGN.md has the exception for the value of a parameter at its bound.
* T1, N1, N2: done.
* Monnahan (2024): the orchestrator has read the paper. It asks for what the help cites it for; section 2.4.3 has the three numbers to report.

**Verified:** whole suite in CI's library layout at 01415177, 217 files, 55,309 passed, 42 skipped, 2 failed: both expected "1 iterations", corrected in the next commit, which changes tests only; the two files of that commit pass. `R CMD check` without vignettes and tests: the 2 known notes. Cost measured with 4 x 1000 made-up draws close to the start, at 0a705ffd.
**Not done:** a real posterior of a large model with the new limits. It is not known how many iterations IO yellowfin needs to reach 400 for every series.

## Gemini's review (`gemini-review.md`, `triage.md`) and usability finding 15

All done as ruled. N2 is as it was.

* **B2, which cases give no R-hat** (posterior 1.8.1, tried): fewer than 4 iterations; chains that do not move, two at two different values, also four chains two at two; and chains that all move once, at the middle, since R-hat compares halves. With one chain at one value and three at another it is infinite. The first case is called too few iterations, the others get an infinite R-hat and "the chains stand at different values". With 4 or 5 iterations there is an R-hat and no effective sample size: too few iterations as well.
* **S1:** when the earlier draws were checked again and fail, the warning has the reasons of that check.
* **Question 1:** `opal_grid_draws()` stops with the call to run *(proposed: `grid_draws_check`)*. Checking inside costs 17 s for each Opakapaka model with 2,000 draws on the new engine and 71 s on 0.2.0's, so 68 s and 4.7 min for a grid of four, at every call, and the result would be lost.
* A grid whose members were checked with an explicit, smaller `min_ess` by this version is accepted.
* **Merged:** `dev` 09672bb7 and `301-followups` 91d7a850; one conflict, two rows of CONFIG-SPEC.

## Settings without effect (found by the article's worker)

* SparseNUTS 1.0.2 has `...` and never reads it, and of `control` it reads six elements. A test compares that list with the code of SparseNUTS, so that an update of the package is noticed.
* **The bundled `assessment_example.rds` was made with the default `adapt_delta` of 0.8,** although its script and the article assessment-tools gave 0.95. Both calls leave it out now, so that they are the call that made the stored draws. Writing it as `control = list(adapt_delta = 0.95)` would give other draws than the stored ones.
* `iter` still works, with SparseNUTS's own warning that it is deprecated.

**Verified at ebfb6da6:** whole suite in CI's library layout, 222 files, 56,079 passed, 0 failed, 42 skipped; `R CMD check` without vignettes and tests: the 2 known notes.

## The reviewer's second check (ebfb6da6), head 146b3512

* G1: `opal_grid_draws()` looks at all members for missing or failed checks first, so the call in its error runs. Not done: `grid$summary$mcmc_passes` keeps its value when the members are checked again with `lapply()`; nothing in opal reads it.
* T2, N3, N4, N5: done. N6, own commit: error `opal_check_failed` *(proposed)* with `object`, also for fits; the message speaks of it only for draws, because the message of a fit appears in the tables of grids and starts. `opal_grid_mcmc()` keeps such draws when an earlier member was sampled. Tried in an interactive session of R. A script that runs without `tryCatch()` still ends without them.

**Verified at 146b3512:** 15 files that can be affected, none failed. The whole suite and `R CMD check` are those of ebfb6da6.
