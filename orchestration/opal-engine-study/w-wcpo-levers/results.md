# W: engine levers on WCPO bigeye (`opal_baseline`)

Section for `report-revision.md`. Worker W, 2026-12-19, sandbox only. Engine: opal upstream `dev` b69f483b (0.2.3) plus `dm-zero-cell.patch` (`options(opal.skip_zero_cells)`), no harvest cap, installed from a local clone. R 4.6.2. One idle 4-core, 15 GB container, one job at a time; every timing below has the load average of its run (about 1.0 = this one process).

**Answer: no, not today.** The three levers make one outer iteration affordable (about 3.4 min, 2.8 GB peak, tape 2.86 M lines), but the Laplace fit of WCPO bigeye did **not converge**: driver (d) was stopped after 36 outer iterations / 37 gradient calls / 2.04 h with the objective only 6.3 below the start (4029.14 -> 4022.82) and the gradient growing to 2.8e3; a default-driver run (12 iterations) and a capped-scale variant (d', 18 gradient calls, 50 min) were equally unfinished. The limit is the number of outer iterations, not the cost of one. No converged fit exists, so no B0, depletion or sigma_R is a result; the numbers at the stopping points are given as such.

## What was run

| step | what | script, log |
|---|---|---|
| 1 | penalised fit: `opal_fit(opal_obj(opal_baseline_data, opal_baseline_parameters, opal_baseline_map, bounds = opal_baseline_bounds), newton_steps = 5)` | `scripts/11-pen-fit.R`, `logs/11-pen-fit.log` |
| 2 | Laplace fit, driver (d): `rdev_y` random, `log_sigma_r` free (log 0.1 .. log 2), warm start at step 1 (fixed effects; `rdev_y` as the inner start), `nlminb(scale = 1/SE)`, SE = sqrt(diag) of the penalised fit's inverse joint Hessian (eigenvalue floor 1e-8 of the maximum; sigma_R SD 0.1), exact SC22 bounds, TMB's own inner solver, `tmbad.sparse_hessian_compress = 1`, zero-cell skip on | `scripts/11-laplace-fit.R`, `11-laplace-post.R`, `logs/11-laplace-fit.log`, `output/11-laplace-d-trajectory.csv` (one row per gradient call) |
| 3a | zero-cell skip on/off | `scripts/11-ablate-zero.R` |
| 3b | compression on/off under `prlimit --as=13958643712` | `scripts/11-memory.sh`, `11-memory-child.R`, `logs/11-memory-*.log` |
| 3c | default driver, 12 outer iterations | `scripts/11-default-driver.R`, `output/11-default-driver-trajectory.csv` |
| extra | d': driver (d) with every SE capped at 1 (not in the brief; run after the others with the time left, cap 3000 s) | `W_SECAP=1 W_TAG=11-laplace-dprime`, `output/11-laplace-dprime-trajectory.csv` |
| diag | finite-difference check of the Laplace gradient | `scripts/11-fd-check.R`, post logs |

Set-up notes. (i) `opal_baseline_data` has no `bias_adj_y`, so the model's default `rep(1, n_year)` applies in both the penalised and the Laplace fit: `bias_adj_y = 1` as asked, no separate arm. (ii) The brief's "stored SC22 fit" is `opal_baseline_parameters`: the penalised refit with the SC22 bounds reproduces it (objective 4087.164083, sigma_R 0.6 fixed), so "penalised" and "stored" are the same point. (iii) A first penalised fit with opal's default bounds (objective 4087.142542, two slots at -7, raw gradient 0.0018; `*-opal-default-bounds.*` files) gave the starting point of the zero-cell ablation only; the Laplace timings of 3a are at that point, the fits start from the SC22-bounds fit. (iv) "Max gradient" below is the raw maximum; the projected one (components pushing out of an active bound set to zero) is stated where it differs.

## Table 1: time, memory and tape per lever

Load average in brackets. "m" measured, "e" estimated.

| lever / item | without | with | change | |
|---|---|---|---|---|
| **zero-cell skip**: tape lines, joint (penalised) objective | 3,703,938 | 2,863,869 | -22.7% | m |
| tape lines, Laplace objective (random-effect build) | 3,704,281 | 2,864,032 | -22.7% | m |
| joint gradient, median of 5 | 43 ms (1.0) | 32 ms (0.6) | -26% | m |
| Laplace gradient, 2 calls | 46.0 s (46.9, 45.1; 1.0) | 35.0 s (34.5, 35.5; 1.0) | -24% | m |
| Laplace objective call incl. inner solve, 2 calls | 101.8 s | 74.3 s | -27% | m |
| first Laplace objective call incl. taping | 169.6 s | 117.6 s | -31% | m |
| peak resident set of that process | 3.82 GB | 2.97 GB | -22% | m |
| **Hessian compression**: peak resident set, random-effect build + one objective call | **> 13 GB cap**: the call returns NaN at the cap (9.2 GB resident when it failed, twice); without the cap the kernel kills it at 15 GB | **2.77 GB** (steady 1.2 GB), 143.5 s (0.2) | >= 4.7 times less | m |
| **driver**: cost of one outer iteration | default 243 s (2917 s / 12 iterations, 26 objective and 13 gradient calls; 1.1) | (d) 204 s (7330 s / 36 iterations, 61 objective and 37 gradient calls; 1.0-1.1) | -16% | m |
| time for 36 outer iterations | default 2.43 h | (d) 2.04 h; (d) without zero-cell skip 2.67 h | | default: e (243 s x 36); without skip: e (7330 s x 1.31, the gradient ratio); (d): m |
| time to a converged fit | not reached by any | | | |
| penalised fit (step 1) | | 75 s incl. build (13 + 10 nlminb iterations, 2 Newton steps; peak 1.9 GB; 0.9) | | m |

Reading. The zero-cell skip is the one lever with a clear effect on speed (about a quarter of every gradient and objective call, as V found on the tape). Compression decides whether the build fits at all: this is the reason the fit can run in 15 GB. The driver lever is not visible here: from the same warm start the unscaled default was ahead of (d) at equal iteration counts (objective 4025.28 against 4025.62 at 13 gradient calls) though it costs more per iteration (more objective calls per iteration). The default start is the stored `opal_baseline_parameters`, which is the penalised optimum, so both drivers start at the same point and differ only in the scaling.

![fig](fig-time-per-configuration.png)

`fig-time-per-configuration.png`: wall time for the same 36 outer iterations (estimated bars in yellow, marked) and peak memory with and without compression.

## Table 2: the Laplace runs and where they stopped

| run | outer iterations | gradient / objective calls | wall time | objective | max gradient (raw) | load |
|---|---|---|---|---|---|---|
| start (penalised fixed effects, Laplace objective) | 0 | | | 4029.144 | 23.3 | |
| (d) | 36 | 37 / 61 | 7330 s | 4022.819 | 2843 | 1.0-1.1 |
| default driver | 12 | 13 / 26 | 2917 s | 4025.279 | 7.1 | 1.1 |
| d' (SE capped at 1) | 17 | 18 / 29 | 3007 s (cap) | 4024.930 | 10.5 | 1.1 |

(d) never reached convergence: it was stopped by me at 02:16 because the gradient had grown from 12 (call 28) to 42, 91, 112, 205, 386, 467, 797 and 2843 while the objective fell by about 0.1 per call (nine calls of growth; the 3 h cap I had set was not reached). The trajectory is in `output/11-laplace-d-trajectory.csv`. The rest of the table is compared at (d)'s last iterate because there is no optimum: the default driver's end point lies at most 1.26 SE (median 0.23 SE; one parameter beyond 1 SE) from it, 2.46 objective units above it. (d)'s last iterate is itself at most 2.9 SE from the penalised fixed effects (sigma_R 2.9 SE, log B0 1.3, the rest <= 1.1).

The extrapolation asked for in 3c cannot be made honestly: neither driver converged, so there is no iteration count to multiply by the per-iteration cost. What is known is a lower bound: more than 2.0 h (36 iterations) for (d), and by the 36-iteration extrapolation (e) about 2.4 h for the default.

## Diagnostics (first)

| | (d) at stop | d' at stop | at the start (V, `10-wcpo-diagnostic.R`) |
|---|---|---|---|
| max gradient, raw (= projected; (d) has one `par_sel` slot at a bound, d' none) | 2843 (`par_sel[12]`; then `par_sel[14]` 1439, `[13]` 1018, `[4]` 946, `log_B0` 726) | 10.5 (`par_sel[12]`, `[14]` 7.0, `[4]` 4.8) | 23.3 |
| analytic against central-difference gradient (h = 1e-3) on the largest component | -2843 against +306: **disagree** | -10.486 against -10.481: agree | `log_sigma_r` -23.3362 against -23.3362 and `log_cpue_q[1]` 19.1300 against 19.1300 (this run; h = 1e-3 and 1e-4) |
| random-effect Hessian at the mode: eigenvalues, condition | 0.0088 .. 1067, **1.2e5** | 0.35 .. 808, 2.3e3 | condition 607 |
| fixed-effect Hessian, Schur complement of the joint Hessian (27 parameters) | indefinite: eigenvalues -239 .. 2.0e3 (also without the slot at its bound) | indefinite: -1.05e3 .. 2.0e3 | positive definite at the penalised optimum (5e-4 .. 2e3) |
| pdHess | not positive definite | not positive definite | |

None of these is a converged-fit diagnostic: both points have gradients far from zero, so an indefinite Schur Hessian is not a statement about the optimum (the Schur complement is of the joint Hessian, an approximation of the Laplace Hessian). What they do show: the analytic gradient is exact at the warm start (6 digits), so the early slow progress is the optimiser, not a wrong gradient; for (d) the gradient and objective stopped being consistent in the region it reached (random-effect Hessian nearly singular, minimum eigenvalue 0.0088 against the prior curvature 1/sigma_R^2 = 1.5), so its last calls were not informative; d' stayed in a region with a consistent gradient but moved 0.01-0.05 objective units per call at gradient about 10-12. No final-gradient polish was done (the brief's rule applies to a converged fit).

## Quantities (not-converged points; for orientation only)

| | penalised = stored SC22 | (d) at stop | d' at stop |
|---|---|---|---|
| objective | 4087.164 (joint, sigma_R 0.6 fixed) | 4022.819 (Laplace) | 4024.930 (Laplace) |
| B0 | 872,992 | 771,741 | 791,080 |
| terminal spawning biomass | 172,263 | 123,231 | 137,840 |
| terminal depletion (SSB / B0) | 0.197 | 0.160 | 0.174 |
| sigma_R | 0.6 (fixed) | 0.804 | 0.723 |
| standard deviation of the 268 deviations | | 0.395 | 0.363 |
| MSY (model units; opal's equilibrium, catch-weighted fleet weights, last-year selectivity) | 25,600 | 23,102 | 23,343 |
| terminal SSB / SSB_MSY | 1.08 | 0.86 | 0.95 |
| u_MSY | 0.61 | 0.58 | 0.60 |

Both runs are heading to a larger sigma_R (0.72-0.80 against the fixed 0.6) and a lower B0 and depletion; whether the converged Laplace values lie there is not known. The Laplace objective is not comparable with the joint one (different quantity). MSY is computed by me from the report with `opal:::.opal_equilibrium` (the engine of `opal_msy`) because `opal_msy` needs a fitted `opal_obj`; fleet weights are the shares of total observed catch weight.

## Caveats

* No converged Laplace fit; nothing here supports a claim about the Laplace estimates. The stop of (d) was a judgment (gradient diverging for 9 calls, the 3 h cap not reached); d' hit its 50 min cap. Whether (d) would have recovered is not known.
* The zero-cell and compression numbers were measured at the penalised point of the first (default-bounds) fit; the effect on timing of the 0.02 objective difference is negligible but not zero.
* The estimated bars in the figure are extrapolations of per-call cost, which grew with iterations in (d).
* Memory "> 13 GB": at the 13 GiB address-space cap the build's objective call returns NaN (allocation failure caught inside TMB) after 9.2 GB resident; the uncapped run is killed by the kernel at the 15 GB container limit. The cap is on address space, which exceeds resident set, so the true uncompressed peak lies between 9.2 and 15+ GB.
* Cause of the slow convergence is not established. The five flat selectivity parameters of the penalised Schur complement (condition 3.8e6) and the near-singular random-effect Hessian reached by (d) are candidates; d' (scale capped at 1) behaved better in the consistency check but not in speed.

## Files

`scripts/11-*.R`, `11-memory.sh`; `output/` (`11-pen-summary.rds`, `11-ablate-zero-{on,off}.rds`, `11-laplace-d-trajectory.csv`, `-checkpoint.rds`, `-post.rds`, the same for `dprime`, `11-default-driver-trajectory.csv` and `.rds`, `11-summary-raw.rds`); `logs/`; `fig-time-per-configuration.png` (`scripts/11-figure.R`).
