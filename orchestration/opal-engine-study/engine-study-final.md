# opal engine study: final synthesis

2026-12-19. Random effects and MCMC on opal at assessment size: what today's engine does, what three prototype formulations would change, and what to build in which order. Written from the result files of each run (listed in `sources-index.md`), not from the earlier summaries; `report-revision.md` is the archived phase 1 record.

**How to read the numbers.** *(m)* measured: printed by a named script on a sandbox branch. *(e)* estimated: extrapolated or derived, basis stated. Sources are cited by short name:

| short | what | sandbox branch, folder under `orchestration/` |
|---|---|---|
| RUN | first io-yft random-effect and MCMC run | `claude/opal-milestone-1-io-yft-re-mcmc`, `opal-milestone-1/prototypes/io-yft-re-mcmc/` |
| V | engine validation (five models) | `claude/opal-milestone-1-engine-validation`, `opal-milestone-1/prototypes/engine-validation/` |
| A, B, Z | bias adjustment; engine bugs; zero cells with OSA and simulation | `claude/opal-engine-study-bias-adj`, `-engine-bugs`, `-zero-cell` |
| R | independent review (reproduced each claim) | `claude/opal-engine-study-review`, `opal-engine-study/r-review/` |
| S, W | synthetic scaling; WCPO bigeye levers | `claude/opal-engine-study`, `opal-engine-study/s-scaling/`, `w-wcpo-levers/` |
| P1, PY | reduced-rank recruitment; one deviation per year | same branch, `p1-reduced-rank/` |
| P2 | state-space prototype (standalone RTMB, not opal) | same branch, `p2-state-space/` |
| P3 | WCPO convergence and tape reduction | same branch, `p3-tape-wcpo/` |
| P4 | WCPO MCMC pilot | same branch, `p4-wcpo-mcmc/` |

Engines: phase 1 (RUN, V, A, B, Z, R) on opal `dev` 361e3e9; S, W, P1, P3, P4 on b69f483b (0.2.3) plus the zero-cell patch; P2 is not opal. Machine: 4 cores, 15 GB. Most wall times were taken with several jobs sharing the cores (±30-50%); iteration counts, call counts, tape sizes and ratios within one run are the reliable comparisons. W and P2 ran one job at a time.

Models: **io-yft**, Indian Ocean yellowfin (256 quarterly recruitment deviations, 52-53 other parameters, Dirichlet-multinomial length compositions); **WCPO bigeye** (`opal_baseline`, 268 quarterly deviations, 26 other parameters, 1194 weight and 568 length compositions); opakapaka (75 deviations), NPO swordfish (46), EPO bigeye (187) for cross-checks.

## 1. Summary

**What is now known.**

1. **Today's engine fits recruitment deviations as random effects at assessment size, but only when the problem is well posed, and it needs a different driver from the default.** io-yft: Laplace fit in 13 outer iterations (493 s) from a warm start with a scaled optimiser, against 133 iterations (4764 s) unscaled and a 3.8 h failure from the default start (m; V, RUN). The failure was two engine bugs, not the Laplace approximation (m; V, B, R; reproduced at the Laplace optimum, the 3.8 h run's own end point was not saved): the final attach restarts the deviations at 0 (#350), and the harvest-rate cap adds its penalty but discards its capped value (#351).
2. **On io-yft the three estimation modes agree once sigma_R and bias adjustment are matched** (m; A, R). B0 within about 1% and MSY within 2.5% across the ramped penalised fit, the Laplace fit and NUTS; the Laplace estimates of log B0 and log sigma_R are within 0.13-0.17 posterior SD of the NUTS marginal modes and their SEs within 3%. Terminal depletion from penalised and Laplace fits is 3-7% below the NUTS posterior, because it is a plug-in at the modes of 256 shrunk deviations.
3. **WCPO bigeye does not converge with quarterly deviations and sigma_R estimated** (m; W, P3). The cause is not the tape size, the terminal deviations or the flat selectivity directions. It is sigma_R: the data curvature of some within-year recruitment contrasts (2004 Q1 against Q2, 2002, 1999-2000) is negative, so the inner problem is convex only below a sigma_R of about 0.75-0.8 at the penalised fixed effects, and the fit drifts there. With sigma_R fixed at 0.6 the optimiser reaches the same point whether or not other parameters are held; stage 4 meets nlminb's criterion but its Hessian is indefinite, and the strict criteria are met only with 8 deviations and 2 selectivity parameters also held. It converges with one deviation per year and sigma_R estimated (PY), and with every reduced-rank basis tried (P1).
4. **Cost with dense recruitment random effects grows as about k^2** in the number of deviations k over 256-2048 (m; S), not k^1.5. At the project's horizon of 300-400 time steps this is affordable: about 1-1.5 min per outer iteration (50-100 s, ±30%) (e). The order matters only if more random processes are added per step.
5. **Exact reductions are worth about half of each Laplace call**: the zero-cell patch (tape -7 to -25%; for multinomial models the saving comes from its simpler density, not from skipping cells) and three tape rewrites (WCPO tape a further -44%, outer iteration 108 -> 61 s) (m; V, Z, P3). Neither changes iteration counts or the order.
6. **A reduced-rank recruitment basis makes cost linear in k at fixed rank, and a state-space formulation makes it linear in the number of steps** (m; P1, P2). Both change the model: a basis of rank 20-40 cannot represent about half the quarter-to-quarter recruitment variance and moves B0; the state-space prototype uses a catch equation opal does not have.
7. **MCMC is viable on io-yft and not yet on WCPO bigeye** (m; V, R, P4). io-yft: 4 chains x 1500 iterations in 87 min, max R-hat 1.042, 0.95% divergences (fisheries 14 and 15 fixed, adapt_delta 0.9, sigma_R 0.6), with a dense metric from the fitted Hessian and no optimiser bounds. WCPO: no draws in 2 h; 26 of its sampled parameters have no proper prior.

**What changed during the study, and why.**

| earlier statement | now | why |
|---|---|---|
| the default random-effect fit fails in the optimiser | two engine bugs (#350, #351) | reproduced at the Laplace optimum: NaN from deviations at 0, 12429.26447 from the modes (V, B, R) |
| cost grows as k^1.5; about 1000 random effects workable | k^2; practical to about 500 | the first fit covered k = 32-256, before the Hessian dominates; S measured 256-2048 |
| MCMC draws outside the optimiser bounds distort the results; the first MCMC run is unusable | they move B0 and depletion by at most 0.02 posterior SD; its B0 and depletion are usable | R conditioned the draws on the box; R-hat of B0 and depletion is 1.001-1.002 |
| a ramped penalised fit is close to the NUTS mean | it targets the Laplace mode (1.1-1.2% below it) | R ran the missing Laplace fit at sigma_R 0.6; the closeness to NUTS was two offsets cancelling |
| Schur-complement SEs replace sdreport as they are | log sigma_R is 30% too large; two extra gradient calls fix it | R compared with sdreport |
| WCPO bigeye is slow because of its tape (2-3 h estimated) | it does not converge with sigma_R free; the tape is not the limit | W ran it; P3 located the ill-posed directions and separated the fixes |
| the WCPO problem is in terminal deviations or flat selectivity | within-year contrasts in mid-series; sigma_R is the fix (same objective; not strict convergence) | P3 eigenvectors; stages 4-5 |
| fix the harvest cap in stage 1a | stage 1b design item, at most 5% tape | measured cost of the candidate fix: tape +10-49% (B); project lead's decision |
| Hessian compression on by default | on for a dense Hessian, off for a sparse one | P2: first Hessian 20 s off against 1,756 s on at 2,000 steps |

**Recommendation in brief.**

* **Now (0.2.x, no model-contract change):** the attach retry (#350); the fix for simulation with random deviations; bias adjustment by estimation mode; the zero-cell skip in estimation builds; a Laplace driver with a warm start, scaling, a final gradient check and corrected Schur SEs; MCMC without optimiser bounds and with proper priors required.
* **Stage 1b, in this order:** tape-lean likelihoods and a build-purpose argument in the new engine from the start; the catch equation with a cap that caps (#351); the recruitment deviation map as a linear map with a density (per step, per year, tied or fixed windows), whose per-year form is the WCPO fix; then the prior machinery.
* **Optional, after a gating prototype:** smooth reduced-rank bases and the state-space formulation. At 300-400 steps neither is needed for the cost of recruitment deviations alone. Keep the 1b state transition in a form that allows the state-space mode later.

## 2. Measured results on today's engine

### 2.1 io-yft: convergence and diagnostics

**Why the default fit failed** (m; V Task 2, B `03-repro-io-yft-attach.R`, R `s05`). At the Laplace optimum, the objective from deviations at 0 is NaN (largest harvest rate 6.66, 701 negative numbers at age); from the fitted modes it is 12429.26447 in about 4 s. `opal_fit()`'s final attach rebuilds from 0. From the default start the outer path is slow in any case: after 60 min, 51 gradient calls, log B0 still 20 SE from the optimum (V). The 3.8 h run's own end point was not saved, so the failure is reproduced at the optimum, not at its last iterate (R). The cap fix changes none of 25 stored fits (objective difference exactly 0); the attach retry is identical by construction whenever the attach succeeds (B).

**Laplace drivers** (m; V Task 1, R `s07`). (a) `nlminb` on the Laplace objective; (d) warm start from the penalised fit, `nlminb(scale = 1/SE)` from the penalised Hessian, exact bounds, TMB's inner solver, Hessian compression.

| model | deviations | (a) iterations, time | (d) iterations, time | reading |
|---|---|---|---|---|
| io-yft | 256 | 133, 4764 s | 13, 493 s | same optimum (parameters within 0.0004 SE), both from the same warm start; (a) had bounds on 2 of 53 parameters (R) |
| opakapaka | 75 | 60, 29 s | 14, 5.7 s | same optimum |
| NPO swordfish | 46 | 153, 58 s | 154, 49 s | no gain in iterations; ends 0.13 lower; 4-5 parameters at bounds |
| EPO bigeye | 187 | capped at 90 min | 70, 3128 s | (d) stopped 0.56 above the best objective, max gradient 0.018 |
| WCPO bigeye | 268 | capped at 12 iterations | 36, 7330 s, stopped | no optimum (section 2.5); row from W: b69f483b, zero-cell skip on; (a) = default driver, 12-iteration cap |

The scaling helps where the penalised Hessian is a good guide (io-yft, opakapaka) and not elsewhere. A scaled driver needs a final gradient check on the unscaled problem and a restart or Newton step when it fails (R). Final gradients of Laplace fits in this study are 0.001-0.03 (one fit 0.10) (P1, R): the Laplace gradient carries noise of about 0.01 from the inner tolerance, so a criterion of 1e-3 is not met without tightening the inner solve.

**Standard errors** (m; R `s08`, `s08b`). Schur-complement SEs take seconds and are within 9% of sdreport's for 52 of 53 parameters, but 30% too large for log sigma_R (0.1055 against 0.0814). Replacing that row and column by a central difference of the Laplace gradient (2 gradient calls, 106 s) gives 0.0806, and all 53 SEs within 0.89-1.06 of sdreport's. sdreport took about 50 min (e; RUN).

**Data fits.** The study has few residual diagnostics for random-effect fits. What exists: on io-yft the full-rank Laplace fit has log-CPUE residual RMSE 0.066 and composition RMSE 0.0778 (m; P1 `ref-fullrank-yft.rds`, sigma_R fixed 0.6); OSA residuals were checked only for equality with and without the zero-cell skip, on two composition rows through the building block of the random-effect branch (`oneStepPredict`) on a fixed-effect model (Z, R). No OSA residual set of a full random-effect fit was produced (section 6).

**Laplace against NUTS, same model** (m; R `s04`).

| quantity | Laplace | NUTS (mean; SD) | difference |
|---|---|---|---|
| log B0 | 14.6311 (SE 0.0474) | 14.6247; 0.0480 | +0.13 SD from the marginal mode |
| log sigma_R | -0.7853 (SE 0.0814) | -0.7613; 0.0836 | -0.17 SD from the marginal mode |
| terminal depletion | 0.2437 (plug-in) | 0.261; 0.026 (mode 0.259, median 0.260) | 0.6-0.7 SD below |

The depletion gap is not mode against mean (the posterior is nearly symmetric); it is a nonlinear function evaluated at shrunk deviations. A marginal estimate from a Laplace fit needs `sdreport(bias.correct = TRUE)` or draws (R). This check rests on one data set; no simulation test of the Laplace approximation was run.

### 2.2 io-yft: quantities by estimation mode

(m; A `04-compare-io-yft.rds`, R `s02a`, `s02b`.)

| fit | sigma_R | bias adjustment | B0 (1e6) | terminal depletion | MSY |
|---|---|---|---|---|---|
| penalised | 0.6 fixed | b = 1 | 2.460 | 0.229 | 99,283 |
| penalised | 0.6 fixed | Methot-Taylor ramp | 2.277 | 0.247 | 91,918 |
| Laplace | 0.6 fixed | b = 1 | 2.305 | 0.238 | |
| NUTS mean | 0.6 fixed | b = 1 | 2.290 | 0.256 | 91,275 |
| penalised | 0.456 fixed | Methot-Taylor ramp | 2.236 | 0.253 | 90,245 |
| Laplace | 0.456 estimated | b = 1 | 2.261 | 0.244 | 91,258 |
| NUTS mean | 0.467 (mean) | b = 1 | 2.249 | 0.261 | 89,105 |

### 2.3 Bias adjustment by mode

(m; A, R `s01`-`s03`.) opal computes recruitment as `BH(S) * exp(rdev - b * sigma_R^2 / 2)`; `b` (`bias_adj_y`) is data, default 1, the same in every mode.

* **Penalised fit:** b = 1 overstates B0 (io-yft +6.7% against the Laplace fit at sigma_R 0.6). A Methot-Taylor ramp, b_y = 1 - SE(rdev_y)^2 / sigma_R^2 from a first fit, brings it 1.1-1.2% below the Laplace fit at the same sigma_R; it converged in 1-2 refits. In R's toy model with known truth (300 replicates) the ramp removes the bias of log R0 (+0.067 to -0.015) and reproduces the Laplace estimate to 0.0003. It needs sigma_R to be right, and a penalised fit does not estimate sigma_R.
* **Laplace and MCMC:** b = 1. Four bundled or case-study models carry SS3 ramps (mean b 0.49-0.77) that would be wrong in such fits: correcting to b = 1 at the model's sigma_R moves B0 by +1.9% (NPO swordfish), +2.6% (opakapaka), +7.8% (bundled io-yft C2) and +9.2% (EPO bigeye; approximate, its fit hit a 60-min cap).
* The split of the penalised-to-Laplace B0 gap (8.1%, penalised at sigma_R 0.6 with b = 1 against Laplace with sigma_R estimated) into "sigma_R" and "ramp" depends on the order (sigma first 4.0% and 5.1%; ramp first 7.4% and 1.7%); neither is the attribution (R).
* `init_bias_adj_a` defaults to 0 while `bias_adj_y` defaults to 1. No current model is affected: each that estimates initial deviations supplies the vector (draft 6).

These results support the project lead's rule (ramp for penalised fits only; b = 1 for Laplace and MCMC). One refinement follows from the same theory and is untested here: a deviation that is held at 0 rather than integrated or sampled needs b = 0 in every mode, as the ramp gives uninformed years in a penalised fit (R's toy: mean b 0.011 in uninformed years). It matters for the window option of section 5.

### 2.4 Computation levers and scaling

**Levers** (m).

| lever | effect | source |
|---|---|---|
| Hessian compression (`tmbad.sparse_hessian_compress = 1`) | io-yft random-effect build 1.4 GB instead of at least 12.8 GB, same objective (checked with 40 random deviations); WCPO 2.77 GB, against a failed build without it (9.2 GB resident at the 13 GB address-space cap; killed at 15 GB without the cap) | RUN `05d`; W |
| zero-count composition cells skipped | objective identical (relative 3e-15), gradient 3e-12; tape -24% (io-yft, DM); -23% (WCPO) and -7 to -15% (other models) from the patch's simpler density, not from skipping (correction below); WCPO Laplace gradient 46.0 -> 35.0 s (W's machine; P3's container is about 2x slower; compare ratios only), memory 3.82 -> 2.97 GB | V Task 4; W; R `s11` |
| tape rewrites: composition likelihood as one matrix product per fishery (`lik`), vectorised population loop (`dyn`), batched length-to-age conversion (`sel`) | objective identical to 3e-12; WCPO tape 2.86 M -> 1.60 M lines (-44%), io-yft 0.82 M -> 0.35 M (-58%); WCPO objective call 35.9 -> 17.2 s, gradient 72.5 -> 44.0 s, one iteration 108 -> 61 s, memory 3.0 -> 1.6 GB; io-yft iteration 17.5 -> 12.0 s | P3 (P3b) |
| scaled driver (d) | io-yft 133 -> 13 iterations; none on NPO swordfish or WCPO | V; W |
| Schur SEs with the 2-gradient correction | about 2 min instead of about 50 (e) | R |
| harvest-cap candidate fix (not adopted) | tape +49% opakapaka, +28% bundled io-yft, +9.6% WCPO | B `06-timing.R` |

**Correction (2026-12-24, from the review of #296; see #364).** The figures for multinomial models in the zero-cell row are right as measured, but the saving is not from skipping cells. opal 0.2.0 adds `lf_addtocomp` to the observed proportions as well as the predicted ones, so no multinomial cell of the bundled models is exactly zero and none is skipped: the reduction came from the patch's simpler way of writing the density, on plain numbers. This covers WCPO bigeye (tape -22.7%, and the Laplace gradient and memory figures beside it) and the other multinomial models. The Dirichlet-multinomial figures stand: its counts are integers with true zeros.

The zero-cell skip is exact only while predicted compositions are renormalised to sum to one (R). In the WCPO tape before the rewrites, weight compositions are 58.6%, length compositions 14.5% and dynamics, growth and selectivity 26.4%; after them the compositions are 90% (m; P3). About 4 tape lines per composition cell remain, so models with many composition cells stay large. `lik` covers the multinomial only; `dyn` assumes selectivity and weights constant over years.

**Scaling with the number of deviations k** (m; S: io-yft extended by mirror-tiling its series, costs at fixed parameters, no fits).

| k | tape lines | peak memory GB | steady inner Hessian s | gradient s | outer iteration s |
|---|---|---|---|---|---|
| 256 | 948,691 | 1.43 | 3.9 | 22.9 | 34.5 |
| 512 | 1,842,986 | 2.36 | 14.7 | 109 | 185 |
| 1024 | 3,731,971 | 4.49 | 63.0 | 449 | 675 |
| 2048 | 7,208,136 | 8.35 | 235 | about 1,600 (e; S's estimate at k = 2000) | about 2,400 (e; S's estimate at k = 2000) |

Exponents (four sizes): steady Hessian 1.99 (1.87-2.11), first Hessian 2.01, tape 0.98, memory 0.86, build 2.09. The inner Hessian is 97-99% dense: every deviation affects every later number at age. Inner Newton iterations do not grow with k (11-13). The zero-cell skip multiplies the outer iteration by 0.76-0.84 at k = 256-1024. Reading (e; S): practical to about k = 500; at 1000 about 2.2 h per fit with 13 iterations; 2000 not practical. These assume iteration counts do not grow with k, and the counts seen range from 13 to 154.

**At the expected horizon of 300-400 steps** (e; interpolated between S's 256 and 512): about 50 s (300) to 100 s (400) per outer iteration on an io-yft-like model, ±30%, before the tape rewrites. A 15-70 iteration fit is then 15 min to 2 h. Cost order is not the binding limit at this horizon; iteration count and well-posedness are.

### 2.5 WCPO bigeye

**With the levers, no fit converged** (m; W, idle machine). Penalised refit reproduces the stored fit (objective 4087.164083, sigma_R 0.6 fixed, 75 s). Laplace with sigma_R free, compression and zero-cell skip on: one outer iteration about 3.4 min and 2.8 GB.

| run | iterations, time | Laplace objective | max gradient | inner Hessian smallest eigenvalue | sigma_R at stop |
|---|---|---|---|---|---|
| start (penalised fixed effects) | | 4029.144 | 23.3 | 0.87 | 0.6 |
| (d), stopped by judgement | 36, 7330 s | 4022.819 | 2843, growing for 9 calls | 0.0088 | 0.804 |
| default driver, capped | 12, 2917 s | 4025.279 | 7.1 | | |
| d' (scales capped at 1), capped | 17, 3007 s | 4024.930 | 10.5 | 0.35 | 0.723 |

At (d)'s end the analytic gradient (-2843) and a central difference (+306) disagree. None of these points gives an estimate.

**Why** (m; P3 P3a).

* The smallest inner-Hessian eigenvalues belong to contrasts between adjacent quarters inside a year in mid-series (2004 Q1 against Q2 with loadings 0.73 and -0.67; 2002 Q1-Q3; 1999 Q4-2000 Q3). Their share in the last 8 quarters is 0.00. Data curvature there is negative (0.866 - 1/0.6^2 = -1.9 at the start), so only the prior keeps the inner problem convex.
* A sigma_R scan at the penalised fixed effects: Laplace objective 4031.957, 4030.917, 4031.013, 4031.850 at sigma_R 0.60, 0.65, 0.70, 0.75; smallest inner eigenvalue 0.867, 0.612, 0.440, 0.329; non-finite Hessian at 0.80. The profile minimum (0.65-0.70) lies close to where the inner problem breaks down.
* The Laplace objective is sharply curved in the fixed effects: a step of 3e-3 along the gradient changes 0.5 log det of the inner Hessian by 0.27; finite-difference checks hold only at h <= 1e-5 (both measured at stage-3 iterates, sigma_R fixed). The cause was not found.
* The fixed-effect Schur complement has two flat directions, `par_sel[16]` and `[19]` (eigenvalues 0.00074 and 0.0029; condition 2.7e6). They are not what stops convergence (stage 5 below reached the same objective without them, at its cap).

**Refits that separate the fixes** (m; P3; driver (d), reduced-tape engine except stage 1, run side by side at load 2-6).

| fit | held | outcome | objective | B0 | depletion |
|---|---|---|---|---|---|
| stage 1 | last 8 deviations at 0 | cap, not converged; sigma_R 0.645 | 4029.909 | | |
| stage 2 | + `par_sel[16]`, `[19]` | cap, not converged; sigma_R 0.714, rising | 4029.366 | | |
| stage 3 | + sigma_R = 0.6 | converged: 31 iterations, max gradient 8.7e-4 (2.7e-5 after a Newton step), Hessian positive definite (at h = 1e-5) | 4030.3455 | 775,520 | 0.187 |
| stage 4 | `par_sel[16]`, `[19]`, sigma_R = 0.6; all 268 deviations free | `nlminb` convergence in 28 iterations; projected gradient 3.6e-3; Schur Hessian indefinite (-0.74), one selectivity parameter at a bound | 4027.3260 | 751,290 | 0.1837 |
| stage 5 | sigma_R = 0.6 alone | cap (45 min), gradient 0.36 | 4027.3261 | 751,420 | 0.1838 |

The objectives of stage 3 and stages 4-5 are not comparable (stage 3 has 8 fewer free deviations).

Stages 4 and 5 reach the same objective and quantities, so fixing sigma_R is what matters. The claim rests on that agreement, not on strict convergence criteria: only stage 3 meets them, and it holds eight deviations and two selectivity parameters as well. The penalised fit gives B0 872,992 and depletion 0.197.

**How well the data inform each deviation** (m; P3 `45-window-*.csv`). Data curvature (inner-Hessian diagonal minus 1/sigma_R^2) is below 1 only at the ends: WCPO steps 1-20 (1952-1956) and 263-268 (2017 Q3-2018 Q4); io-yft the last 4 steps and scattered early ones (one early contrast, 1954 Q3/Q4, with data curvature about 0.5, is the exception to the ends-only pattern in WCPO). A count rule (cohorts seen by 20 or fewer composition observations at selectivity above 0.1) picks a terminal window of 6 quarters on WCPO and 7 on io-yft (curvature below 1: 6 and 4) but misses WCPO's early window. These poorly informed deviations are held by the prior and are not the ill-posed directions, which sit where data curvature is largest (block medians 8-17; 22-48 at the largest loadings).

## 3. Formulation prototypes

### 3.1 Reduced-rank recruitment basis (P1)

`rdev = B z`, z ~ N(0, sigma_R^2 I), with a k x r matrix B in the data: the leading eigenvectors of an AR(1) correlation (rho 0.5 "ar5", 0.9 "ar9"), cubic B-splines with a random-walk prior, orthonormal Legendre polynomials in time ("pol"), a year-by-season polynomial tensor, and a year indicator (PY, section 3.2). Prototype patch: 7 lines in `R/model.R`.

**Cost** (m; `cost-table.csv`, `cost-exponents.csv`; load 1-7, the k = 2048 points inflated by up to 2x).

| | outer iteration at k = 256 | at 1024 | exponent in k |
|---|---|---|---|
| full rank (S, zero-cell skip) | 26 s | 541 s | 2.18 (three sizes, wide interval) |
| r = 20 | 2.0 s | 9.5 s | 1.16 (1.07-1.25) |
| r = 40 | 3.8 s | 21 s | 1.07 (0.58-1.55) |
| r = k/12 | | 43 s | 2.13 (1.88-2.38) |

Cost is about linear in k at fixed r and returns to k^2 if r grows with k. Memory is hardly relieved (7.0 against 8.35 GB at k = 2048) and the model build is not helped (exponent 2.2-2.4).

**Convergence and data fits.** All io-yft fits that started converged (`nlminb` code 0, 72-117 iterations, max gradient 0.004-0.025, one B-spline r = 20 fit 0.10, Hessian positive definite). Every WCPO fit converged with sigma_R estimated (60-131 iterations, 7-37 min under load, max gradient 0.001-0.012), where full rank did not. Several WCPO fits have a non-positive-definite fixed-effect Hessian from the flat selectivity direction. On io-yft, index and composition fits are unchanged from r = 20 up: log-CPUE RMSE 0.065-0.081 (0.065-0.075 for the AR(1) and spline bases) against 0.066 at full rank (0.097-0.100 at r = 10); composition RMSE 0.0776-0.0778 against 0.0778.

**What the basis smooths away** (m). Share of the variance of the full-rank deviations outside the span of B, io-yft: ar5 0.51 (r = 20), 0.43 (r = 40), 0.23 (r = 80). WCPO, against the penalised deviations: ar5 0.33 (r = 20), 0.24 (r = 40); per year 0.17. The retained part is the low-frequency series; quarter-to-quarter spikes are lost (`fig-recruitment.png`).

**Quantities, io-yft** (m; `fit-table.csv`; full rank B0 2.305e6 and depletion 0.238 at sigma_R 0.6, 2.261e6 and 0.244 with sigma_R 0.456 estimated).

| basis | sigma_R fixed 0.6: B0 change, r = 20 / 40 | depletion, r = 20 / 40 | sigma_R estimated, r = 40: sigma_R, B0 change, depletion |
|---|---|---|---|
| ar5 | +18% / +9% | 0.174 / 0.205 | 0.46, +2.5%, 0.222 (r = 80: 0.43, -1.2%, 0.244) |
| ar9 | +32% / +17% | 0.170 / 0.184 | 0.29, -3.0%, 0.224 |
| B-spline | +26% / +16% | 0.180 / 0.186 | 0.67, +27%, 0.175 |
| polynomial, random | +28% / +12% | 0.185 / 0.217 | |
| polynomial, penalised fixed | +32% / +12% | 0.179 / 0.216 | |

P1's one-line summary ("B0 +9-18% at sigma_R 0.6; about 3% at r >= 40 with sigma_R estimated") holds for the AR(1) bases; the B-spline breaks it (+27% at r = 40, +148% at r = 20, sigma_R estimated); the table above, from its own output file, is the fuller picture. A rank of 10 is not usable (B0 4.9e6 to 8.7e6).

Two things confound these shifts and were not separated. First, sigma_R changes meaning: AR(1) bases are not variance-preserving (marginal variance of B z is 0.03-0.27 sigma_R^2 for ar5 r = 20, 0.18-0.48 for r = 40), so estimated values (0.29 to 1.18) are not recruitment SDs. Second, all fits used b = 1, which is the right correction only when the marginal variance is sigma_R^2; with a basis it needs sigma_R^2 diag(B B'). Part of the upward B0 shift at fixed sigma_R may be this mismatch. It is not all of it, because the spline and polynomial bases, scaled to unit average variance, shift as much.

**Model choice** (m). AIC (fixed parameters only) prefers autocorrelated bases at r = 40-80 to iid full rank on io-yft (ar5 r = 80: 24908.6 against 24964.5). This compares priors, not the approximation: it says the data prefer some autocorrelation in recruitment and that r = 10-20 is too small.

**MULTIFAN-CL-style polynomials.** MFCL's orthogonal-polynomial recruitment (`src/myorth.cpp`, `src/recinpop_orth.cpp`) builds monomials on [-1, 1] in year, season and region, orthonormalises their tensor products by Gram-Schmidt, estimates the coefficients as penalised fixed effects (no integration), and adds a penalty of 0.01 times the sum of squared coefficients per level, leaving the year intercept unpenalised. P1's `pol` basis spans the same space as MFCL's year basis but differs in its penalty: weight 1/(2 sigma_R^2) = 1.39 on rescaled coefficients, the intercept included, and one dimension over quarterly steps (factual notes; penalty weight read from the MFCL source for this report).

* Penalised fixed coefficients fit in 1 s (io-yft) and 6-7 s (WCPO) because there is no inner solve. On io-yft, both at sigma_R 0.6, B0 is within 0-3% and depletion within 0.006 of the random-coefficient fit. On WCPO the random-coefficient fits estimated sigma_R (0.33-0.35), so their 6-10% higher B0 and 0.025-0.035 higher depletion mix the integration with sigma_R.
* A global polynomial follows local recruitment swings worse than local bases: io-yft Laplace objective 12445.1 (pol r = 40) against 12426.4 (ar5) and 12425.2 (spline). It also puts 4-10 times sigma_R^2 of marginal variance at the ends of the series. This carries over to MFCL's form.
* The year-by-season tensor was worse still, but only under P1's single penalty; MFCL penalises each level separately, which was not tried.
* This route gives no marginal likelihood and no estimate of sigma_R.

**WCPO quantities** are in section 3.3 with the per-year fit.

### 3.2 One deviation per year (PY)

Every quarter of a year takes that year's deviation (67 instead of 268; year-indicator basis in P1's patch, because b69f483b does not run `recruitment(deviations = "per_year")`). sigma_R estimated.

* **Convergence** (m): `nlminb` code 0 in 70 iterations, 2179 s at load 4-5 (about 31 s per iteration); max gradient 0.0031 (0.0246 after a restart: gradient noise); Schur Hessian positive definite (0.34-4051).
* **Inner Hessian at the optimum** (m): smallest eigenvalue 4.06, condition 590, against 0.0088 and 1.2e5 at W's quarterly stopping point. Tying the quarters of a year removes the near-singular directions that P3 identified. The two sources agree.
* **Fit** (m): objective 4025.865, within the range of the reduced-rank fits (ar5 r = 20-40: 4023.1-4026.9; no converged quarterly fit exists to compare). The within-year contrasts are 17% of the variance of the penalised quarterly deviations.
* **Quantities** (m): sigma_R 0.419 (SE 0.123; the SD of annual deviations, not comparable with the quarterly 0.6), B0 790k, depletion 0.198.

### 3.3 WCPO bigeye across the converged alternatives

No free quarterly Laplace fit exists to compare against. The converged alternatives (m):

| fit | sigma_R | objective | B0 | terminal depletion | convergence quality | source |
|---|---|---|---|---|---|---|
| penalised quarterly | 0.6 fixed | 4087.164 (joint) | 873k | 0.197 | converged | W |
| Laplace, quarterly, stage 3 (8 deviations and 2 selectivity parameters held) | 0.6 fixed | 4030.346 | 776k | 0.187 | strict criteria met | P3 |
| Laplace, quarterly, stage 4 (all deviations free) | 0.6 fixed | 4027.326 | 751k | 0.184 | optimiser converged; Hessian indefinite | P3 |
| Laplace, per year | 0.42 est. | 4025.865 | 790k | 0.198 | converged, Hessian PD | PY |
| Laplace, ar5 r = 20 / 40 | 0.60 / 0.52 est. | 4026.9 / 4023.1 | 906k / 871k | 0.195 / 0.195 | converged; PD | P1 |
| Laplace, ar5 r = 40 | 0.6 fixed | 4024.767 | 876k | 0.185 | converged (code 0, 57 iterations); max free gradient 2.6e-4 in one evaluation, no restart; 3 selectivity parameters at bounds; Hessian PD (0.24-1.4e4) | P1 `fit-table.csv` (not in P1's tables) |
| Laplace, B-spline r = 40 | 0.46 est. | 4018.5 (best AIC, 8091.1) | 670k | 0.181 | converged; PD | P1 |
| Laplace, polynomial r = 20 / 40 | 0.33 / 0.35 est. | 4028.2 / 4023.7 | 783k / 787k | 0.206 / 0.199 | converged; Hessian not PD | P1 |
| penalised polynomial r = 20 / 40 | 0.6 fixed | joint, not comparable | 739k / 707k | 0.181 / 0.164 | converged; PD | P1 |

Stage 3 used b = 1 for the 8 deviations held at 0 (16.5% below the curve; effect on B0 and depletion not measured).

Objectives are comparable only within one prior structure. B0 ranges from 670k to 906k and depletion 0.172-0.233 across the Laplace reduced-rank fits (0.164 with the penalised polynomial) (P1's text gives 706-906k; its table has the spline r = 40 fit at 670k). For this stock, the choice of recruitment structure moves B0 by more than the choice of estimation mode did on io-yft.

### 3.4 State-space formulation (P2)

A purpose-built RTMB model, not opal: log numbers at age are random effects with process error, so each step depends only on the previous one. Quarterly steps, 12 ages, three fleets, Baranov catch with a random walk in log F, age compositions, simulated data, one seed. The "current" form (deviations random, numbers deterministic) is the same model for comparison.

**Cost order and sparsity** (m; one run at a time).

| | state-space | current form |
|---|---|---|
| inner Hessian | block-banded: a 15 x 15 block per step, coupled only to the next step; 0.6% nonzeros at 256 steps | 100% dense |
| steady Hessian exponent in steps T | 1.06 (1.04-1.09) | 2.03 (1.85-2.22) with k = T |
| outer iteration exponent | 1.04 (1.01-1.08), T = 256-4000 | about 2 (objective 1.96, gradient 2.00; outer 1.75, wide interval; T = 256-1000) |
| Cholesky factor nonzeros | proportional to T | k^2 |
| compression | off: first Hessian 20 s at T = 2000; on: 1,756 s | on, needed for memory |

The current-form exponent reproduces S's k^2 on a different, lighter model: the order belongs to the formulation.

**At 300-400 steps** (m at 256 and 500; in between (e), linear).

| per step count | state-space, log F random, compression off, T = 256 / 500 | state-space, F fixed, compression off, 256 / 500 | 300-400 (e) | current form, one random process (k = T), 256 / 500 | current form, four random processes (k = 4T), 256 / 500 |
|---|---|---|---|---|---|
| build (`MakeADFun`) | 0.23 / 0.41 s | 0.20 / 0.39 s | 0.3 s | 0.21 / 0.36 s | 0.23 / 0.41 s |
| first Hessian (one-off taping) | 2.2 / 4.4 s | 1.2 / 2.6 s | 2.6-3.5 s | 2.1 / 8.2 s | 11.7 / 53 s |
| steady Hessian | 0.011 / 0.022 s | 0.007 / 0.013 s | 0.013-0.018 s | 0.13 / 0.51 s | 1.19 / 5.85 s |
| outer iteration | 0.11 / 0.23 s | 0.065 / 0.14 s | 0.13-0.18 s | 1.5 / 4.2 s | 15.9 / 93 s |
| peak memory | 0.72 / 1.15 GB | 0.57 / 0.81 GB | 0.8-1.0 GB | 0.37 / 0.48 GB | 0.56 / 1.27 GB |

Set-up cost is small at this horizon if compression is off; with it on, the first Hessian is 21 s at 256 steps and 100 s at 500. Full fits (m): state-space 30 iterations, 3.2 s at 256 steps; current form with four random processes 57 iterations, 741 s. The state-space fits at 1000 steps and more recover the simulation truth within about 0.15 on the log scale.

At 300-400 steps the state-space form is roughly 20-30 times cheaper per iteration than the current form with recruitment as the only random process (like for like, fishing mortality fixed in both, second and fifth columns: 0.065 against 1.5 s at 256 steps, 0.14 against 4.2 s at 500), and over 100 times with four random processes per step (the table's first and last columns). These are the prototype's times. In opal the tape per step is about 6 times larger (about 3,700 lines against 600) and the state has 28 or more ages against 12, so a state-space opal would cost several times more per step (e; P2), still linear.

**What opal's dynamics would need** (e; P2's reading of the b69f483b code, nothing implemented).

1. **Catch.** opal solves each fishery's harvest rate from known catch and penalises 1 - sum F with `posfun()`. With random states this is a steep penalty on a function of the random effects. P2 used Baranov with estimated F and did not prototype the known-catch case; it is the main risk and is tied to #351.
2. **Observation models.** The index likelihood already reads numbers by step. Compositions use catch at age within a year, which keeps the band narrow.
3. **Process variances.** A second variance (survival process error, sigma_N) joins sigma_R; bias adjustment becomes a correction on the mean of the age-0 transition and its behaviour by mode would have to be measured again.
4. **Initial state.** The equilibrium becomes the prior mean of the first state.
5. **Simulation and OSA.** Simulation needs the transition written as a time loop; OSA refits should be cheap with a sparse Hessian (not measured).
6. **MCMC.** Joint sampling faces about 28 x T states (about 7,200 for io-yft) instead of T deviations, with two variance parameters; not run.
7. **Configuration and contract.** A state array, sigma_N and an initial SD; stored fits change layout.

Effort (e; P2): a first state-space model behind an option is 300-500 lines changed plus tests; the full change is a multi-PR milestone of several weeks.

## 4. MCMC viability

### 4.1 io-yft

(m; RUN, V Task 3, R `s09`, `s09b`, `s10`.) Joint NUTS over deviations and other parameters, SparseNUTS, sigma_R fixed at 0.6 unless stated.

| run | max R-hat | min bulk / tail ESS | divergences | draws outside optimiser bounds | leapfrog steps per draw | wall time |
|---|---|---|---|---|---|---|
| dense metric, no bounds, 3 x (500 + 1000), default adapt_delta, all 308 parameters | 1.476 (one fishery's selectivity; B0 and depletion 1.001-1.002) | 6 / 16 | 5.2% | 24.5% (R) | 60-64 | 2867 s |
| as above with sigma_R sampled, 4 chains | 1.092 | 31 / 51 | 2.0% | 24.8% (R) | 63 (one chain 127) | 3799 s |
| dense metric from the fitted Hessian, fisheries 14 and 15 fixed, 4 x (500 + 1000), adapt_delta 0.9 | 1.042 | 113 / 63 | 0.95% | 22.7% | 126 | 5211 s |
| same plus five logistic widths fixed (one seed) | 1.090 | 35 | 1.18% | 13.7% | 62-126 | 4035 s |
| `opal_mcmc()` as designed: diagonal (stan) metric with bounds | not finished | | | | | warm-up 100 of 400 after 33 min; about 8 h (e) |

* SparseNUTS 1.0.2 refuses bounds with a dense metric, so `opal_mcmc(metric = "dense")` stops today.
* The draws outside the box are in `log_lf_tau` of fleets with little composition data (below -9) and logistic selectivity widths (beyond ±7). opal's priors there are proper (normal, SD 2). Keeping only the in-box draws moves B0 and depletion by 0.00-0.02 posterior SD (R). V had concluded the opposite; R's check is direct and is the one to use.
* The first run's B0 and depletion agree with the better-mixed run within 0.21 posterior SD in log B0 (R). Its caveat is the 5.2% divergences.
* No funnel in sigma_R on io-yft: `log_sigma_r` R-hat 1.002, bulk ESS 954 (RUN). The slow parameters are selectivity (fisheries 5, 14, 15).
* One seed per configuration. No NUTS run on a model with a bias ramp. Log sigma_R has no prior in the sampled model (flat on the log scale; R).
* opakapaka for comparison: 4 x 1500 in about 1 min, max R-hat 1.006-1.014 (A).

### 4.2 WCPO bigeye pilot (P4)

**No draws** (m). Two chains, dense metric from the penalised Hessian, adapt_delta 0.9, no bounds, sigma_R fixed 0.6: stopped at the 2 h cap with both chains at warm-up iteration 150 of 400 (about 30 s per iteration over the first 50, 42 s on average over 150). There is no R-hat, ESS, divergence or out-of-bounds result.

* Joint gradient 0.023 s alone, 0.042 s inside a chain; so about 1,000-1,200 gradients per warm-up iteration on average (e; inferred from wall time, not counted).
* The penalised Hessian is positive definite with condition 5.3e7 (V's io-yft metric: eigenvalues 0.59 to 1.0e5).
* 26 sampled parameters (log B0, 4 log q, 21 selectivity) have no proper prior; the model's `priors` list is empty. The posterior may be improper in those directions, and the project lead's rule (a proper prior on every sampled parameter) would have stopped this run before it started.
* sigma_R was fixed, so the pilot says nothing about a sigma_R funnel on the stock whose Laplace fit fails through sigma_R.

### 4.3 Cost per draw by size

| model | sampled parameters | joint gradient | measured | per iteration and chain (derived) | 4 x 1500 on 4 cores |
|---|---|---|---|---|---|
| opakapaka | 75 deviations plus the other parameters | about 1 ms (V) | about 1 min for 4 x 1500 (A) | about 0.04 s | about 1 min (m) |
| io-yft, default adapt_delta | 308 | 20 ms (RUN) | 2867 s, 3 chains, 62 leapfrogs | 1.9 s | about 48 min (m, 3 chains) |
| io-yft, adapt_delta 0.9 | 304 | 20 ms | 5211 s, 126 leapfrogs | 3.5 s | 87 min (m) |
| WCPO bigeye, as configured | 294 | 23 ms (42 ms in chain) | 30 s per iteration over the first 50, 42 s average over 150 | 30-49 s in warm-up | not reached; about 12-20 h if the warm-up pace held (e); post-warm-up pace not measured |
| WCPO bigeye, if it adapted to io-yft's 126 leapfrogs | 294 | 42 ms | | about 5 s (e) | about 2.2 h (e); the pilot gives no evidence that it would |

Extensions, none run: with the tape rewrites the WCPO joint gradient falls 23% (31 -> 24 ms; P3). With per-year or reduced-rank deviations the latent vector is 67 or r instead of 268 (P1). With a state-space formulation it is about 40 x 268, about 10,700 states (e).

### 4.4 Prior machinery

The rule "no optimiser bounds; proper priors on every sampled parameter; report the share of draws outside the bounds" is supported by the io-yft results and exposed as necessary by the WCPO pilot. It creates a need the package cannot meet today: seeing what the priors imply. Draft 7 proposes `opal_prior_sample()`, a prior pushforward of B0, depletion, MSY and trajectories with the share of draws in which catch exceeds the stock, prior predictive checks, and prior-posterior contraction. Costs are one dynamics pass per draw. It depends on the MCMC change (draft 4) and on the fix for simulation with random deviations (milestone-1 draft 35). The catch-exceeds-stock share is a direct measure of how much unbounded sampling needs the harvest cap (#351).

## 5. Recommendation

### 5.1 Reasoning

* At 300-400 steps with recruitment as the only random process, today's dense formulation is affordable (1-1.5 min per iteration (e); the tape rewrites cut an iteration by 31% on io-yft and 44% on WCPO). The measured obstacles are the driver, two bugs, ill-posed quarterly contrasts when sigma_R is free, and missing priors. None of them needs a new formulation.
* The WCPO failure has a cheap structural fix with direct evidence: tie quarters within a year (converged with sigma_R estimated; objective within the range of the reduced-rank fits, no converged quarterly fit exists to compare) or fix sigma_R (same optimum with and without the other holds; strict convergence shown only with them). A smooth basis also converges but moves B0 by 9-32% on io-yft at ranks 20-40 with sigma_R fixed, changes the meaning of sigma_R and needs a bias adjustment that was not built.
* The state-space formulation is the only route to several random processes per step at this horizon (over 100 times cheaper per iteration in the prototype), and the design document makes state-space capability a requirement. Its evidence is a prototype with a catch equation opal does not have, and its main risk (known catch with a cap under random states) is unmeasured.
* The per-year tie, the window option and a smooth basis are one mechanism: a linear map from a short vector to the per-step deviations, with a density on the short vector. The design document already asks for a deviation map and for deviations passed to a density.

### 5.2 Now: stage 1a follow-ups or a 0.2.x maintenance release

No change to the model contract (v6) in any of these.

| order | item | evidence | trade-offs and effects |
|---|---|---|---|
| 1 | Attach retry from the fitted modes (#350, decided) | section 2.1 | none on stored fits |
| 2 | Simulation for models with random deviations (milestone-1 draft 35) | `simulate()` errors for every such model on b69f483b | prerequisite of the principle that simulation works for every model, of self-tests of the Laplace approximation and of prior predictive checks |
| 3 | Bias adjustment by mode (draft 2) with the initial-state default (draft 6): Methot-Taylor helper for penalised fits; random-effect and MCMC fits with a ramp below 1 warn and reset to 1 | section 2.3 | random-effect fits of the four ramped models move B0 by 2-9%; NEWS entry and re-rendered vignettes; penalised fits are unchanged unless the helper is used |
| 4 | Zero-count cells skipped in estimation builds only (draft 5); OSA and simulation always build the full density | sections 2.4; Z | objective identical to rounding; requires renormalised predictions (keep a test); the build-purpose switch is defensive |
| 5 | Laplace driver (draft 3): warm start with the penalised deviations as the inner start, scaled `nlminb` with exact bounds, compression on, a final gradient check on the unscaled problem with a restart, Schur SEs with the 2-gradient correction for variance parameters; add a diagnostic that reports the inner Hessian's smallest eigenvalues and each deviation's data curvature | sections 2.1, 2.5 | no gain on flat problems (NPO swordfish, EPO bigeye); the diagnostic is what would have named the WCPO problem in minutes (e; assumes a steady inner Hessian plus a 268 x 268 eigen-decomposition) |
| 6 | MCMC (draft 4): no optimiser bounds, classed error for sampled parameters without a proper prior, dense metric from the fitted Hessian, share of draws outside the fit's bounds reported with its effect on B0 and depletion | section 4 | until #351 lands, draws that reach infeasible catch give NaN, which NUTS records as divergences; whether any of io-yft's 0.95% are of this kind was not checked; say so in the output; data-poor selectivity (fleets without compositions, logistic widths below a bin) needs priors or fixing first |

For a quarterly model whose Laplace fit will not converge today, the practical advice from the evidence is: fix sigma_R, or fit it by profile over a few values, and check the inner Hessian's smallest eigenvalue at each.

### 5.3 Stage 1b: what to build, in order

1. **Tape-lean observation likelihoods and a build-purpose argument, designed into the new engine.** The 1b engine rewrites the dynamics and indexes likelihoods by observation event; write them in P3's forms from the start (one matrix product per fishery with constants built in R; catch at age only where a composition uses it), with the plain form kept as a reference test. Make the build purpose (estimation, diagnosis, reporting) an explicit argument of the runtime builder, carrying the zero-cell skip, and make Hessian compression a per-build setting chosen from the Hessian's density. Trade-off: retrofitting the rewrites into 0.2.x would give WCPO-size models -44% per iteration two to three months earlier (e; from the stage 1b target of finishing by end of February, devlog 2026-12-15), but the population-loop rewrite assumes time-invariant selectivity and would be discarded; only the multinomial likelihood rewrite (-25% WCPO tape) is a candidate for 0.2.x if WCPO work cannot wait.
2. **Catch equation with a cap that caps (#351), at most 5% tape.** Decide it with the Baranov design (a smooth cap on F and a catch penalty are already specified there). It is a precondition for clean unbounded MCMC, for inner solves started far from the modes, and for any state-space mode. Slack fits either stay bit-identical or change at rounding level; state which.
3. **The recruitment deviation map as a linear map with a density.** `rdev = B z` with B built in R from the configuration:
   * per step (identity), per year (indicator) and per event, as the configuration specification already names;
   * a window option: deviations selected by the user, or proposed from the data-curvature diagnostic, are tied to a neighbour or year, or fixed at 0;
   * bias adjustment computed from the map (sigma_R^2 diag(B B'); 0 for a deviation fixed at 0) so the mode rule of section 2.3 holds under any map.
   Per year is the WCPO fix and should ship first. Contract: the random-effect vector changes length and name, so this is model contract v7; align it with the bump already planned for the new engine. Cost of the evidence gap: which window treatment (tie, fix, tighter prior) is best was not compared (section 6).
4. **Prior machinery (draft 7)** once items 2 and 3 and the simulation fix are in: prior sampling, pushforward with the catch-exceeds-stock share, prior predictive checks, contraction.
5. **Keep the state transition a function of the previous state only**, as the event-walk design intends, and keep process deviations addressable by a density, so a state-space mode can be added without another engine rewrite.

### 5.4 Optional, each behind a gate

| item | gate | why optional |
|---|---|---|
| Smooth reduced-rank bases (AR(1) eigenbasis, B-spline) as further maps | a sigma_R convention and bias adjustment from the map are implemented; projections beyond the series are defined; a simulation test shows B0 unbiased at the chosen rank | not needed for cost at 300-400 steps; at ranks 20-40 they move B0 and lose about half the quarterly variance; AIC says the data like autocorrelation, which an AR(1) density on full-rank deviations would also give, at dense cost |
| MFCL-style penalised polynomial recruitment | wanted for replicating MULTIFAN-CL assessments through the converter | fits in seconds, but a global polynomial tracks recruitment worse than local bases and gives no sigma_R |
| State-space mode (numbers at age random) | a prototype with opal's known-catch harvest rate and the new cap under random states converges and stays banded; simulation and OSA work in it | research track in the design document; unmeasured main risk; needed when several random processes per step are wanted (selectivity or survival deviations), where the dense form costs k^2 with k a multiple of the steps |
| Parallel inner-Hessian columns | measured on io-yft and WCPO first | divides the constant by the core count at best; unmeasured |
| Another back end | a like-for-like compiled-TMB comparison | not tested by anything in this study |

### 5.5 Where sources disagree, and which this report uses

| topic | sources | used | why |
|---|---|---|---|
| cost exponent | R: k^1.5 (32-256); S: k^2 (256-2048); P2 current form: 2.03 | k^2 | wider range, reproduced on a second model |
| WCPO fit time and cause | V: tape, 2-3 h (e); W: no convergence; P3: sigma_R and within-year contrasts | W and P3 | V's estimate assumed convergence; its start diagnostics still hold |
| which WCPO fix matters | P3 main text ("not separated"); P3 follow-up stages 4-5 | the follow-up | it ran the separating fits; note they agree on the objective, not on strict criteria |
| MCMC out-of-bounds draws; first MCMC run | V against R | R | direct computation on the draws |
| ramp against NUTS | A's first reading against R | R | R ran the like-for-like Laplace fit |
| reduced-rank B0 shift | P1 summary line (+9-18%; about 3%) against P1 `fit-table.csv` | the table (+9-32% with sigma_R 0.6 at r = 20-40; -3% to +27% with sigma_R estimated at r >= 40, up to +148% at r = 20) | the summary covers the ar5 basis only |
| WCPO reduced-rank B0 range | P1 text 706-906k; table includes 670k | 670-906k | table |
| WCPO per-iteration time | W 204 s; P3 108 s (base), 61 s (reduced) | each in its own context | W counts all objective calls per iteration on an idle machine; P3 counts one objective and one gradient on a container whose gradient is twice as slow as W's; compare ratios only |
| harvest-cap tape cost on WCPO | B +9.6%; R +9.0% | either | different operation counts |
| `stage-1b-notes.md` | says k^1.5 in its cost item and names flat selectivity as the WCPO limit | superseded by S and P3 | its item 5 still says k^1.5 (item 1 already cites S); its WCPO paragraph predates P3 |

## 6. Untested items and caveats

**Not tested.**

* OSA residuals and simulation for a full random-effect fit. The OSA evidence is two composition rows per method; simulation with random deviations fails on b69f483b. The principle that both work for every model is not yet demonstrated for random-effect models, under any formulation.
* A simulation test of the Laplace approximation; the check is one data set against NUTS.
* Window treatments compared as refits (tied, fixed at 0, tighter prior); only "last 8 at 0" was fitted, with b = 1. The b = 0 point for fixed deviations (section 2.3) is an inference from theory.
* A free quarterly WCPO Laplace fit with sigma_R estimated: none converged, so WCPO has no like-for-like benchmark for any alternative, and no Laplace-against-NUTS comparison.
* MCMC on WCPO with proper priors, with sigma_R sampled, or with per-year deviations; NUTS under a bias ramp; more than one seed anywhere.
* The reduced-rank patch with OSA, simulation, projections, MCMC or the configuration layer; the per-year fit through opal's own `recruitment(deviations = "per_year")`.
* State-space with known catch and a harvest cap; with length compositions; at opal's tape size; its MCMC, OSA and simulation.
* The tape rewrites for Dirichlet and Dirichlet-multinomial likelihoods and for time-varying selectivity.
* Parallel Hessian columns; CPUE centring; any other back end.
* MFCL's per-level penalties on a year-by-season basis.

**Caveats on what was measured.**

* Wall times are mostly from shared cores (±30-50%). S's gradient at k = 256 varied 9.6-29.6 s across repeats. P1's k = 2048 points and all P1 and P3 fit times are under load.
* Capped or stopped runs are stopping points, not estimates: W's three WCPO runs; P3 stages 1, 2 and 5; EPO bigeye's Laplace fits (flat valley; approximate); NPO swordfish at the sigma_R bound.
* "Converged" for Laplace fits here means `nlminb` code 0 with a final gradient of 0.001-0.03 (one fit 0.10), except P3 stage 3 (2.7e-5 after a Newton step).
* S's extrapolations beyond k = 1024 assume iteration counts independent of k; the k = 2048 gradient was not measured.
* P2's times are the prototype's (12 ages, about 600 tape lines per step, Baranov); its random-effect count includes states and is not comparable with S's k. One seed.
* P1's two lost outputs (io-yft and WCPO ar5 r = 80) are quoted from logs without quantities. AIC counts fixed parameters only and compares different priors.
* PY assumes the first quarter of the series is season 1; its sigma_R is an annual SD.
* P4 measured the pace of warm-up only; the gradients per iteration are inferred.
* The effort figures (reduced-rank feature 3-4 weeks, penalised-polynomial route about 1 week, state-space several weeks) are the workers' estimates, not measurements.
* The WCPO quantities in section 3.3 are for comparing formulations of a bundled evaluation model; none is an assessment result.

## Figures to include

| figure | path (branch `claude/opal-engine-study` unless stated) |
|---|---|
| io-yft recruitment and depletion by estimation mode | RUN branch, `orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/output/fig/fig1-recruitment-depletion.png` |
| memory of the random-effect build with and without compression | RUN branch, same folder, `fig2-memory-re-build.png` |
| MCMC traces of the slow selectivity parameters; of sigma_R | RUN branch, same folder, `fig3-trace-slow-parameters.png`, `fig4-trace-sigma-r.png` |
| cost and memory against k, dense formulation | `orchestration/opal-engine-study/s-scaling/output/scaling.png` |
| WCPO time per configuration and memory with and without compression | `orchestration/opal-engine-study/w-wcpo-levers/fig-time-per-configuration.png` |
| WCPO and io-yft tape share by component, before and after the rewrites | `orchestration/opal-engine-study/p3-tape-wcpo/fig-tape-share-by-component.png` |
| data curvature per recruitment deviation (WCPO) | `orchestration/opal-engine-study/p3-tape-wcpo/fig-deviation-informedness.png` |
| deviation windows by rule, WCPO and io-yft | `orchestration/opal-engine-study/p3-tape-wcpo/fig-window-wcpo.png`, `fig-window-ioyft.png` |
| reduced-rank cost against k | `orchestration/opal-engine-study/p1-reduced-rank/fig-cost-vs-k.png` |
| recruitment series, full rank against reduced rank (io-yft, WCPO) | `orchestration/opal-engine-study/p1-reduced-rank/fig-recruitment.png` |
| state-space cost against steps; sparsity pattern at 256 steps | `orchestration/opal-engine-study/p2-state-space/output/cost-vs-T.png`, `output/sparsity-T256.png` |
