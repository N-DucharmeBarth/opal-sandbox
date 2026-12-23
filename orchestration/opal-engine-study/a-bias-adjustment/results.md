# Worker A: recruitment bias adjustment under penalised, Laplace and NUTS fits (results)

Measured 2026-12-18/19 on opal upstream `361e3e9` (R 4.6.2, RTMB 2.0, TMB 1.9.25, SparseNUTS 1.0.2), installed from a read-only local clone; engine code unchanged. Four cores shared with worker B (load about 4: wall times are inflated). Nothing was pushed to opal. Branch `claude/opal-engine-study-bias-adj`. Every number below is **measured** unless marked estimated; each has a script (`scripts/`) and an output file (`output/`). The io-yft run's outputs (`01-fit-fixed.rds`, `02-summary-random.rds`, `03-mcmc-*-analysis.rds`) come from branch `claude/opal-milestone-1-io-yft-re-mcmc`.

## Summary

* **W8 holds for the quantities it names, with one qualification.** io-yft penalised with a Methot-Taylor ramp from its own inverse Hessian: B0 2.460e6 -> 2.277e6 at sigma_R 0.6 (-0.54% from the sigma-fixed NUTS mean, -0.26% from its median); 2.236e6 at sigma_R 0.456 (-1.09% from the run's Laplace fit). MSY within 0.7% (0.6) and 1.1% (0.456). Terminal depletion is not closed: +/- 3-4% off (MT-penalised 0.247 against NUTS 0.255 and 0.244 Laplace at 0.6/0.456): that remainder is mode against mean, not bias adjustment.
* **The ramp is large for a penalised io-yft**: mean b_y 0.53 (sigma_R 0.6) and 0.44 (0.456), 4 steps at 0. SS3's five-parameter ramp fitted to b_y (RMSE 0.07-0.08) gives the same answers as b_y itself within 0.15% in B0.
* **Of the 8.8% gap between the run's penalised B0 (2.460e6, sigma_R 0.6, b = 1) and its Laplace B0 (2.261e6, sigma_R 0.456), 4.0% is sigma_R (pen b=1 at 0.456: 2.362e6) and the rest the ramp** (pen MT at 0.456: 2.236e6).
* **Ramped models fitted with random effects: the ramp matters little when sigma_R is estimated, because the Laplace fit pulls sigma_R down** (opaka 0.30, bundled C2 0.25, npo-swo at the 0.1 bound, epo-bet 0.33 against 0.52, 0.6, 0.42, 0.6 in the models). Full adjustment (b = 1) changes B0 by +1.0% (opaka, C2), -0.2% (npo-swo), +2.3% (epo-bet). Holding sigma_R at the model's value (isolates the adjustment): B0 +2.6% (opaka), +1.9% (npo-swo), +7.8% (C2), +9.2% (epo-bet), terminal depletion -2.5%, -1.4%, -7.3%, -7.1%.
* Opaka (cheap), three-way at sigma_R 0.52 with a 4 x (500 + 1000) dense-metric NUTS (1 min): B0 penalised b=1 4619, own ramp 4499, Methot-Taylor 4474, NUTS mean 4433 (+4.2%, +1.5%, +0.9%); depletion 0.665 / 0.682 / 0.685 against 0.710.
* The rule is by mode, not by model: **penalised: b_y = 1 - SE^2/sigma_R^2 (or its ramp); Laplace and MCMC: b = 1.** It belongs at setup as a default tied to whether `recruitment_deviation` is `random`, with a fit-time override; details in Task 4.

## Task 1: inventory (`scripts/01-inventory.R` -> `output/01-inventory.rds`)

| model | source | steps / deviations | `bias_adj_y` min / mean / max | steps below 1 | sigma_R (fixed in the model) |
| --- | --- | --- | --- | --- | --- |
| io-yft (run's model, 1a defaults) | `00-setup.R` + `01-fit-fixed.rds` | 256 | 1 / 1 / 1 | 0 | 0.6 |
| io_yft_data (bundled C2) | `opal_obj(io_yft_data, ...)` | 256 | 0 / 0.511 / 0.711 | 256 | 0.6 |
| opaka | `opaka_quickstart_inputs()` | 75 | 0 / 0.767 / 0.869 | 75 | 0.52 |
| npo-swo O2 | `npo-swo-opal-fits.rds` | 47 (46 free) | 0 / 0.773 / 0.937 | 47 | 0.42 |
| epo-bet O2 | `epo-bet-opal-fits.rds` | 188 (187 free) | 0 / 0.489 / 0.566 | 188 | 0.6 |

Every ramped model carries an SS3 ramp (zero at the first and last deviation, one flat top; 23-165 distinct values). The bundled C2 is the 0.51 mean quoted in the brief's 0.49-0.77 range; sigma_R is fixed in all five models' maps (estimated only in the random-effect fits below). Where it enters (opal 361e3e9): `get_recruitment()` in `R/recruitment.R:32`, `rec = alpha*S/(beta+S) * exp(rdev - bias_adj * 0.5 * sigma_r^2)`; `model.R:113` defaults `bias_adj_y` to 1 when absent; `config-parameters.R:249` and `opal-verbs.R:467` write 1 into the `recruitment_bias_adjustment` rows. It is data, not a parameter, and is the same in every fitting mode. (`init_bias_adj_a` is the analogous vector for the initial state, not studied.)

## Task 2: random-effect (Laplace) fits, the model's ramp against `bias_adj_y = 1`

`scripts/02-lib.R` (driver), `02-re-fit.R`, `02b-warm-from-ramp-fix.R`, `08-task2-table.R` -> `output/02-<model>-<ramp|full>[-fix].rds`, `08-task2-table.rds`. Driver as briefed: `rdev_y` random, `log_sigma_r` free (bounds 0.1-2) or, in the "-fix" rows, held at the model's value; start at the penalised optimum (fixed effects and the penalised `rdev_y` as the inner start); `nlminb` in coordinates scaled by the penalised fit's covariance (fixed-effect block of the inverse joint Hessian, SD 0.1 for log sigma_R), box bounds by clamping, TMB's own inner solver, `tmbad.sparse_hessian_compress = 1`, 60 min cap. "ramp" = the model's `bias_adj_y` as is; "b = 1" = `bias_adj_y` set to 1, everything else equal, same start and scaling. The objectives of the two are of different models and not compared. Quantities by `qty()` in `02-lib.R` (B0, terminal static depletion, MSY by the run's algorithm, mean recruitment = mean age-0 numbers over the steps).

**sigma_R estimated** (percent change = b = 1 against the ramp):

| model | sigma_R ramp / b=1 | B0 ramp -> b=1 | % B0 | % depletion (term.) | % MSY | % mean recruitment | % mean rec / R0 | fit time (s) ramp / b=1; max gradient |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| opaka | 0.3038 / 0.3039 | 4202 -> 4242 | +0.95 | -0.84 (0.711 -> 0.705) | +0.95 | -0.07 | -1.01 | 8 / 7; 1e-3 |
| npo-swo | 0.1 / 0.1 (lower bound) | 78184 -> 78059 | -0.16 | -1.05 (0.349 -> 0.345) | -0.13 | -0.56 | -0.40 | 50 / 13; 0.11 / 0.009 |
| bundled C2 | 0.2485 / 0.2478 | 3.686e6 -> 3.723e6 | +1.02 | -1.36 (0.326 -> 0.322) | +1.05 | -0.63 | -1.63 | 410 / 445; 0.015 / 0.004 |
| epo-bet | 0.3254 / 0.3244 | 4.081e5 -> 4.173e5 | +2.27 | -2.60 (0.374 -> 0.365) | +2.27 | -0.27 | -2.48 | 2953 / 2543; 0.008 / 0.21 |

**sigma_R held at the model's value** (isolates the adjustment; same driver, `-fix`):

| model | sigma_R | B0 ramp -> b=1 | % B0 | % depletion (term.) | % MSY | % mean recruitment | % mean rec / R0 | fit time (s); max gradient |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| opaka | 0.52 | 4379 -> 4494 | +2.64 | -2.45 (0.697 -> 0.680) | +2.63 | -0.17 | -2.74 | 3 / 3; 5e-4 |
| npo-swo | 0.42 | 79446 -> 80948 | +1.89 | -1.45 (0.317 -> 0.313) | +1.88 | -0.22 | -2.08 | 6 / 7; 0.002 / 0.004 |
| bundled C2 | 0.6 | 3.844e6 -> 4.145e6 | +7.82 | -7.26 (0.332 -> 0.308) | +7.87 | -1.85 | -8.97 | 246 / 250; 0.008 / 0.001 |
| epo-bet | 0.6 | 4.748e5 -> 5.186e5 | +9.23 | -7.13 (0.439 -> 0.408) | +9.18 | +0.64 | -7.86 | 3606 (capped, not converged: max gradient 3.0, objective flat to 0.01 over the last 40 gradients) / 504 (b = 1 fit warm-started from the ramp optimum); max gradient 0.6 |

Reading. (1) The adjustment always moves B0 up and terminal depletion down when b goes to 1, in proportion to (1 - mean b) sigma_R^2: tiny at sigma_R 0.1-0.3 (-0.2% to +2.3% B0), 2-9% at sigma_R 0.42-0.6. (2) The Laplace fits shrink sigma_R from 0.52/0.6/0.6 to 0.30/0.25/0.33 (opaka, C2, epo-bet) and to the bound for npo-swo, so with sigma_R estimated the choice matters little for these; the models at their SS3 sigma_R do not. (3) The brief's "+1% B0 on opaka" is the sigma-estimated figure (+0.95%); "up to +9.4% mean recruitment at sigma_R 0.6" is not reproduced in absolute recruitment (-1.9% C2, +0.6% epo-bet) and is close to the drop in recruitment relative to R0 (-9.0% C2, -7.9% epo-bet), the likely meaning. (4) The b = 1 npo-swo fit with sigma_R estimated is a boundary solution (sigma_R at 0.1); its final gradient with the ramp, 0.11, is the largest of the sigma-estimated fits: treat that pair as indicative (use the fixed-sigma rows for this model). epo-bet's fixed-sigma ramp fit hit the 60 min cap; its pair is approximate (B0 +9.2%) and the b = 1 fit was restarted from the ramp optimum after the container was restarted during the first run (that run, started from the penalised optimum, had reached objective 6198.2457 after 2916 s, above the 6198.2187 of the restarted fit; and the capped ramp fit ended at 6198.018).

## Task 3: penalised fits with a Methot-Taylor ramp

### io-yft (`scripts/03-io-yft-mt.R`, `03-lib.R`, `04-compare-io-yft.R` -> `output/03-io-yft-mt.rds`, `04-compare-io-yft.rds`)

Procedure: penalised fit (`nlminb`, bounds from the fit, Newton polish; max gradient at most 3e-3) with b = 1 (at 0.6 it reproduces the run's fit 1: objective 12396.87, B0 2.460e6); b_y = clip(1 - SE(rdev_y)^2 / sigma_R^2, 0, 1) from the inverse joint Hessian (positive definite); refit with b_y; repeat until the largest change in b_y is below 0.02 (sigma_R 0.6: two refits, change 0.022 then 0.0018; sigma_R 0.456: one refit, change 0.010). The "SS3 ramp" column fits SS3's five parameters (last early year, first full year, last full year, first recent year, maximum) to the last b_y by least squares and refits with the ramp (change in the ramp after refit 0.001): the fitted ramps are (-35, 152, 252, 254, 0.70) at 0.6 and (-19, 149, 252, 254, 0.60) at 0.456 (RMSE 0.077 and 0.070; deviations are in years 1-256, so the ramp rises linearly over the first 150 steps, is flat to step 252 and drops in the last three).

| fit | B0 (1e6) | terminal depletion | MSY | B_MSY (1e3) | terminal B/B_MSY | mean recruitment (numbers) |
| --- | --- | --- | --- | --- | --- | --- |
| sigma_R 0.6: penalised, b = 1 (the run's fit 1) | 2.460 | 0.2286 | 99283 | 713 | 0.789 | 19639 |
| sigma_R 0.6: penalised, Methot-Taylor b_y | 2.277 | 0.2472 | 91918 | 660 | 0.853 | 19994 |
| sigma_R 0.6: penalised, SS3 ramp | 2.274 | 0.2477 | 91778 | 659 | 0.854 | 19975 |
| NUTS, sigma_R fixed 0.6 (the run): mean / median | 2.290 / 2.283 | 0.2555 / 0.2548 | 91275 / 91216 | 667 / 664 | 0.875 / 0.872 | |
| sigma_R 0.456: penalised, b = 1 | 2.362 | 0.2390 | 95311 | 685 | 0.824 | 20213 |
| sigma_R 0.456: penalised, Methot-Taylor b_y | 2.236 | 0.2528 | 90245 | 648 | 0.872 | 20431 |
| sigma_R 0.456: penalised, SS3 ramp | 2.234 | 0.2530 | 90182 | 648 | 0.873 | 20419 |
| Laplace (run, sigma_R 0.456 estimated) | 2.261 | 0.2437 | 91258 | 655 | 0.840 | |
| NUTS, RE model (sigma_R free, mean 0.467): mean / median | 2.249 / 2.246 | 0.2610 / 0.2600 | 89105 / 88988 | 653 / 654 | 0.897 / 0.891 | |

Percent difference of the penalised fits from the benchmarks (B0 / depletion / MSY):

| penalised fit | vs NUTS fixed-sigma mean | vs NUTS fixed-sigma median | vs Laplace (run) | vs NUTS RE mean |
| --- | --- | --- | --- | --- |
| 0.6, b = 1 | +7.4 / -10.5 / +8.8 | +7.7 / -10.3 / +8.8 | +8.8 / -6.2 / +8.8 | +9.4 / -12.4 / +11.4 |
| 0.6, Methot-Taylor | -0.5 / -3.3 / +0.7 | -0.3 / -3.0 / +0.8 | +0.7 / +1.4 / +0.7 | +1.3 / -5.3 / +3.2 |
| 0.6, SS3 ramp | -0.7 / -3.1 / +0.6 | -0.4 / -2.8 / +0.6 | +0.6 / +1.7 / +0.6 | +1.1 / -5.1 / +3.0 |
| 0.456, b = 1 | +3.1 / -6.5 / +4.4 | +3.4 / -6.2 / +4.5 | +4.5 / -1.9 / +4.4 | +5.0 / -8.4 / +7.0 |
| 0.456, Methot-Taylor | -2.3 / -1.1 / -1.1 | -2.1 / -0.8 / -1.1 | -1.1 / +3.8 / -1.1 | -0.6 / -3.1 / +1.3 |
| 0.456, SS3 ramp | -2.4 / -1.0 / -1.2 | -2.1 / -0.7 / -1.1 | -1.2 / +3.9 / -1.2 | -0.6 / -3.0 / +1.2 |

Reading: the penalised-versus-NUTS gaps in the run's headline (B0 +7.4%, MSY +8.8%, depletion -10.5% against the sigma-fixed NUTS mean) fall to -0.5%, +0.7% and -3.3% with the ramp, and the sigma_R 0.456 penalised fit with the ramp is within 1.1% of the Laplace fit in B0 and MSY. The remaining 3-4% in terminal depletion is of the sign and size of mode against mean for a skewed posterior (the run's Laplace against NUTS RE differ by 7% in depletion for the same reason). The B0 of the sigma_R 0.456 penalised fit lies 2.3% below the sigma-fixed NUTS mean only because its sigma_R is smaller: the two are different models.

### Opaka (`05a-opaka-mt.R`, `05b-opaka-nuts.R`, `05c-opaka-mt-nutssigma.R`, `06-compare-opaka.R` -> `output/05*.rds`, `06-compare-opaka.rds`)

Opaka: 75 deviations, 127 parameters, the model's sigma_R 0.52, its own ramp (mean 0.767). NUTS (`SparseNUTS::sample_snuts`, 4 chains x (500 + 1000), `metric = "dense"`, `Qinv` = inverse joint Hessian at the fitted point, `skip_optimization = TRUE`, no bounds passed; seed 20261218) with b = 1: 56 s (sigma_R fixed 0.52) and 59 s (sigma_R free, started from the Laplace optimum and conditional modes); R-hat at most 1.006 and 1.014, bulk ESS at least 488 and 475; divergences 1, 12, 3, 5 and 4, 0, 8, 3 of 4000. Quantities: all 4000 draws for B0 and depletion; 300 random draws (seed 7) for MSY and recruitment.

sigma_R fixed at 0.52 (the model's):

| fit | B0 | terminal depletion | MSY | mean recruitment |
| --- | --- | --- | --- | --- |
| penalised, b = 1 | 4619 (+4.2%) | 0.665 (-6.4%) | 214.5 (+3.5%) | 219.7 |
| penalised, the model's own ramp | 4499 (+1.5%) | 0.682 (-4.0%) | 208.9 (+0.9%) | 220.1 |
| penalised, Methot-Taylor (two fits; mean b 0.71) | 4474 (+0.9%) | 0.685 (-3.5%) | 207.8 (+0.3%) | 220.0 |
| penalised, SS3 ramp (ramp -32, 37, 73, 75, 0.8) | 4470 (+0.8%) | 0.686 (-3.4%) | 207.6 (+0.2%) | 220.0 |
| Laplace, b = 1 | 4494 (+1.4%) | 0.680 (-4.2%) | 208.7 (+0.8%) | 219.1 |
| Laplace, own ramp | 4379 (-1.2%) | 0.697 (-1.8%) | 203.3 (-1.8%) | 219.5 |
| NUTS, b = 1: mean (median) | 4433 (4422) | 0.710 (0.708) | 207.1 (207.4) | 224.2 (224.6) |

(Percent against the NUTS mean.) With sigma_R estimated, the NUTS RE posterior has mean sigma_R 0.467 (median 0.464; sd 0.049), Laplace 0.304: B0 NUTS mean 4377, Laplace b = 1 4242 (-3.1%), penalised Methot-Taylor at the posterior-mean sigma_R 0.467 4397 (+0.5% from the NUTS mean) and at the Laplace sigma_R 4225. For opaka, then, the Methot-Taylor ramp matches the NUTS mean to under 1% in B0 and MSY, as the brief reported, and the model's own SS3 ramp is closer to it than b = 1 (the SS3 ramp for opaka is nearly the Methot-Taylor one). The Laplace mode being 1.4% above the NUTS mean in B0 at fixed sigma_R is mode against mean, as for io-yft.

## Task 4: helper sketch and where the rule goes (design notes; no opal PR)

`scripts/07-methot-taylor-ramp.R` holds `methot_taylor_ramp(fit)` (tested on opaka's `opal_fit()` object in `07-test-helper.R`: returns b_y, the SE of every deviation, sigma_R, the five SS3 ramp parameters (-32.6, 37.2, 74.0, 74.0, 0.84 for opaka fitted with its own ramp), the ramp evaluated at the steps, and the RMSE). Inputs: a penalised fit (`opal_rtmb(fit)` gives the objective; the Hessian is `obj$he()` at the optimum, positive definite required, error otherwise; an error for a fit with random effects). It does not refit. Usage: `d <- fit$data; d$bias_adj_y <- methot_taylor_ramp(fit)$ramp_b`, refit; one refit is enough (the b_y of the refit moved by 0.0018 at most for io-yft after the first refit, and 0.001 for opaka's ramp). Not handled in the sketch: deviations fixed by the map (npo-swo and epo-bet have one) have no SE and need b interpolated or 0; the `init_bias_adj_a` vector of the initial state.

**Rule by mode** (measured effect in Tasks 2-3):

| deviations | `bias_adj_y` | why |
| --- | --- | --- |
| penalised (fixed-effect parameters, sigma_R fixed) | Methot-Taylor b_y or its SS3 ramp, from a first fit | the mode of the joint density is biased high for B0 (io-yft +7.4% against the NUTS mean at 0.6); the ramp removes most of it (-0.5%) |
| integrated (Laplace) | 1 | the integral already averages the exponent; a ramp biases B0 downward (opaka +1.0% to +2.6%, C2 +1.0% to +7.8% when switched to 1) |
| sampled (MCMC of the joint density, or of the Laplace-marginal) | 1 | same, and the posterior mean of recruitment then has the right scale |

**Where opal should apply it.** Setup cannot compute a ramp (it needs a fit), so:
1. **Setup default stays 1** (`config-parameters.R:249`), correct for the two cases that have a precise answer (random, sampled), with an addition: when the config has `recruitment_deviation` rows with `random = FALSE`, `opal_setup()` says once that a penalised fit with b = 1 overstates B0 and points at the fit-time option below.
2. **Fit-time, penalised**: `opal_fit(..., bias_adjust = c("none", "methot_taylor"))` (or a separate `opal_bias_adjust(fit)` verb that returns the refit): two penalised fits, b from the first, the second with b_y (or the ramp); store `bias_adj_y` and its provenance in the fit. The fit is cheap relative to the model (io-yft penalised 95 s) so the cost is one refit.
3. **Fit-time, random or sampled**: if `data$bias_adj_y` has any value below 1 (an SS3-converted model, or a penalised fit's stored data re-used for `opal_mcmc()` or a Laplace fit), warn and set it to 1, or require `bias_adj_y = "keep"` to override. This is the direction that affects the shipped models today (all four ramped models above); the converter in `shared/ss3-to-opal/` is where the SS3 ramp enters. I did not read `opal_mcmc()` to check whether it re-uses the fit's data (not measured).
So: **both**: the default at setup (always 1, with a message for penalised deviations), and the override at fit time (where the mode is known and where both directions can be corrected). The sigma_R estimated in a penalised fit is a separate problem (not studied).

## Where W8 is right, and what it does not cover

* Right (measured): the run's penalised B0, MSY and depletion differences against the sampled and integrated fits are mostly the missing ramp: B0 +7.4%, MSY +8.8% (at 0.6 against NUTS), the ramp brings them to -0.5% and +0.7%.
* Right (measured): the ramped case-study models carry a ramp into a random-effect fit that is wrong there. The size is small when sigma_R is estimated (it falls to 0.25-0.33 and the exponent shrinks with sigma_R^2) and 2-9% in B0 when sigma_R is held at the model's 0.42-0.6.
* Not covered by W8: (a) the residual 3-4% in depletion between the ramped penalised fit and the sampled/integrated ones (mode against mean); (b) Laplace against NUTS (mode against mean again, 1-3% in B0); (c) the sigma_R difference (0.6 against 0.456) is a model difference that moves the penalised B0 by 4%, as large as the ramp; (d) the brief's "up to +9.4% mean recruitment" at sigma_R 0.6 is not reproduced as such: with b = 1, mean recruitment in numbers is -1.9% (C2) and +0.6% (epo-bet), while recruitment relative to R0 is -9.0% and -7.9% (B0 rises 7.8% and 9.2%), which may be the quantity meant.

## Caveats

* Laplace fits use a warm start from the penalised optimum with TMB's own inner solver and a scaled `nlminb`; they stop at `nlminb`'s relative convergence with the final maximum gradient given in the table (up to 0.15 at the npo-swo sigma_R bound, 0.015 for C2). No fit was repeated with a tighter tolerance; the epo-bet fits stalled for many iterations at objective changes below 1e-3 (finished by relative convergence, 2950 s and 2540 s; the b = 1 fit stopped with maximum gradient 0.21).
* The npo-swo Laplace fit puts sigma_R at the lower bound 0.1 (`log(0.1)`, the bound used for all random-effect fits here): the data support almost no recruitment variability, so its "sigma_R estimated" row is a bound solution; use the fixed-sigma rows for that model.
* MSY uses the run's algorithm (`opal_msy()`'s equilibrium, fleet weights = catch share of the last 10 years: 40 steps for io-yft, C2 and epo-bet, 10 for opaka and npo-swo); mean recruitment = mean of age-0 numbers over the steps.
* NUTS for opaka used b = 1 and no comparison with a ramp in NUTS. I did not run NUTS on io-yft (the run's draws are used) or on the other models.
* The penalised fits' maximum gradients are at most 3.3e-3 (io-yft), 2.9e-3 (opaka); B0 changes by well under 0.1% between such points.
