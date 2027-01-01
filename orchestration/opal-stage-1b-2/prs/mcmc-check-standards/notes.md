# The MCMC check in line with good practice: notes

Branch `tmp-mcmc-check-standards` on the fork, from 0d78cec3 (pull request 441). Design agreed with the orchestrator before building (six points, all in the draft).

* **Code:** new file `R/opal-mcmc-check.R` (limits, quantities, texts, summary). `.opal_check_draws()` gives `biology` and `quantities` from one pass: the diagnosis of a draw also returns what it judged, `pass`.
* **Reference:** Monnahan, C.C. 2024. Fisheries Research 275: 107024, doi 10.1016/j.fishres.2024.107024 (found at Crossref).
* **Texts:** an effective sample size is rounded down and R-hat up, so that a warning never says "400, below 400".
* **An infinite value has a rank,** so the posterior package gives it a finite R-hat. The check sets the numbers of such a series to NA, which fails.
* **The posterior package warns "The ESS has been capped"** for a few draws that alternate. Seen in one test with very few draws; left as it is.
* **The two engines** give the same numbers for the same draws but for rounding: R-hat folds the draws at their median, and the two in the middle are equally far from it. The test allows 2e-3.
* **Other uses of `min_ess`:** `opal_mcmc()`, `opal_attach_mcmc()` and `opal_grid_mcmc()` through `check_args`; `opal_bias_adjust()` only validates it, since it checks fits. `vignettes/assessment-tools.qmd` checks the bundled draws and prints the summary: it shows the new lines. It was not rendered here.

**Verified at the head:** whole suite in CI's library layout, 216 files, 55,274 passed, 0 failed, 42 skipped; `R CMD check` without vignettes and tests: the 2 known notes. Cost measured with 4 x 1000 made-up draws close to the start: table in the draft as text.
**Not done:** a real posterior of a large model with the new limits. It is not known how many iterations IO yellowfin needs to reach 400 for every series.
