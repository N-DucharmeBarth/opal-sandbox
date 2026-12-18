# Report revision: random effects and MCMC on opal at full size (engine study)

Revision of the shared report's sections, for the parent to fold into the Claude Doc. Order follows the user's principle: fit and diagnostics first (model fit and convergence, MCMC diagnostics, bias-adjustment and estimation-mode checks), then the management quantities as a comparison across estimation modes, then computation and scaling.

**Tags.** *Measured*: a number printed by a named script into a named output on a sandbox branch. *Estimated*: derived or extrapolated, with the basis stated. Branch short names used below:

| short | sandbox branch | folder |
| --- | --- | --- |
| RUN | `claude/opal-milestone-1-io-yft-re-mcmc` | `orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/` |
| V | `claude/opal-milestone-1-engine-validation` | `orchestration/opal-milestone-1/prototypes/engine-validation/` |
| A | `claude/opal-engine-study-bias-adj` | `orchestration/opal-engine-study/a-bias-adjustment/` |
| B | `claude/opal-engine-study-engine-bugs` | `orchestration/opal-engine-study/b-engine-bugs/` |
| Z | `claude/opal-engine-study-zero-cell` | `orchestration/opal-engine-study/z-zero-cell-osa-sim/` |

All on opal upstream `dev` 361e3e9 (B also on 8ee5dd9: identical files and numbers), R 4.6.2, RTMB 2.0, TMB 1.9.25, SparseNUTS 1.0.2, 4 cores, 15 GB. Wall times taken while other jobs shared the cores are marked "under load"; iteration and call counts are load-free.

Status: the independent review (Opus, unanchored) is running; verdicts that change a conclusion will be marked here before this goes into the doc. 

## 1. Summary

1. **The 3.8 h failure of the default random-effect fit was two engine bugs, not the optimiser or the Laplace approximation** (measured; V Task 2, B). `opal_fit()`'s final attach rebuilds the model with the recruitment deviations at 0; at the Laplace optimum that start removes more fish than exist, because the harvest-rate cap (`posfun()`) adds its penalty but discards its capped value; the objective is NaN and the attach errors. From the fitted modes the same objective is 12429.26447 in 4.5 s. Neither bug changes any of 25 stored fits. User decision: the attach retry lands in milestone 1; the cap is redesigned in stage 1b (cost target at most 5% tape).
2. **A fast Laplace driver works where the problem is well conditioned** (measured; V Task 1 variant d): warm start from the penalised fit, `nlminb(scale = 1/SE)` with the penalised SEs, exact bounds, TMB's own inner solver. io-yft 133 -> 13 iterations (4764 -> 493 s), opaka 60 -> 14, no gain on NPO swordfish (flat objective), EPO bigeye stops 0.56 higher on a flat valley. Bounds are required (unbounded scaling drove NPO sigma_R to 3e-7).
3. **MCMC as `opal_mcmc()` would run it cannot combine a dense metric with bounds** (SparseNUTS refuses), and with bounds (stan metric) it would take about 8 h. Without bounds, with the two unidentified fisheries (14, 15) fixed: max R-hat 1.042, 0.95% divergences (was 1.476 and 5.2%), but 22.7% of draws lie outside opal's optimiser bounds (measured; V Task 3). Proposal: no bounds in MCMC, proper priors on every sampled parameter.
4. **Recruitment bias adjustment must follow the estimation mode** (measured; A). A penalised fit with a Methot-Taylor ramp brings io-yft's B0 from 2.460e6 to 2.277e6, within 0.5% of the NUTS mean at the same sigma_R; Laplace and MCMC need b = 1, but four bundled or case-study models carry SS3 ramps into such fits (B0 +2.6% to +9.2% when corrected at the model's sigma_R).
5. **Skipping zero-count composition cells is exact** and cuts the tape 7-25% and gradient time up to 39%; OSA residuals and simulation are unchanged (measured; V Task 4, Z).
6. Management quantities agree across estimation modes once sigma_R and bias adjustment are matched: B0 within about 1%, MSY within 1%; terminal depletion differs by 3-4% between modes and means (measured; A).

## 2. Model and set-up

io-yft: Indian Ocean yellowfin tuna (opal 1a route, `00-setup.R` on RUN), 256 quarterly recruitment deviations as random effects plus 52-53 fixed parameters (308 in all), 17 fisheries, Dirichlet-multinomial length compositions. Other models (V, A, B): bundled opakapaka (75 deviations), bundled `io_yft_data` C2, EPO bigeye O2 (187), NPO swordfish O2 (46), bundled WCPO bigeye `opal_baseline` (268), read from their contract-v6 stored fits.

## 3. Model fit and convergence

### 3.1 Why the default random-effect fit failed (measured)

| evaluation at the Laplace optimum theta* | value | time | source |
| --- | --- | --- | --- |
| inner start at deviations 0 | NaN | 0.02-47 s | V `04-task2-default-start.R`, `t2-partB.rds`; B `03-repro-io-yft-attach.R` |
| inner start at the stored conditional modes | 12429.26447 | 3.7-4.5 s | same |
| inner start at the penalised fit's deviations | 12429.26447 | 84 s | V Task 2 |
| inner start at half the penalised deviations | NaN | | V Task 2 |
| dynamics at theta*, deviations 0: largest harvest rate; negative numbers at age | 6.66; 701 | | B `03-io-yft-attach-lib-dev.log` |

* The error is raised by `opal_attach_fit()` (`R/opal-lifecycle.R:131`, `.opal_refit_runtime()` `:176`, reached from `.opal_optimise_attach()` `:432`), which builds a new runtime with the random effects at their configured values; the rebuild is deliberate (#261).
* The NaN comes from the harvest cap: `do_dynamics()` (`R/dynamics.R:281`) and `get_harvest_rate()` (`:397`) use only `posfun()`'s penalty. On opaka with `log_B0` lowered by 1: NaN, harvest rate 3.97, 360 negative numbers (B `01-repro-posfun-opaka.R`).
* With the cap fixed, the attach from 0 converges (to 12429.26447) but takes 372 s or more under load against 4.5 s from the modes (B `03b`).
* From the default start the outer path is slow regardless: after 60 min, 51 gradient calls, objective 14047 against 12429, `log_B0` still 20 SE from theta*; 42 of 101 objective calls NaN (V Task 2 part A, `t2-partA.rds`). Phases cannot help: random effects stay at their start until the last phase.
* Effect on stored fits of both fixes: none; 25 fits, objective difference exactly 0, largest harvest rate 0.42 (B `04`, `05-effect-comparison.csv`).

### 3.2 Laplace fits across models (measured; V Task 1, `t1-summary.csv`; variant d rows from V's updated `results.md`)

Variants: (a) `nlminb` on TMB's objective with opal's bounds; (d) warm start, `nlminb(scale = 1/SE)` from the diagonal of the penalised fit's inverse Hessian, exact bounds, TMB inner solver, Hessian compression. (b, c: full-Cholesky scaling with clamped bounds and a hand-written inner solver; superseded, not recommended: the clamping is a workaround and the inner solver's absolute tolerance stalled on WCPO bigeye.)

| model | random effects | (a) iterations, time | (d) iterations, time | objective (a) / (d) | note |
| --- | --- | --- | --- | --- | --- |
| io-yft | 256 | 133, 4764 s | 13, 493 s | same; parameters within 0.0004 SE | |
| opaka | 75 | 60, 29 s | 14, 5.7 s | same | |
| NPO swordfish | 46 | 153, 58 s | 154 | 2455.989 / 2455.860 | 7 of 47 parameters without curvature, 4-5 at bounds; up to 0.43 SE apart in those |
| EPO bigeye | 187 | cap 90 min (not converged), 6172.676 | 70, 3128 s (load 6) | (d) 6173.209 vs 6172.650 for (b, c) | (d) stopped on relative convergence, max gradient 0.018, in a flat valley |
| WCPO bigeye | 268 | not finished | not run | | §6 |

Reading: the scaling removes the outer problem's bad conditioning where the penalised Hessian is a good guide to the Laplace one (io-yft, opaka). Where the objective is flat in several directions (NPO, EPO) it does not, and convergence criteria matter more than the driver: EPO's (d) fit should be run to a tighter tolerance before its numbers are used. Unbounded scaling is invalid: on NPO it took sigma_R to 3e-7 and a selectivity parameter to -576, objective 2280.6 (V Task 1, first attempt).

### 3.3 Standard errors

Schur-complement SEs from the joint Hessian take seconds; sdreport (needed for valid SEs of variance parameters such as log sigma_R) took about 50 min on io-yft (RUN). [Review claim 8 pending.] sdreport belongs in any fit-time budget for random-effect models.

## 4. MCMC diagnostics (io-yft, sigma_R fixed; measured)

| run | metric, bounds | fixed parameters | max R-hat | min bulk / tail ESS | divergences | draws outside optimiser bounds | wall time | source |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| earlier run, 3 chains | dense (SparseNUTS optimisation), none | none (308) | 1.476 | 6 / 16 | 157 of 3000 (5.2%) | not computed | 2867 s | RUN `03-mcmc-fixed-dense.rds` |
| 4 x (500 + 1000), adapt_delta 0.9 | dense from fitted Hessian, none | fisheries 14, 15 (304) | 1.042 | 113 / 63 | 38 of 4000 (0.95%) | 22.7% | 5211 s | V `05-task3-mcmc.R`, `t3-mcmc-dense.rds` |
| same, one seed | same | plus widths of fisheries 1, 2, 3, 10, 12 | 1.090 | 35 | 1.18% | 13.7% | 4035 s | V updated `results.md` |
| `opal_mcmc()` default | stan (diagonal), opal's bounds | 14, 15 | not finished: warm-up iteration 100 of 400 after 33 min (estimated full run about 8 h) | | | | | V `logs/t3-stan-short.log` |

* The earlier run's posterior summaries are not converged (R-hat 1.48, ESS 6) and should not be quoted as posterior means.
* SparseNUTS 1.0.2 refuses bounds with the dense metric ("only 'unit' or 'stan' metrics"); `opal_mcmc(metric = "dense")` passes the object's bounds and would stop.
* Draws outside bounds: `log_lf_tau` of fleets 3, 4, 7, 11-13 below -9 and logistic selectivity widths beyond ±7 (V Task 3). These parameters have little information and the posterior runs to and past the optimiser's box; fixing five widths reduced the share to 13.7% but did not improve mixing (one seed; may be chain variation). The remaining slow parameters are fishery 5's selectivity.
* adapt_delta 0.9 halved the step size and doubled the trees (126 leapfrog steps per draw): about 2 times the work per draw (V Task 3).
* Proposal (user direction): `opal_mcmc()` drops optimiser bounds by default; requires a proper prior on every sampled parameter (classed error naming any without, explicit opt-in to keep bounds as a truncated prior); bounds only where declared as part of a prior; reports the share of draws outside the fit's bounds as a diagnostic. Dependencies: the harvest-cap fix (unbounded draws reach the NaN region) and a bin-scale prior on logistic widths (the likelihood is flat below one length bin).
* Opaka for comparison (A `05b`): 4 x (500 + 1000), dense, no bounds, about 1 min: max R-hat 1.006-1.014, bulk ESS at least 475.

## 5. Bias adjustment and estimation mode (measured; A)

Where it enters (opal 361e3e9): `get_recruitment()` (`R/recruitment.R:32`): `rec = BH(S) * exp(rdev - bias_adj_y * 0.5 * sigma_R^2)`; `bias_adj_y` is data, default 1, the same in every mode.

Rule (Methot and Taylor 2011): for a penalised fit, b_y = 1 - SE(rdev_y)^2 / sigma_R^2 (or an SS3 ramp fitted to it), from a first fit; for integrated (Laplace) or sampled (MCMC) deviations, b_y = 1. [Review claim 1 pending.]

Inventory (A `01-inventory.R`):

| model | `bias_adj_y` mean (min-max) | sigma_R |
| --- | --- | --- |
| io-yft (study) | 1 | 0.6 |
| bundled `io_yft_data` C2 | 0.51 (0-0.71) | 0.6 |
| opaka | 0.77 (0-0.87) | 0.52 |
| NPO swordfish O2 | 0.77 (0-0.94) | 0.42 |
| EPO bigeye O2 | 0.49 (0-0.57) | 0.6 |

Checks:

* **Penalised io-yft with b = 1 overstates B0.** With a Methot-Taylor ramp (mean b 0.53 at sigma_R 0.6, 0.44 at 0.456; converged in 1-2 refits) B0 moves 2.460e6 -> 2.277e6 (sigma_R 0.6) and 2.362e6 -> 2.236e6 (0.456). SS3's five-parameter ramp fitted to b_y gives the same B0 within 0.15% (A `03-io-yft-mt.R`, `03-io-yft-mt.rds`).
* **Decomposition of the run's penalised-vs-Laplace B0 gap (8.8%)**: 4.0% is sigma_R (0.6 vs 0.456), the rest the ramp (A `04-compare-io-yft.rds`).
* **Ramps carried into random-effect fits** (A `02-re-fit.R`, `08-task2-table.rds`; percent change in B0 from the model's ramp to b = 1): sigma_R held at the model's value: opaka +2.6%, NPO swordfish +1.9%, bundled C2 +7.8%, EPO bigeye +9.2% (terminal depletion -2.5%, -1.4%, -7.3%, -7.1%). With sigma_R estimated the Laplace fits shrink sigma_R to 0.25-0.33 (NPO swordfish to its 0.1 bound) and the change is -0.2% to +2.3%. An earlier claim of "+9.4% mean recruitment" is not reproduced in absolute terms (-1.9% C2, +0.6% EPO); recruitment relative to R0 falls 9.0% and 7.9%.
* **Opaka three-way at sigma_R 0.52** (B0 against the NUTS mean 4433): penalised b = 1 4619 (+4.2%), own ramp 4499 (+1.5%), Methot-Taylor 4474 (+0.9%); Laplace b = 1 4494 (+1.4%).
* Proposal: setup default stays 1 with a message when deviations are penalised; `opal_fit()` gains a fit-time Methot-Taylor option for penalised fits (helper `methot_taylor_ramp()` sketched in A `07-methot-taylor-ramp.R`); random-effect and MCMC fits with a ramp below 1 warn and reset to 1 unless kept explicitly. Not yet checked: whether `opal_mcmc()` reuses a penalised fit's ramped `bias_adj_y`.

## 6. Management quantities across estimation modes (io-yft; measured, A `04-compare-io-yft.rds`)

| fit | sigma_R | bias adjustment | B0 (1e6) | terminal depletion | MSY |
| --- | --- | --- | --- | --- | --- |
| penalised (run's fit 1) | 0.6 fixed | b = 1 | 2.460 | 0.229 | 99283 |
| penalised | 0.6 fixed | Methot-Taylor | 2.277 | 0.247 | 91918 |
| NUTS mean (median) | 0.6 fixed | b = 1 | 2.290 (2.283) | 0.256 (0.255) | 91275 |
| penalised | 0.456 fixed | b = 1 | 2.362 | 0.239 | 95311 |
| penalised | 0.456 fixed | Methot-Taylor | 2.236 | 0.253 | 90245 |
| Laplace | 0.456 estimated | b = 1 | 2.261 | 0.244 | 91258 |
| NUTS, sigma_R free: mean (median) | 0.467 mean | b = 1 | 2.249 (2.246) | 0.261 (0.260) | 89105 |

With sigma_R and bias adjustment matched, B0 and MSY agree to about 1% across penalised, Laplace and sampled fits; terminal depletion differs by 3-4% (mode against mean for a skewed posterior). The sigma_R-fixed NUTS run behind the NUTS rows is the earlier, unconverged run (R-hat 1.48); its B0 and MSY are stable enough to compare at this precision only if the review confirms it [review claim 10 pending]; a converged rerun (§4 row 2) can replace it.

**WCPO bigeye (`opal_baseline`, 268 random effects): big tape, not a bad start or an ill-conditioned random-effect problem** (measured, run alone at load 0.4; V `10-wcpo-diagnostic.R`, its log, `results.md`). The start is right: the Laplace path's `rdev_y` equals the stored values (-0.69 to 1.09), the stored objective 4087.164083 is reproduced and no harvest rate exceeds 0.42. The random-effect Hessian at the mode is well conditioned (eigenvalues 0.87 to 526, condition 607) and plain Newton solves the inner problem in 6 iterations. The fixed-effect problem is badly scaled but not hard: Schur-complement condition 3.8e6, its five worst directions each essentially one selectivity parameter (`par_sel` 16, 19, 3, 9, 18), which a diagonal scale handles. The cost is the tape: 3.70M lines against 1.02M for io-yft, 14 s per random-effect Hessian (169 s the first time, taping), 40-66 s per objective call and 45 s per outer gradient, so 2-3 min per outer iteration and an estimated 2-3 h for a 60-70 iteration fit on a quiet machine (4-10 min per gradient under the load of the original runs). The earlier variant (c) also failed on a solver bug: its absolute inner tolerance sits below the rounding floor (gradient stalls at 4.6e-7), so it spent 43 Hessians per inner solve; variant (c) is not proposed. As on io-yft, the joint objective at `rdev_y` = 0 is NaN, so the attach retry (draft 1a) applies here too.

## 7. Where the computation goes

* **Hessian compression** (`TMB::config(tmbad.sparse_hessian_compress = 1)`) builds the io-yft random-effect model in about 1.4 GB instead of 12.8 GB with the same objective (RUN `05d-compress-identity.rds`). [Review claim 7 pending.]
* **Zero-count composition cells** (V Task 4, `06-task4-zero-cells.R`, `t4-zero-cells.rds`): identical objective (relative 3e-15) and gradient (3e-12); tape -24% (io-yft, DM), -25% (bundled `io_yft_data`, DM), -23% (WCPO bigeye), -7% to -15% (other multinomial models); gradient time -37% and -39% (DM), -8% to -26% elsewhere, 0 where too small to time. `opal_osa()` residuals max difference 0 and simulation identical (Z). The class guard in the sandbox patch keeps the full density during OSA's re-tape but not in `opal_osa()`'s initial build; the proposal makes the shortcut depend on the build's purpose (estimation only), with no extra build or re-optimisation (full build 12.7 s on io-yft; Z `05-build-cost.R`).
* **Harvest-cap candidate fix cost** (B `06-timing.R`): tape +49% opaka, +28% io-yft (age-based fit 899,982 -> 1,154,144, near the 1.2e6 gate in `test-atomic-matmul.R`), +9.6% WCPO bigeye; gradient +5-25% under load. User decision: not in stage 1a; a 1b design item with a target of at most 5% tape, decided with the catch equation (Baranov scope).

## 8. Scaling and back end (estimated)

Cost model (estimated from the io-yft measurements): a Laplace outer iteration costs one inner Hessian of the deviations (dense when log R is the random effect, so about one reverse sweep per random effect) plus a gradient; the number of outer iterations depends on conditioning (13 to 150 above), not on size; sdreport is a further one-off cost of the same order as a fit. NUTS cost per draw grows with tree depth (126 leapfrog steps per draw at 304 parameters with adapt_delta 0.9). Extrapolation to about 1000 random effects keeps RTMB workable; beyond a few thousand a state-space formulation (log N, log F as random effects with a banded Hessian) is needed. At 268 random effects and a 3.7M tape (WCPO bigeye, §6) the per-iteration cost is 2-3 min, dominated by the tape, consistent with the cost model: tape size, not the number of random effects alone, sets the cost at this scale. [Review claim 12 pending.]

## 9. Ranked changes

1. Attach retry from the fitted modes when the fresh-start attach fails (issue draft 1a; milestone 1, user decision). The harvest cap is a stage 1b design item with a cost target of at most 5% tape (draft 1b; user decision: the measured +10-49% tape is too costly for an F method 1b rewrites); it is a prerequisite for unbounded MCMC.
2. Mode-aware bias adjustment and a Methot-Taylor helper (issue draft 2).
3. Fast Laplace driver: warm start with the penalised deviations as the random effects' starting values, diagonal outer scaling, exact bounds, Hessian compression, sdreport in the budget (#340 comment, draft 3).
4. MCMC: no optimiser bounds, proper priors on every sampled parameter, draws-outside-bounds diagnostic, dense metric from the fitted Hessian, data-poor selectivity (fleets without compositions; logistic widths below one bin) (draft 4).
5. Skip zero-count composition cells in estimation builds only (draft 5).
6. Stage 1b: state-space sparsity, reduced-rank bases, CPUE centring, parallel Hessian columns, a cost model including sdreport (`stage-1b-notes.md`).

## 10. Caveats

* Most wall times were taken on 4 shared cores (load 2-6); counts of iterations, calls and tape sizes are the reliable comparisons.
* EPO bigeye's Laplace fits stopped on relative convergence in a flat valley (variant d 0.56 above variants b and c; A's fixed-sigma ramp fit capped at 60 min, not converged): its numbers are approximate.
* NPO swordfish's sigma-estimated Laplace fit is at the sigma_R lower bound.
* MCMC diagnostics rest on one seed per configuration; NUTS was not run on a ramped model.
* The harvest-cap patch's full test suite ran on the penultimate variant (1169 tests, 0 failures); the final variant ran the 14 affected files (107 tests, 0 failures).
* No random-effect composition fit was used for the OSA check (Z): the random-effect branch of `opal_osa()` was exercised on two rows (78 cells) per method.
