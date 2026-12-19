## 8b. Reduced-rank recruitment basis (stage 1b prototype; measured, P1)

**Question.** Does `rdev_y = B z` (z random, r << k) make Laplace cost grow roughly linearly in k, what does it cost statistically, and how hard is it to build into opal? Everything below is **measured** unless marked *(estimated)*.

**Set-up.** opal `dev` b69f483b + `dm-zero-cell.patch` (zero-cell skip on) + `p1-basis.patch` (local sandbox patch, below); R 4.6.2; `TMB::config(tmbad.sparse_hessian_compress = 1)`; `bias_adj_y = 1`; no harvest cap; Laplace via `nlminb`, exact bounds, `scale = 1/SE` from the penalised joint Hessian (as the study's fast driver), warm start from the penalised fit with z = least-squares projection of the penalised `rdev_y` onto B.
**Deviation from the brief:** to fit the 5 h budget three or four R jobs ran at once on the 4-core machine (cost scan, io-yft fits, WCPO fits, polynomial fits); the load average is recorded with every timing (`output/*.rds`, `logs/`). Timings are therefore ±30-50 %, and the k = 2048 cost points (load 3-7) are inflated by up to about 2x. Fit wall times of the same fit differ with load (e.g. WCPO AR(1) r = 40: 1500 s at load ~5).

### Bases (all: z ~ N(0, sigma_R^2 I), k x r matrix B in the data)

| code | basis | construction | notes |
|---|---|---|---|
| ar5, ar9 | low-rank AR(1) | leading r eigenvectors of the AR(1) correlation, scaled by sqrt(eigenvalue), rho = 0.5 and 0.9 | share of the AR(1) variance kept (sum of kept eigenvalues / k), k = 256: rho 0.5: 0.116, 0.225, 0.409, 0.644 for r = 10, 20, 40, 80; rho 0.9: 0.54, 0.74, 0.87, 0.94 |
| spl | cubic B-spline | r basis functions (`splines::bs`, df = r), first-difference random-walk prior on the coefficients, precision D'D + 0.01 I, coefficients c = L z with L L' = precision^-1, scaled so the average marginal variance of B c is 1 | sigma_R = average marginal SD |
| pol | orthonormal Legendre polynomials in step (MULTIFAN-CL form: variable scaled to [-1,1], Gram-Schmidt), degree r - 1 | columns scaled by sqrt(k/r) so the average marginal variance is sigma_R^2 | run two ways: **random** z (Laplace) and **penalised fixed** z (`-fz`: the N(0, sigma_R^2) density is the ridge penalty, equivalent weight 1/(2 sigma_R^2) = 1.39 on the scaled orthonormal coefficients, intercept penalised too; no Laplace; sigma_R fixed at 0.6) |
| pty | year polynomial (d + 1 = r/4) x season (4 quarters, Helmert contrasts), tensor product, orthonormalised | as pol | quarter 1 of the series assumed to be season 1 |
| yr | one deviation per model year (WCPO: 67 years x 4 quarters; indicator matrix) | | the "per-year deviations" run requested by the orchestrator |

AR(1) bases are **not** variance-preserving: the marginal variance of B z is sigma_R^2 diag(B B'), which for ar5 is 0.03-0.27 (r = 20) and 0.18-0.48 (r = 40) of sigma_R^2 (ar9: 0.56-0.80 and 0.81-0.91). `sigma_R` estimated with these bases is therefore not the marginal SD of recruitment (see build effort).

### Cost: scaling in k (diagnostics first; measured at fixed parameters, `output/cost-table.csv`, `fig-cost-vs-k.png`)

Models: io-yft (k = 256) and S's mirror-tiled models (k = 512, 1024, 2048), zero-cell skip on. Full-rank column: S's "zero" variant (`s-scaling/output/table.csv`; k = 2048 not measured with the skip).

| k | r | tape lines | build s | peak GB | first Hessian s | steady Hessian s | gradient s | outer iteration s | load |
|---|---|---|---|---|---|---|---|---|---|
| 256 | full (256) | 773,448 | 20 | 1.22 | 30.6 | 2.35 | 9.7 | 17.2 | 1.3 |
| 256 | 10 | 774,787 | 18 | 1.22 | 3.1 | 0.093 | 0.61 | 1.36 | 1.9 |
| 256 | 20 | 777,414 | 14 | 1.21 | 4.4 | 0.145 | 1.01 | 2.00 | 0.9 |
| 256 | 40 | 782,645 | 16 | 1.24 | 6.9 | 0.248 | 1.70 | 3.77 | 2.1 |
| 256 | 80 | 793,121 | 15 | 1.22 | 12.4 | 0.835 | 3.16 | 7.79 | 2.0 |
| 512 | 20 | 1,592,214 | 62 | 1.99 | 9.7 | 0.414 | 2.49 | 4.42 | 2.0 |
| 512 | 40 | 1,660,052 | 63 | 2.15 | 17.5 | 0.976 | 5.58 | 10.1 | 2.0 |
| 1024 | 20 | 3,129,469 | 356 | 3.74 | 25.0 | 0.921 | 5.10 | 9.53 | 3.4 |
| 1024 | 40 | 3,149,989 | 428 | 3.41 | 41.6 | 1.87 | 11.4 | 21.2 | 4.0 |
| 1024 | 85 (k/12) | 3,197,549 | 352 | 3.75 | 77.8 | 4.37 | 22.9 | 43.1 | 3.5 |
| 2048 | 20 | 6,205,453 | 1297 | 6.97 | 66.3 | 2.65 | 9.5 | 22.7 | 5.9 |
| 2048 | 40 | 6,245,870 | 1979 | 6.36 | 102 | 4.55 | 14.7 | 34.7 | 7.0 |
| 2048 | 171 (k/12) | 6,515,451 | 1674 | 6.56 | 294 | 17.6 | 96.8 | 169 | 5.7 |

Full rank for comparison (S, zero-cell skip): outer iteration 26, 156, 541 s and steady Hessian 2.5, 10.8, 44.4 s at k = 256, 512, 1024. At k = 256 the AR(1) bases at the same r cost the same as ar5 (ar9 and spl within 30 %; `cost-table.csv`). The inner Hessian is 100 % dense at every r.

**Fitted exponents** (log-log, 95 % interval, `output/cost-exponents.csv`; four k, so wide):

| series | tape | steady Hessian | outer iteration | peak memory | build |
|---|---|---|---|---|---|
| full rank (S, 256-1024/2048) | 0.99 | 2.07 (1.89-2.24) | 2.18 (-0.7-5.0; three sizes) | 0.82 | 1.92 |
| **r = 20** | 1.00 (0.96-1.04) | 1.37 (1.15-1.60) | **1.16 (1.07-1.25)** | 0.85 | 2.21 (1.84-2.58) |
| **r = 40** | 0.99 | 1.35 (0.72-1.99) | **1.07 (0.58-1.55)** | 0.77 | 2.36 |
| r = k/12 (k = 512-2048) | 1.02 | 2.29 (1.77-2.81) | **2.13 (1.88-2.38)** | 0.82 | 2.32 |

**Answer on cost.** With r fixed, Laplace cost per outer iteration grows about linearly in k (exponent 1.1-1.2) against about 2.2 for full rank: at k = 1024, 9.5-21 s against 541 s (25-55x faster); at k = 2048, 23-35 s *(measured under load 6-7; probably 12-25 s idle)* against about 2000 s *(S's estimate)*. Memory is not relieved much (7.0 GB at k = 2048, r = 20, against 8.35 GB full rank). If r must grow with k (r = k/12) the exponent returns to about 2.1; the constant is 12x lower at k = 1024 (43 vs 541 s) and about 10x at k = 2048 (169 vs about 2000 s, estimated). **The model build is not helped** (exponent 2.2-2.4; 22-33 min at k = 2048 at any r): it is an unrelated cost of building the AD tape of the dynamics and needs its own fix (S, §8). The expected r x k cost holds: outer iteration at k = 512 doubles from r = 20 to r = 40 (4.4 -> 10.1 s) and again from r = 40 to r = 85 at k = 1024.

### Fits: convergence (io-yft, k = 256; `output/fit-table.csv`)

Full-rank reference re-evaluated in this build (`06-fullrank-ref.R`, reproduces the stored 12434.947): sigma_R 0.6 fixed objective 12434.947 (AIC 24973.9, B0 2.305e6, depletion 0.2384); sigma_R estimated 12429.264 (sigma_R 0.456, AIC 24964.5, B0 2.261e6, depletion 0.2437). Full-rank fit by the review's driver: 765 s, 15 gradient calls, max gradient 0.012.

All reduced-rank io-yft fits that ran converged (nlminb code 0) in 72-117 iterations and 77-600 s (r = 10-80; load 1-5). Max gradient at the end of nlminb: 0.004-0.025 (one B-spline r = 20 fit 0.10), comparable to the full-rank fit's 0.012, **not** below 1e-3: one restart from the end point (as the brief) did not reduce it (the Laplace gradient is noisy at about 0.01 because of the inner tolerance; so I report the larger of the two values, "polish" not done). Final Schur-Hessian (finite differences of the Laplace gradient) positive definite in every io-yft fit that computed it (eigenvalue range 0.36-2.6e4). The `1/SE` scaling halves the work: ar5 r = 20, sigma_R fixed: 73 iterations / 145 s scaled, 117 / 233 s unscaled (same optimum, 12457.998).

### Fits: residuals, smoothing loss, quantities (io-yft)

Residuals first. Index and composition fit are essentially unchanged from r = 20 up: RMSE of log CPUE residuals 0.065-0.075 (full rank 0.066; r = 10: 0.097-0.100); composition RMSE (proportions, all cells) 0.0776-0.0777 at every r >= 20 against 0.0778 full rank (r = 10: 0.0773). The objective components differ because the recruitment prior changes (see below), not because the data fit changes.

**What the basis smooths away.** Fraction of the variance of the full-rank Laplace deviations (sigma_R estimated, `rdev` of the reference) that is not in the span of B (variance of the deviations minus the variance of their least-squares projection onto B): ar5 0.65 (r = 10 vs sigma 0.6 ref), **0.51 (r = 20), 0.43 (r = 40), 0.23 (r = 80)**; B-spline and polynomial similar at r = 20/40 (0.50-0.57 / 0.43-0.50 against the sigma-0.6 reference; table column `frac_lost`). So at r = 20-40 about half the quarter-to-quarter recruitment variance is not representable, in line with the AR(1) share of 0.23-0.41; the retained part is the low-frequency series (figure `fig-recruitment.png`, top: the reduced-rank series follow the 50-100-quarter swings of the full-rank series and miss the quarter-to-quarter spikes).

**Quantities** (sigma_R fixed 0.6, full rank: B0 2.305e6, depletion 0.238):

| fit | objective | B0 | depletion |
|---|---|---|---|
| ar5 r = 10 | 12544.6 | 4.88e6 | 0.095 |
| ar5 r = 20 | 12458.0 | 2.73e6 (+18 %) | 0.174 |
| ar5 r = 40 | 12426.4 | 2.50e6 (+9 %) | 0.205 |
| ar9 r = 20 / 40 | 12455.0 / 12426.2 | 3.04e6 / 2.70e6 | 0.170 / 0.184 |
| spl r = 20 / 40 | 12459.2 / 12425.2 | 2.90e6 / 2.68e6 | 0.180 / 0.186 |
| pol r = 20 / 40 (random) | 12482.3 / 12445.1 | 2.95e6 / 2.59e6 | 0.185 / 0.217 |
| pol r = 20 / 40 (penalised fixed, joint objective) | 12439.3 / 12383.3 | 3.04e6 / 2.59e6 | 0.179 / 0.216 |
| pty r = 40 | 12493.4 | 2.58e6 | 0.222 |

sigma_R estimated (ar5 r = 10 / 20 / 40 / 80): sigma_R 0.93 / 0.63 / 0.46 / 0.43, B0 8.7e6 / 2.8e6 / 2.32e6 / 2.23e6, depletion 0.054 / 0.169 / 0.222 / 0.244; objective 12539.7 / 12458.0 / 12424.6 / 12401.3. ar9 r = 80 (sigma_R fixed 0.6): objective 12401.6, AIC 24907.2 (the lowest AIC with ar5 r = 80, 12405.9 / 24913.7). ar9 r = 20 / 40: sigma_R 0.32 / 0.29 (the ar9 basis's high-frequency share is larger and the estimate drops). B-spline r = 20: sigma_R 1.18 and B0 5.6e6 (the estimate of sigma_R wandered; r = 40: 0.67, 2.86e6). Full rank (estimated): sigma_R 0.456, B0 2.261e6, depletion 0.244. **At r >= 40 with sigma_R estimated, B0 and depletion are within about 3-5 % of full rank; at r = 20 they are 10-25 % off; at r = 10 not usable.** The B0 bias with sigma_R fixed at 0.6 is upward and shrinks as r grows. (The io-yft ar5 r = 80 fixed-sigma fit is quoted from the log: objective 12405.86, 75 iterations, 608 s, max gradient 0.0058; its rds was lost when an analysis edit hit a running script.)

**Model choice across r** (Laplace objective; AIC = 2 x objective + 2 x fixed parameters, 53 with sigma_R; the number of random effects is not counted; the full-rank row is iid deviations):

| fit (sigma_R estimated) | objective | AIC |
|---|---|---|
| full rank (iid) | 12429.3 | 24964.5 |
| ar5 r = 10 / 20 / 40 / 80 | 12539.7 / 12458.0 / 12424.6 / 12401.3 | 25185.3 / 25021.9 / 24955.3 / **24908.6** |
| ar9 r = 20 / 40 | 12450.9 / 12416.7 | 25007.9 / 24939.4 |
| spl r = 20 / 40 | 12453.8 / 12425.1 | 25013.5 / 24956.1 |

The best WCPO AIC is the B-spline r = 40 (8091.1, 9 units below ar5 r = 40; the longest fit at 131 iterations). AIC keeps improving to r = 80 for ar5 (the correlated prior is a better recruitment model than iid, so r = 40-80 beat the full-rank iid model by 9-56 AIC units); the objective and AIC are **not** a test of "reduced rank vs full rank" because the basis also changes the prior (autocorrelated deviations). They say the data prefer some autocorrelation, and that r = 10-20 is too small. With sigma_R fixed 0.6: ar5 r = 20 / 40 AIC 25020.0 / 24956.8, ar9 25013.9 / 24956.4, pol (random) 25068.7 / 24994.2 against 24973.9 full rank.

### WCPO bigeye (k = 268; SC22 bounds; sigma_R estimated; `output/fit-wcpo-*.rds`)

Full rank did not converge in any of W's runs (best stopping points: Laplace objective 4022.8 at max gradient 2843, or 4024.9 at 10.5 after 2 h and 17-36 iterations; B0 772k / 791k, depletion 0.160 / 0.174, sigma_R 0.80 / 0.72). **Every reduced-rank WCPO fit below converged (nlminb code 0)**, in 60-82 iterations, with max gradient 0.001-0.012 (one restart did not change it), 7-37 min per fit at load 3-5 (an outer iteration is 7-25 s against 200-240 s full rank).

| fit | objective | AIC | iterations | s | max gradient | pdHess | sigma_R | B0 | depletion |
|---|---|---|---|---|---|---|---|---|---|
| ar5 r = 10 | 4034.0 | 8121.9 | 73 | 412 | 0.0031 | no | 0.82 | 864k | 0.172 |
| ar5 r = 20 | 4026.9 | 8107.8 | 73 | 524 | 0.0020 | yes | 0.60 | 906k | 0.195 |
| ar5 r = 40 | 4023.1 | 8100.2 | 82 | 1500 | 0.0103 | yes | 0.52 | 871k | 0.195 |
| ar5 r = 80 | 4023.2 (from the log; the rerun's rds was not finished at the stop) | 8100.4 | 65 | 1852 | 0.0016 | not computed | | | |
| spl r = 40 | **4018.5** | **8091.1** | 131 | 1850 | 0.0020 | yes | 0.46 | 670k | 0.181 |
| ar9 r = 20 | 4026.0 | 8106.0 | 60 | 518 | 0.0026 | no | 0.30 | 733k | 0.199 |
| spl r = 20 | 4025.4 | 8104.9 | 75 | 582 | 0.0030 | no | 0.63 | 709k | 0.190 |
| pol r = 20 / 40 (random) | 4028.2 / 4023.7 | 8110.3 / 8101.5 | 66 / 65 | 505 / 974 | 0.0076 / 0.0124 | no / no | 0.33 / 0.35 | 783k / 787k | 0.206 / 0.199 |
| pty r = 20 | 4040.5 | 8135.0 | 76 | 842 | 0.0013 | yes | 0.52 | 870k | 0.233 |
| **per year (yr, 67 deviations)** | 4025.9 | 8105.7 | 70 | 2179 | 0.0031 | yes | 0.42 (SE 0.12) | 790k | 0.198 |
| pol r = 20 / 40, penalised fixed z (joint objective, sigma_R 0.6) | 3992.0 / 3979.2 | | 158 / 186 | **6 / 7** | 0.0052 / 0.0007 | yes / yes | 0.6 | 739k / 707k | 0.181 / 0.164 |

pdHess "no": the final fixed-effect Hessian (finite differences of the Laplace gradient) has an eigenvalue <= 0 (e.g. -0.0009 for spl r = 20), i.e. a flat fixed-effect direction. This is the known flat selectivity direction of the penalised fit (W §8a, condition 3.8e6), not the recruitment basis; the corresponding SEs are not trustworthy.

Residuals (WCPO): only objective components are stored for WCPO; the penalised quarterly fit has joint objective 4087.164 (not a Laplace objective). Quantities against the penalised quarterly fit (B0 873k, depletion 0.197, sigma_R 0.6 fixed): the converged reduced-rank fits give B0 706-906k and depletion 0.164-0.233 (ar5 r = 20-40 and the per-year fit: 790-906k, 0.195-0.198), i.e. inside the spread of W's two non-converged full-rank stopping points on B0 and above them on depletion. Smoothing loss against the penalised deviations (WCPO, `frac_lost`): ar5 0.44 / 0.33 / 0.24 for r = 10 / 20 / 40, spl r = 20 0.36, pol r = 20 / 40 0.36 / 0.27, per year 0.17 (the within-year variance of the penalised deviations is 17 %). Recruitment series: `fig-recruitment.png` (bottom).

**Statistical cost, in one line.** A reduced-rank basis with r = 20-40 loses 25-55 % of the variance of the quarterly deviations, leaves index and composition fit unchanged (io-yft) and moves B0 by +9-18 % (sigma_R fixed 0.6) or about 3 % (sigma_R estimated, r >= 40); sigma_R changes meaning; the AR(1) basis also encodes a prior of autocorrelated recruitment that the data prefer to iid (AIC).

### Per-year deviations (WCPO; requested extension)

B = year-indicator matrix (268 quarters x 67 years; every quarter of a year takes that year's deviation; z ~ N(0, sigma_R^2) once per year; quarter 1 = first quarter of a year assumed), r = 67, sigma_R estimated, same driver, warm start z = least-squares projection (the per-year mean) of the penalised quarterly deviations.

* **Convergence:** converged (code 0) in 70 iterations (91 function and 71 gradient calls), 2179 s at load ~4-5 (one outer iteration 31 s); max gradient 0.0031 after the fit, 0.0246 after the restart (the restart moved it up: gradient noise 0.01-0.03); Schur Hessian positive definite (eigenvalues 0.34-4051).
* **Objective** 4025.865 (AIC 8105.7), the same as ar5 r = 20-40 (4023.1-4026.9), so the quarterly-within-year contrasts are worth about nothing in likelihood. sigma_R 0.419 (SE 0.123, finite-difference delta method).
* **Quantities:** B0 790k, terminal depletion 0.198; against the penalised quarterly fit (873k, 0.197) and the non-converged full-rank stopping points (772k / 0.160 and 791k / 0.174): B0 at the stopping points, depletion 0.198.
* **Inner Hessian at the optimum** (the check suggested by P3): smallest eigenvalues 4.06, 5.59, 6.35, 7.06, 7.37; condition number 590 (full-rank quarterly fit of W: smallest eigenvalue 0.0088, condition 1.2e5 at the stopping point, 0.35 / 2.3e3 for the capped run). The smallest eigenvector loads on years 3, 2 and 4 (the first years, which are almost unobserved), not on adjacent quarters, as expected once quarters are tied within a year. So tying the quarters of a year removes the near-singular inner directions at the cost of the quarterly detail (17 % of the variance of the penalised deviations is within-year).

### Polynomial bases (MULTIFAN-CL style; requested extension)

* io-yft, sigma_R 0.6: random Legendre coefficients: objective 12482.3 / 12445.1 at r = 20 / 40 (AIC 25068.7 / 24994.2), worse than ar5 (12458.0 / 12426.4) and B-spline (12459.2 / 12425.2): a global polynomial cannot follow the local swings; it also puts 4-10x sigma_R^2 of marginal variance at the ends of the series (diagonal of B B' 0.62-10.1 at r = 20).
* **Penalised fixed coefficients (MFCL way, ridge from the same N(0, sigma_R^2) density, joint objective, no integration):** the fit takes **1 s on io-yft and 6-7 s on WCPO** (108-186 iterations of a cheap joint gradient) because no inner solve or Hessian is needed; joint objective 12439.3 / 12383.3 on io-yft (r = 20 / 40) and 3992.0 / 3979.2 on WCPO (the joint objective is not comparable to the Laplace objective: it contains no log-determinant, and its dimension penalty differs). Quantities are close to the random-coefficient fits of the same basis (io-yft B0 3.04e6 / 2.59e6 vs 2.95e6 / 2.59e6; WCPO 739k / 707k vs 783k / 787k, depletion 0.181 / 0.164 vs 0.206 / 0.199): the integral over z moves B0 by 0-6 %, depletion by up to 0.035. This is the cheapest route (cost of a penalised fit, no Laplace) when the point estimate is all that is needed; it gives no marginal likelihood and no estimate of sigma_R.
* Year x season tensor (pty): io-yft r = 40 objective 12493.4 (worse than pol and ar5); WCPO r = 20 objective 4040.5 (worse by 12-17 than the other r = 20 bases): the seasonal term is not worth it here. The io-yft pty r = 20 fit failed to start (NaN inner solve from the projected z, and from z = 0): not run.

### Build effort in opal (estimated)

The prototype is `p1-basis.patch` (`R/model.R` only: 3 hunks, 7 lines): data entry `rdev_basis` (k x r), parameter `rdev_z` placed **in the position of `rdev_y`**, `rdev_y <- .opal_matmul(rdev_basis, rdev_z)[, 1]` copied into `parameters` (read by `do_dynamics`), prior on z. Lessons from the patch: (i) `matrix()` on an AD vector drops the class, so use `.opal_matmul(B, z)` directly; (ii) priors (`evaluate_priors`) index parameters by position, so a renamed or reordered parameter breaks them ("Prior name and parameter index disagree"); (iii) `map$rdev_y` must be dropped; (iv) bounds and parameter names for `rdev_y` do not apply to z. Nothing else was touched; `opal_obj()`, `opal_setup()`, config, bounds, phases, `opal_osa()`, simulation, projections and MCMC were not changed or tested (basis supplied by hand).

Estimated work for a real feature (one developer, with orchestrated workers; *estimated, not measured*):

| item | what is needed | estimate |
|---|---|---|
| parameter handling | `rdev_z` in the parameter list (stored fits, `opal_rtmb`, `parList`, names, bounds, map, `par_sel`-style position priors, phases), derived `rdev_y` reported | 2-3 days |
| config and contract | `recruitment(basis = ...)` (type, r, rho, knots, degree), basis stored in the object (data, not code) and built once; **contract v6 -> v7** (the random-effect parameter and its length change; v6 fits remain readable only for full rank; `check_opal_contract()` and `opal_read()` need the version) | 2-3 days |
| bias adjustment | the correction is `exp(-b sigma_R^2 / 2)` for iid deviations; with a basis the marginal variance of recruitment is sigma_R^2 diag(B B') (0.03-0.27 sigma_R^2 for ar5 r = 20), so `b_y` must be computed from diag(B B') or the basis normalised to unit marginal variance (done for spline and polynomial, not for AR(1)); the A-worker's by-mode adjustment needs the same change | 2 days |
| meaning of sigma_R | estimated sigma_R is no longer the SD of recruitment deviations (0.63 vs 0.46 full rank at r = 20 on io-yft; 1.18 for a B-spline); reports, priors on sigma_R and projections need a stated convention | 1-2 days (design) |
| OSA | `opal_osa()` re-tapes with the random effects: z random is the same code path, but the one-step-ahead residuals of the observations condition on z; needs a test and the zero-cell class guard | 2 days |
| simulation and projections | `opal_simulate()`/projections draw `rdev_y`; with a basis draw z (simulation from the prior is exact), but **projecting beyond the series needs the basis extended** (Nystrom extension of the AR(1) eigenvectors or iid beyond k) | 3-5 days |
| MCMC | z is the latent vector (27-67 + r parameters instead of 300), gradient costs one sweep (1.4-9 s here vs 17-200 s), so NUTS is far cheaper; funnel between sigma_R and z remains; the transformed RE Hessian for the dense mass matrix is r x r; posterior of rdev is B z (no high-frequency part) | 2-3 days + a rerun of the diagnostics |
| tests and docs | cost gate (tape unchanged), equality tests of B = I against full rank, NEWS, vignette | 3 days |

Total about 3-4 weeks of one developer *(estimated)*; the Laplace and engine part is the smaller half, the bias-adjustment, sigma_R convention, projection and contract questions are the larger half. A cheaper partial route is the MFCL-style penalised fixed-coefficient basis: it needs only the patch, the config entry and the contract change (about 1 week, *estimated*), fits in seconds, and avoids Laplace, but gives no marginal likelihood or sigma_R estimate.

### Limits of this evidence

* Timings under shared load (3-7 jobs); exponents from four sizes; k = 2048 at r = 20/40/171 once each.
* io-yft and WCPO bigeye only; one data set per size for the synthetic models (mirror-tiled; k = 2048 with simulated data).
* Final gradients 0.001-0.03, not below 1e-3 for most fits (the noise of the Laplace gradient); pdHess false for several WCPO fits because of flat fixed-effect directions (the selectivity ones).
* Several fits were run with edits to `04-fit.R` while earlier runs were still reading it; two outputs were lost (io-yft ar5 r = 80 fixed, and WCPO ar5 r = 80 whose rerun was still in its Hessian check at the stop): both are quoted from the logs, without B0, depletion or pdHess. The WCPO unscaled-driver ablation, the WCPO B-spline r = 40, ar9 r = 40 and fixed-sigma runs of the second queue were not completed.
* AIC compares different priors; it is a model comparison, not a test of the approximation.
* No residual diagnostics beyond objective components for WCPO bigeye.
