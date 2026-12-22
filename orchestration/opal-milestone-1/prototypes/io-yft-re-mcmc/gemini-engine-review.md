# Gemini second opinion on the engine-options study: condensed and triaged (2026-12-18)

Run by the user (R 4.6.2, RTMB 3.0, TMB 1.9.27, SparseNUTS 1.0.2, opal 361e3e9). Reviewed the measurement run, the Fable engine review and the validation run in progress.

## Changes the conclusions (accepted; to verify in the validation run where marked)

| Id | Finding | Consequence |
| --- | --- | --- |
| W8 | io-yft's 1a model used bias_adj_y = 1 in every step, which is right for Laplace and MCMC but wrong for the penalised fit. Gemini refit the penalised MLE with Methot-Taylor b_y = 1 - SE^2/sigma_R^2: B0 2.46e6 -> 2.28e6 (sigma_R 0.6), within 0.6% of the NUTS mean; at sigma_R 0.456, 2.24e6, within 1.1% of Laplace. Conversely, opaka, npo-swo, epo-bet and bundled io_yft_data (C2) carry SS3 ramps (mean 0.49-0.77) into random-effect fits: +1% B0 on opaka; up to +9.4% mean recruitment at sigma_R 0.6 | The report's "MLE is not the posterior mean" and "profiling sigma_R biases B0" are mostly the bias adjustment, not the estimation method. opal needs mode-aware bias adjustment (1 for random or sampled deviations) and a Methot-Taylor ramp helper for penalised fits. Verify in validation task 5 |
| W2 | do_dynamics() and get_harvest_rate() add the posfun penalty but discard its capped value, so harvest rates exceed 1 and numbers go negative (io-yft at the Laplace optimum with rdev = 0: hrate up to 7.3, 696 negative numbers, NaN objective). opal_attach_fit() rebuilds the runtime with rdev = 0, discarding the converged modes, which is what failed after 3.8 h, after nlminb had converged | Engine bug (posfun cap) and fit bug (attach discards modes): both 1a follow-up issues. Verify in validation task 2 |
| W1 | SparseNUTS refuses bounds with any metric but "stan" and "unit"; opal_mcmc() always passes bounds, so opal_mcmc(metric = "dense") errors | Rank 5 (dense metric default) needs a design: unconstrain inside the objective, or drop the safety bounds for dense sampling |
| W5 | Full Cholesky outer scaling breaks box bounds (clamping traps parameters; npo-swo variants disagree by 0.09 NLL and up to 6.5 in a parameter); the chord inner solver has two bugs (log-determinant at the pre-polish point; early exit at a non-stationary u). Diagonal scaling (nlminb scale = 1/SE) cuts io-yft's outer condition number 71,320 -> 35, keeping exact bounds | Replace ranks 2-3 with diagonal scaling plus warm start (fixed effects and penalised rdev modes); drop the hand-rolled chord solver (ask TMB upstream if needed) |
| W4 | phases cannot warm-start random effects (random rows must be free only in the last phase; rdev held at 0 before) | the warm start needs an explicit two-step in opal_fit() (or #281) |
| W3 | log recruitment as the random effect does not give a banded Hessian: conditioned catch alone couples all later cohorts (98-100% dense in TMBad) | drop that idea; a sparse Hessian needs a state-space (log N, log F) formulation |
| W6 | Schur-complement SEs omit the log-determinant's curvature: invalid for variance parameters (log sigma_R 1.30 off) | rank 8 only for non-variance parameters, or drop |
| W7 | jointPrecision was not NULL (it sat one level down in the saved list) | correct the record; compression does not break sdreport(getJointPrecision = TRUE) |

## Weakly supported (accepted as caveats)
* S1: the 7.0 -> 4.5 min step is mostly load and uncounted gradient Hessians; credit outer scaling, not the chord solver.
* S2: compressed-Hessian memory was measured at one tape size; re-measure at a larger T.
* S3: fixing fisheries 14-15 still leaves R-hat 1.115 and 2.6% divergences: sub-bin logistic widths of well-sampled fleets and the posfun bug also need fixing (ranks 4, 7 and W2 together).
* S4: adapt_delta 0.9 likely costs time, not saves it; benchmark before defaulting.
* S5: the review's printed zero-cell snippet is incomplete; the validation run's dm-zero-cell.patch is the one to use (OSA/simref guard). The gr_rel_p = 4.94 is a metric artifact at the MLE.
* S6: NUTS cost grows about d^(1/4), and the dense metric's memory and matrix products blow up at 20,000; sdreport (2p outer gradients) belongs in the Laplace time budget.
* S7: the scaling model misses parallel Hessian columns, SIMD vector-mode AD, reduced-rank bases, state-space sparsity, Woodbury/Nystrom approximations, VI.
* S8: CPUE mean-centring makes log_cpue_q a nuisance location, not catchability, and couples all index observations: a 1b design question.

## Nits
N1 relative gradient at the MLE; N2 02b-re-warm.R dropped bounds on 50 of 53 parameters (name matching); N3 a typo; N4 the 0.8% sparsity is only the terminal rdev, which no data inform (drop it); N5 redundant solve.

## Confirmed sound
Compression (essential and exact); dense Hessian at n = 256 and no gain from sparse, banded or Lanczos; the review's six corrections of results.md; the zero-cell identity and speed-ups (-12% to -25% tape on 8 cases, objective equal to 3e-15); taping bottleneck; stay on RTMB.

## Source split
Gemini found 8 conclusion-changing errors across the run (Sonnet) and the review (Fable), including two engine bugs (posfun cap, attach resetting modes) that neither saw, and the bias-adjustment confound the user raised.
