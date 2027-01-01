# The default prior on the uncentred catchability: SD 5, 1.5 or none (#302)

A prior on the uncentred q (`catchability_unit = "uncentred"`) is also one on the size of the stock, and every
index adds one. Decided on 2026-12-22: lognormal, SD 5, to be tried on real models before it is final.

All fits: new engine, default preset's rules, no bounds on q, three Newton steps, the same start for the fits of
a model. The priors are centred on the default starts: B0 by `opal_config()`'s rule (20 times the
largest catch), q at the level of its index over the unfished stock at that B0. "B0 start x 3": B0's
start, and with it the centres of the priors on q, are 3 times that.

Change of B0 and of the last year's depletion (spawning output over B0) from the fit without a prior on q; in brackets
in standard errors of log(B0). No prior on B0; with the default one (SD 1) the changes are nearly the same (`summary.csv`).

| Model (indices) | B0: SE of log | Depletion (SE) | SD 5 | SD 1.5 | SD 5, B0 start x 3 | SD 1.5, B0 start x 3 |
| --- | --- | --- | --- | --- | --- | --- |
| Opakapaka (2) | 0.068 | 0.694 (0.051) | +0.00% (0.00), +0.0000 | +0.05% (0.01), +0.0004 | +0.02% (0.00), +0.0002 | +0.2% (0.03), +0.0017 |
| `io_yft` (4) | 0.076 | 0.332 (0.036) | +0.06% (0.01), +0.0001 | +0.7% (0.09), +0.0008 | +0.13% (0.02), +0.0001 | +1.5% (0.19), +0.0018 |
| `opal_baseline` (4) | 0.094 | 0.232 (0.025) | +0.15% (0.02), +0.0003 | +1.7% (0.18), +0.0034 | +0.36% (0.04), +0.0007 | +4.0% (0.42), +0.0082 |
| `wcpo_bet` (1) | 0.085 | 0.210 (0.027) | +0.06% (0.01), +0.0001 | +0.6% (0.08), +0.0017 | +0.10% (0.01), +0.0003 | +1.1% (0.13), +0.0029 |
| npo-swo (7) | 0.074 | 0.318 (0.037) | +0.03% (0.00), +0.0002 | +0.3% (0.04), +0.0022 | +0.06% (0.01), +0.0004 | +0.7% (0.09), +0.0045 |
| npo-swo (7), data at 3% of their weight | 0.128 | 0.313 (0.129) | +0.5% (0.04), +0.006 | **+9.5% (0.7), +0.08** | +1.7% (0.13), +0.019 | **+220% (9), +0.47** |

* **SD 5 is harmless in every case.** With the full data it moves B0 by at most 0.36% (0.04 SE) and depletion
  by at most 0.0007, and changes no standard error by more than 0.3%. The start of B0 at a third of the
  default moves less.
* **SD 1.5 is not, where the data say little.** With the full data it moves B0 by up to 4% (0.4 SE). With the data of
  the swordfish model at 3% of their weight and a start of B0 that is 3 times too high, it takes B0 to 3 times
  the estimate and depletion from 0.31 to 0.78; there one selectivity parameter is at its bound too.
* The move is upwards where the default start of q is below the fitted one, as in all models with the default start.
* As a rule of thumb, for small changes: log(B0) moves by about n x d x SE(log B0)^2 / SD^2, for n indices whose fitted
  q is exp(d) times the centre of its prior (a rough guide: 0.8 to 6 times the changes above). So SD 5 matters when SE(log B0) is near 1.

**Recommendation: keep SD 5.** It is still a proper prior, as MCMC without bounds needs (#365; MCMC was not run here).

## The start of q

The fitted q over its default start: Opakapaka 1.7 and 1.3, `io_yft` 2.5 to 2.6, `opal_baseline` 2.3,
`wcpo_bet` 4.4, npo-swo 2.3 to 3.9. The issue asked for a factor of 3 on the bundled models: `wcpo_bet` misses it.
The start is that of an unfished stock, so it is too low by about the mean depletion, and that stock is much depleted.

**The upper bound** (`03-depleted.R`, `depleted.csv`; raised by the orchestrator). The centred q has 10 times its start.
For the uncentred one that is too near: `wcpo_bet` already uses 4.4 of it. In the small model of the tests a stock falls to
1.5% of the unfished one, with an index of all five years and no error. The fitted q is 12, 17 and 35 times the
start for a start of B0 of 1.06, 1.5 and 3 times the truth. With a bound of 10 every fit has q at the bound (B0 hardly
moves here, but the objective is 7 to 253 too high); with 100, 1000 or none each gives the true B0 and q, with the same
number of iterations. **Proposed: 1000 times**, the mirror of the lower bound of 0.001: a start of B0 3 times too high and
a stock at 1% of the unfished one need 300. The other idea, the level over the stock at the starting values, does not
help with a start of B0 that is too high, because the stock is not depleted there. With an index of the last three years
only, the model has a flat optimum at a large B0 too. From a start at the true B0 both units find the truth when q starts at the
level over the stock there; from the default start of q, and from a B0 3% or more too high in either unit, the fit goes to
the flat one, whatever the bound.

The level over the stock *at the starting values* was tried first. It is nearer, but with a third of the default B0 the
Opakapaka stock collapses at the start, and the fitted q of its second index was 2e-8 of that start.

## Estimated hyperstability

`04-hyperstability.R` (`hyperstability.csv`): with `V^omega` alone the default prior and bounds of the uncentred q pull an estimated omega,
and more so the larger the stock in numbers: a true 0.4 becomes 0.405 for 280 fish and 0.465 for 280,000. Relative to the unfished
stock, or to the mean of the series, it is 0.400 for both, as centred. Decided on 2026-12-31: relative to the unfished stock.

`05-condition.R` (`condition-*.csv`): real models with omega estimated for each index, no prior or bounds on q. At the same estimates
the three forms (centred, unfished, mean) have the same objective, and each stays there. From the model's own start `io_yft` gives the same fit to
1e-14 in all three; Opakapaka and npo-swo end at different optima (1774.4 centred, 1719.4 the others; 2442.3 centred, 2458.5 and
2459.3). They need several starts in any unit.

## Which optimum a fit reaches, with hyperstability 1

`06-optima.R` (`optima-*.csv`), `07-starts.R` (`starts-npo_swo.csv`): no prior or bounds on q, five Newton steps (three in
`07-starts.R`). The two units are then one model, but the search goes another way. Made with this branch merged locally with `tmp-301-mcmc`, for
`opal_multistart()`.

| Model | From the default start: centred / uncentred | `opal_multistart()` from it, best: centred / uncentred |
| --- | --- | --- |
| Opakapaka | 1719.742 / 1719.742 | the same, 11 of 11 starts in both |
| `io_yft` | 13792.699 / 13792.699 | the same, 7 of 7 in both |
| `wcpo_bet` | 92359.404 / 92359.404 | the same, 11 of 11 in both |
| `opal_baseline` | 4103.620 / 4103.620 | not run (over 2 minutes a fit) |
| npo-swo | 2452.5 / **2518.7** | 2452.5 / 2485.8 (11 starts); 2438.4 / 2441.8 (62 starts) |

* The four bundled models end at the same optimum. From the source's own values `opal_baseline` stops 0.027 higher uncentred, with B0
  0.6% higher. The difference of 1.17 on Opakapaka that the review saw does not come up here, without prior and bounds.
* npo-swo has many optima. From the same 62 jittered starts the uncentred fit ends higher in 47 and lower in 15 (medians about 30
  higher). It is not the start of q: from the same predictions as the centred one it ends higher in 50 of 62. The likely reason is that the
  uncentred q moves with B0, so the search has a longer and narrower valley; that was not tested.

## Random effects

With random recruitment the two units are different models: the centre is a mean of predictions that depend on the deviations, and
these are integrated out with one of the two q held. No prior or bounds on q below.

`08-laplace.R` (`laplace-*.csv`), the best of three starts (penalised estimates, the other unit's result, one jittered):

| | Opakapaka: centred / uncentred | npo-swo: centred / uncentred |
| --- | --- | --- |
| Objective (not comparable) | 1765.77 / 1766.98 | 2496.87 / 2498.10 |
| B0 | 4756.8 / 4754.4 | 80,397 / 79,325 |
| SE of log B0 | 0.0682 / 0.0682 | 0.073 / 0.073 |
| Last depletion (SE) | 0.691 / 0.696 (0.05) | 0.318 / 0.299 (0.03) |

npo-swo: gradients of 0.07, a Hessian that is not positive definite and many optima, so a part of its difference can be the optimum.

`10-joint.R`: with a flat prior on log q the joint density of stock, deviations and q is one in both units (a shift of log q). Integrating
q too, by Laplace, gives one marginal of B0 (to 4e-10); with q outside the integral they differ by 0.17 to 0.18. No chains were run.

`09-laplace-simulation.R` (`results/simulation-*.csv`): the small model, 25 years, sigma_R 0.3 (fixed), index SD 0.1, 150 sets. 16 sets in which the
catches could not be taken are not used, nor those without an estimate in any form (1 and 26).

| | Index of 25 years (133 sets): centred / uncentred / q integrated | Index of the last 15 (108 sets) |
| --- | --- | --- |
| RMSE of log B0 | 0.304 / 0.313 / 0.304 | 0.327 / 0.461 / 0.327 |
| Median error of log B0 | +0.084 / +0.085 / +0.084 | +0.069 / +0.090 / +0.069 |
| RMSE of the log of the last spawning output | 0.371 / 0.387 / 0.371 | 0.462 / 0.623 / 0.461 |
| Median absolute error of log B0 | 0.103 / 0.105 / 0.102 | 0.070 / 0.104 / 0.070 |
| RMSE of log B0 without the three largest errors | 0.265 / 0.272 / 0.265 | 0.241 / 0.315 / 0.240 |
| Sets with a larger error of B0 than centred | - / 97 / 31 | - / 86 / 19 |

With the short index a few sets make much of the difference, but the medians say the same. The reviewer's simulations, without opal, agree
(`review.md`): little difference in B0 with a long index, a clear one with a short index.

The centred unit does better, nearly as a fit that integrates q. The likely reason is that the centred q hardly depends on the deviations. One small model and two
designs; leaving sets out favours strong recruitment in all forms; all intervals of 95% held the true B0, so they are too wide here.

## What to know

* npo-swo: priors other than those of the table are removed, and three selectivity parameters that every fit
  takes to a bound are held at the stored fit. Some other selectivity parameters hardly change the objective, so
  the Hessian is not positive definite; the standard errors there are approximate. Gradients are below 1e-7, but in
  the fits at 3% of the weight with SD 1.5 and the start x 3 (0.02 to 0.04). Four of its 36 fits do not pass the fit check (one with SD 5, three with SD 1.5).
* No model was made with `opal_config()` itself. They are imports with the default preset's rules, as in the study of #304.

## Files

`common.R` (models), `01-fit.R` (one model and start, six fits), `run-all.sh` (all of them; about an hour), `02-table.R`,
`03-depleted.R`, `04-hyperstability.R`, `05-condition.R <model>`, `06-optima.R <model> [n]`, `07-starts.R`,
`08-laplace.R <model>`, `09-laplace-simulation.R <first> <last> <sd> ...`, `10-joint.R`.
Fits in `results/`, all changes in `summary.csv`. opal: `tmp-302-catchability-unit` at the commit
"Default start of the uncentred catchability from the unfished stock".
