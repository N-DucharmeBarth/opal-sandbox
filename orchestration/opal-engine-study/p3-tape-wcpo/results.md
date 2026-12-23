# P3: WCPO bigeye Laplace convergence and a tape diet (stage 1b)

Section for `report-revision.md` (next to §8a). Worker P3, 2026-12-19, sandbox only. Engine: opal upstream `dev` b69f483b (0.2.3) plus `dm-zero-cell.patch` (as W), compression on (`tmbad.sparse_hessian_compress = 1`), zero-cell skip on, `bias_adj_y = 1` (model default), no harvest cap, R 4.6.2, one 4-core 15 GB container. The tape-diet patches (`p3-*.patch`, below) are local to this study. Every timing has the load average of its run; "m" = measured, "e" = estimated. Scripts `scripts/31-*`, `35-*`, `36-*`, `37-*`, `39-*` to `43-*` (P3a), `32-*`, `33-*`, `34-*`, `38-*` (P3b); logs, outputs and the figure sit beside this file.

## Answers

1. **Does WCPO's Laplace fit converge once its ill-posed directions are handled? Yes once sigma_R is fixed as well, no with sigma_R free (measured).** **With the last 8 deviations fixed at 0, `par_sel[16]` and `par_sel[19]` fixed at their penalised values and `log_sigma_r` fixed at 0.6 (stage 3), W's driver (d) converges**: 31 iterations, 32 gradient calls, 2764 s (load 3-6; about 1 min per iteration alone), objective 4030.3455, max gradient 8.7e-4 (2.7e-5 after one Newton step), analytic gradient confirmed by central differences (h = 1e-5), Hessian positive definite (finite-difference Hessian of the Laplace gradient at h = 1e-5: 0.26 to 1.9e4; Schur complement of the joint Hessian: 0.040 to 2019). With `log_sigma_r` free it does not: stage 1 (30 min) and stage 2 (60 min, sigma_R climbing to 0.71 with the gradient jumping to 93) end unconverged, as W's runs did, and the unscaled default driver on stage 3 had not converged in 60 min (gradient 4.2). So sigma_R is the free direction, but which of the three fixes is necessary was not separated (no run fixed sigma_R alone). The ill-posed directions of the inner problem are not terminal or early deviations but within-year contrasts of recruitment (see below), which stay in the problem and are harmless at sigma_R = 0.6.
2. **What can a tape reduction buy? About half of every Laplace call, not a converged fit.** Three exact patches (`lik`, `dyn`, `sel`, enabled by `pre`) cut WCPO's tape from 2.86 M to 1.60 M lines (-44 %; io-yft 0.82 M to 0.35 M, -58 %) with the objective equal to 3e-12 and the gradient to 3e-11 (relative). On WCPO the steady Laplace objective call goes from 35.9 s to 17.2 s (-52 %), the Laplace gradient from 72.5 s to 44.0 s (-39 %), the steady inner Hessian from 9.6 s to 4.8 s (-50 %), peak memory from 3.0 GB to 1.6 GB (-46 %): one outer iteration (one objective and one gradient call) goes from about 108 s to 61 s (-44 %, m). It cannot buy the iteration count (the fit does not stall on cost per iteration) and it does not change the cost order (the inner Hessian still needs about k sweeps of the tape, k about 268 random effects, so cost stays about k times the tape and a larger model pays about k^2).

## P3a. WCPO convergence

### Ill-posed directions (diagnostics first; m)

Inner (random-effect) Hessian of the Laplace objective at the mode, `rdev_y` over 268 quarter steps (step 1 = 1952 Q1), five smallest eigenvalues and where their eigenvectors load (|loading| > 0.1):

| point | sigma_R | smallest five eigenvalues | largest | condition | where the eigenvectors sit |
|---|---|---|---|---|---|
| start = penalised optimum | 0.6 | 0.866, 1.292, 1.363, 1.378, 1.393 | 526 | 607 | single contrasts between adjacent quarters inside a year: 2004 Q1 against Q2 (0.73, -0.67), 2002 Q1-Q3, 1954 Q3 against Q4, 1999 Q4-2000 Q3, 2011 Q4-2012 Q3 |
| W's (d) end point | 0.804 | 0.0088, 0.440, 0.447, 0.475, 0.497 | 1067 | 1.2e5 | the same kind: 2003 Q4-2004 Q3 (-0.77 on 2004 Q1, 0.60 on Q2), 1999 Q3-2000 Q3, 2008 Q4-2009 Q3, 1997 Q4-1998 Q2, 2000 Q1-Q4 |
| stage-3 iterate (below) | 0.6 | 0.676, 1.09, 1.20 (three computed) | 631 | 935 | 2004 Q1-Q3, 2002 Q1-Q3, 1999 Q4-2000 Q3 |

* **None of the ill-posed inner directions is a terminal or an early deviation.** The share of each eigenvector in the last 8 quarters is 0.00 at both points; the one early direction (1954 Q3/Q4, the third eigenvalue at the start) sits where only CPUE and weight compositions exist and is no smaller than the mid-series ones. The terminal deviations are held up by the prior (curvature 1/sigma_R^2 = 2.8 at 0.6) because the data say nothing about them. So "terminal deviations mapped to 0" cannot remove the small eigenvalues, and it did not (stage 1 below).
* **They are within-year contrasts of recruitment with negative data curvature.** Every eigenvalue below the prior curvature 1/sigma_R^2 means the data part of the Hessian is negative there: 0.866 - 1/0.6^2 = -1.9 at the start, 0.0088 - 1/0.804^2 = -1.5 at (d)'s end point (e: taking the prior as the only sigma-dependent part of the inner Hessian). The inner problem is therefore convex only for sigma_R below a limit that depends on the fixed effects.
* **sigma_R scan at the penalised fixed effects (m, `41-sigma-scan`)**: Laplace objective 4031.957 (sigma_R 0.60), 4030.917 (0.65), 4031.013 (0.70), 4031.850 (0.75); smallest inner eigenvalue 0.867, 0.612, 0.440, 0.329 (data curvature -1.91, -1.76, -1.60, -1.45: it improves with sigma_R, so the limit is not the naive 0.72); 0.5 log det 183.5, 166.7, 151.7, 137.7; at 0.80 the inner problem returns a non-finite Hessian and the scan stops. So at this point the sigma_R profile has an interior minimum near 0.65-0.70 (a fall of 1.04 from 0.60), and the inner problem breaks down between 0.75 and 0.80. W's (d) reached 0.804 with a different set of fixed effects and a smallest eigenvalue of 0.0088: it ended at the edge of the region where the Laplace objective can be evaluated (consistent with its diverging gradient; the cause was not tested further).
* **Fixed-effect Schur complement at the penalised optimum** (26 fixed effects, rdev marginalised): eigenvalues 0.00074 (`par_sel[16]`, 1.00), 0.0029 (`par_sel[19]`, 1.00), then 0.299 (`par_sel[6]`), 0.424 (`[3]`), 0.495 (`[9]`), 0.503 (`[18]`), 0.808 (`[5]`) up to 2019: condition 2.7e6. The two flat directions are single selectivity parameters (16 and 19), three orders of magnitude below the next; the rest are one selectivity parameter each as well (V's five: 16, 19, 3, 9, 18 all appear).

### Refits (warm start at the penalised fit; Laplace, sigma_R free unless stated)

Warm start at the penalised fit (stored SC22 fit, W); every run starts from the same Laplace objective, 4031.956844 (stage 1: W's engine; later runs the reduced engine, which reproduces that value to six digits). Stages as in the brief, in order: 1 = last 8 quarters of `rdev_y` fixed at 0; 2 = stage 1 plus `par_sel[16]` and `par_sel[19]` fixed at the penalised values (the two flat Schur directions); 3 = stage 2 plus `log_sigma_r` fixed at log 0.6. "(d)" = W's driver (`nlminb`, scale 1/SE), "default" = `nlminb` unscaled, "(e)" = my projected quasi-Newton started at the Schur-complement Hessian. Max gradient is the raw maximum (no parameter at a bound is pushing out in the runs shown).

| stage | driver | engine | gradient / objective calls | wall time | load | objective | max gradient | sigma_R | outcome |
|---|---|---|---|---|---|---|---|---|---|
| 1 | (d) | W | 9 / 17 | 1855 s (cap 1800) | 1.7-2.2 (shared with tape jobs) | 4029.909 | 9.84 | 0.645 | cap, not converged |
| 2 | (e) | reduced | 4 / 14 | 860 s, stopped by me | 1.0-2.0 | 4029.683 | 232 (a jump after a rejected line search; 13 two calls earlier) | 0.662 | stopped |
| 3 | (e) | reduced | 5 / 15 | 843 s, stopped by me | 1.2-2.6 | 4030.405 | 23 (4.7 at the best point) | 0.600 | stopped, steps rejected |
| 2 | (d) | reduced | 29 / 52 | 3569 s (cap 3600) | 3.5-6.1 (three fits and diagnostics side by side) | 4029.366 | 1.56 (seen 93 at 2832 s) | 0.714 | cap, not converged; sigma_R still rising |
| **3** | **(d)** | reduced | **32 / 49** (31 iterations) | **2764 s** | 3.2-6.1 (same) | **4030.3455** | **8.7e-4** | 0.6 (fixed) | **converged** (`nlminb` convergence 0, "relative convergence (4)") |
| 3 | default | reduced | 41 / 73 | 3590 s (cap 3600) | 3.2-6.1 (same) | 4030.534 | 4.17 | 0.6 (fixed) | cap, not converged |

Load of the last three runs is high because three fits and the roughness diagnostics ran side by side (one core each, 4 cores); the wall times are therefore not the 1-1.5 min per iteration of the quiet-machine timings below. A first 13-minute run of stage 3 (d) is the prefix of the 46-minute one.

**Stage 3 (d), the converged fit: diagnostics (m)**

| check | result (m) |
|---|---|
| convergence of the driver | `nlminb` convergence 0, "relative convergence (4)", 31 iterations, 32 gradient / 49 objective calls |
| max gradient (raw = projected; no parameter at a bound) | 8.7e-4 at the end of `nlminb`; **2.7e-5 after one Newton step** (Hessian from central differences of the gradient, h = 1e-5, step length within the trust radius 1; objective changed by -2.0e-9, predicted -1.7e-9). With the h = 1e-4 Hessian the step gave 3.7e-4 (objective -2.2e-8); with the forward-difference Hessian 8.3e-4 |
| analytic gradient against central differences | agree at h = 1e-5 (-0.000868 against -0.00125 on `par_sel[1]`); at h = 1e-3 the quotient is -5.83 and at 1e-4 -0.040 (curvature, see above), so the check is only meaningful at h <= 1e-5 |
| positive-definite Hessian | **Schur complement of the joint Hessian at the Laplace mode (24 fixed effects): eigenvalues 0.040 to 2019, positive definite, condition 5.0e4**. Finite-difference Hessian of the Laplace gradient: h = 1e-4 indefinite (central -7.5e3 .. 6.8e4; forward -640 .. 1.2e4); **h = 1e-5 central: eigenvalues 0.260 to 1.85e4 on the 24 free parameters, positive definite, condition 7.1e4**: the stricter test, passed only with a step this small |
| inner (random-effect) Hessian at the optimum | eigenvalues 0.650 to 660, condition 1.0e3; smallest three: 0.650 (2004 Q1-Q3), 1.062 (2002 Q1-Q3), 1.178 (1999 Q4-2000 Q3), as at the start |
| objective | 4030.345532 (Laplace); the start was 4031.956844 |

Quantities (m; not comparable in objective across columns: the joint objective of the penalised fit and the Laplace objectives are different quantities):

| | penalised = stored SC22 fit (W) | stage 3 (d), converged | W's (d) at its stop | W's d' at its stop |
|---|---|---|---|---|
| objective | 4087.164 (joint) | 4030.3455 (Laplace) | 4022.819 (not converged) | 4024.930 (not converged) |
| B0 | 872,992 | 775,520 | 771,741 | 791,080 |
| terminal spawning biomass | 172,263 | 145,290 | 123,231 | 137,840 |
| terminal depletion (SSB / B0) | 0.197 | 0.187 | 0.160 | 0.174 |
| sigma_R | 0.6 (fixed) | 0.6 (fixed) | 0.804 | 0.723 |
| standard deviation of the free deviations | | 0.329 (260 deviations) | 0.395 (268) | 0.363 (268) |

Reading. Against the penalised fit, marginalising the 260 free deviations at sigma_R = 0.6 lowers B0 by 11 % (873 k to 776 k) and terminal depletion from 0.197 to 0.187; W's unconverged stopping points (sigma_R 0.72-0.80) are lower still (0.160-0.174), so the further fall W saw goes with the larger sigma_R, which the converged fit does not estimate. These are not Laplace estimates in the sense of the brief (sigma_R, the last 8 deviations and two selectivity parameters are held), and no MSY or SSB/SSB_MSY was recomputed. Stage 2 (sigma_R free) at its 60-minute cap: objective 4029.366, sigma_R 0.714, gradient 1.56, not converged (B0 not computed).


### Why none converged (m, `37-roughness`, `36-dircheck`)

The converged fit (stage 3) and its predecessors share one feature: **the Laplace objective is extremely curved and its third derivative is large, so only very small steps are in its quadratic range.** All checks below are at the stage-3 iterates, with the reduced engine; the base engine reproduces the values of the first three.

* **Gradient is exact; the difference quotient needs h <= 1e-5.** At the converged point, central differences of the Laplace objective on `par_sel[1]` give -5.83 (h = 1e-3), -0.0397 (1e-4), -0.00125 (1e-5) against the analytic -0.000868 (`43-fdcheck`): the error falls as h^2, so the gradient is right and the function bends sharply (f changes by +3.6e-5 and +4.4e-5 for steps of 1e-4 either way: second derivative about 7.5e3 on that parameter). At the earlier iterate (the stage-3 (e) point) the analytic and central-difference slopes agree to 4 digits at h = 1e-4 (-6.5969 against -6.596) and to 3 % at 1e-3 (`36-dircheck`).
* **Along -g the objective is not quadratic beyond about 1e-3 (`37-roughness`, `39-jump`, `40-eigjump`).** From the stage-3 (e) point, change in the Laplace objective for a step of h along -g/|g| (|g| = 6.6): h = 1e-3: -0.006 (the slope predicts -0.0066); 2e-3: +0.014 (-0.013); 3e-3: +0.293 (-0.020); 1e-2: +0.934; 3e-2: +0.708; on the other side -3e-3: +0.022 (+0.020), -1e-2: +0.091. At 3e-3 the joint term at the re-solved modes changes by +0.020 and **0.5 log det of the inner Hessian by +0.273**; along +h it is 180.21, 180.20, 180.22, 180.49, 181.05, 180.23 at h = 0, 1e-3, 2e-3, 3e-3, 1e-2, 3e-2. The inner problem is solved to 3e-9 at each point and a repeated call gives the identical value; the base engine gives the identical numbers at h = 0, 1e-3, 2e-3, 3e-3. Between h = 2e-3 and 3e-3 the diagonal of the inner Hessian rises by up to 4.3 (2012 Q1, of 100) and by 3.0-3.4 in 2016 Q2-Q4 (7.8 to 11.2, +44 %) while the conditional modes move by 0.003: the recent-year curvature is very sensitive to the fixed effects. The cause was not found.
* **Consequences seen in the fits.** A finite-difference Newton step from the stage-3 (e) point (Hessian by forward differences, h = 1e-4, positive definite 0.29-2020) predicted -0.09 and gave +0.70 within a parameter change of 0.1; my quasi-Newton (e) spent 5 halvings of the step per iteration; the finite-difference Hessian at the converged point is indefinite at h = 1e-4 (forward -640 to 1.2e4, central -7.5e3 to 6.8e4) and positive definite only at h = 1e-5 (0.26 to 1.85e4): the step has to be that small for this curvature. `nlminb` with the 1/SE scaling copes (stage 3 converged) because its trust region stays small; the default driver, which starts with unit scale, did not in 60 min.
* **sigma_R scan** (see above): at the penalised fixed effects the Laplace objective has its minimum near sigma_R = 0.65-0.70 and the inner problem cannot be solved above 0.75-0.8; with sigma_R free the runs drift to 0.66-0.80 and fail (W's (d): 0.804 and a gradient of 2800; stage 2 (d) here: 0.714, gradient 93 at 2832 s).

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

Why the compositions dominate: the tape grows with observation cells. WCPO has 1194 weight observations of 200 bins (238,800 cells, all positive, so the zero-cell skip saves nothing there) and 568 length observations of 95 bins (53,960 cells); each cell costs a matrix-product output, a logarithm, a constant for its count and a product (about 4 lines) once the rebinning and normalisation are batched. The block of dynamics, growth and selectivity (268 steps, 15 fisheries, 40 ages) fell from 756 k to 139 k lines (m).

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

Not done: the brief's MakeTape for one time step. The vectorised loop already reduces the population part to 139,029 lines including growth and selectivity (8.7 % of the WCPO tape), so a tape per step could remove at most that; it would not touch the compositions, which are 90 % of what is left. A tape per observation would put the logarithm cells inside an atomic, shrinking the line count further but not the work done per sweep (e; not tried).

### Time, memory and tape per configuration (m; one process at a time, alone on the machine; load in the last column)

Configurations: `base` = W's engine; `lik` = p3-pre + p3-lik; `dyn` = p3-pre + p3-dyn; `all` = p3-pre + lik + sel + dyn. Joint gradient: median of 5. Laplace objective and gradient: second of two calls at a point 1e-4 (relative) from the start (the first call gave 69.6 s on the base engine, 52.9 s with `lik`: the two calls agree within 5 %). Inner Hessian: `spHess` at a new point, median of the later calls. Peak resident set of the whole process (both builds). Load average at start-end of each process.

**WCPO bigeye**

| config | tape lines | build joint (s) | joint gradient (ms) | build Laplace (s) | first Laplace objective (s) | Laplace objective, steady (s) | Laplace gradient, 2nd call (s) | inner Hessian, steady (s) | peak resident (MB) | load |
|---|---|---|---|---|---|---|---|---|---|---|
| base | 2,863,869 | 19.0 | 31.0 | 14.4 | 113.3 | 35.9 | 72.5 | 9.6 | 2991 | 1.00-1.00 |
| lik | 2,160,055 (-25%) | 15.1 | 31.0 (-0%) | 11.1 | 57.2 | 25.3 (-29%) | 49.8 (-31%) | 4.5 (-53%) | 1998 (-33%) | 1.00-1.03 |
| dyn | 2,406,927 (-16%) | 11.5 | 32.0 (+3%) | 10.7 | 93.5 | 32.9 (-8%) | 60.2 (-17%) | 7.7 (-21%) | 2732 (-9%) | 1.02-1.00 |
| all | 1,603,223 (-44%) | 9.6 | 24.0 (-23%) | 6.5 | 34.8 | 17.2 (-52%) | 44.0 (-39%) | 4.8 (-50%) | 1601 (-46%) | 1.00-1.00 |

**io-yft**

| config | tape lines | build joint (s) | joint gradient (ms) | build Laplace (s) | first Laplace objective (s) | Laplace objective, steady (s) | Laplace gradient, 2nd call (s) | inner Hessian, steady (s) | peak resident (MB) | load |
|---|---|---|---|---|---|---|---|---|---|---|
| base | 823,023 | 16.4 | 10.0 | 11.1 | 42.5 | 6.1 | 11.4 | 1.5 | 1246 | 1.00-1.00 |
| lik | 698,450 (-15%) | 14.5 | 9.0 (-10%) | 9.5 | 32.6 | 4.2 (-31%) | 10.2 (-10%) | 1.2 (-18%) | 1107 (-11%) | 1.00-1.00 |
| dyn | 496,756 (-40%) | 8.3 | 9.0 (-10%) | 7.1 | 26.4 | 5.2 (-15%) | 11.4 (+0%) | 1.2 (-17%) | 995 (-20%) | 1.00-1.13 |
| all | 347,035 (-58%) | 8.6 | 8.0 (-20%) | 9.4 | 17.5 | 3.1 (-49%) | 8.9 (-22%) | 0.7 (-50%) | 788 (-37%) | 1.12-1.17 |

Reading. (i) The composition rewrite (`lik`) shortens WCPO's tape by 25 % and cuts the Laplace gradient by 31 %, the inner Hessian by 53 % and memory by 33 %, more than the lines suggest; the dynamics rewrite (`dyn`) shortens it by 16 % and gives 8-21 % (e: the sequential population steps are cheaper per line than the composition cells). (ii) io-yft gains less in time (gradient -22 %, objective -49 %) than in lines (-58 %): its tape is smaller and a larger part of the call is fixed overhead (inner solve, sparse Hessian structure). (iii) Joint gradients (31 ms on WCPO, 10 ms on io-yft) are small against the Laplace gradient (44-72 s on WCPO; e: the Laplace gradient is dominated by the inner Hessian and its derivative, which sweep the tape about k times).

### What the best combination buys per outer iteration, and what it cannot

* **WCPO (m):** objective call 35.9 -> 17.2 s, gradient 72.5 -> 44.0 s, so an outer iteration with one call of each 108 -> 61 s (-44 %); first objective call (taping) 113 -> 35 s; peak memory 3.0 -> 1.6 GB. W's measured 204 s per outer iteration (more objective calls per iteration) would scale to about 115 s (e).
* **io-yft (m):** objective 6.1 -> 3.1 s, gradient 11.4 -> 8.9 s: 17.5 -> 12.0 s per iteration (-31 %).
* **Cannot buy:** the iteration count: with sigma_R free the fits fail on the objective, not on the cost of an iteration (P3a), and the well-posed stage 3 still needed 31 iterations (about 65 s each alone on the reduced engine, m for the first 12 iterations, so about 35 min, against about 56 min at the original engine's 1.8 min per iteration (e)); the k^2 order (cost is k sweeps of the tape for the inner Hessian, and the tape itself grows with the number of observation cells, which no exact rewriting changes: about 4 lines per composition cell remain); anything on a model whose cost is the number of composition cells rather than the population loop. Further exact reductions would have to drop the constants (a count that enters as a ConstOp) or the logarithm per cell, which needs an atomic with its own derivatives (an engine change, not a patch to the R code).

## Caveats

* All fits ran with the reduced engine (p3-pre + lik + sel + dyn) except stage 1, which used W's engine; the objective is identical to the digits printed (above), so this is the same problem, but the fits are not W's runs. The stage-1 run shared the machine with tape-profile jobs (load 1.9-2.1), so its per-iteration time is not comparable.
* The P3a caps were 30 min (stage 1) and 60 min (stages 2-3); the stage-2 and stage-3 quasi-Newton and finite-difference Newton attempts were stopped by me after 14-18 min once they showed no progress (logs `*-stopped.log`). "Not converged" is a statement about these budgets and drivers, not a proof that no minimum exists.
* The sigma_R scan is at one set of fixed effects (the penalised optimum); it shows an interior minimum there and a breakdown of the inner problem above 0.75, not where a converged Laplace fit would put sigma_R.
* The cause of the jump of 0.5 log det along the gradient direction (above) was not identified; the three tests run (inner tolerance, repeat call, base engine) rule out the inner solve and the patches, not the model.
* The numerical `p3-dyn` assumes time-invariant selectivity and weights; it needs a guard in the engine. `p3-lik` covers the multinomial composition likelihood (both datasets use it), not Dirichlet or Dirichlet-multinomial. ADREPORT quantities of the unfished trajectory are dropped if `opal.p3_skip0` is set (not used in the timings).
* "Converged" for stage 3 means the three brief criteria as far as they could be tested: gradient below 1e-3 after one Newton step (yes, 2.7e-5), analytic gradient agreeing with a central difference (yes, only at h <= 1e-5), positive-definite Hessian (yes for the finite-difference Hessian of the Laplace gradient at h = 1e-5 and for the Schur complement of the joint Hessian; not at h = 1e-4). Its objective is the Laplace objective with eight deviations, two selectivity parameters and sigma_R held, not the free Laplace fit.
* Timings on different containers differ: this session's Laplace gradient on the base engine (72.5 s) is twice W's (35 s); only the ratios within this session are compared.

## Files

`p3-*.patch` (made on top of `dm-zero-cell.patch`, which is in branch `claude/opal-milestone-1-engine-validation`; apply in the order pre, lik, sel, dyn; comp is separate and not kept): `p3-pre-fixed-parameters.patch` (`R/model.R`), `p3-lik-multinomial.patch` and `p3-comp-batch-rebin.patch` (`R/likelihoods.R`), `p3-sel-batched-pla.patch` (`R/selectivity.R`), `p3-dyn-vectorised.patch` (`R/dynamics.R`). The patches are gated by options (`opal.p3_fixed`, `opal.p3_fast_lik`, `opal.p3_sel`, `opal.p3_dyn`, `opal.p3_skip0`), off by default, set by the scripts through environment variables (`P3_FIXED`, `P3_LIK`, `P3_SEL`, `P3_DYN`, `P3_SKIP0`).
`scripts/`: `31-common.R` (set-up), `31-eigen.R`, `31-laplace-fit.R` (drivers d, e, default), `31-post.R`, `31-run-final-fits.sh`, `35-newton-*.R` and `35-run-newton.sh` (finite-difference Newton), `36-dircheck.R`, `37-roughness.R`, `39-jump.R`, `40-eigjump.R`, `41-sigma-scan.R`, `43-fdcheck.R`, `42-fit-table.R`; `32-tape-profile.R`, `32-tape-ops.R`, `32-run-*.sh`, `33-timing.R`, `33-run-*.sh`, `34-figure.R`, `38-summarise-timing.R`. `output/` (all small), `logs/`, `fig-tape-share-by-component.png`.

## Addendum: how well do the data inform each deviation (brief P3a step 4; partial, added after the main write-up)

Measured at the penalised point (sigma_R 0.6, all 268 deviations random), `scripts/44-informedness.R`, `logs/44-informedness.log`, `output/44-informedness.rds`, `fig-deviation-informedness.png`. Data curvature = inner-Hessian diagonal minus the prior 1/sigma_R^2 = 2.78.

| steps | median data curvature | minimum | loading in the 5 smallest eigenvectors |
|---|---|---|---|
| 1952 Q1-1956 Q4 | 0.51 | 0.41 | 1.00 (the 1954 Q3/Q4 contrast) |
| 1957-1986 (six blocks) | 1.6-3.8 | 1.1-3.4 | about 0 |
| 1987-1996 | 6.2-8.5 | 3.9-4.3 | about 0 |
| 1997-2006 | 11.9-15.9 | 6.8-7.8 | 1.0 and 2.0 (1999-2000, 2002, 2004) |
| 2007-2011 | 16.6 | 11.5 | 0.17 |
| 2012-2016 | 13.1 | 2.0 | 0.83 (2011 Q4-2012 Q3) |
| 2017 Q1-2018 Q4 | 0.54 | 0 | about 0 |

* Data curvature falls below 1 only in the first 12 steps (0.41-0.6 from 1952 Q1 to 1954 Q4, where only CPUE informs the cohorts) and in the last 6 (2017 Q3 to 2018 Q4: 0.77, 0.56, 0.52, 0.21, 0.07, 0.00); the last two quarters are uninformed (< 0.1). The last-year values rise to 12-17 in 2015 and fall steadily through 2016 (4-7) and 2017 (1.4-1.8 to 0.8).
* Coverage (m): every composition and CPUE series runs to the last step (268) except length fishery 13 (last 218); first composition steps: weight fishery 15 at 4, 1/4 at 21, 6 at 24, length 13 at 53, the rest 70-183; CPUE of all four indices covers 1952-2018. So no cohort lacks a later observation by construction; the data information in the last years comes from fish too young to be selected, not from missing years.
* **The small-eigenvalue directions do not match the poorly informed years** (they sit at 1999-2004 and 2011-12, where data curvature is largest, 8-17), apart from the one early contrast. Poor information at the ends and ill-posedness of the inner problem are different things here: the ends have little data curvature but the prior holds them (eigenvalue about 2.8), the ill-posed contrasts have strongly negative data curvature in the middle.
* **Rule that would pick the ends (e):** fix or tie a deviation when its data curvature (inner-Hessian diagonal minus 1/sigma_R^2) is below about 1: this picks the first 12 quarters and the last 6 on WCPO. It does not pick the eigenvector-evidence years, and fixing the last 8 (stage 1) did not help convergence (stage 3, which also fixed sigma_R, did).
* **Not done (time):** the comparison of treatments (tied to the neighbouring deviation, tighter prior) as refits, the per-fleet table of which source sees which cohort at which age, and the same rule on io-yft. Only treatment (i), mapping the last 8 quarters to 0, was run (stages 1-3).

## Deviation window evidence (follow-up requested by the orchestrator; no-fit part measured, fits below)

Data and code: `scripts/45-window.R`, `output/45-window-wcpo.csv` and `-ioyft.csv` (one row per deviation: data curvature at the penalised point, at the stage-3 optimum (WCPO), the number of observations that see the cohort from each length fleet, weight fleet and CPUE index), `fig-window-wcpo.png`, `fig-window-ioyft.png`, `logs/45-window-*.log`. Deviation `rdev_y[t]` is the cohort that enters at age 1 in step t+1. A source "sees" it at an observation step s when the cohort's age s - t (capped at the plus group; cohorts older than the oldest age are not counted) has fleet selectivity above 0.1 (selectivity at the penalised point, constant in time). Data curvature = inner-Hessian diagonal minus 1/sigma_R^2 (sigma_R = 0.6). All m.

| | WCPO (268 steps) | io-yft (256 steps) |
|---|---|---|
| data curvature < 0.5 | steps 1-10 and 266-268 (13) | steps 2, 4, 6, 7 and 254-256 (7) |
| data curvature < 1 | steps 1-20 (1952 Q1-1956 Q4) and 263-268 (2017 Q3-2018 Q4) (26) | 19, mostly 253-256 and scattered early steps (2, 3, 4, 6, 7, 9, 12, 13, 15-17, 28, 30, 36, 52) |
| data curvature < 2 | steps 1-34 and 260-268 (43) | 66, steps 1-65 scattered and 251-256 |
| rule R0: no composition observation sees the cohort (n_comp = 0) | 1 deviation: step 268 (2018 Q4) | 3: steps 254-256 (2015 Q2-Q4) |
| rule R5: n_comp <= 5 | steps 267-268 | steps 252-256 (2014 Q4-2015 Q4) |
| rule R20: n_comp <= 20 | steps 263-268 (2017 Q3-2018 Q4) | steps 250-256 (2014 Q2-2015 Q4) |
| Spearman correlation, data curvature against n_comp | 0.74 | 0.62 |
| stage-3 optimum against the penalised point (data curvature) | correlation 0.997; last quarters 13.98, 19.67, 15.12, 9.01, 6.91, 7.63, 4.82, 2.16 (steps 253-260) | not computed |

Reading.
* **The terminal rule works and matches the low-curvature end on both stocks.** On WCPO, R20 (cohorts seen by 20 or fewer composition observations) picks 2017 Q3-2018 Q4, exactly the quarters whose data curvature is below 1 (263-268); on io-yft R20 picks 2014 Q2-2015 Q4 and the data curvature falls below 1 at 253-256 (R5 picks 252-256). So **io-yft's terminal years are picked too**, with the same size of window (6-7 quarters). A cohort that no composition sees at a selected age is the last 1-3 quarters; with n_comp <= 20 the window is 6-7 quarters.
* **The early end is not covered by the composition rule.** WCPO's first 20 steps have data curvature 0.4-0.6 although 45-53 weight observations count them as seen: they are seen only when old (near the plus group and with little biomass left), so the count of observations overstates what they tell; only CPUE (35 observations) and these old-age weight observations inform them. A count of observations at "selected age" is a weak proxy there; the data curvature itself is the better measure. io-yft's first steps are scattered low values (0.38-1.04), not a clean window.
* **The ill-posed inner directions are a different set** (mid-series and unrelated to either rule): the largest loadings of the five smallest eigenvectors are at WCPO steps 202, 209, 12, 242, 11, 210 (2002, 2004, 1954-55, 2012 Q2) and at io-yft steps 13, 79, 5, 70, 72, 112 (see the CSV `load_small_eig`). So a rule for tying start and end deviations addresses poor information, not the inner Hessian's small eigenvalues, which the stage runs show are harmless at sigma_R = 0.6.
* The proposed rule for an option: fix (or tie) deviations whose data curvature at the penalised optimum is below about 1 (equivalently, cohorts seen by 20 or fewer composition observations at selectivity above 0.1 at the end of the series). Window sizes on WCPO: first 20, last 6 quarters; on io-yft last 4-7.

### Two fits to separate the fixes (m; (d) driver, reduced engine, 45-min cap, run side by side at load about 2-3)

| fit | fixed | gradient / objective calls | wall time | objective | max gradient (raw / projected) | sigma_R | B0 | terminal depletion | outcome |
|---|---|---|---|---|---|---|---|---|---|
| stage 4 | `par_sel[16]`, `[19]`, `log_sigma_r` = 0.6; **all 268 deviations free** | 29 / 38 | 2099 s | 4027.3260 | 0.105 / 0.0036 (`par_sel[6]` at a bound) | 0.6 | 751,290 | 0.1837 | `nlminb` convergence 0 ("relative convergence"); projected gradient above 1e-3 |
| stage 5 | **`log_sigma_r` = 0.6 alone** (deviations and selectivity free) | 34 / 46 | 2707 s (cap 2700) | 4027.3261 | 0.363 / 0.363 | 0.6 | 751,420 | 0.1838 | cap, not converged by the gradient criterion |

Diagnostics. Inner Hessian at both end points: eigenvalues 0.573 to 726, condition 1.3e3 (the same within-year contrasts, harmless at sigma_R 0.6). Schur complement of the joint Hessian: **not positive definite in either** (smallest -0.74 and -0.68), with `par_sel[6]` at a bound in both and `par_sel[16]`, `[19]` also at bounds in stage 5; central differences of the objective on the largest-gradient component disagree at h = 1e-3 (-1.21 against -0.0036 and -2.42 against -0.363), which is the large-curvature artefact seen before and was not re-tested at 1e-5. No Newton polish or finite-difference Hessian was run. Both fits reach the same objective (4027.3260 and 4027.3261) and the same B0 (751 k) and terminal depletion (0.184): they are at, or within a flat ridge of, the same point.

Reading. With sigma_R fixed at 0.6, **fixing the last 8 deviations and the two flat selectivity parameters is not what made stage 3 converge**: with all 268 deviations free (stage 4) `nlminb` converges in 28 iterations, and with nothing else fixed (stage 5) it reaches the same objective to 2e-5 within the cap. So sigma_R is the fix that matters (the free direction), as stages 1-2 (sigma_R free: unconverged) already suggested. The strict criteria are not fully met for stages 4-5 (projected gradient 3.6e-3 and 0.36; Schur indefinite because selectivity parameters sit at their bounds on the flat ridge), so "converged" here means the optimiser converged and the objective has stopped moving, not the brief's three tests. Against stage 3 (B0 775 k, depletion 0.187) and the penalised fit (873 k, 0.197), freeing the last 8 deviations lowers B0 by 3 % and depletion by 0.003; the objectives of stages 3 and 4-5 are different problems (8 fewer free deviations) and not comparable. Not run: the tied-to-neighbour against mapped-to-0 treatment comparison.

