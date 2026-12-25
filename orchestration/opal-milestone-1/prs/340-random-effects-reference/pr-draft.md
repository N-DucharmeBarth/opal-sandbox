# Reference fits with random effects and MCMC for Indian Ocean yellowfin

## What this changes

Part of #340 (part A: the fits on today's engine; part B, the comparison with the new engine, stays open). **No code in `R/` changes.**

One model, the refined model of `io-yft-new-interface`, is fitted with penalised deviations, with random effects (Laplace) and with MCMC (NUTS), each at sigma_R 0.6 and with sigma_R estimated (penalised: fixed at the Laplace estimate). Terminal values at the start of the last quarter, with standard error or posterior SD:

| | B0 (1000 t) | depletion | B/B_MSY | sigma_R |
| --- | --- | --- | --- | --- |
| Penalised, bias adjusted | 4052 (293) | 0.304 (0.035) | 1.064 (0.121) | 0.6 |
| Laplace | 4150 (306) | 0.307 (0.032) | 1.073 (0.112) | 0.6 |
| MCMC | 4110 (302) | 0.303 (0.034) | 1.057 (0.120) | 0.6 |
| Penalised, bias adjusted | 3748 (218) | 0.324 (0.033) | 1.131 (0.118) | 0.345 |
| Laplace | 3815 (227) | 0.325 (0.032) | 1.135 (0.111) | 0.345 (0.036) |
| MCMC | 3769 (212) | 0.319 (0.033) | 1.110 (0.116) | 0.346 (0.037) |

* The largest gap to MCMC is in U_MSY, about 0.8 posterior SD for the penalised and Laplace fits alike. All other gaps are below 0.3.
* Both MCMC references have R-hat of at most 1.006 and at least 480 effective draws for every main quantity. Divergent transitions: 20 of 6000 (0.3%) at sigma_R 0.6, 31 of 4000 (0.8%) with it estimated. **Some selectivity parameters mix poorly** (R-hat up to 1.015 and 1.030, from 186 and 85 effective draws), so their posteriors are not a reference.
* No bias of the Laplace approximation was detected in 120 simulated data sets: -0.01 standard errors for log B0 and -0.08 for log sigma_R (Monte Carlo error 0.09 each). The joint F test gives p = 0.27, but is weak (it finds a bias of 0.5 standard errors 52% of the time).
* opal's default metric, `"stan"`, did best of three, without parameter bounds and started near a fit (one run each on one model). No default changes.

**Files**

* `dev/vignettes/io-yft-random-effects.qmd`: the article. Its last tables give the numbers for part B with a tolerance: objectives and B0 of the optimised fits; mean, SD and quantiles of the MCMC runs. It cites the methods and packages used.
* `dev/vignettes/io-yft-random-effects-cache.rds` (0.7 MB): for each fit all parameters, bias factors and standard errors, enough to evaluate its objective again; for the MCMC references means, SDs and correlations of all parameters; summaries and 1,000 thinned draws of the main quantities for each run at sigma_R 0.6 and estimated (not the metric runs). The draws of all parameters are left out; the script makes them again.
* `data-raw/generate-io-yft-random-effects-reference.R`: makes everything, one stage at a time (hours).
* `tests/testthat/test-io-yft-random-effects.R` with a helper and a 25 kB reference: an extended test of one Laplace evaluation, the log posterior at three draws, `opal_msy()` at one and a short NUTS chain. 50 s, 12 expectations.

**Checks.** The test fails with a recruitment bias factor of 0.49 instead of 0.5, with sigma_R dropped from the normalising constant of the deviations' prior, and with an MSY yield 1.5 times too large. The fits were made on `dev` abd9c282. On 3a12ea7d the objectives of all five optimised fits, rebuilt from this PR's files alone, are identical to the stored ones.

**For the reviewer to decide**

* sigma_R has no default prior, and estimating it needs one. The fits use a lognormal prior, centre 0.6 and SD 1 on the log scale. It moves sigma_R by 0.06 standard errors and B0 and depletion by less than 0.01.

**Found on the way, not fixed here**: `opal_mcmc()` starts the chains in the wrong place when the object has bounds, which is the default (`issue-draft-45-mcmc-start-bounds.md`). The fits here use no bounds.

NEWS entry (Internal):

* A developer article compares penalised, random-effect and MCMC fits of the refined Indian Ocean yellowfin model and holds the reference numbers for the new engine (#340).

Test-time rationale: none needed; the new file takes under 60 s and runs only with the extended tests. `_test-times.csv` has no row for it yet: add it from this PR's `test-times` artifact.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (run as `R CMD check` with `NOT_CRAN=true` on 0f52a781, without vignettes, manual and the other extended tests: no errors or warnings, 0 test failures; 2 NOTEs, `.renvignore` and `head`/`tail` imports, neither from files of this PR. The one commit after it, 43333a9d, changes only files that are not in the built package; the extended test was run on it)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Ke1Ntf1EXts2JnHUo
