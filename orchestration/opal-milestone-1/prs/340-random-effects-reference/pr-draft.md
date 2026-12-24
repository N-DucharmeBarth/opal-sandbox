# Reference fits with random effects and MCMC for Indian Ocean yellowfin

## What this changes

Part of #340 (part A: the fits on today's engine; part B, the comparison with the new engine, stays open). **No code in `R/` changes.**

One model, the refined model of `io-yft-new-interface`, is fitted with penalised deviations, with random effects (Laplace) and with MCMC (NUTS), each at sigma_R 0.6 and with sigma_R estimated (penalised: fixed at the Laplace estimate). Terminal values, with standard error or posterior SD:

| | B0 (1000 t) | depletion | sigma_R |
| --- | --- | --- | --- |
| Penalised, bias adjusted | 4052 (293) | 0.304 (0.035) | 0.6 |
| Laplace | 4150 (306) | 0.307 (0.032) | 0.6 |
| MCMC | 4110 (302) | 0.303 (0.034) | 0.6 |
| Penalised, bias adjusted | 3748 (218) | 0.324 (0.033) | 0.345 |
| Laplace | 3815 (227) | 0.325 (0.032) | 0.345 (0.036) |
| MCMC | 3769 (212) | 0.319 (0.033) | 0.346 (0.037) |

* The largest gap to MCMC is in U_MSY, about 0.8 posterior SD for the penalised and Laplace fits alike.
* Both MCMC references have R-hat of at most 1.006 and at least 480 effective draws for every main quantity. **Some selectivity parameters mix poorly** (from 85 effective draws), so their posteriors are not a reference.
* The Laplace approximation passes `checkConsistency()` on 120 simulated data sets (p = 0.27).
* opal's default metric, `"stan"`, did best of three (one run each), without parameter bounds. No default changes.

**Files**

* `dev/vignettes/io-yft-random-effects.qmd`: the article. Its last table gives the numbers for part B with a tolerance and the reason for each.
* `dev/vignettes/io-yft-random-effects-cache.rds` (0.5 MB): summaries and 1,000 thinned draws of the main quantities for each run at sigma_R 0.6 and estimated (not the metric runs). The draws of all parameters are left out; the script makes them again.
* `data-raw/generate-io-yft-random-effects-reference.R`: makes everything, one stage at a time (hours).
* `tests/testthat/test-io-yft-random-effects.R` with a helper and a 25 kB reference: an extended test of one Laplace evaluation, the log posterior at three draws and a short NUTS chain. 47 s, 11 expectations.

**Checks.** The test fails (4 expectations each) with a recruitment bias factor of 0.49 instead of 0.5, and with sigma_R dropped from the normalising constant of the deviations' prior. The fits were made on `dev` abd9c282. On b5d3d735 the four stored optima and eight posterior draws give the same objectives to the last digit.

**For the reviewer to decide**

* sigma_R has no default prior, and estimating it needs one. The fits use a lognormal prior, centre 0.6 and SD 1 on the log scale. It moves sigma_R by 0.06 standard errors and B0 and depletion by less than 0.01.

**Found on the way, not fixed here**: `opal_mcmc()` starts the chains in the wrong place when the object has bounds, which is the default (`issue-draft-mcmc-starts.md`). The fits here use no bounds.

NEWS entry (Internal):

* A developer article compares penalised, random-effect and MCMC fits of the refined Indian Ocean yellowfin model and holds the reference numbers for the new engine (#340).

Test-time rationale: none needed; the new file takes under 60 s and runs only with the extended tests. `_test-times.csv` has no row for it yet: add it from this PR's `test-times` artifact.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (run as `R CMD check` with `NOT_CRAN=true`, without vignettes, manual and the other extended tests: no errors or warnings, 0 test failures; 2 NOTEs, none from files of this PR)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Ke1Ntf1EXts2JnHUo
