# PR C: #359, 0.2.x part (`359-bias-adjustment`)

Issue text: `orchestration/opal-milestone-1/posting-2026-12-20/issue-D2-bias-adjustment-by-mode.md` (`{{D6}}` = #358, `{{N1}}` = the stage 1b deviation-map issue; do not cite N1 by number). Helper sketch and results: branch `claude/opal-engine-study`, `orchestration/opal-engine-study/a-bias-adjustment/` (`07-methot-taylor-ramp.R`, `results.md`). Start from `upstream/dev` as it is then; PR A (#356, #358) comes first.

## Decisions
* **Values are never changed by default.** The reset to b = 1 is stage 1b.
* `methot_taylor_ramp(fit)` (exported): b_y, SEs, sigma_R, the fitted five-parameter ramp and its values. Classed errors for a fit with random effects and for a Hessian that is not positive definite. A deviation fixed by the map gets b = 0.
* Penalised option: a verb `opal_bias_adjust(fit, form = c("values", "ramp"))`, not an `opal_fit()` argument. It computes b_y, refits once and stores `bias_adj_y` with its provenance. It covers `init_bias_adj_a` for estimated initial deviations by the same rule.
* `opal_setup()` says once, when deviations are penalised with b = 1, that B0 is overstated and names `opal_bias_adjust()`.
* Random-effect fits and `opal_mcmc()` warn once per call (not per start or chain) when an integrated or sampled deviation has b below 1, and say how to set it. Deviations fixed by the map do not count. Check whether `opal_mcmc()` reuses a penalised fit's data, and so its ramp.
* Put the code in a new `R/bias-adjustment.R`; `R/opal-fit.R` and `R/opal-mcmc.R` get one call each.

## Acceptance
As in the issue. The io-yft number (B0 2.460e6 -> about 2.28e6 at sigma_R 0.6) is checked once and recorded in the notes; the package test uses opakapaka. No stored fit or vignette number changes. Vignettes and tests that now warn: list them; fix the vignette text only if a rendered page would show the warning.
