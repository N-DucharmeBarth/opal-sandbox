Random effects and MCMC on a full-size model: io-yft reference before the engine swap, revisited after

Part of milestone "Stage 1b: new engine". Part A should run early, before the new engine replaces the 0.2.x one. Part B runs at the end of stage 1b.

## Problem

opal supports random effects on whole deviation sets (e.g. `random = TRUE` on the recruitment deviations) and stores MCMC draws. Neither is tested on a full-size model. IO yellowfin has about 310 fixed effects plus a few hundred recruitment deviations, with Dirichlet-multinomial compositions. A new engine most easily drifts unnoticed exactly here: Laplace accuracy, inner-optimisation failures, posterior geometry. Once the engine is replaced, a reference on the current engine can no longer be made.

A sandbox prototype (December 2026, derived-quantity uncertainty) also found:
* SparseNUTS with a dense metric taken from the stored Hessian gave 2 × 500 draws of the io_yft fit in about 200 s;
* opal's default Stan diagonal metric had not finished 2 × 150 iterations in 25 min.

So the default MCMC route is effectively unusable at this model size today.

## Part A: reference on the current engine (early 1b)

The same io-yft model fitted three ways:
1. recruitment deviations as penalised fixed effects (today's default);
2. recruitment deviations as random effects (Laplace), with sigma_R estimated;
3. NUTS MCMC. The sampler and metric are chosen and justified; a dense metric from the Hessian is the starting point.

For each, record:
* the estimates and uncertainty of B0, terminal depletion, recruitment and the MSY quantities (via the post-fit reporting of #303 where available; otherwise `opal_msy()` per draw);
* wall time, and machine details;
* diagnostics:
  * Laplace: the inner-optimisation convergence, plus a check of the Laplace approximation, e.g. a `checkConsistency()`-style simulation or a comparison with the MCMC marginal;
  * MCMC: R-hat, bulk and tail ESS, divergences, and the tree depth.

Also:
* Decide opal's default MCMC metric and settings for full-size models (e.g. a dense metric from the Hessian when one is available), so the documented path finishes in minutes, not hours.

Deliverables:
* A developer article in `dev/vignettes/` built from a cache (the MCMC may take hours), comparing the three fits.
* The cache, as the stage 1b reference.
* An extended-tier smoke test (`OPAL_EXTENDED_TESTS`): one Laplace evaluation and a few NUTS draws, so the coverage job catches breakage on every PR.

## Part B: revisit at the end of stage 1b (new engine)

* Rerun Part A on the new engine and compare it with the Part A reference:
  * estimates within stated tolerances;
  * uncertainty within Monte Carlo error for the MCMC;
  * wall time against Part A.
* Explain or fix any difference before 1b closes.
* Decide whether the comparison becomes a user-facing article.

## Acceptance

* Part A: the article, the cache and the smoke test are merged before the engine swap. The default MCMC settings are documented and finish on io-yft in a stated time, with converged diagnostics.
* Part B: a comparison table, new engine against the reference, with every difference explained.
