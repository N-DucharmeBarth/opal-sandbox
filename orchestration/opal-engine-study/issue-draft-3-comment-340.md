Comment for #340 (Part A plan: random-effect fitting at full size)

Results of the sandbox engine study (opal 361e3e9; io-yft with 256 recruitment deviations as random effects, plus opakapaka, EPO bigeye, NPO swordfish and WCPO bigeye). Every number below was measured by a script on a sandbox branch; the full account is in the study's report.

**What made the default random-effect fit fail (3.8 h, then an error).** Not the optimiser and not the Laplace approximation. `opal_fit()`'s final attach rebuilds the model with the deviations at 0, and at the Laplace optimum that start removes more fish than exist because the harvest cap's capped value is discarded; the objective is NaN. From the fitted modes the same objective takes 4.5 s. Both bugs have their own issue (harvest cap and attach retry); they are a prerequisite for the plan below.

**Proposed Part A plan, in order:**

1. **Start from a penalised fit, with its deviations as the random effects' starting values.** The fit alone is not enough: the runtime resets to the configured values (0). Phases cannot provide this (random effects stay at their start until the last phase). From the default start the outer path made 51 gradient calls in 60 min and was still 20 SE from the optimum.
2. **Hessian compression on by default** for random-effect builds (`TMB::config(tmbad.sparse_hessian_compress = 1)`): same objective, about 1.4 GB instead of 12.8 GB on io-yft.
3. **Diagonal outer scaling with exact bounds**: `nlminb(scale = 1/SE)` with SE from the penalised fit's inverse Hessian (SD 0.1 for log sigma_R), opal's bounds passed as they are. io-yft 133 -> 13 iterations (4764 -> 493 s); opakapaka 60 -> 14; NPO swordfish no gain (flat objective); EPO bigeye stops on a flat valley 0.56 above the best objective found. Full-Cholesky scaling is not proposed: it needs a change of variables that breaks box bounds (unbounded, it drove NPO sigma_R to 3e-7), and the hand-written inner solver tried with it stalled on WCPO bigeye.
4. **sdreport in the budget.** Valid SEs for variance parameters (log sigma_R) need sdreport, about 50 min on io-yft, comparable to the fit itself; the fit's time estimate and progress reporting should include it, and it should be optional.
5. **MCMC metric against bounds: a design decision.** SparseNUTS refuses bounds with a dense metric; `opal_mcmc(metric = "dense")` passes bounds and would stop; the stan metric with bounds would take about 8 h on io-yft. Proposal in the MCMC issue: no optimiser bounds in MCMC, proper priors on every sampled parameter.
6. **The terminal deviation**: the last recruitment deviation(s) are informed only by the penalty; estimate them as random effects with the rest or fix them at 0, but do not leave a free fixed effect there (to settle in the PR).

**Measured costs on io-yft for planning**: penalised fit 95 s; Laplace fit with items 1-3 about 8 min; sdreport about 50 min; NUTS (dense metric from the fitted Hessian, 4 x 1500, adapt_delta 0.9) 87 min on 4 cores.

**Bias adjustment** must follow the estimation mode (separate issue): b = 1 for Laplace and MCMC; SS3 ramps carried into random-effect fits move B0 by 2-9% at the model's sigma_R.

[Orchestrator: check item 6 against the review before posting; the study measured no terminal-deviation effect directly.]
