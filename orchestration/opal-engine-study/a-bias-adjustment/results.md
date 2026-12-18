# Worker A: recruitment bias adjustment under penalised, Laplace and NUTS fits (results)

Measured 2026-12-18/19 on opal upstream `361e3e9` (R 4.6.2, RTMB 2.0, TMB 1.9.25, SparseNUTS 1.0.2), installed from a read-only local clone; engine code unchanged. Four cores shared with worker B (load about 4: wall times are inflated). Nothing was pushed to opal. Branch `claude/opal-engine-study-bias-adj`. Every number below is **measured** unless marked estimated; each has a script (`scripts/`) and an output file (`output/`). The io-yft run's outputs (`01-fit-fixed.rds`, `02-summary-random.rds`, `03-mcmc-*-analysis.rds`) come from branch `claude/opal-milestone-1-io-yft-re-mcmc`.

## Summary

* **W8 holds for the quantities it names, with one qualification.** io-yft penalised with a Methot-Taylor ramp from its own inverse Hessian: B0 2.460e6 -> 2.277e6 at sigma_R 0.6 (-0.54% from the sigma-fixed NUTS mean, -0.26% from its median); 2.236e6 at sigma_R 0.456 (-1.09% from the run's Laplace fit). MSY within 0.7% (0.6) and 1.1% (0.456). Terminal depletion is not closed: +/- 3-4% off (MT-penalised 0.247 against NUTS 0.255 and 0.244 Laplace at 0.6/0.456): that remainder is mode against mean, not bias adjustment.
* **The ramp is large for a penalised io-yft**: mean b_y 0.53 (sigma_R 0.6) and 0.44 (0.456), 4 steps at 0 (the last deviation, and the early ones with no data). SS3's five-parameter ramp fitted to b_y (RMSE 0.07-0.08) gives the same answers as b_y itself within 0.15% in B0.
* **Of the 8.8% gap between the run's penalised B0 (2.460e6, sigma_R 0.6, b = 1) and its Laplace B0 (2.261e6, sigma_R 0.456), 4.0% is sigma_R (pen b=1 at 0.456: 2.362e6) and the rest the ramp** (pen MT at 0.456: 2.236e6).
* **Ramped models fitted with random effects: the ramp matters little when sigma_R is estimated, because the Laplace fit pulls sigma_R down** (opaka 0.30, bundled C2 0.25, npo-swo at the 0.1 bound, epo-bet 0.33 against 0.52, 0.6, 0.42, 0.6 in the models). Full adjustment (b = 1) changes B0 by +1.0% (opaka, C2), -0.2% (npo-swo), EPOBET_EST (epo-bet). Holding sigma_R at the model's value (isolates the adjustment): B0 +2.6% (opaka), +1.9% (npo-swo), +7.8% (C2), EPOBET_FIX (epo-bet), terminal depletion -2.5%, -1.4%, -7.3%, EPOBET_FIXD%.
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
