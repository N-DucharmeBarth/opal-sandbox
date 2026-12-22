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
| W | `claude/opal-engine-study-wcpo-levers` | `orchestration/opal-engine-study/w-wcpo-levers/` (WCPO bigeye levers; opal `dev` b69f483b + zero-cell patch; the two 4 MB penalised-fit `.rds` files only on W's branch) |
| S | `claude/opal-engine-study-scaling` | `orchestration/opal-engine-study/s-scaling/` (synthetic scaling, k = 256-2048) |
| R | `claude/opal-engine-study-review` | `orchestration/opal-engine-study/r-review/` (independent review: `review.md`, `snippets/`, `output/`) |

All on opal upstream `dev` 361e3e9 (B also on 8ee5dd9: identical files and numbers), R 4.6.2, RTMB 2.0, TMB 1.9.25, SparseNUTS 1.0.2, 4 cores, 15 GB. Wall times taken while other jobs shared the cores are marked "under load"; iteration and call counts are load-free.

Status: checked by the independent review (R; Opus, unanchored, reproducing each claim with a snippet). Its corrections are folded in and marked "(review)". Two of them reverse conclusions of the validation run (V) on MCMC (§4); the parent has them for a possible tie-break.

## 1. Summary

1. **The 3.8 h failure of the default random-effect fit was two engine bugs, not the optimiser or the Laplace approximation** (measured; V Task 2, B). `opal_fit()`'s final attach rebuilds the model with the recruitment deviations at 0; at the Laplace optimum that start removes more fish than exist, because the harvest-rate cap (`posfun()`) adds its penalty but discards its capped value; the objective is NaN and the attach errors. From the fitted modes the same objective is 12429.26447 in 4.5 s. Neither bug changes any of 25 stored fits. User decision: the attach retry lands in milestone 1; the attach retry is #350; the cap is redesigned in stage 1b as #351 (cost target at most 5% tape).
2. **A fast Laplace driver works where the problem is well conditioned** (measured; V Task 1 variant d): warm start from the penalised fit, `nlminb(scale = 1/SE)` with the penalised SEs, exact bounds, TMB's own inner solver. io-yft 133 -> 13 iterations (4764 -> 493 s), opaka 60 -> 14, no gain on NPO swordfish (flat objective), EPO bigeye stops 0.56 higher on a flat valley, so the driver needs a final gradient check (review). Bounds are required (unbounded scaling drove NPO sigma_R to 3e-7).
3. **MCMC as `opal_mcmc()` would run it cannot combine a dense metric with bounds** (SparseNUTS refuses), and with bounds (stan metric) it would take about 8 h. Without bounds, with the two unidentified fisheries (14, 15) fixed: max R-hat 1.042, 0.95% divergences (was 1.476 and 5.2%); 22.7% of draws lie outside opal's optimiser bounds, but keeping only the in-box draws (an exact sample of the bounded posterior, since opal's priors there are proper) moves B0 and depletion by at most 0.02 posterior SD (measured; V Task 3, review). Proposal: no bounds in MCMC, proper priors on every sampled parameter.
4. **Recruitment bias adjustment must follow the estimation mode** (measured; A). A penalised fit with a Methot-Taylor ramp brings io-yft's B0 from 2.460e6 to 2.277e6, 1.1-1.2% below a Laplace fit at the same sigma_R (the ramp targets the Laplace mode; review); Laplace and MCMC need b = 1, but four bundled or case-study models carry SS3 ramps into such fits (B0 +2.6% to +9.2% when corrected at the model's sigma_R).
5. **Skipping zero-count composition cells is exact** and cuts the tape 7-25% and gradient time up to 39%; OSA residuals and simulation are unchanged (measured; V Task 4, Z).
6. Management quantities agree across estimation modes once sigma_R and bias adjustment are matched: B0 and MSY within about 1-2%. Terminal depletion from penalised and Laplace fits is 3-7% below the NUTS posterior: a plug-in at the modes of the deviations against a marginal summary, not mode against mean (the posterior is nearly symmetric); a marginal estimate from a Laplace fit needs TMB's epsilon method or draws (measured; A, review).
7. **Standard errors without the 50-min sdreport**: the Schur-complement SE of log sigma_R is 30% too large, but replacing its row and column with a central difference of the Laplace gradient (2 gradient calls, about 2 min) brings all 53 SEs within 0.89-1.06 of sdreport's (measured; review).
8. **Scaling**: every Hessian-based cost of a Laplace fit grows as about k^2 in the number of log-recruitment random effects over k = 256-2048 (first and steady inner Hessian k^2.01 and k^1.99; tape k^0.98; memory k^0.86, 8.4 GB at 2048; measured, S); the earlier k^1.5 was fitted over 32-256. A Laplace fit is practical to about k = 500 (outer iteration 3 min); at k = 1000 only with the fast driver (about 2.2 h for 13 iterations; estimated); k = 2000 is not practical (about 9 h fast, 4 days default; estimated). The zero-cell skip cuts the constant (outer iteration -16 to -24%), not the exponent; only a sparser formulation changes the order (§8).
9. **WCPO bigeye is not fittable by Laplace today** (measured; W): compression and the zero-cell skip make one outer iteration affordable (about 3.4 min, 2.8 GB; without compression the build exceeds 13 GB), but no driver converged: (d) stopped after 36 iterations and 2.0 h with its gradient diverging, the default driver at its 12-iteration cap. The limit is the number of iterations, not their cost; the diagonal scaling showed no benefit on this model (§8a).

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
| io-yft | 256 | 133, 4764 s | 13, 493 s | same; parameters within 0.0004 SE | (a) had bounds on only 2 of 53 parameters (names matched unexpanded; review); same optimum |
| opaka | 75 | 60, 29 s | 14, 5.7 s | same | |
| NPO swordfish | 46 | 153, 58 s | 154 | 2455.989 / 2455.860 | 7 of 47 parameters without curvature, 4-5 at bounds; up to 0.43 SE apart in those |
| EPO bigeye | 187 | cap 90 min (not converged), 6172.676 | 70, 3128 s (load 6) | (d) 6173.209 vs 6172.650 for (b, c) | (d) stopped on relative convergence, max gradient 0.018, in a flat valley |
| WCPO bigeye | 268 | capped at 12, 2917 s, 4025.279 (not converged; W) | 36, 7330 s, 4022.819 (stopped, gradient diverging; W) | no optimum reached | §8a; d' (scales capped at 1): 17, 3007 s, 4024.930 |

Reading: the scaling removes the outer problem's bad conditioning where the penalised Hessian is a good guide to the Laplace one (io-yft, opaka). Where the objective is flat in several directions (NPO, EPO) it does not, and convergence criteria matter more than the driver: EPO's (d) fit stopped on "relative convergence" with the objective changing 0.0009 over its last 20 gradients (review): diagonal scaling is a sound default only with a final gradient check and a Newton polish or restart when it fails. Unbounded scaling is invalid: on NPO it took sigma_R to 3e-7 and a selectivity parameter to -576, objective 2280.6 (V Task 1, first attempt).

### 3.3 Standard errors

Measured (review `s08`): Schur-complement SEs from the joint Hessian take seconds and are within 9% of sdreport for 52 of 53 fixed effects (log B0 2%), but 30% too large for log sigma_R (0.1055 against sdreport 0.0814; NUTS SD 0.0836). Replacing only the log sigma_R row and column of the Schur Hessian by a central difference of the Laplace gradient (2 gradient calls, 106 s under load) gives 0.0806, and all 53 SEs within 0.89-1.06 of sdreport's. sdreport took about 50 min on io-yft (RUN); with the correction it is not needed for fixed-effect SEs.

## 4. MCMC diagnostics (io-yft, sigma_R fixed; measured)

| run | metric, bounds | fixed parameters | max R-hat | min bulk / tail ESS | divergences | draws outside optimiser bounds | wall time | source |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| earlier run, 3 chains | dense (SparseNUTS optimisation), none | none (308) | 1.476 | 6 / 16 | 157 of 3000 (5.2%) | not computed | 2867 s | RUN `03-mcmc-fixed-dense.rds` |
| 4 x (500 + 1000), adapt_delta 0.9 | dense from fitted Hessian, none | fisheries 14, 15 (304) | 1.042 | 113 / 63 | 38 of 4000 (0.95%) | 22.7% | 5211 s | V `05-task3-mcmc.R`, `t3-mcmc-dense.rds` |
| same, one seed | same | plus widths of fisheries 1, 2, 3, 10, 12 | 1.090 | 35 | 1.18% | 13.7% | 4035 s | V updated `results.md` |
| `opal_mcmc()` default | stan (diagonal), opal's bounds | 14, 15 | not finished: warm-up iteration 100 of 400 after 33 min (estimated full run about 8 h) | | | | | V `logs/t3-stan-short.log` |

* The earlier run is not converged in one fishery's selectivity (R-hat 1.48, ESS 6), but B0 and depletion themselves have R-hat 1.001-1.002 and bulk ESS 2000-3100, and log B0 is within 0.21 posterior SD of the better-mixed run (review `s10`). Its B0 and depletion summaries are usable with the caveat of 5.2% divergences.
* SparseNUTS 1.0.2 refuses bounds with the dense metric ("only 'unit' or 'stan' metrics"); `opal_mcmc(metric = "dense")` passes the object's bounds and would stop.
* Draws outside bounds: `log_lf_tau` of fleets 3, 4, 7, 11-13 below -9 and logistic selectivity widths beyond ±7 (V Task 3). These parameters have little information and the posterior runs past the optimiser's box. opal's priors on them are proper (normal, SD 2), so the unbounded run samples a proper posterior; the in-box draws are an exact sample of the bounded one, and B0 and terminal depletion differ between the two by 0.00-0.02 posterior SD (review `s09`, fixed and random-effect runs). The earlier statement that the unbounded run is not the posterior of the model and that the discrepancy is not small is withdrawn for these quantities; fixing five widths reduced the share to 13.7% but did not improve mixing (one seed; may be chain variation). The remaining slow parameters are fishery 5's selectivity.
* adapt_delta 0.9 halved the step size and doubled the trees (126 leapfrog steps per draw): about 2 times the work per draw (V Task 3).
* Proposal (user direction): `opal_mcmc()` drops optimiser bounds by default; requires a proper prior on every sampled parameter (classed error naming any without, explicit opt-in to keep bounds as a truncated prior); bounds only where declared as part of a prior; reports the share of draws outside the fit's bounds as a diagnostic. Dependencies: the harvest cap, #351 (unbounded draws reach the NaN region) and a bin-scale prior on logistic widths (the likelihood is flat below one length bin).
* Opaka for comparison (A `05b`): 4 x (500 + 1000), dense, no bounds, about 1 min: max R-hat 1.006-1.014, bulk ESS at least 475.

## 5. Bias adjustment and estimation mode (measured; A)

Where it enters (opal 361e3e9): `get_recruitment()` (`R/recruitment.R:32`): `rec = BH(S) * exp(rdev - bias_adj_y * 0.5 * sigma_R^2)`; `bias_adj_y` is data, default 1, the same in every mode.

Rule (Methot and Taylor 2011): for a penalised fit, b_y = 1 - SE(rdev_y)^2 / sigma_R^2 (or an SS3 ramp fitted to it), from a first fit; for integrated (Laplace) or sampled (MCMC) deviations, b_y = 1. Confirmed with qualifications (review `s01`, a toy model with known truth, 300 replicates): the ramp removes the penalised fit's bias (log R0 +0.067 -> -0.015) and reproduces the Laplace estimate, not the posterior mean, so it corrects towards the marginal (Laplace) mode; it is exact in the linear-Gaussian case, needs sigma_R to be right (Methot and Taylor tune sigma_R with it), and biases a model whose recruitment data are only on the log scale. b = 1 matches the mean parameterisation that opal's equilibrium quantities assume. Separately, `init_bias_adj_a` defaults to 0 in `get_initial_numbers()` (`R/dynamics.R:145`) while `bias_adj_y` defaults to 1 (`R/model.R:113`): a model without `init_bias_adj_a` mixes the two parameterisations.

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
* **The benchmark for a ramped penalised fit is a Laplace fit at the same sigma_R** (review `s02b`: Laplace, sigma_R fixed 0.6, b = 1: B0 2.305e6, objective 12434.947, 14 iterations). Methot-Taylor penalised B0 is 1.2% below it at 0.6 and 1.1% below the Laplace fit at 0.456. Its closeness to the NUTS mean at 0.6 (-0.5%) is two offsets cancelling (Laplace mode +0.7% above the NUTS mean).
* **Decomposition of the run's penalised-vs-Laplace B0 gap (8.1-8.8%)** depends on the order: sigma_R first, 4.0% sigma_R and 5.1% ramp; ramp first, 7.4% ramp and 1.7% sigma_R (the ramp's effect scales with sigma_R^2). Neither split is the attribution (A `04-compare-io-yft.rds`, review `s02a`).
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
| Laplace (review `s02b`) | 0.6 fixed | b = 1 | 2.305 | 0.238 | |
| Laplace | 0.456 estimated | b = 1 | 2.261 | 0.244 | 91258 |
| NUTS, sigma_R free: mean (median) | 0.467 mean | b = 1 | 2.249 (2.246) | 0.261 (0.260) | 89105 |

With sigma_R and bias adjustment matched, B0 and MSY agree to 1-2% across penalised (Methot-Taylor), Laplace and sampled fits: the ramped penalised fit is 1.1-1.2% below the Laplace mode at the same sigma_R, and the Laplace mode 0.7% above the NUTS mean (review). Terminal depletion differs more (penalised and Laplace 0.238-0.253 against NUTS 0.256-0.261): the penalised and Laplace values are plug-ins at the modes of the deviations, not summaries of the marginal posterior, which is nearly symmetric (mode, median, mean within 0.002; review `s04`); a Laplace-world marginal estimate needs `sdreport(bias.correct = TRUE)` or draws. The sigma_R-fixed NUTS rows come from the earlier run; its B0 and depletion are well mixed (R-hat 1.001-1.002, ESS 2000-3100; §4).

**WCPO bigeye (`opal_baseline`, 268 random effects): big tape, not a bad start or an ill-conditioned random-effect problem** (measured, run alone at load 0.4; V `10-wcpo-diagnostic.R`, its log, `results.md`). The start is right: the Laplace path's `rdev_y` equals the stored values (-0.69 to 1.09), the stored objective 4087.164083 is reproduced and no harvest rate exceeds 0.42. The random-effect Hessian at the mode is well conditioned (eigenvalues 0.87 to 526, condition 607) and plain Newton solves the inner problem in 6 iterations. The fixed-effect problem is badly scaled but not hard: Schur-complement condition 3.8e6, its five worst directions each essentially one selectivity parameter (`par_sel` 16, 19, 3, 9, 18), which a diagonal scale handles. The cost is the tape: 3.70M lines against 1.02M for io-yft, 14 s per random-effect Hessian (169 s the first time, taping), 40-66 s per objective call and 45 s per outer gradient, so 2-3 min per outer iteration and an estimated 2-3 h for a 60-70 iteration fit on a quiet machine (4-10 min per gradient under the load of the original runs). The earlier variant (c) also failed on a solver bug: its absolute inner tolerance sits below the rounding floor (gradient stalls at 4.6e-7), so it spent 43 Hessians per inner solve; variant (c) is not proposed. As on io-yft, the joint objective at `rdev_y` = 0 is NaN, so the attach retry (#350) applies here too. The lever run (W, §8a) found the 2-3 h estimate optimistic: no Laplace fit converged in 2 h, so WCPO bigeye gives no Laplace management quantities in this study.

## 7. Where the computation goes

* **Hessian compression** (`TMB::config(tmbad.sparse_hessian_compress = 1)`) builds the io-yft random-effect model in about 1.4 GB instead of 12.8 GB with the same objective (RUN `05d-compress-identity.rds`). (Numbers reproduced by the review.)
* **Zero-count composition cells** (V Task 4, `06-task4-zero-cells.R`, `t4-zero-cells.rds`): identical objective (relative 3e-15) and gradient (3e-12); tape -24% (io-yft, DM), -25% (bundled `io_yft_data`, DM), -23% (WCPO bigeye), -7% to -15% (other multinomial models); gradient time -37% and -39% (DM), -8% to -26% elsewhere, 0 where too small to time. `opal_osa()` residuals max difference 0 and simulation identical (Z). The class guard in the sandbox patch keeps the full density during OSA's re-tape but not in `opal_osa()`'s initial build; the proposal makes the shortcut depend on the build's purpose (estimation only), with no extra build or re-optimisation (full build 12.7 s on io-yft; Z `05-build-cost.R`).
* **Harvest-cap candidate fix cost** (B `06-timing.R`): tape +49% opaka, +28% io-yft (age-based fit 899,982 -> 1,154,144, near the 1.2e6 gate in `test-atomic-matmul.R`), +9.6% WCPO bigeye; gradient +5-25% under load. User decision: not in stage 1a; a 1b design item with a target of at most 5% tape, decided with the catch equation (Baranov scope).

## 8. Scaling and back end (measured to k = 2048, S; extrapolations estimated)

Cost model: a Laplace outer iteration costs one inner Hessian of the deviations plus a gradient; with log R as the random effect the Hessian is 99.2% dense at the optimum (measured; review `s05`), so it costs about one reverse sweep of the tape per random effect. Measured on the io-yft tape with the last k deviations random (review `s12`): Laplace gradient 0.7, 1.7, 5.5, 15.2 s and first random-effect Hessian 2.7, 6.0, 13.4, 38.1 s at k = 32, 64, 128, 256, about k^1.5; peak memory 1.0-1.3 GB. The number of outer iterations depends on conditioning (13 to 154 above), not on size; fixed-effect SEs need 2 extra gradients (§3.3), not a 50-min sdreport. At 268 random effects and a 3.7M tape (WCPO bigeye, §6) an outer iteration costs 2-3 min.

**Synthetic scaling (S, `s-scaling/results.md`).** io-yft extended by mirror-tiling its time series (k = 256, 512, 1024, 2048; per-step data density unchanged, observations simulated from the bundled estimates; the k = 256 build reproduces the bundled objective), opal `dev` b69f483b, compression on, b = 1, every cost measured at fixed parameters (no fits). 4 shared cores, load 1.7-4.6: timings ±30%, exponents fitted over a factor of 8 in k.

| k | tape lines | peak mem GB | first Hessian s | steady Hessian s | gradient s | outer iteration s | RE Hessian density |
|---|---|---|---|---|---|---|---|
| 256 | 948,691 | 1.43 | 41 | 3.9 | 22.9 | 34.5 | 0.992 |
| 512 | 1,842,986 | 2.36 | 146 | 14.7 | 109 | 185 | 0.965 |
| 1024 | 3,731,971 | 4.49 | 659 | 63.0 | 449 | 675 | 0.983 |
| 2048 | 7,208,136 | 8.35 | 2,548 | 235 | ~1,600 (est.) | ~2,400 (est.) | 0.991 |

Exponents (log-log, 95% interval): first Hessian 2.01 (1.82-2.19), steady Hessian 1.99 (1.87-2.11), build 2.09, tape 0.98, memory 0.86 (four sizes); gradient 2.15 and outer iteration 2.14 (three sizes, wide intervals, but tied to the steady Hessian by a stable ratio: gradient about 7 and outer iteration about 11.5 steady Hessians at every size). Inner Newton iterations do not grow with k (11-13) and converged from rdev = 0 here. The k^1.5 above was fitted over 32-256, before the Hessian dominates; over 256-2048 the order is k^2: about k reverse sweeps of a tape proportional to k, building a dense matrix.

![Cost and peak memory against k (S). Filled points measured; open circles at 2000 estimated.](s-scaling/output/scaling.png)

Practicality (estimated from the per-iteration cost and io-yft's 13 iterations with the fast driver, 133 with the default): **k about 500** practical (outer iteration 3 min, fit about 40 min fast, 6.8 h default); **k = 1000** about 10 min per iteration, 2.2 h (1.9-2.6) fast, 23 h default, so workable only with the fast driver and an overnight budget; **k = 2000** about 30 min per gradient, 9 h (7-10) fast, 4 days default, not practical. Memory binds next at about k = 4000 (15 GB; estimated). Iteration counts are assumed not to grow with k; SEs by sdreport would add far more (the 2-gradient Schur route of §3.3 avoids that). The zero-cell skip (applies cleanly to b69f483b; objective identical) changes the constant by a factor that does not trend with k (tape 0.86, steady Hessian 0.66-0.74, outer iteration 0.76-0.84; measured to k = 1024), not the exponent.

The earlier statement that about 1000 random effects remain workable is replaced by the figures above. The density is a property of the log R formulation, not of RTMB: a state-space formulation (log N, log F as random effects, banded Hessian) or a reduced-rank recruitment basis changes the order; parallel Hessian columns divide the constant by the core count. "Stay on RTMB" remains a separate decision that these measurements do not test (no other back end was run). NUTS cost per draw grows with tree depth (126 leapfrog steps per draw at 304 parameters, adapt_delta 0.9).

## 8a. WCPO bigeye with the engine levers (measured, W)

opal `dev` b69f483b plus the zero-cell patch, no harvest cap; one job at a time on an idle 4-core, 15 GB machine (load about 1.0, recorded per timing). The penalised refit with the SC22 bounds reproduces the stored fit (objective 4087.164083, sigma_R 0.6 fixed; 75 s, peak 1.9 GB); `bias_adj_y` = 1 (the data carry none). Laplace: `rdev_y` random from the penalised deviations, `log_sigma_r` free, compression on. Full account `w-wcpo-levers/results.md`.

**Answer: not practical today.** One outer iteration is affordable; the fit did not converge in any of three runs.

**Diagnostics at the stopping points** (none is an optimum):

| | (d), stopped | d' (scales capped at 1) | start (V) |
|---|---|---|---|
| outer iterations, gradient calls, wall | 36, 37, 7330 s | 17, 18, 3007 s (cap) | |
| Laplace objective | 4022.819 | 4024.930 | 4029.144 |
| max gradient | 2843 (`par_sel[12]`), growing over its last 9 calls | 10.5 | 23.3 |
| analytic vs central-difference gradient | -2843 vs +306: disagree | -10.486 vs -10.481 | agree (6 digits) |
| RE Hessian condition (min eigenvalue) | 1.2e5 (0.0088) | 2.3e3 (0.35) | 607 (0.87) |
| fixed-effect Schur Hessian | indefinite | indefinite | positive definite |

The default driver stopped at its 12-iteration cap at 4025.279 (max gradient 7.1). The gradient is exact at the start, so the slow progress is the optimiser's; (d) then reached a region where the inner Hessian is nearly singular (minimum eigenvalue 0.0088 against the prior curvature 1.5) and its gradient stopped being consistent with the objective. Candidate causes, not established: the five flat selectivity directions of the penalised Schur complement (condition 3.8e6) and that near-singular inner problem.

**Time, memory and tape per lever:**

| lever | without | with | change |
|---|---|---|---|
| zero-cell skip: tape | 3.70 M lines | 2.86 M lines | -22.7% |
| zero-cell skip: Laplace gradient | 46.0 s | 35.0 s | -24% |
| zero-cell skip: Laplace objective call (inner solve) | 102 s | 74 s | -27% |
| zero-cell skip: peak memory | 3.82 GB | 2.97 GB | -22% |
| Hessian compression: peak memory, build + one call | over 13 GB (NaN at the cap; killed at 15 GB uncapped) | 2.77 GB | at least 4.7x |
| driver: one outer iteration | default 243 s | (d) 204 s | -16% |
| driver: 36 outer iterations | default 2.4 h (est.) | (d) 2.0 h; without zero-cell skip 2.7 h (est.) | |
| time to a converged fit | not reached | not reached | |

![Wall time for 36 outer iterations and peak memory with and without compression (W).](w-wcpo-levers/fig-time-per-configuration.png)

From the same warm start the unscaled default was ahead of (d) at equal gradient calls (4025.28 vs 4025.62 at 13): the diagonal scaling that cut io-yft from 133 to 13 iterations gave nothing here. Compression decides whether the model fits in memory at all; the zero-cell skip saves a quarter of every call; neither touches the iteration count.

**Quantities at the stopping points (orientation only, not estimates):** B0 873k penalised, 772k (d), 791k d'; terminal depletion 0.197, 0.160, 0.174; sigma_R 0.6 (fixed), 0.80, 0.72; MSY (W's equilibrium calculation, catch-share fleet weights) 25.6k, 23.1k, 23.3k. Both runs were moving to a larger sigma_R and a lower B0.

**Practicality.** For WCPO bigeye the Part A plan needs more than the three levers: a fit that converges. What to try next (not run): fix or bound the flat selectivity parameters (or the data-poor selectivity priors of draft 4), a full-Newton polish from the default driver's end point, and a final-gradient check that restarts instead of following (d) into the inconsistent region.

## 9. Ranked changes

1. Attach retry from the fitted modes when the fresh-start attach fails (#350; milestone 1, user decision). The harvest cap is a stage 1b design item with a cost target of at most 5% tape (#351; user decision: the measured +10-49% tape is too costly for an F method 1b rewrites); it is a prerequisite for unbounded MCMC.
2. Mode-aware bias adjustment and a Methot-Taylor helper (issue draft 2).
3. Fast Laplace driver: warm start with the penalised deviations as the random effects' starting values, diagonal outer scaling with a final gradient check that also catches an inconsistent gradient and restarts (WCPO bigeye, §8a), exact bounds, Hessian compression; SEs from the Schur complement with a 2-gradient correction for variance parameters instead of sdreport (#340 comment, draft 3).
4. MCMC: no optimiser bounds, proper priors on every sampled parameter, draws-outside-bounds diagnostic, dense metric from the fitted Hessian, data-poor selectivity (fleets without compositions; logistic widths below one bin) (draft 4).
5. Skip zero-count composition cells in estimation builds only (draft 5).
6. Stage 1b: state-space sparsity (the k^2 growth is the formulation's), reduced-rank bases, CPUE centring, parallel Hessian columns, a cost model including SEs (`stage-1b-notes.md`).

## 10. Caveats

* Most wall times were taken on 4 shared cores (load 2-6); counts of iterations, calls and tape sizes are the reliable comparisons.
* EPO bigeye's Laplace fits stopped on relative convergence in a flat valley (variant d 0.56 above variants b and c; A's fixed-sigma ramp fit capped at 60 min, not converged): its numbers are approximate.
* NPO swordfish's sigma-estimated Laplace fit is at the sigma_R lower bound.
* WCPO bigeye has no converged Laplace fit (W stopped (d) by judgment after its gradient diverged for 9 calls; d' hit its 50-min cap); its Laplace quantities are stopping points, not estimates. Its zero-cell timings were taken at the default-bounds penalised point (objective 0.02 different).
* Two conclusions changed after the independent review, against the validation run: the share of MCMC draws outside the optimiser bounds (22.7%) does not distort B0 or depletion (at most 0.02 posterior SD), and the earlier MCMC run's B0 and depletion summaries are usable (their R-hat is 1.001-1.002; the caveat is its 5.2% divergences).
* MCMC diagnostics rest on one seed per configuration; NUTS was not run on a ramped model.
* The 3.8 h run's end point (`opt$par`) was not saved; its failure is reproduced at the Laplace optimum theta*, not at its own last iterate (review).
* The OSA evidence for the zero-cell change is narrow (two rows per method in the random-effect branch); the build-purpose flag is defensive, not a fix for a present bug (review).
* The harvest-cap patch's full test suite ran on the penultimate variant (1169 tests, 0 failures); the final variant ran the 14 affected files (107 tests, 0 failures).
* No random-effect composition fit was used for the OSA check (Z): the random-effect branch of `opal_osa()` was exercised on two rows (78 cells) per method.
