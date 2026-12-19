# P3: WCPO bigeye Laplace convergence and a tape diet (stage 1b)

Section for `report-revision.md` (next to §8a). Worker P3, 2026-12-19, sandbox only. Engine: opal upstream `dev` b69f483b (0.2.3) plus `dm-zero-cell.patch` (as W), compression on (`tmbad.sparse_hessian_compress = 1`), zero-cell skip on, `bias_adj_y = 1` (model default), no harvest cap, R 4.6.2, one 4-core 15 GB container. The tape-diet patches (`p3-*.patch`, below) are local to this study. Every timing has the load average of its run; "m" = measured, "e" = estimated. Scripts `scripts/31-*` (P3a), `32-*`, `33-*`, `34-*` (P3b); logs, outputs and the figure sit beside this file.

## Answers

1. **Does WCPO's Laplace fit converge once its ill-posed directions are handled? No (measured).** @@ANS1@@
2. **What can a tape reduction buy? About half of every Laplace call, not a converged fit.** Three exact patches cut WCPO's tape from 2.86 M to 1.60 M lines (-44 %; io-yft 0.82 M to 0.35 M, -58 %) with the objective equal to 3e-12 and the gradient to 3e-11 (relative). On WCPO the steady Laplace objective call goes from 35.9 s to 17.2 s (-52 %), the Laplace gradient from 72.5 s to 44.0 s (-39 %), the steady inner Hessian from 9.6 s to 4.8 s (-50 %), peak memory from 3.0 GB to 1.6 GB (-46 %): one outer iteration (one objective and one gradient call) goes from about 108 s to 61 s (-44 %, m). It cannot buy the iteration count (the fit does not stall on cost per iteration) and it does not change the cost order (the inner Hessian still needs about k sweeps of the tape, k about 268 random effects, so cost stays about k times the tape and a larger model pays about k^2).

## P3a. WCPO convergence

### Ill-posed directions (diagnostics first; m)

Inner (random-effect) Hessian of the Laplace objective at the mode, `rdev_y` over 268 quarter steps (step 1 = 1952 Q1), five smallest eigenvalues and where their eigenvectors load (|loading| > 0.1):

| point | sigma_R | smallest five eigenvalues | largest | condition | where the eigenvectors sit |
|---|---|---|---|---|---|
| start = penalised optimum | 0.6 | 0.866, 1.292, 1.363, 1.378, 1.393 | 526 | 607 | single contrasts between adjacent quarters inside a year: 2004 Q1 against Q2 (0.73, -0.67), 2002 Q1-Q3, 1954 Q3 against Q4, 1999 Q4-2000 Q3, 2011 Q4-2012 Q3 |
| W's (d) end point | 0.804 | 0.0088, 0.440, 0.447, 0.475, 0.497 | 1067 | 1.2e5 | the same kind: 2003 Q4-2004 Q3 (-0.77 on 2004 Q1, 0.60 on Q2), 1999 Q3-2000 Q3, 2008 Q4-2009 Q3, 1997 Q4-1998 Q2, 2000 Q1-Q4 |
| stage-3 iterate (below) | 0.6 | 0.676, 1.09, 1.20 (three computed) | 631 | 935 | 2004 Q1-Q3, 2002 Q1-Q3, 1999 Q4-2000 Q3 |

* **None of the ill-posed inner directions is a terminal or an early deviation.** The share of each eigenvector in the last 8 quarters is 0.00 at both points; the one early direction (1954 Q3/Q4, the third eigenvalue at the start) sits where only CPUE and weight compositions exist and is no smaller than the mid-series ones. The terminal deviations are held up by the prior (curvature 1/sigma_R^2 = 2.8 at 0.6) because the data say nothing about them. So "terminal deviations mapped to 0" cannot remove the small eigenvalues, and it did not (stage 1 below).
* **They are within-year contrasts of recruitment with negative data curvature.** Every eigenvalue below the prior curvature 1/sigma_R^2 means the data part of the Hessian is negative there: 0.866 - 1/0.6^2 = -1.9 at the start (e: this takes the prior as the only sigma-dependent part of the inner Hessian; the bias-adjustment term in recruitment also depends on sigma_R, slightly). The inner problem is convex only while 1/sigma_R^2 exceeds that: sigma_R below about 0.72 at the start point, and at W's (d) end point 0.0088 - 1/0.804^2 = -1.54, i.e. singular at sigma_R = 0.806 (e). **(d) stopped at sigma_R = 0.804, 0.002 from the value at which its own inner problem stops being convex.** As an eigenvalue goes to 0 the Laplace term +0.5 log det of the inner Hessian goes to minus infinity, so the Laplace objective keeps falling towards that boundary: the sigma_R direction has no interior optimum in this region, which is the likely reason (d)'s gradient grew and its objective fell by 0.1 per call (inference from these numbers, not a separate test).
* **Fixed-effect Schur complement at the penalised optimum** (26 fixed effects, rdev marginalised): eigenvalues 0.00074 (`par_sel[16]`, 1.00), 0.0029 (`par_sel[19]`, 1.00), then 0.299 (`par_sel[6]`), 0.424 (`[3]`), 0.495 (`[9]`), 0.503 (`[18]`), 0.808 (`[5]`) up to 2019: condition 2.7e6. The two flat directions are single selectivity parameters (16 and 19), three orders of magnitude below the next; the rest are one selectivity parameter each as well (V's five: 16, 19, 3, 9, 18 all appear).

### Refits (warm start at the penalised fit; Laplace, sigma_R free unless stated)

@@FITTABLE@@

### Why none converged (m, `37-roughness`, `36-dircheck`)

@@ROUGH@@

## P3b. Tape composition and reduction

### Profile (joint objective, tape lines; m)

Components are built by switching the CPUE, length and weight composition likelihoods off one at a time (`cpue_switch`, `lf_switch`, `wf_switch` = 0); the increment over "dynamics only" is that component's share. "Dynamics" includes growth, probability of length at age, selectivity and the population loop.

| | full | dynamics, growth, selectivity | CPUE | length compositions | weight compositions |
|---|---|---|---|---|---|
| WCPO before | 2,863,869 | 756,213 (26.4 %; of which growth + PLA + selectivity 312,250) | 25,462 (0.9 %) | 414,342 (14.5 %) | 1,677,542 (58.6 %) |
| WCPO after (all patches) | 1,603,223 | 139,029 (8.7 %) | 25,462 (1.6 %) | 278,332 (17.4 %) | 1,170,076 (73.0 %) |
| io-yft before | 823,023 | 471,954 (57.3 %; growth + PLA + selectivity 195,339) | 12,501 (1.5 %) | 338,568 (41.1 %) | none |
| io-yft after | 347,035 | 91,493 (26.4 %) | 12,501 (3.6 %) | 243,041 (70.0 %) | none |

![tape share by component](fig-tape-share-by-component.png)

Why the compositions dominate: the tape grows with observation cells. WCPO has 1194 weight observations of 200 bins (238,800 cells, all positive, so the zero-cell skip saves nothing there) and 568 length observations of 95 bins (53,960 cells); each cell costs a matrix-product output, a logarithm, a constant for its count and a product (about 4 lines) once the rebinning and normalisation are batched. The population loop (268 steps, 15 fisheries, 40 ages) cost 444 k lines before and about 40 k after.

### Reductions (each a separate patch; objective identical; tape lines of the joint objective; m)

| patch (file touched) | what it does | WCPO tape | io-yft tape | WCPO Laplace gradient / objective | |
|---|---|---|---|---|---|
| `p3-comp-batch-rebin.patch` (`likelihoods.R`) | rebin, add the constant and normalise every composition row with atomic matrix products per fishery instead of per observation | 2,847,848 (-0.6 %) | not run | not run | **negligible; not kept**: the per-observation likelihood (log, product, constants), not the rebinning, is the cost |
| `p3-pre-fixed-parameters.patch` (`model.R`) | parameters mapped out are replaced by their numeric values so growth, probability of length at age and weights are plain R | 2,863,701 (-0.006 %) | n/a | n/a | tape unchanged (TMBad already folds constants), but it makes the probability-of-length matrix a numeric constant, which `p3-lik` needs |
| `p3-lik-multinomial.patch` (`likelihoods.R`; with pre) | multinomial composition likelihood written for the tape: one product `M c` of the age-structured catch with the constant rebin-times-PLA matrix per fishery, `log(pm)` and a product on the positive cells, `log` of the row sum; numeric evaluations (reports) keep the old code | 2,160,055 (-24.6 %) | 698,450 (-15.1 %) | 49.8 s (-31 %) / 25.3 s (-29 %) | exact (see below) |
| `p3-sel-batched-pla.patch` (`selectivity.R`; with pre) | one atomic product for the length-to-age conversion of all length-based fisheries | 2,765,104 (-3.4 %) | 826,528 (+0.4 %) | not run | marginal; constants of the matrix offset the gain on io-yft |
| `p3-dyn-vectorised.patch` (`dynamics.R`; with pre) | population loop for the tape: exploitable numbers and harvest rates of all fisheries as two matrix-vector products per step; catch at age only for the (fishery, year) cells a composition uses; assumes selectivity and weight constant over years (true of `opal_model`; the sandbox guard is an option) | 2,406,927 (-16.0 %) | 496,756 (-39.6 %) | 60.2 s (-17 %) / 32.9 s (-8 %) | exact |
| the unfished trajectory (`number0`, REPORT/ADREPORT only), optional in `p3-dyn` | not computed while taping | 2,405,611 (-0.05 % more) | no change | | negligible: TMBad already drops unused operations; not recommended (it removes ADREPORT quantities) |
| **lik + sel + dyn (+ pre)** | | **1,603,223 (-44.0 %)** | **347,035 (-57.8 %)** | **44.0 s (-39 %) / 17.2 s (-52 %)** | |

Exactness (m, `33-timing`): at the warm start the joint objective equals the original to 1.4e-12 (WCPO 4087.164083, io-yft 14920.569400) and the Laplace objective to 2.7e-12 (4029.144252; io-yft 14866.538970); the largest gradient difference over all outer parameters is 5.8e-10 (relative 2.5e-11) on WCPO and 2.7e-12 on io-yft. A Laplace fit with the reduced engine reproduces the original first objective to six digits (4031.956844, `31-stage*` logs).

Not done: the brief's MakeTape for one time step. The vectorised loop already reduces the population part to 139,029 lines including growth and selectivity (8.7 % of the WCPO tape), so a tape per step could remove at most that; it would not touch the compositions, which are 91 % of what is left. A tape per observation would put the logarithm cells inside an atomic, shrinking the line count further but not the work done per sweep (e; not tried).

### Time, memory and tape per configuration (m; one process at a time, alone on the machine; load in the last column)

@@TIMING@@

Reading. (i) The patches act on the operations that dominate each part: the composition cells (`lik`) cost WCPO 31 % of the Laplace gradient and 53 % of the inner Hessian with a 25 % shorter tape, more than the lines suggest; the population loop (`dyn`) is cheap per line (the sequential steps) so a 16 % shorter tape gives 8-17 %. (ii) io-yft gains less in time (gradient -22 %, objective -49 %) than in lines (-58 %): its tape is smaller and a larger part of the call is fixed overhead (inner solve, sparse Hessian structure). (iii) Joint gradients (32 ms on WCPO, 10 ms on io-yft) are small against the Laplace gradient (44-72 s): a Laplace gradient is dominated by the inner Hessian and its derivative, which is where the tape size enters, k sweeps deep.

### What the best combination buys per outer iteration, and what it cannot

* **WCPO (m):** objective call 35.9 -> 17.2 s, gradient 72.5 -> 44.0 s, so an outer iteration with one call of each 108 -> 61 s (-44 %); first objective call (taping) 113 -> 35 s; peak memory 3.0 -> 1.6 GB. W's measured 204 s per outer iteration (more objective calls per iteration) would scale to about 115 s (e).
* **io-yft (m):** objective 6.1 -> 3.1 s, gradient 11.4 -> 8.9 s: 17.5 -> 12.0 s per iteration (-31 %).
* **Cannot buy:** the iteration count (P3a: the fits are not limited by 1.8 min per iteration but by an objective that needs tiny steps); the k^2 order (cost is k sweeps of the tape for the inner Hessian, and the tape itself grows with the number of observation cells, which no exact rewriting changes: about 4 lines per composition cell remain); anything on a model whose cost is the number of composition cells rather than the population loop. Further exact reductions would have to drop the constants (a count that enters as a ConstOp) or the logarithm per cell, which needs an atomic with its own derivatives (an engine change, not a patch to the R code).

## Caveats

* All fits ran with the reduced engine (p3-pre + lik + sel + dyn) except stage 1, which used W's engine; the objective is identical to the digits printed (above), so this is the same problem, but the fits are not W's runs. The stage-1 run shared the machine with tape-profile jobs (load 1.9-2.1), so its per-iteration time is not comparable.
* The P3a caps were 30 min (stage 1) and 60 min (stages 2-3); the stage-2 and stage-3 quasi-Newton and finite-difference Newton attempts were stopped by me after 14-18 min once they showed no progress (logs `*-stopped.log`). "Not converged" is a statement about these budgets and drivers, not a proof that no minimum exists.
* The sigma_R singular value (0.72, 0.806) and the claim that the Laplace objective is attracted to it are arithmetic on measured eigenvalues, not a profile over sigma_R.
* The numerical `p3-dyn` assumes time-invariant selectivity and weights; it needs a guard in the engine. `p3-lik` covers the multinomial composition likelihood (both datasets use it), not Dirichlet or Dirichlet-multinomial. ADREPORT quantities of the unfished trajectory are dropped if `opal.p3_skip0` is set (not used in the timings).
* Timings on different containers differ: this session's Laplace gradient on the base engine (72.5 s) is twice W's (35 s); only the ratios within this session are compared.

## Files

`p3-*.patch` (made on top of `dm-zero-cell.patch`; apply in the order pre, lik, sel, dyn; comp is separate and not kept): `p3-pre-fixed-parameters.patch` (`R/model.R`), `p3-lik-multinomial.patch` and `p3-comp-batch-rebin.patch` (`R/likelihoods.R`), `p3-sel-batched-pla.patch` (`R/selectivity.R`), `p3-dyn-vectorised.patch` (`R/dynamics.R`). The patches are gated by options (`opal.p3_fixed`, `opal.p3_fast_lik`, `opal.p3_sel`, `opal.p3_dyn`, `opal.p3_skip0`), off by default, set by the scripts through environment variables (`P3_FIXED`, `P3_LIK`, `P3_SEL`, `P3_DYN`, `P3_SKIP0`).
`scripts/`: `31-common.R` (set-up), `31-eigen.R`, `31-laplace-fit.R` (drivers d, e, default), `31-post.R`, `31-run-final-fits.sh`, `35-newton-*.R` and `35-run-newton.sh` (finite-difference Newton), `36-dircheck.R`, `37-roughness.R`; `32-tape-profile.R`, `32-tape-ops.R`, `32-run-*.sh`, `33-timing.R`, `33-run-*.sh`, `34-figure.R`, `38-summarise-timing.R`. `output/` (all small), `logs/`, `fig-tape-share-by-component.png`.
