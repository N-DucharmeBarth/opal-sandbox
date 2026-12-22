# PR C: #359, 0.2.x part (`359-bias-adjustment`)

Issue text: `orchestration/opal-milestone-1/posting-2026-12-20/issue-D2-bias-adjustment-by-mode.md` (`{{D6}}` = #358, `{{N1}}` = the stage 1b deviation-map issue; do not cite N1 by number). Helper sketch and results: branch `claude/opal-engine-study-bias-adj`, `orchestration/opal-engine-study/a-bias-adjustment/` (`07-methot-taylor-ramp.R`, `results.md`). Start from `upstream/dev` as it is then; PR A (#356, #358) comes first.

## Decisions
* **Values are never changed by default.** The reset to b = 1 is stage 1b.
* `methot_taylor_ramp(fit)` (exported): b_y, SEs, sigma_R, the fitted five-parameter ramp and its values. Classed errors for a fit with random effects and for a Hessian that is not positive definite. A deviation fixed by the map gets b = 0.
* Penalised option: a verb `opal_bias_adjust(fit, form = c("values", "ramp"))`, not an `opal_fit()` argument. It computes b_y, refits once and stores `bias_adj_y` with its provenance. It covers `init_bias_adj_a` for estimated initial deviations by the same rule.
* `opal_setup()` says once, when deviations are penalised with b = 1, that B0 is overstated and names `opal_bias_adjust()`.
* Random-effect fits and `opal_mcmc()` warn once per call (not per start or chain) when an integrated or sampled deviation has b below 1, and say how to set it. Deviations fixed by the map do not count. Check whether `opal_mcmc()` reuses a penalised fit's data, and so its ramp.
* Put the code in a new `R/bias-adjustment.R`; `R/opal-fit.R` and `R/opal-mcmc.R` get one call each.

## Acceptance
As in the issue. The io-yft number (B0 2.460e6 -> about 2.28e6 at sigma_R 0.6) is checked once and recorded in the notes; the package test uses opakapaka. No stored fit or vignette number changes. Vignettes and tests that now warn: list them; fix the vignette text only if a rendered page would show the warning.

## Added 2026-12-22 (user decisions; they win over the text above)
* An absent `init_bias_adj_a` stays 0 in 0.2.x. So the warning for random-effect and MCMC fits **also covers estimated or sampled initial deviations without the vector** (b = 0). The `opal_check()` note for that case is #358, in PR A: do not repeat it in the same call.
* **Second issue in this PR, own commit:** composition samples in steps where their fleet has no catch. Text: `../../issue-368-samples-without-catch-warning.md` (#368). A classed warning from `opal_setup()` and from the start of a fit from a data list, once; no result changes; a row in the CONFIG-SPEC message catalogue.
  * A fleet without any catch is not warned about: the engine already predicts its compositions from numbers at age and selectivity (`R/model.R`, `comp_pred_fya`). Use the engine's own rule for "no catch", including negative cells.
  * PR #354 adds `.opal_setup_check_composition_samples()` after `.opal_setup_check_observation_timing` in the same list and reads the steps with `.opal_row_timing()`. Start from `upstream/dev` after #354 merges if it has; otherwise put the new check elsewhere in the list and record the conflict check.
* Spec-test author: one for both issues (not the PR's worker).
* **Statistical correctness first** (`../../worker-rules.md`). It applies here: the five-parameter ramp approximates b_y = 1 - SE^2/sigma_R^2, and one refit stops short of a fixed point. `form = "values"` is the default. The PR text and help page give the size of both effects, measured on opakapaka and io-yft.
* **Design first.** Before writing the code, write `design.md` in this folder: exported signatures and defaults, return values, class names of every condition, where each message is raised, what happens for fixed deviations, multistart, phases, a fit from a data list and a configured fit. Send it to the orchestrator, then carry on with it as your default; the spec-test author works from the accepted version.
* The engine study's sketch is evidence, not reviewed code.
