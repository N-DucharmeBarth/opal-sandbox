# #340 part A: notes

Fork branch `340-random-effects-reference`, rebased onto `upstream/dev` 3a12ea7d; the fits were
made on abd9c282.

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

## Phase 2: results

Full results are on the fork branch `tmp-340-reference-results`.

Terminal values are at the start of the last step (256). NUTS: posterior mean (SD). Laplace
and penalised: estimate (delta-method SE); Laplace depletion and B/B_MSY are bias corrected, the
SEs are those of the uncorrected values. `opal_msy()` gives B/B_MSY one step later (257).

| | B0 (1000 t) | depletion | MSY (1000 t per quarter) | U_MSY | B/B_MSY | sigma_R |
| --- | --- | --- | --- | --- | --- | --- |
| penalised, b = 1 | 4422 (320) | 0.279 (0.032) | 160.9 (11.4) | 0.178 (0.005) | 0.975 (0.111) | 0.6 fixed |
| penalised, bias adjusted | 4052 (293) | 0.304 (0.035) | 147.4 (10.4) | 0.178 (0.005) | 1.064 (0.121) | 0.6 fixed |
| Laplace | 4150 (306) | 0.307 (0.032) | 150.8 (10.9) | 0.177 (0.005) | 1.073 (0.112) | 0.6 fixed |
| NUTS (4 x 1500) | 4110 (302) | 0.303 (0.034) | 150.5 (10.7) | 0.173 (0.005) | 1.057 (0.120) | 0.6 fixed |
| penalised, bias adjusted | 3748 (218) | 0.324 (0.033) | 136.5 (7.7) | 0.177 (0.005) | 1.131 (0.118) | 0.345 fixed |
| Laplace | 3815 (227) | 0.325 (0.032) | 138.8 (8.0) | 0.177 (0.005) | 1.135 (0.111) | 0.345 (0.036) |
| NUTS (4 x 1000) | 3769 (212) | 0.319 (0.033) | 138.3 (7.4) | 0.173 (0.005) | 1.110 (0.116) | 0.346 (0.037) |

* The largest gap to NUTS is U_MSY, 0.8 posterior SD for the penalised and Laplace fits
  alike.
* No parameter is at a bound in any optimised fit, and no draw of the five NUTS runs
  without bounds reaches the harvest cap (largest harvest rate 0.42). SparseNUTS
  does not report non-finite evaluations. 85 to 89% of the draws have at least one
  selectivity parameter outside the optimiser's bounds of -7 to 7 (sampled without bounds). With
  the other draws only, no main quantity of the two references moves by more than 0.09 posterior
  SD.
* sigma_R from the starts 0.4 and 0.9: same optimum (objective 14132.991855, largest
  parameter difference 8e-9).
* The sigma_R prior moves log sigma_R by 0.06 SE (0.3452 with, 0.3431 without), log
  B0 by 0.008 SE and depletion by 0.004 SE.
* A Laplace fit's derived quantities need `sdreport(bias.correct = TRUE)`. At the mode
  of the deviations depletion is 0.281 (sigma_R 0.6); corrected 0.307; NUTS 0.303.
  Draws from the joint normal approximation are no substitute (mean 0.346).

**Convergence, worst main quantity (U_MSY each time)**

| Run | adapt_delta | R-hat | bulk ESS | divergent |
| --- | --- | --- | --- | --- |
| nuts-fixed, 4 x 1000 | 0.90 | 1.013 | 389 | 98 (2.5%) |
| nuts-fixed-long, 4 x 1500 | 0.98 | 1.004 | 774 | 20 (0.3%) |
| nuts-estimated, 4 x 1000 | 0.95 | 1.006 | 482 | 31 (0.8%) |

`nuts-fixed` misses the limits, so `nuts-fixed-long` is the reference. A few selectivity
parameters mix poorly (long run: R-hat to 1.015, bulk ESS from 186; sigma_R estimated: 1.030,
85): two selectivity shapes fit about equally well. B0 and depletion differ little between them
(4.10 against 4.14 million t; 0.302 against 0.298). E-BFMI is 0.93 or more, and 0.47 to 0.49
with sigma_R estimated.

**Laplace check.** 120 data sets simulated at the Laplace estimates (4 seeds, about 40 min on 4
cores). Mean gradient of all 55 fixed effects, prior part removed: p = 0.27 (Hotelling's
F; TMB's chi-squared test rejects falsely here, 2e-6, and 8e-7 for the control). Control on the
joint density, which has no approximation: p = 0.24. Implied bias: log B0 -0.01 SE (Monte Carlo
error 0.09), log sigma_R -0.08 (0.09), largest of any parameter -0.22 (0.08, a selectivity
parameter). The joint test finds a bias of 0.5 SE only 52% of the time, so the values per
parameter are the stronger evidence.

**Metric comparison.** sigma_R 0.6, no bounds, adapt_delta 0.9, 4 x 1000 draws, one run each.
U_MSY is the slowest main quantity every time. ESS is bulk ESS; "all in" counts the warm-up.

| Metric | warm-up | gradients per draw | U_MSY ESS | R-hat | ESS per 1000 gradients | all in | worst parameter ESS | divergent |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| dense, Hessian | 500 | 81 | 389 | 1.013 | 1.2 | 0.71 | 42 | 98 |
| diagonal, Hessian | 150 | 125 | 1185 | 1.003 | 2.4 | 2.0 | 216 | 60 |
| stan (opal's default) | 500 | 129 | 1786 | 1.003 | 3.5 | 1.7 | 816 | 41 |

**Recommendation: keep `metric = "stan"` as the default, and fix the starts (finding 1) or
sample without bounds (#365).** It is best or level for the slowest quantity, the only one with
ESS above 400 for all 310 parameters, and needs no Hessian. The diagonal metric is close; with
one run each their order is uncertain. The dense metric is best for B0 (6.7 ESS per 1000
gradients against 4.4 for stan) but slow for U_MSY and some selectivity. This is one model; a
change of the default is the user's decision, and none is proposed.

Pooled, these three runs are within 0.05 posterior SD (2.8 Monte Carlo errors) of
`nuts-fixed-long` for all main quantities. Most are slightly lower, but they are strongly
correlated: over all 310 parameters the differences have SD 1.02 in Monte Carlo errors, as
expected. For the main quantities the largest difference of a single run is 2.9 errors, inside the proposed limit of 4.

An earlier stan run with bounds started at the wrong place (finding 1) and says nothing about
the metric; it is kept as `metric-stan-wrong-starts`.

**Test.** `test-io-yft-random-effects.R` (extended): 50 s on the idle machine, 12 expectations
(one is `opal_msy()` at a stored draw). Fails when the MSY yield is 1.5 times too large (1
expectation), and (4 or 5 expectations) when the recruitment bias factor is 0.49 instead of 0.5, and when sigma_R
is dropped from the normalising constant of the deviations' prior. Run by hand it needs
`NOT_CRAN=true` as well as `OPAL_EXTENDED_TESTS=true`; otherwise it is skipped without a failure.

**Reference points for part B.** `fits$<fit>$point` of the cache holds every free parameter, b,
sigma_R and the SEs; Laplace fits also have the Hessian of the fixed effects. On `dev` 3a12ea7d all
five objectives, rebuilt from the repository's files alone, are identical to the stored ones
(difference 0). The two MCMC references have means, SDs, quantiles and correlations of all
parameters. Their full draws are only on `tmp-340-reference-results`; the script remakes them.

**Penalised refits need b held.** b off by 0.001 (the stopping rule of `opal_bias_adjust()`) moves
B0 by 2.0e-4. With b held, a refit from the b = 1 fit gives the same B0 to 2e-15 (90 s).

**Review of 05fe0e9b** (`review.md`): all ten findings and the nits are done. The quantities were
recomputed from the stored fits and draws; only B/B_MSY changed. No fit was repeated.

### Findings about opal, for possible issues

1. (`issue-draft-45-mcmc-start-bounds.md`) **`opal_mcmc()` starts the chains in the wrong place when the object has finite bounds,
   which is its default (`metric = "stan"`, `init = "auto"`).** SparseNUTS and StanEstimators
   take starting values on the unbounded (logit) scale when bounds are given; `opal_mcmc()`
   passes natural values. Here log B0 = 15.30 with bounds 0 and 22 started at 21.999995 =
   22 plogis(15.30), B0 about 3.6 billion t, and no chain reached the posterior in 300
   iterations. A two-parameter RTMB model without opal shows the same (start 15, first draw
   21.99999; 14.9 when the start is converted; 15.1 without bounds), also for
   `init = "last.par.best"`. Converting the starts with
   `qlogis((p - lower) / (upper - lower))` is not a fix: StanEstimators also evaluates the
   model at the values as they are, which gives NaN here, and the run stops. What works is to
   sample without bounds (#365 proposes that). Seen with SparseNUTS 1.0.2 and StanEstimators
   0.4.0. opal's stored posteriors are
   fine (checked by the orchestrator), and `opal_check()` fails the run that did not arrive
   (R-hat of log B0 2.7).
2. `simulate()` returns no length data at all when one fleet's samples are switched off
   (`use = FALSE`): RTMB drops a data vector that is simulated only in part, with no
   message.
3. `RTMB::checkConsistency()` in its fast mode stops on an opal object with priors: it
   puts the observations in front of the parameters, and opal finds the parameter of a
   prior by its position.
4. The Laplace build of 256 deviations needs `TMB::config(tmbad.sparse_hessian_compress
   = 1)` (1.45 GB instead of over 14 GB); opal does not set it.

The script works around all four; none is changed in opal here.
