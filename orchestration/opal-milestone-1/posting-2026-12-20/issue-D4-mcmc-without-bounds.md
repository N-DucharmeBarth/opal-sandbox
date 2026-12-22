# opal_mcmc(): sample without optimiser bounds, require proper priors, and handle data-poor selectivity

Enhancement (MCMC defaults). Found by the engine study for #340 Part A. Scheduled after the harvest-rate cap (#351, stage 1b; decided 2026-12-20): until it caps, unbounded draws can reach the NaN region. #351's acceptance includes an MCMC run without optimiser bounds, which settles the scale of its penalty for infeasible catch.

## Problem

Bounds are an optimiser device; they are not part of the model's prior. `opal_mcmc()` passes the object's optimiser bounds to SparseNUTS, which causes three problems:

1. **The dense metric refuses bounds.** SparseNUTS 1.0.2 errors with a dense metric and bounds ("only 'unit' or 'stan' metrics"), so `opal_mcmc(metric = "dense")` stops.
2. **The metric that accepts bounds is impractical.** With the default stan (diagonal) metric and bounds, io-yft (304 parameters) reached warm-up iteration 100 of 400 after 33 min, which puts 4 x 1500 iterations at about 8 h. The parameters' scales span a factor of 200, and the diagonal metric starts from the identity.
3. **Bounds act as hidden priors.** The box truncates the posterior where the data say little, and nobody declared that. In practice the truncation hardly matters for the management quantities: opal's priors on the affected parameters are proper (normal, SD 2), the in-box draws of an unbounded run are an exact sample of the bounded posterior, and on io-yft B0 and terminal depletion differ between the two by at most 0.02 posterior SD. So dropping the bounds costs nothing measurable there, and it removes the sampler conflict.

## Measured (sandbox, io-yft, sigma_R fixed)

| run | max R-hat | min bulk ESS | divergences | draws outside the optimiser's bounds |
| --- | --- | --- | --- | --- |
| earlier: dense, no bounds, all selectivity free, 3 chains | 1.476 (one fishery's selectivity; B0 and depletion 1.001-1.002) | 6 | 5.2% | not computed |
| dense metric from the fitted Hessian, no bounds, fisheries 14 and 15 (no compositions) fixed, 4 x (500 + 1000), adapt_delta 0.9 | 1.042 | 113 | 0.95% | 22.7% |
| same, plus five logistic widths fixed (one seed) | 1.090 | 35 | 1.18% | 13.7% |

Two groups of parameters lie outside the bounds:
* `log_lf_tau` (Dirichlet-multinomial overdispersion) of fleets with little composition data, below -9;
* logistic selectivity widths, beyond ±7.

The first group's posterior runs past the box; with the bounds treated as part of the model, the in-box draws (77% here) are its sample. Logistic widths below about one length bin leave the likelihood flat, because the predicted compositions cannot tell them apart. Fixing five widths did not improve mixing; the remaining slow parameters are fishery 5's selectivity. adapt_delta 0.9 halves the step size and doubles the trees (126 leapfrog steps per draw).

## Proposal

1. `opal_mcmc()` does not pass optimiser bounds by default. This also resolves the dense-metric conflict. The default metric becomes dense, from the inverse of the fitted Hessian (`Qinv`, `skip_optimization = TRUE`; 6.8 s on io-yft).
2. Every sampled parameter must have a proper prior. `opal_mcmc()` stops with a classed error naming each parameter without one. An explicit opt-in keeps the optimiser bounds as a declared truncated (uniform) prior.
3. Bounds apply in MCMC only where the configuration declares them as part of a prior.
4. Diagnostics reported by `opal_mcmc()`:
   * max R-hat;
   * min bulk and tail ESS;
   * divergences per chain;
   * tree depth;
   * the share of draws outside the fit's optimiser bounds, per parameter, and the change in key quantities (B0, depletion) when only in-box draws are kept, in posterior SD.
5. Data-poor selectivity:
   * fleets without compositions (fisheries 14 and 15 here) need their selectivity fixed, mirrored or given an informative prior; `opal_check()` should flag them before MCMC;
   * logistic widths need a prior on the scale of a length bin, for example a lower soft bound at a fraction of the bin width, because the likelihood is flat below one bin.
6. Defaults: 4 chains, 500 warm-up plus 1000 draws, adapt_delta 0.9 for models of this size. Measured on io-yft: R-hat 1.04 and 0.95% divergences against 1.48 and 5.2% at the old setting, at about 2 times the work per draw.

## Dependencies

* The harvest-rate cap (#351) comes first. Unbounded draws reach parameter values where the current dynamics give NaN.
* The bin-scale prior on logistic widths (item 5).

## Acceptance

* `opal_mcmc()` on io-yft (or the bundled `io_yft_data` with random effects):
  * runs with the dense metric and no optimiser bounds;
  * stops with a classed error listing the parameters without a proper prior, until priors are supplied;
  * with priors, reaches max R-hat below 1.05 and divergences below 1% at the defaults.
* The draws-outside-bounds diagnostic is reported and tested.
* opakapaka runs end to end (4 x 1500 in about 1 min in the sandbox).

Sources: sandbox branch `claude/opal-milestone-1-engine-validation`, `orchestration/opal-milestone-1/prototypes/engine-validation/` (`results.md` Task 3; scripts `05-task3-mcmc.R`, `08-task3-analyse.R`; outputs `t3-mcmc-dense.rds`, logs `t3-*.log`); the earlier run on `claude/opal-milestone-1-io-yft-re-mcmc` (`output/03-mcmc-fixed-dense.rds`); opakapaka NUTS on `claude/opal-engine-study-bias-adj` (`a-bias-adjustment/output/05b-*.rds`).
