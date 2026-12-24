# Review of #340 part A (05fe0e9b)' in s and '## Checked and clean' in s: t=s
b=t[t.index('# Review of #340 part A'):]
b=b[:b.index('

## Rulings (orchestrator, 2026-12-24)

* 1: fix. For every fit the full parameter vector with the deviations, the bias factors, sigma_R and the standard errors; the Hessian where it stays small (the cache may grow to about 1 MB). For the MCMC runs also the posterior covariance or the draws of all parameters, thinned, if the size allows; else say where they are kept for good, not on a `tmp-` branch.
* 2 to 10: fix. 4: same step for all terminal values; if MSY follows `opal_msy()`, name the step. 5: corrected values. 6: hold b at the stored values, and check the claim. 7: add SDs and quantiles with their Monte Carlo errors.
* The test: add one stored `opal_msy()` value.
* Nits: all, unless one needs a new fit; then say so.
* No new long runs. Then the same reviewer checks the changes.
