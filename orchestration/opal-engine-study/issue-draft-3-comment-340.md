Comment for #340 (Part A plan: random-effect fitting at full size)

Results of the sandbox engine study (opal 361e3e9; io-yft with 256 recruitment deviations as random effects, plus opakapaka, EPO bigeye, NPO swordfish and WCPO bigeye). Every number below was measured by a script on a sandbox branch; the full account is in the study's report.

**What made the default random-effect fit fail (3.8 h, then an error).** Not the optimiser and not the Laplace approximation. `opal_fit()`'s final attach rebuilds the model with the deviations at 0, and at the Laplace optimum that start removes more fish than exist because the harvest cap's capped value is discarded; the objective is NaN. From the fitted modes the same objective takes 4.5 s. The attach retry is #350 (milestone 1); the harvest cap is #351 (stage 1b design item).

**Proposed Part A plan, in order:**

1. **Start from a penalised fit, with its deviations as the random effects' starting values.** The fit alone is not enough: the runtime resets to the configured values (0). Phases cannot provide this (random effects stay at their start until the last phase). From the default start the outer path made 51 gradient calls in 60 min and was still 20 SE from the optimum.
2. **Hessian compression on by default** for random-effect builds (`TMB::config(tmbad.sparse_hessian_compress = 1)`): same objective, about 1.4 GB instead of 12.8 GB on io-yft.
3. **Diagonal outer scaling with exact bounds and a final gradient check**: `nlminb(scale = 1/SE)` with SE from the penalised fit's inverse Hessian (SD 0.1 for log sigma_R), opal's bounds passed as they are. io-yft 133 -> 13 iterations (4764 -> 493 s); opakapaka 60 -> 14; NPO swordfish no gain (flat objective); EPO bigeye stops on "relative convergence" in a flat valley 0.56 above the best objective found (the objective changed 0.0009 over its last 20 gradients), so the driver must check the final gradient and polish or restart when it is not small. Full-Cholesky scaling is not proposed: it needs a change of variables that breaks box bounds (unbounded, it drove NPO sigma_R to 3e-7), and the hand-written inner solver tried with it stalled on WCPO bigeye.
4. **Standard errors without a full sdreport.** Schur-complement SEs from the joint Hessian are within 9% of sdreport for every fixed effect except log sigma_R (30% too large: 0.1055 against 0.0814). Replacing only that row and column with a central difference of the Laplace gradient (2 gradient calls, about 2 min) brings all 53 SEs within 0.89-1.06 of sdreport's, against about 50 min for sdreport on io-yft. Keep sdreport optional, for derived quantities and `bias.correct`.
5. **MCMC metric against bounds: a design decision.** SparseNUTS refuses bounds with a dense metric; `opal_mcmc(metric = "dense")` passes bounds and would stop; the stan metric with bounds would take about 8 h on io-yft. Proposal in the MCMC issue: no optimiser bounds in MCMC, proper priors on every sampled parameter.
6. **The terminal deviations** are informed mainly by the prior; the study did not measure their effect. To settle in the PR whether they stay random with the rest or are fixed at 0.

**Measured costs on io-yft for planning**: penalised fit 95 s; Laplace fit with items 1-3 about 8 min; corrected SEs about 2 min (sdreport about 50 min); NUTS (dense metric from the fitted Hessian, 4 x 1500, adapt_delta 0.9) 87 min on 4 cores.

**Scale.** With log recruitment deviations as the random effects the inner Hessian is 99% dense, and on the io-yft tape every Hessian-based Laplace cost grows as about k^2 in the number of random effects over k = 256-2048 (measured on a mirror-tiled io-yft; memory 8.4 GB at 2048). A fit is practical to about k = 500; at 1000 it takes about 2.2 h with the fast driver (estimated), at 2000 about 9 h. The zero-cell skip cuts the constant, not the order; larger models need a sparser formulation (stage 1b). WCPO bigeye (268 random effects, 3.7M tape) costs 2-3 min per outer iteration, an estimated 2-3 h per fit.

**Bias adjustment** must follow the estimation mode (separate issue): b = 1 for Laplace and MCMC; SS3 ramps carried into random-effect fits move B0 by 2-9% at the model's sigma_R.

