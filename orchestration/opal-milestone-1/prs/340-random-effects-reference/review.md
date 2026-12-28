# Review of #340 part A (05fe0e9b)

**Verdict:** The fits look sound, and every number I could recompute matches the cache. One finding is blocking for the PR's purpose: most of the reference points that part B needs are not in the repository. Two results are also misreported: the sign of the Laplace bias, and the date of B/B_MSY.

Short names below: "article" is `dev/vignettes/io-yft-random-effects.qmd`, "script" is `data-raw/generate-io-yft-random-effects-reference.R`, "cache" is `dev/vignettes/io-yft-random-effects-cache.rds`.

## Blocking

**1. The table's first rows cannot be used: "objective at the reference parameters", but the parameters are not stored (article:451-453).**
- *Verified:*
  - The cache holds no parameter vector for `pen`, `pen-at-estimate` or `laplace-fixed`. It also lacks the 256 bias factors b of the penalised fits; only `mean_b` is there.
  - Only `laplace-estimated` is complete: `par` and `mode` in `tests/testthat/_reference/io-yft-random-effects.rds`. The article does not say so.
- The brief says the 0.2.0 engine goes with #309 and this is the only chance. The rest sits on a `tmp-` branch, according to the notes.
- *Fix:*
  - Add to the cache, for each fit, the full parameter vector (deviations included), b, sigma_R and the Hessian or SEs. The vectors are a few kB each.
  - Name their location in the table.

## Should-fix

**2. The Laplace bias has the wrong sign (script, `consistency` in stage `cache`: `bias_se = as.numeric(V %*% m) / …`; article:312-318; notes).**
- The gradient is that of the negative log likelihood, so bias ≈ −H⁻¹·mean(gradient).
- *Verified:* TMB's own `summary.checkConsistency` uses `bias <- -iH %*% mu`.
- The values should read −0.01 (log B0), −0.08 (log sigma_R) and −0.22 (par_sel.45). Sizes and Monte Carlo errors stay the same.
- *Fix:* add the minus sign and rebuild that part of the cache.

**3. "Passes `checkConsistency()` (p = 0.27)" is not what that function reports (article:305-310; PR text).**
- The script computes its own Hotelling F test, after removing the prior's gradient. That is the better choice for n = 120 and 55 parameters, but the article does not mention it.
- *Verified:* I turned the stored p-values back into T² (117.8 and 120.8). TMB's chi-square rule then gives p ≈ 2e-6 (Laplace) and 8e-7 (joint). Anyone who runs `summary()` will see an apparent failure.
- The joint test is also weak. My calculation, assuming the gradient covariance equals the information: a bias of 0.5 SE in one direction is found 52% of the time, and 0.3 SE 17%.
- *Fix:*
  - Say that an F test is used, and why.
  - Replace "passes" with "no bias detected".
  - Lead with the per-parameter limits (Monte Carlo error about 0.09 SE for log B0 and log sigma_R), which are the stronger evidence.

**4. "Terminal B/B_MSY" is one quarter later than the other terminal values (script, `quantities_at()`: `spawning_biomass_y[n + 1L]`; caption article:142; notes).**
- The caption says all terminal values are at the start of the last quarter (step 256). B/B_MSY uses step 257, as `opal_msy()` does.
- *Verified* for `pen`: 1.233/1.159 = 1.064 at step 256; the table shows 1.139, which is step 257.
- *Fix:* state the step in the caption and in the part B table, or use step 256.

**5. Uncorrected Laplace B/B_MSY is plotted beside MCMC and looks like a real difference (article:115-131, fig-main, 269).**
- *Verified:* the correction is already in the cache. Corrected biomass at step 257 over B_MSY gives:

| sigma_R | shown | corrected | MCMC | gap shown (SD) | gap corrected (SD) |
|---|---|---|---|---|---|
| 0.6 | 1.053 | 1.148 | 1.133 | 0.61 | 0.12 |
| estimated | 1.121 | 1.196 | 1.171 | 0.41 | 0.21 |

- *Fix:* show the corrected values. B_MSY depends on the fixed effects only (checked, see below).
- Also say that the SE beside a corrected value is that of the uncorrected one (`bias.correct.control = list(sd = FALSE)`).

**6. Tolerance for the penalised refits (article:454-456).**
- B0 is to agree within 1e-4 (relative). `opal_bias_adjust()` stops when b changes by less than 1e-3.
- *Suspected, not run:* from the two `pen` fits, log B0 moves about 0.16 per unit of mean b. A b that is off by 1e-3 everywhere would therefore shift B0 by about 1.6e-4, so a correct engine could fail.
- *Fix:* compare with b held at the stored values (needs finding 1), or widen this row.

**7. The MCMC rows compare means only (article:460-465).**
- A new engine with the wrong posterior spread would pass.
- The mean tolerances are reasonable: 0.07-0.11 posterior SD for most, 0.20-0.25 for U_MSY and sigma_R.
- *Fix:*
  - Add SDs or the 2.5% and 97.5% quantiles, with their Monte Carlo errors.
  - Say that the limit must use the new run's own MCSE if its length or metric differs.

**8. The metric recommendation goes further than its evidence (article:400-418).**
- "The stan metric needs no fit": *verified* in the script that the stan run started from points drawn around a fitted optimum with the Hessian's covariance (`nuts_starts()`). A start without a fit was not tested. Say so.
- "Bulk ESS above 400 for every parameter" is true (816), but the smallest tail ESS is 289, below the article's own limit of 400.
- The caveat about one run each is good. It should also cover the unequal warm-ups (500 and 150).

**9. The PR text leaves out the divergences of the two references.**
- They are 20 of 6000 (0.3%) and 31 of 4000 (0.8%). The article's table has them.
- Neither text gives the selectivity R-hat, up to 1.030 with sigma_R estimated (9 parameters above 1.01).
- *Fix:* add both.

**10. Methods and packages are not credited.**
- The article has no references.
- *Fix:* cite TMB/RTMB and the Laplace check (Kristensen et al. 2016), the bias correction (Thorson & Kristensen 2016), NUTS/Stan, SparseNUTS, the bias adjustment, and R-hat/ESS (`posterior`). The script's comments already name the first two papers.

## Nits
- article:365-366: "many draws" have a selectivity parameter beyond the bounds. The notes say 89%; give the number. The planned check of the main quantities from the draws inside the bounds is not reported anywhere I found.
- article:185: "about 0.177" is hard-coded; the penalised fit at 0.6 is 0.1778, shown as 0.178 in the table.
- fig-series: recruits are plotted a quarter early. Deviation 1 first changes step 2 (verified), but it is drawn at 1952.0.
- tbl-main and fig-main label the penalised fit "estimated"; only the fig-series caption says its sigma_R is fixed.
- tbl-runs: the penalised minutes leave out the first fit (99 s for `pen`), and the Laplace minutes leave out the build.
- Script header: `delta-*` also needs `quantities-pen`, and `OPAL_SHA` must be set or the cache records an empty SHA. Neither is documented.
- article:476: "each writes one file" is not true of `penalised` (two) or `consistency-*` (parts). The seeds of the metric and consistency runs are not listed.
- fig-series: the penalised line is almost hidden under the MCMC line.

## Extended test
It passes: 11 expectations, 47 s. My deliberate errors, in private copies:

| Error | Noticed? |
|---|---|
| depletion off by 1e-5 (relative) | yes, 1 failure |
| CPUE sigma × 1.0001 | yes, 3 |
| no plus group in the initial numbers | yes, 4 |
| extra Jacobian term in the sigma_R prior | yes, 4 |
| random effects ignored | yes, stops with an error |
| dynamic depletion halved, MSY yield × 1.5 and B_MSY halved, `opal_mcmc()` start and metric replaced (all in one build) | **no, all pass** |

- The last row fits the test's stated scope, but MSY, U_MSY and B/B_MSY are in the part B table. One stored `opal_msy()` value would cover them. `opal_mcmc()` is bypassed on purpose, and the helper says so.
- **Chance failure in CI is unlikely.** I shifted the chain's start by 1e-11 to 1e-7 posterior SD. The draws moved by at most about 1e-6 SD against a limit of 1e-3, and leapfrog and divergence counts did not change. I ran one platform only.
- A new SparseNUTS, StanEstimators or Stan version could change the draws legitimately. Say so in the test comment.
- The test-coverage workflow runs it on every pull request, as the article says.

## Checked and clean
- **Numbers:** apart from the findings above, the article's and PR's estimates, SEs, gaps (0.81 and 0.85 at most; the others below 0.30), R-hat, ESS, divergences, p-values, metric table and the 1 in 1,400 false-alarm rate agree with the cache.
- **Independent evaluation:** I rebuilt the full Laplace objective with 256 random deviations at the stored estimates. It gives 14132.99185531, equal to the cache, with largest gradient 1.6e-7. All 12 derived quantities of that fit match.
- **Priors:** the sigma_R prior enters as a normal on log sigma_R, which is the lognormal with its Jacobian for a sampler on the log scale. Laplace and NUTS use the same configuration. The other priors are the same in all fits, from the script.
- **MSY and U_MSY** do not change when all deviations are set to 0.
- **Bias adjustment:** b = 1 for Laplace and NUTS is right. With it, the penalised fit is 1.04 SD from MCMC in B0; adjusted, 0.19.
- **Script:** settings, seeds, `adapt_delta` and warm-up match the article and the cache.
- **Rendering:** the article renders from the cache. I looked at all three figures; units and captions are right apart from the points above. No local paths. The English is plain.

## Not checked
- No fit, NUTS chain, simulation or `sdreport()` was rerun, and I did not run the script's stages from a clean checkout; I only read them and ran its model and quantity functions.
- From the notes only: the 89%, the failed run with bounds, the memory figures, "every Hessian is positive definite" for the penalised fits (the cache has eigenvalues for the Laplace fits only), and identical results on abd9c282 and b5d3d735.
- `R CMD check`, and the test under `covr` or on another platform.

## Rulings (orchestrator, 2026-12-24)

* 1: fix. For every fit the full parameter vector with the deviations, the bias factors, sigma_R and the standard errors; the Hessian where it stays small (the cache may grow to about 1 MB). For the MCMC runs also the posterior covariance or the draws of all parameters, thinned, if the size allows; else say where they are kept for good, not on a `tmp-` branch.
* 2 to 10: fix. 4: same step for all terminal values; if MSY follows `opal_msy()`, name the step. 5: corrected values. 6: hold b at the stored values, and check the claim. 7: add SDs and quantiles with their Monte Carlo errors.
* The test: add one stored `opal_msy()` value.
* Nits: all, unless one needs a new fit; then say so.
* No new long runs. Then the same reviewer checks the changes.

## Second look (same reviewer, 0f52a781, 2026-12-25 00:30Z): go

All ten findings and the nits are closed. Rebuilt from the repository's files alone: all five objectives (equal to 10 decimals or better). Tolerances checked against three other runs (largest of 132 differences 2.9 errors, limit 4). The `opal_msy()` value noticed both errors tried. Five new nits sent to the worker: checklist, NA columns in the cache's `parameters` table, "up to 2e-4", twice the spread of the starts, runs without bounds for part B. References: the journal papers confirmed online; Hoffman & Gelman 2014 and the `posterior` and RTMB entries from memory only.
