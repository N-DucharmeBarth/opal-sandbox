# Derived-quantity uncertainty on io-yft: results

Prototype for #303 (post-fit reporting) and the reference-point work. Model: the stored io_yft age-SF fit (`inst/extdata/io_yft_age_sf_fit.rds`; 256 time steps, 28 ages, 20 fisheries, 1 season, 319 fixed effects, no random effects). opal dev 5911102 (0.2.2), R 4.6.2, RTMB 2.0. One core of a cloud container; timings move by 20-40% between runs (taping times in particular), so read them as orders of magnitude. Engine changes are in a local copy only (`engine/`); nothing was pushed to opal.

## Summary

* **Post-fit route works.** Adding reported quantities to a copy of the fitted object and rebuilding at the stored parameters gives a bit-identical objective, a gradient difference of exactly 0, and estimates and SEs identical (difference 0) to a build that had the reports on from the start.
* **The cost is the re-tape, not the Hessian.** `sdreport()` re-tapes the model with `ADreport = TRUE`: 8-17 s here, whatever is reported. The Hessian (`optimHess`, 319 parameters) is 5 s, and each reported value adds only about 1.5-2 ms. DESIGN §5.7's 0.02-0.06 s per value is 10-30 times too high for this model; per-value cost is irrelevant until tens of thousands of values.
* Reusing a stored Hessian saves only the Hessian share: about 3-5 s of 18-22 s. Numbers-at-age for all years (7168 values) adds about 10 s to `sdreport` (28.6 s against 18.8 s with the Hessian reused) and costs no more tape time.
* **Guard.** A configuration hash that leaves out `outputs`, plus the existing objective check at the stored optimum, refused a changed prior and a changed likelihood weight, and accepted an outputs-only change. The objective check alone also catches both, but cannot catch a change that leaves the objective unchanged at the optimum, so the hash is the primary guard.
* **Draws path:** 0.135-0.147 s per draw (200 draws 29 s, 1000 draws 135 s); about 0.1 s of that is rebuilding the history with `report()`, 0.033 s the grid search. Draw SDs of MSY, B_MSY and U_MSY are within 3% of the delta-method SEs; SDs of spawning biomass and depletion are 20-40% above them, and of terminal B/B_MSY 32% above.
* **In-model Newton solver is feasible.** 6 Newton steps from a fixed start (0.05) reproduce `opal_msy()`'s grid to 1e-8 relative, ADREPORT MSY, B_MSY, R_MSY, U_MSY and terminal B/B_MSY, give SEs within 2-3% of the draws for MSY quantities, and add no measurable cost to fn/gr. About 90 lines of engine code. Verdict: **worth taking into stage 1b**, provided a bound clamp and a convergence flag are added (below).

## Task 1: delta path

Build cost and the effect of the reported set (`scripts/01-delta-path.R`, `01b-sdreport-cost.R`). The stock model reports 1028 values (four series).

| reported set (extra values) | tape, s | sdreport, Hessian reused, s | sdreport, Hessian recomputed, s | gradient diff |
| --- | --- | --- | --- | --- |
| stock four series only (0) | 18.7 | 18.8 | 22.3 | n/a |
| + recruitment (256) | 15.0 | 18.1 | 20.4 | 0 |
| + numbers, ages 4-10, all years (1792) | 9.2 | 12.7 | 17.4 | 0 |
| + vulnerable biomass, fishery 1 (256) | 8.3 | 9.1 | 13.7 | 0 |
| + numbers, all ages, all years (7168) | 15.1 | 28.6 | 26.4 | 0 |
| all of the above (10500 in total) | 7.8 | 24.6 | n/a | n/a |

Notes: the "tape" column is the model rebuild at the stored parameters, which includes the objective check against the stored optimum (the first column drifts between 8 and 19 s with machine load; it is the same operation). `getReportCovariance = FALSE` was used in the cost split (the covariance of 8000 values is 0.5 GB and adds 1-4 s).

Where the `sdreport` time goes (`01b`, `getReportCovariance = FALSE`, Hessian reused):

| reported values | ADREPORT tape, s | sdreport total, s | sdreport minus tape, s |
| --- | --- | --- | --- |
| 1028 | 16.9 | 18.1 | 1.2 |
| 1284 | 13.9 | 15.2 | 1.3 |
| 2820 | 14.2 | 19.9 | 5.7 |
| 8196 | 11.2 | 28.1 | 16.9 |
| 8708 | 8.5 | 25.6 | 17.1 |

So: fixed about 9-17 s (re-taping), then about 2 ms per value above roughly 1000 values. Time for one extra series of a few hundred values: not measurable above the fixed cost. Hessian: `optimHess` 5.1 s (about 640 gradient calls at 8 ms); stored as a dense 319 x 319 matrix it is 0.8 MB.

Equality with a build that has the reports on from the start (parameters taken from the unfitted start, evaluated at the stored optimum, all 10500 values on): objective difference 0, maximum estimate difference 0, maximum SE difference 0. Recomputing against reusing the Hessian gave the same estimates and SEs (the stored Hessian is the same `optimHess` result).

Guard (`config_hash()` in `scripts/common.R` hashes the same target as opal's identity, with the outputs keys removed from `data`):

| change to the fitted object | hash excluding outputs | objective check at stored parameters alone |
| --- | --- | --- |
| extra reported quantities only | same, accepted | accepted |
| prior on `log_B0` tightened (sd 1 to 0.5) | differs, refused | refused (rebuilt objective differs from the stored one) |
| `lambdas$lf[1]` set to 2 | differs, refused | refused |

## Task 2: draws path

Draws: normal, mean the stored optimum, covariance `solve(H)` (Hessian eigenvalues 0.25 to 1.7e4, positive definite). Per draw: `report()` at the draw, then a copy of `opal_msy()`'s per-draw search (grid of 201, `optimise` refinement; `scripts/02-draws-path.R`). Fleet weights: share of the last 40 time steps' catch in numbers (fisheries 11 and 10 have 40% and 18%); year index 256; `u_max` 1. No draw was non-finite or at the bound. Seeds are fixed in the script.

| draws | total, s | per draw, s |
| --- | --- | --- |
| 200 | 29.4 | 0.147 |
| 1000 | 134.8 | 0.135 |

At the MLE: `report()` 0.133 s, MSY search 0.033 s.

| quantity | MLE (grid) | draws, mean | sd | 5% | 50% | 95% |
| --- | --- | --- | --- | --- | --- | --- |
| MSY | 150470 | 150622 | 11316 | 133562 | 150062 | 170734 |
| B_MSY | 1.174e6 | 1.180e6 | 9.04e4 | 1.049e6 | 1.176e6 | 1.342e6 |
| U_MSY | 0.1462 | 0.1446 | 0.0035 | 0.1394 | 0.1442 | 0.1510 |
| terminal B / B_MSY | 1.350 | 1.589 | 0.162 | 1.340 | 1.584 | 1.875 |

P(B < B_MSY): 0 of 200 and 0 of 1000 draws. (The terminal-B draw mean is 18% above its MLE; the stock is not close to B_MSY by this definition, so the probability is robustly zero here.) With 200 draws the SDs are within 5% of the 1000-draw values.

Delta-method SE (from `sdreport`, Hessian reused) against the 1000-draw SD:

| quantity (time step) | MLE | delta SE | draws SD | draws / delta |
| --- | --- | --- | --- | --- |
| spawning biomass (1) | 4.100e6 | 3.10e5 | 3.19e5 | 1.03 |
| spawning biomass (64) | 3.972e6 | 5.40e5 | 6.55e5 | 1.21 |
| spawning biomass (128) | 3.709e6 | 3.20e5 | 3.96e5 | 1.24 |
| spawning biomass (192) | 2.117e6 | 2.07e5 | 2.57e5 | 1.24 |
| spawning biomass (256) | 1.494e6 | 1.78e5 | 2.19e5 | 1.23 |
| spawning biomass (257, terminal) | 1.585e6 | 1.93e5 | 2.39e5 | 1.24 |
| static depletion (64 / 128 / 192 / 256 / 257) | | | | 1.24 / 1.31 / 1.39 / 1.32 / 1.33 |

The draws are normal in the unconstrained parameters and the report is nonlinear in 256 recruitment deviations, so the draw means sit above the MLE (spawning biomass at step 64: 4.63e6 against 3.97e6) and the draw SDs above the linearised SEs. I did not test which of the two is closer to the truth (that needs MCMC); the point is that the two routes differ by up to 40% for the biomass series and by 2-3% for the MSY quantities.

## Task 3: in-model Newton solver

Local engine copy (`engine/engine-prototype.patch`, new file `engine/msy-newton.R`), data switch `msy_switch` (+ `msy_fleet_weights`, `msy_start`, `msy_nsteps`, `msy_deriv`). The equilibrium yield `Y(u)` is written with the model's own AD quantities (selectivity and weight at the chosen year, M, spawning potential, alpha, beta), reduced by the fixed fleet weights to two age vectors. dY/du and d2Y/du2 come from **nested AD**: `MakeTape` of Y, `jacfun()` for the gradient, then the `jacfun()` of the first component of that gradient for the curvature. RTMB differentiates through these nested tapes, so the delta-method SEs include the dependence of the Newton iterates on the parameters. A central-difference version (`msy_deriv = "cd"`, 3 yield evaluations per step) is in the same file.

Agreement at the MLE (6 steps from 0.05) with the grid of `opal_msy()` (task 2 copy):

| quantity | Newton | grid | relative difference |
| --- | --- | --- | --- |
| MSY | 150470.3 | 150470.3 | 2e-16 |
| B_MSY | 1174420.7 | 1174420.7 | 2e-08 |
| R_MSY | 88707.3 | 88707.3 | 3e-09 |
| U_MSY | 0.1462468 | 0.1462468 | 1e-08 |
| terminal B / B_MSY | 1.349925 | 1.349925 | 2e-08 |

Delta SE against the 1000-draw SD (task 2):

| quantity | delta SE | draws SD | draws / delta |
| --- | --- | --- | --- |
| MSY | 11072 | 11316 | 1.02 |
| B_MSY | 87798 | 90367 | 1.03 |
| R_MSY | 6692 | 6880 | 1.03 |
| U_MSY | 0.00360 | 0.00352 | 0.98 |
| terminal B / B_MSY | 0.1228 | 0.1617 | 1.32 |

The terminal B/B_MSY gap is the terminal biomass's (1.24 in the table above) plus its covariance with B_MSY.

Steps and start (absolute error of U_MSY against the converged value, `03-newton-solver.log`):

| start \ steps | 2 | 3 | 4 | 6 | 10 |
| --- | --- | --- | --- | --- | --- |
| 0.02 | 1.5e-2 | 1.0e-3 | 5.3e-6 | 1.9e-9 | 1.9e-9 |
| 0.05 | 6.1e-3 | 1.8e-4 | 1.7e-7 | 1.9e-9 | 1.9e-9 |
| 0.20 | 1.3e-3 | 8.3e-6 | 1.5e-9 | 1.9e-9 | 1.9e-9 |
| 0.30 | 6.4e-2 | 1.8e-2 | 1.5e-3 | 1.3e-9 | 1.9e-9 |

(1.9e-9 is the optimiser tolerance of the reference, not the solver.) Starts 0.01-0.30 converge within 6 steps. Start 0.4 reaches 0.1454 after 6 steps; start 0.5 gives -0.07 after 6 steps and 0.1446 after 10; start 0.7 jumps to 3.37, where seasonal survival is negative (invalid). In the model, 3 steps from 0.05 gave U_MSY 0.14606 (1.7e-4 low) with the same SEs to 3 digits; 6 and 10 steps, and start 0.3, are identical to 7 digits (SE of MSY 11071.54 in all of them).

Cost, switch off against on (`03-newton-solver.log`): tape 21.4 s against 18.0 s (noise in the tape time), gradient 4.46 ms against 4.62 ms, objective and gradient bit-identical (difference 0). `fn` timings are unreliable (repeated calls at the same parameters are cached by TMB); the gradient is the honest measure. The solver is not on the objective's tape path (ADREPORT only), so it costs nothing per evaluation, and costs at `sdreport` time about the same as any other ADREPORT. The central-difference variant: estimates within 1.5e-7 and SEs within 2e-7 relative of nested AD; same cost.

Failure modes (plain R, same tapes; `scripts/03b-failure-modes.R`, `03-newton-solver.log`):

| case | grid in (0, 1] | Newton (6 steps from 0.05) | comment |
| --- | --- | --- | --- |
| MLE (steepness 0.8) | 0.1450 (grid step 0.0025) | 0.1462 | |
| selectivity x 0.2 | 0.730 | 0.7312 | |
| selectivity x 0.05 (MSY above the bound) | 1.000 (at the bound) | 2.925 | Newton returns the interior stationary point beyond `u_max`: needs a clamp |
| steepness 0.999 (flat curve) | 0.2100 | 0.2104 | fine; curvature is small but nonzero |
| steepness 0.21 | 0.005 | 0.0038 | fine; grid step coarse |
| steepness 0.25 / 0.4 / 0.6 / 0.9 / 0.95 / 0.99 | | match grid to its resolution | |
| only the fishery with the oldest selectivity | 0.2825 | 0.2827 | |
| start 0.5 or more | | diverges or leaves the valid range (above) | needs a safe start or a damped step |

Seasons: with four seasons and three fleets (synthetic inputs, `03c`) the tape equals `.opal_equilibrium()` and Newton equals the optimiser (0.1226576). The io-yft model has one season, so the season loop was not exercised in the model.

Size and readability: `msy-newton.R` is 60 lines including comments (the yield function 20, the derivative tapes 5, the Newton loop 15, two small helpers that exist only because base `c()` and `colSums()` drop the AD class in this context); the hook in `model.R` is 27 lines (reducing fleets, calling the solver, five ADREPORTs); the optional report block in `dynamics.R` 25 lines. Honest reading: the yield function reads like the equations (DESIGN principle 2 holds); the nested `MakeTape`/`jacfun` layer is the one hard-to-read part (a reader must know that the tape output is itself differentiable). The central-difference variant has no such layer and agrees to 2e-7; for readability it is the better first version, and nested AD can replace it later.

What a production version needs:

* **Bound and convergence.** Clamp u (smooth, e.g. `u_max * plogis(z)` solved in z, or a damped step) and return the "at bound" flag, which `opal_msy()` reports today; report the solver residual dY/du as a convergence diagnostic (it should be a data-switched warning, not an error in the objective).
* **Fixed, safe start.** Start 0.05-0.2 is a fixed 6-step recipe here; a start from M (for example a fraction of M) is more portable than a literal. A step cap (such as half the current u) avoids the divergent starts above.
* **Multi-fleet allocation.** Works as is: the fleet weights enter through the two age vectors. Weights must be data (choice of the scientist, as in `opal_msy()`), and per-year or per-block selectivity needs a choice of the reference year, as `opal_msy()`'s `year` does. An allocation estimated inside the model would need a derivative with respect to it and is not covered.
* **Seasons and partitions (DESIGN §6, §7).** Seasons: the loop exists and matches the plain-R equilibrium on a synthetic four-season case; the in-model test with seasons is outstanding. Partitions (sex, area): the reduction to age vectors would become per-partition vectors plus a recruitment split and, for areas, the movement matrix in the per-recruit step; not tried. Anything that makes recruitment depend on more than spawning output (random effects on productivity, regimes) changes the equilibrium definition, and the reference points with it.
* **Random effects:** untested; `hessian.fixed` with a joint precision recomputed by `sdreport` would take the recomputation cost of the Laplace Hessian, which the numbers here do not cover.
* **Recruitment floor.** The solver uses `alpha - beta / spr` without the `max(0, .)` of `opal_msy()`. Where a trial u pushes it negative the solver is outside the valid region anyway; a production version should return NA and a flag instead of continuing.
* **Cost at scale.** About 20 s of tape per `sdreport()` call suggests building the `ADreport` tape once and reusing it for several reports if #303 offers repeated post-fit reporting.

## Recommendation for #303

* **Hessian storage.** Store the fixed-effect Hessian of the stored optimum in the fit (dense, with the active parameter names and the objective and maximum gradient at which it was taken; 0.8 MB at 319 parameters, growing as n squared, so cap or compress above a few thousand parameters). Use it as `hessian.fixed`. The saving is modest here (3-5 s of about 20), because the re-tape dominates, so storage is a convenience and a guarantee of identical SEs between sessions, not a speed requirement; for models with random effects or a slower gradient it matters more. Recomputing on demand is acceptable if the size is a problem. The check is cheap: positive definite, symmetric, gradient at the stored optimum near zero.
* **Guard.** Two layers: (1) a configuration hash over the target that opal's identity already uses, with `outputs` removed (and anything else that only changes what is reported, never the objective); (2) the existing rebuild-and-compare of the objective at the stored parameters (relative tolerance 1e-6, as `.opal_obj_make_runtime()` does), plus identical active parameter names. Refuse when either fails and say which one. Hash alone is not enough for a hash that excludes something wrongly; the objective check alone misses changes that leave the objective at the optimum unchanged.
* **Report cost.** Document the real cost model: a fixed re-tape (about 10-20 s here, per call) plus about 2 ms per value, and offer a single call for several quantities. Do not budget by value count (DESIGN §5.7's per-value figure).
* **Draws.** Offer draws as the route for functions that are not ADREPORTable (anything grid-searched), at about 0.14 s per draw here, and say that draw SDs of the biomass series exceed delta SEs by 20-40% in this model. Where the quantity can be put in the model, prefer the in-model route.
* **MSY.** If the stage 1b engine has a place for derived equilibrium quantities, the in-model solver (central-difference version first, nested AD as an option) gives MSY, B_MSY, U_MSY and terminal status with delta-method SEs at no objective cost, agrees with the grid to 1e-8 and with the draws to 3%, and keeps `opal_msy()`'s grid as the check and for MCMC. It needs the clamp and convergence flag above.

## Files

* `scripts/`: `common.R` (set-up, config hash), `01-delta-path.R`, `01b-sdreport-cost.R`, `02-draws-path.R`, `03-newton-solver.R`, `03b-failure-modes.R`, `03c-seasons-check.R`. Run from outside the repository root with R `--no-init-file`; `PROTO_SCRATCH` points at a folder holding `lib-dev/` (opal dev installed) and `lib-local/` (the patched copy installed); `engine/README.md` says how to build both.
* `engine/`: `engine-prototype.patch` (against dev 5911102; `R/dynamics.R`, `R/model.R`, new `R/msy-newton.R`), `msy-newton.R`.
* `output/`: raw results (`.rds`, the solver log). The Hessian is not committed (it is rebuilt by script 01).

## MCMC (follow-up)

How the in-model solver behaves on posterior draws (`scripts/04-mcmc-timing.R`, `05-mcmc-solver.R`). The solver code was extended in the local copy for this: `msy_u_max` (smooth clamp of every Newton iterate to [1e-4, u_max], here 1), the solver quantities also REPORTed (so `report(draw)` returns them), and a convergence residual `|dY/du| * u / Y` (converged when below 1e-6). Fixed 6 steps; start from data (`msy_start`).

**Draws.** No bundled object has usable stored draws for this model (the bundled `mcmc_fit.rds` does not load in dev as an io_yft object), so I ran `SparseNUTS::sample_snuts` on the stored fit with the solver switch off: 2 chains, 250 warm-up, dense metric from the stored Hessian (`Qinv`), `skip_optimization = FALSE`, seed 20261217; 1000 draws retained (500 per chain; SparseNUTS returned 500 per chain for `num_samples = 250`, I did not chase why), 202 s. A first attempt with the `stan` diagonal metric (opal's default) had not finished 2 x 150 iterations in 25 minutes (deep trees at 319 parameters, about 5-9 ms per gradient), so I stopped it. The sampler ignores bounds in this set-up. The draws were not checked for convergence (no R-hat or ESS stored): they are test draws, not an assessment posterior.

**Sampling time, switch off against on** (same seed and settings, 2 chains x (50 warm-up + 50), includes the optimisation and the tape):

| switch | seconds |
| --- | --- |
| off | 63.5 |
| on (6 Newton steps, nested AD) | 68.4 |

The difference (8%) is within the run-to-run spread of this machine (the tape alone varies by 5 s). The solver is outside the objective's tape path, so the sampler's gradient cost is unchanged; objective and gradient were bit-identical with the switch on and off at draws 1, 100, 250, 400 and 500 (difference 0 for both).

**Per draw** (`report()` at the draw; mean over 1000):

| item | seconds per draw |
| --- | --- |
| `report()`, switch off | 0.108 |
| `report()`, switch on, start 0.05 | 0.114 |
| `report()`, switch on, start = MLE U_MSY (0.14625) | 0.112 |
| grid search (`opal_msy()` copy, 201 points + refinement) | 0.019 |

So the solver adds about 0.004-0.006 s per draw (the tape build is a one-off of about 18 s per object); the grid adds 0.019 s. Both are small against the 0.1 s of rebuilding the history.

**Convergence, clamping and agreement with the grid** (1000 draws; U_MSY ranged 0.137-0.157, so no draw came near the bound):

| start | non-converged (residual above 1e-6) | clamped | non-finite | max rel. diff MSY | max rel. diff U_MSY | share above 1e-6 (MSY / U_MSY) | max rel. diff terminal B/B_MSY |
| --- | --- | --- | --- | --- | --- | --- | --- |
| fixed 0.05 | 0 | 0 | 0 | 1.2e-15 | 3.6e-8 | 0 / 0 | 4.7e-8 |
| MLE U_MSY | 0 | 0 | 0 | 1.2e-15 | 3.6e-8 | 0 / 0 | 4.7e-8 |

The largest residual was 1.2e-11. The two starts agree to the printed digits (the 3.6e-8 in U_MSY is the tolerance of the grid's `optimise`, not of the solver). The grid had no draw at the bound either. The MLE start buys nothing here; the fixed 0.05 is enough for this posterior.

**Posterior summaries** (identical from the solver and from the grid to the digits shown):

| quantity | mean | sd | 5% | 50% | 95% |
| --- | --- | --- | --- | --- | --- |
| MSY | 143847 | 11257 | 126139 | 143300 | 162566 |
| U_MSY | 0.1457 | 0.0031 | 0.1411 | 0.1452 | 0.1512 |
| terminal B / B_MSY | 1.496 | 0.128 | 1.292 | 1.490 | 1.715 |

P(B < B_MSY) = 0 from both (0 of 1000). Against the Hessian-normal draws of task 2 (MSY 150622 +- 11316; terminal B/B_MSY 1.589 +- 0.162), the NUTS draws have a lower MSY mean (-4%), a lower terminal B/B_MSY (-6%) and a smaller SD of it (0.128 against 0.162; the delta SE was 0.123).

**Reading.** On posterior draws the solver matches the grid and costs less per draw on top of `report()` (about 0.005 s against 0.019 s for the grid, both small against the 0.1 s history rebuild), with no failures in 1000 draws inside the bounds. This posterior did not reach the cases that differ (draws at the bound, flat curves), so the failure modes above remain the open ones; the clamp and residual flag were exercised only at their no-op setting here (the clamped case was run in plain R earlier, selectivity x 0.05, before the clamp was added).
