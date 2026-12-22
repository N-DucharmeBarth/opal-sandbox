MCMC prior machinery: prior sampling, prior pushforward of derived quantities, prior predictive checks and prior-posterior contraction

Enhancement (MCMC). Follows the MCMC issue on sampling without optimiser bounds (proper priors on every sampled parameter; engine-study draft 4). Depends on that issue and on the random-effect simulate fix (milestone-1 draft 35: `simulate()` fails for every model with random recruitment deviations). Coupled to the harvest-rate cap (#351).

## Problem

Once every sampled parameter must have a proper prior, users need to see what those priors imply before sampling and how much the data moved them after. opal has no way to draw from the priors, so:

* a prior that looks harmless per parameter can imply implausible stocks once pushed through the dynamics (B0, depletion, MSY, catch larger than the stock);
* priors chosen to replace the optimiser bounds (engine-study draft 4) cannot be checked against the bounds they replace;
* nobody can tell which posterior quantities are informed by data and which repeat the prior (the terminal recruitment deviations, data-poor selectivity and composition overdispersion in the engine study are candidates).

## Proposal

1. **`opal_prior_sample(cfg, n)`** draws `n` parameter sets from the configuration's priors table in natural units, converted to the engine's parameters by the same transforms as the fit. Random effects follow their hierarchy: recruitment deviations drawn given the drawn sigma_R (and any AR or basis structure in the configuration). Fixed or mapped parameters stay at their configured values. It stops with the same classed error as `opal_mcmc()` when a sampled parameter has no proper prior.
2. **Prior pushforward of derived quantities**: run each draw through the dynamics (no data needed) and return B0, depletion, MSY and the SSB and recruitment trajectories in the same format as posterior summaries. Diagnostic: **the share of draws in which a fleet's catch exceeds the available stock** (where the dynamics need the harvest cap; #351), and the share giving non-finite values, each per parameter group where possible.
3. **Prior predictive checks**: simulate observations from each prior draw (needs the random-effect simulate fix, draft 35) and compare their range with the data (index levels, mean length or age, catch-at-age shape): data outside the prior predictive range flag a prior in conflict with the data.
4. **Prior-posterior comparison** after `opal_mcmc()`: per parameter and per derived quantity, posterior SD over prior SD (contraction) and a prior-posterior overlap measure, so that quantities the data do not inform are visible in the output (and in a plot).

## Acceptance

* `opal_prior_sample()` on opakapaka and on io-yft (random recruitment deviations) returns draws whose summaries match the priors table (means and SDs within Monte Carlo error) and deviations with the drawn sigma_R.
* Pushforward reports B0, depletion, MSY and trajectories, and the catch-exceeds-stock and non-finite shares (tested on a prior wide enough to trigger them).
* Prior predictive simulation runs once draft 35 is fixed (tested for a fixed-effect and a random-effect model).
* Contraction and overlap are reported by the MCMC summary and tested on a parameter fixed by data and one not informed by data.

## Notes

* Costs are small: one dynamics pass per prior draw (no gradients, no Hessians).
* The catch-exceeds-stock share before and after the harvest cap is a direct check of #351.
* The engine study's MCMC viability section (`engine-study-final.md`) gives the cost per draw and the mixing caveats (sigma_R funnel, data-poor selectivity) that these tools help diagnose.
