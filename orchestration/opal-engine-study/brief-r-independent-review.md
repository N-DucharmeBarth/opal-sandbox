# Reviewer R: independent review of the engine study's conclusions

You are the independent reviewer of the opal engine study (random effects, MCMC and the computational engine of opal, an RTMB stock assessment package). Your job is to check, from the raw material, whether each claim below is true, and to say so with evidence. Report to the engine-study orchestrator, session `session_01DnfY2J5J6dvSoQcfPPtUSm`, with `send_message`: one message when done, leading with the verdicts that change a conclusion. Sandbox only: never push to the opal fork or write to upstream (CLAUDE.md, "GitHub access to opal"); push only your own sandbox branch.

## Ground rules

* Form your own view from code, scripts and outputs. Do not read: `engine-review.md` (branch `claude/opal-milestone-1-engine-review`), `gemini-engine-review.md` or any other review or triage in `orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/`, the shared report (Claude Doc), or `orchestration/opal-engine-study/STATUS.md` and the issue drafts. The workers' `results.md` files listed below may be used to locate scripts and outputs and to read what was claimed; do not take their reasoning as evidence.
* Reproduce every claim you rule on with a snippet: R code that loads the named output (or rebuilds the model) and prints the number. Put each snippet in your folder and quote the printed result next to your verdict. Re-run fits only where a stored output cannot settle the question; prefer short runs (minutes) and say so where a verdict rests on a stored output you could not regenerate.
* Statistics count as much as code. For each claim say whether it is correct, correct with a qualification (state it), wrong (state the right version), or not checkable (say why).
* R: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1`, then the environment lines in CLAUDE.md; run R with `--no-init-file`. opal: clone `https://github.com/N-DucharmeBarth-NOAA/opal`, check out `361e3e9` (and `8ee5dd9` for the posfun fix base), install into your own library.

## Raw material

All on the sandbox repository `N-DucharmeBarth/opal-sandbox` (fetch the branches by name):

| what | branch | path |
| --- | --- | --- |
| io-yft measurement run (penalised, Laplace, NUTS fits; costs) | `claude/opal-milestone-1-io-yft-re-mcmc` | `orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/scripts/`, `output/` (`01-*`, `02b-re-warm*.rds`, `03-mcmc-*.rds`, `05*-*.rds`, `machine.txt`) |
| validation across models (Laplace drivers a-d, attach failure, MCMC with and without bounds, zero cells, WCPO bigeye diagnostic) | `claude/opal-milestone-1-engine-validation` | `orchestration/opal-milestone-1/prototypes/engine-validation/` (`scripts/`, `output/`, `logs/`, `results.md`, `dm-zero-cell.patch`) |
| bias adjustment by estimation mode | `claude/opal-engine-study-bias-adj` | `orchestration/opal-engine-study/a-bias-adjustment/` |
| harvest-rate cap and attach reset | `claude/opal-engine-study-engine-bugs` | `orchestration/opal-engine-study/b-engine-bugs/` (incl. `patches/`) |
| zero cells, OSA and simulation | `claude/opal-engine-study-zero-cell` | `orchestration/opal-engine-study/z-zero-cell-osa-sim/` |
| opal engine | opal `361e3e9` | `R/dynamics.R`, `R/likelihoods.R`, `R/opal-lifecycle.R`, `R/opal-fit.R`, `R/opal-residuals.R`, `R/osa-distributions.R`, `R/opal-mcmc*.R`, `R/model.R` |
| literature | | Methot, R.D. and Taylor, I.G. 2011. Adjusting for bias due to variability of estimated recruitments in fishery assessment models. Can. J. Fish. Aquat. Sci. 68: 1744-1760 (read from your own knowledge or a public copy) |

The study model is io-yft: Indian Ocean yellowfin, 256 recruitment deviations as random effects, 52-53 fixed parameters, 17 fisheries, Dirichlet-multinomial length compositions.

## Claims to check

Bias adjustment and estimation mode
1. For a penalised (fixed-effect, deviations estimated with a penalty) fit, the Methot-Taylor adjustment b_y = 1 - SE(rdev_y)^2 / sigma_R^2 is the right correction for the lognormal mean of recruitment; when deviations are integrated out (Laplace) or sampled (NUTS) the correct value is b_y = 1 in every year. Check the statistics, and check what opal's likelihood does with `bias_adj_y` (where it enters, whether the same term is right in all three modes).
2. io-yft used b_y = 1 throughout. A penalised fit with a Methot-Taylor ramp moves B0 from 2.460e6 to 2.277e6 at sigma_R 0.6, within 0.5% of the sigma-fixed NUTS mean, and gives 2.236e6 at sigma_R 0.456, within 1.1% of the Laplace fit. Of the 8.8% penalised-to-Laplace B0 gap, about 4.0% is sigma_R and the rest the ramp. The remaining 3-4% gap in terminal depletion is mode against mean.
3. Four other models (bundled io-yft C2, opaka, NPO swordfish, EPO bigeye) carry SS3 ramps (mean b 0.49-0.77) into fits where deviations would be random. With sigma_R held at the model's value, switching a Laplace fit from the ramp to b = 1 changes B0 by +2.6% to +9.2%; with sigma_R estimated it goes to 0.25-0.33 and the change is -0.2% to +2.3%.

Laplace against penalised fits; random-effect fitting
4. The Laplace and penalised fits differ (B0 2.26e6 vs 2.46e6) mainly because of sigma_R and bias adjustment, not a failure of the Laplace approximation. Is the Laplace approximation adequate here (256 deviations, informative compositions)? Any evidence either way in the outputs (e.g. NUTS with random sigma_R vs Laplace)?
5. The 3.8 h failure of the default Laplace fit of io-yft was not the optimiser: at the Laplace optimum with deviations at 0, the dynamics remove more than the stock (harvest rate above 1, negative numbers), the objective is NaN, and `opal_attach_fit()` evaluates there because it rebuilds with deviations at 0. Starting the inner solve at the fitted (or penalised) deviations gives 12429.26447.
6. `do_dynamics()` and `get_harvest_rate()` add `posfun()`'s penalty but discard its capped value. The proposed per-age cap changes no objective of 25 stored fits (exactly 0 difference) and costs +10-49% tape.
7. A fast Laplace driver (warm start from the penalised fit, `nlminb(scale = 1/SE)` with SE from the penalised inverse Hessian, exact bounds, TMB's inner solver, `tmbad.sparse_hessian_compress = 1`) reaches the same optimum in 13 iterations / 493 s on io-yft against 133 / 4764 s, 14 against 60 on opaka, no gain on NPO swordfish, and stops 0.56 objective units higher on EPO bigeye. Hessian compression gives the same Laplace objective with far less memory (12.8 GB to 1.4 GB). Are these comparisons fair (load, start, convergence criteria)? Is diagonal scaling a sound default?
8. Standard errors of variance parameters (log sigma_R) from the Schur complement of the joint Hessian are not valid; sdreport is needed and costs about 50 min on io-yft.

MCMC
9. `opal_mcmc()` with a dense metric cannot pass bounds to SparseNUTS 1.0.2 (it refuses bounds except with the "stan" and "unit" metrics). Dense, no bounds, fisheries 14 and 15 fixed, 4 x (500 + 1000), adapt_delta 0.9: max R-hat 1.042, min bulk ESS 113, 0.95% divergences, and 22.7% of draws outside opal's optimiser bounds. The stan metric with bounds would need about 8 h. Fixing five more selectivity widths gave R-hat 1.090 and ESS 35 (one seed). Check the diagnostics are computed correctly (rank-normalised R-hat, bulk/tail ESS, divergence counts after warm-up) and whether the conclusions follow. Is "no bounds in MCMC, proper priors on every sampled parameter" the right statistical position, and what do the 22.7% draws outside bounds imply for the posterior of the model as fitted?
10. The earlier MCMC (R-hat 1.48, 5.2% divergences) was not converged; the posterior means it reported should not be used.

Composition likelihood
11. Skipping zero-count cells in the multinomial and Dirichlet-multinomial is exact (identity of the log density, not an approximation; check the algebra including the DM normalising terms when predictions sum to one), gives tape -7% to -25% and gradient time to -39%, and leaves `opal_osa()` residuals and simulation unchanged; the class guard does not cover the initial OSA build, so a build-purpose flag is needed.

Scaling and back end
12. Cost model: Laplace cost per outer iteration ≈ inner Hessian evaluations (dense in the deviations, about one tape sweep per random effect) plus gradient; NUTS cost grows roughly as d^(1/4) leapfrog steps per draw; sdreport belongs in the budget. Extrapolated to ~1000 random effects, the current RTMB back end remains workable; beyond a few thousand, a state-space formulation (log N, log F) with a banded Hessian is needed because log R as the random effect gives a 98-100% dense Hessian. Is the reasoning sound? Is "stay on RTMB" supported by the measurements, and what would falsify it?
13. WCPO bigeye (`opal_baseline`, 268 random effects) did not finish a Laplace fit; the diagnostic in the validation folder (`10-wcpo-diagnostic.R`, when present) attributes it to tape size, conditioning or the start. Check the attribution.

## Output

Branch `claude/opal-engine-study-review` (create from `claude/opal-engine-study`), folder `orchestration/opal-engine-study/r-review/`: `review.md` (one section per claim: verdict, snippet, printed result, reasoning), `snippets/`, small outputs. Also list anything important the claims miss. Push the branch, then send the orchestrator one short message: the verdicts that change a conclusion first, then the path.
