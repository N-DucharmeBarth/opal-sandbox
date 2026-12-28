# Answers to "With the 0.2.4 orchestrator" in OPEN-ITEMS.md (for the hand-over message)

* #338 on `main`: in the release (three points of PR 346, by hand). Refusing a stored fit with `-Inf` catch waits for 0.3.0; 0.2.4 warns.
* `opal_check()` on b: says 1, or 1/m for a deviation that m steps or ages share. In the release, and on `dev` with `main-into-dev-0.2.4`.
* `_test-times.csv`: `main` does not have this file, so not in the release. 28 rows (370, 372, 374 and other missing files) in `main-into-dev-0.2.4`.
* Penalty for infeasible catch in the help of `opal_profile()` and `opal_mcmc()`: in the release, text only (4a63d2f2); on `dev` with `main-into-dev-0.2.4`.
* `simulate()` cutting fractions of multinomial sample sizes: a sentence in `?opal_build`, in the release; on `dev` with `main-into-dev-0.2.4`. No change of the draws in 0.2.x; the new engine rounds (#300).
