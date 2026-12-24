# #340 part A: notes

Fork branch `340-random-effects-reference` from `upstream/dev` abd9c282.

## Phase 1: plan (2026-12-24)

**Model.** The refined model of the article `io-yft-new-interface`, data unchanged. 310 free parameters with sigma_R fixed: 256 recruitment deviations, B0, 4 catchabilities, 49 selectivity values. Reasons: it is documented and built with today's interface; the fishery without compositions shares another fishery's selectivity, which removes the worst mixing of the December trial (first model of the article, R-hat 1.48); it is close to C2 (B0 within 0.1%, terminal depletion within 2%), whose legacy layout goes with #309. One change: the bias adjustment ramp is left out, so b is set per fit.

**Fits**

| | sigma_R | b |
| --- | --- | --- |
| Penalised | 0.6; again at the Laplace estimate | `opal_bias_adjust()` until settled; b = 1 also kept, to show its effect |
| Laplace | 0.6; estimated | 1 |
| NUTS, joint density | 0.6; estimated | 1 |

sigma_R is not estimated in a penalised fit: `prs/sigma-r-penalty/results.md` shows that estimate is far too low or zero.

**Priors.** Every free parameter has a proper prior except sigma_R:

| Parameter | Prior (scale it is sampled on) | Optimiser bounds |
| --- | --- | --- |
| log B0 (1) | normal, SD 1 | 0 to 22 |
| log q (4) | normal, SD 1.5 | 3.7 to 13.0 |
| selectivity (49) | normal, SD 2 | -7 to 7 |
| deviations (256) | normal, SD sigma_R | -5 to 5 |
| log sigma_R (1) | **none** | log 0.1 to log 2 |

With sigma_R fixed the posterior is proper. With it estimated it is not without the bounds, because the likelihood does not go to 0 as sigma_R does. Proposed: lognormal prior on sigma_R, centre 0.6, SD 1 on the log scale (the width of the B0 prior), in the Laplace and the NUTS fit alike.

**Bounds.** SparseNUTS 1.0.2 refuses bounds with a dense metric. The priors are proper, so the draws are made without bounds; the share outside the bounds, and the main quantities from the draws inside only, are reported. The parameters concerned are the double normal plateau slots, which the data hardly inform (posterior SD near the prior's 2).

**Measured** (4 cores, Xeon 2.6 GHz, 15 GB; several jobs at once)

| Item | Time |
| --- | --- |
| Penalised fit from the article's estimates | 104 s |
| Joint gradient; joint Hessian | 14 ms; 6 s |
| Laplace: build, objective, gradient | 91 s, 32 s, 15 s; 1.5 GB |
| NUTS, dense metric, adapt_delta 0.9 | about 120 gradients and up to 3 s per draw; 3 divergences in 100 draws |

Expected: 4 chains x (500 + 1000) about 1 h; a Laplace fit with its Hessian about 1 h.

**Runs.** All in this container, one stage per process, each writing its result at the end; small results pushed here after each stage, full draws to a `tmp-` branch on the fork. Order: penalised, the two Laplace fits, NUTS with sigma_R fixed, NUTS with it estimated, the metric comparison (stan and one alternative), the Laplace check.

**Laplace check.** `RTMB::checkConsistency()` on simulated data (deviations simulated too, possible since #356), about 100 data sets, and the Laplace marginals against the NUTS ones.
