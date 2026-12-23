# MCMC prior machinery: prior sampling, prior pushforward of derived quantities, prior predictive checks and prior-posterior contraction

Enhancement (MCMC). Follows the MCMC issue on sampling without optimiser bounds ({{D4}}: proper priors on every sampled parameter). Depends on that issue and on the random-effect simulate fix ({{D35}}: `simulate()` fails for every model with random recruitment deviations). Coupled to the harvest-rate cap (#351).

## Problem

Once every sampled parameter must have a proper prior, users need to see what those priors imply before sampling and how much the data moved them after. opal has no way to draw from the priors, so:

* a prior that looks harmless per parameter can imply implausible stocks once pushed through the dynamics (B0, depletion, MSY, catch larger than the stock);
* priors chosen to replace the optimiser bounds ({{D4}}) cannot be checked against the bounds they replace;
* nobody can tell which posterior quantities are informed by data and which repeat the prior (the terminal recruitment deviations, data-poor selectivity and composition overdispersion in the engine study are candidates).

Kim and Neubauer (2025) show both effects in stock assessment models. The model structure can silently truncate a prior to avoid negative biomass, so that the prior actually used (the realised prior) differs from the stated one; and a uniform prior with bounds, meant to be uninformative, can be highly informative for stock status. They recommend routine prior predictive checks. The harvest-rate cap (#351) adjusts the prior in the same implicit way.

## Proposal

1. **`opal_prior_sample(cfg, n)`** draws `n` parameter sets from the configuration's priors table in natural units, converted to the engine's parameters by the same transforms as the fit. Random effects follow their hierarchy: recruitment deviations drawn given the drawn sigma_R (and any AR or basis structure in the configuration). Fixed or mapped parameters stay at their configured values. It stops with the same classed error as `opal_mcmc()` when a sampled parameter has no proper prior.
2. **Prior pushforward of derived quantities**: run each draw through the dynamics (no data needed) and return B0, depletion, MSY and the SSB and recruitment trajectories in the same format as posterior summaries. Diagnostic: **the share of draws in which a fleet's catch exceeds the available stock** (where the dynamics need the harvest cap; #351), and the share giving non-finite values, each per parameter group where possible. The draws run the same model code as the fit, cap and penalty included.
3. **Prior predictive checks**: simulate observations from each prior draw (needs the random-effect simulate fix, {{D35}}) and compare their range with the data (index levels, mean length or age, catch-at-age shape): data outside the prior predictive range flag a prior in conflict with the data.
4. **Prior-posterior comparison** after `opal_mcmc()`: per parameter and per derived quantity, posterior SD over prior SD (contraction) and a prior-posterior overlap measure, so that quantities the data do not inform are visible in the output (and in a plot).
5. **Stated against realised prior**: a prior-only run of the sampler (no data likelihood; cap and penalty on) compared with the draws of `opal_prior_sample()`, per parameter and for B0 and depletion. A difference shows where the cap, or another feasibility rule, changes the prior.
6. **Simulation-based calibration (SBC)** built on the pieces above: true values from the realised prior, simulated data, a refit per replicate, and the ranks of chosen quantities. It turns the scripts of the acceptance tests of #351 and {{D4}} into a function.

## Acceptance

* `opal_prior_sample()` on opakapaka and on io-yft (random recruitment deviations) returns draws whose summaries match the priors table (means and SDs within Monte Carlo error) and deviations with the drawn sigma_R.
* Pushforward reports B0, depletion, MSY and trajectories, and the catch-exceeds-stock and non-finite shares (tested on a prior wide enough to trigger them).
* Prior predictive simulation runs once {{D35}} is fixed (tested for a fixed-effect and a random-effect model).
* Contraction and overlap are reported by the MCMC summary and tested on a parameter fixed by data and one not informed by data.
* On opakapaka, without optimiser bounds and with the cap of #351 (the checks of Kim 2026):
  * with priors that stay clear of infeasible catch, the prior-only run and `opal_prior_sample()` agree within Monte Carlo error; with priors wide enough to reach it, the difference is reported;
  * the SBC function reproduces the ranks of #351's acceptance test at the chosen penalty scale;
  * divergences and tree-depth saturation are reported with both.

## Notes

* Costs of items 1-4 are small: one dynamics pass per prior draw (no gradients, no Hessians). Items 5 and 6 run the sampler, item 6 once per replicate.
* The catch-exceeds-stock share before and after the harvest cap is a direct check of #351.
* The MCMC section of the sandbox engine study gives the cost per draw and the mixing caveats (sigma_R funnel, data-poor selectivity) that these tools help diagnose.

References: Kim, K. and Neubauer, P. (2025), Fisheries Research 288, 107405. Kim, K. (2026), Fisheries Research 303, 107890, doi:10.1016/j.fishres.2026.107890.
