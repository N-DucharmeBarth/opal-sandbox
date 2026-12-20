# Phase 3 T: end-to-end fit timings, before and after the measured changes

Worker T, 2026-12-20. R 4.6.2, RTMB 2.0, TMB 1.9.25; one 4-core, 15.7 GB container. Every number is **measured (m)**, from one run per configuration (no repeats). Scripts: `fit.R` (one fit), `run-ioyft.sh`, `run-ioyft2.sh`, `run-ioyft3.sh`, `run-wcpo.sh`, `analyze.R`, `agree2.R`; raw output: `output/fit-<label>.rds` (result record, parameter vector, per-gradient trace), `output/summary.csv`, `output/agreement-pairs.csv`, `logs/`.

## Result

* **io-yft Laplace (256 random deviations, sigma_R estimated): 96.8 min → 13.1 min (7.4×)** from dev with the default driver to the recommended options with the fast driver. The tape diet alone gives 3.0× (96.8 → 32.3 min), the fast driver alone 3.1× (96.8 → 31.7 min). They compound **less than multiplicatively** (3.0 × 3.1 = 9.2 expected, 7.4 observed): the diet's per-gradient gain is 3.0× at the default driver's points but 2.4× at the fast driver's, while the fast driver's fixed part (penalised fit, Hessian, build: about 33 s) is only 4 % of 13 min, so it is not the reason; I did not isolate why (the inner solves are probably cheaper near the optimum, which makes what the diet does not touch a larger share; not tested).
* **WCPO bigeye Laplace with per-year deviations (67 random effects): 75.8 min → 19.9 min (3.8×)**: the diet 2.4× (75.8 → 31.2), the fast driver 1.6× on the recommended options (31.2 → 19.9). The fast driver on dev did **not** finish in its 40 min cap (88 gradient calls, projected gradient 0.59), so its ratio to row (4) is a bound: at least 2.0×.
* **Convergence is the caveat that outranks the times.** No Laplace fit reaches the 1e-3 gradient criterion: nlminb stops on "relative convergence" with the projected maximum gradient 0.006-0.055 (io-yft) and 0.008-0.014 (WCPO, free parameters). **The default driver stops earlier, at a worse point, than the fast driver**: io-yft 6.5e-5 higher objective (a flat direction in the selectivity parameters, differing by up to 0.012 in `par_sel[37]`), WCPO 5.5e-3 higher with B0 790,215 against 783,379 and one selectivity parameter at -6.63 (its bound) against -0.054. So the speed-up of the fast driver is partly the default driver working harder to a slightly worse stopping point, and "same optimum" holds to 1e-6 only for the same driver with and without the options, not across drivers (agreement table).
* **Options do not change the answer** (objective, same driver, dev against the recommended options): 3.2e-7 io-yft default, 8.7e-7 io-yft fast, 1.3e-7 WCPO default, 3.0e-8 and 1.4e-10 penalised: all under 1e-6. Parameter vectors agree to 1e-4 in absolute terms only for WCPO default (1.1e-4 max abs) and penalised WCPO (6e-8); io-yft differs by 1.3e-4 (fast) to 1.0e-3 (default) on the flat `par_sel` directions, so the 1e-4 criterion is **not** met on io-yft Laplace (see agreement).
* **Memory** (peak resident, whole process, one fit): WCPO 3.6-4.0 GB (dev) against 1.5-1.7 GB (options), 0.42×; io-yft 1.4-1.5 GB against 0.86-0.94 GB, 0.6×.

## The recommended options ("rec", D)

`catch = pope_cap_scalar`, `lik = lean` (lean multinomial; WCPO's own likelihoods are multinomial), `dyn = "ops"` (operator walk), `fixed = TRUE`, `sel = "batched"`, `zero_cells = TRUE`, **`dyn_skip0 = FALSE`** (the unfished trajectory is kept, as the project lead requires), state deterministic, `purpose = "estimation"`. Library: fork `tmp-engine-proto-int` b3b4047 (`/home/user/lib-proto`). "dev" is upstream `dev` b69f483 (`/home/user/lib-dev`), except the WCPO Laplace rows, below. `fixed = TRUE` is re-stamped with sigma_R free before the Laplace build (D's H1); checked in every rec row (`sigma_r_constant = FALSE` in the records) and sigma_R is estimated (io-yft 0.2485, WCPO 0.419-0.421).

## Protocol (what was run)

* **Default driver**: `nlminb` on TMB's `fn`/`gr` from the stored start (`io_yft_parameters`, `opal_baseline_parameters`; deviations at their stored values, sigma_R from log 0.6), the model's bounds plus sigma_R in [0.1, 2], no scaling, `iter.max` 300.
* **Fast driver** ("d"): the penalised fit (fixed-effect deviations, `nlminb` from the stored start) as the warm start, `nlminb(scale = 1/SE)` with SE from the penalised joint Hessian (eigenvalue floor 1e-8), exact bounds, then the final gradient check, which restarts once (≤ 100 iterations) when the projected maximum gradient exceeds 1e-2. The reported time **includes** the penalised fit, the Hessian and the build. No Newton polish, no pdHess (neither is in the brief; D's fits show pdHess TRUE on io-yft and FALSE on WCPO, unchanged here and not recomputed).
* `TMB::config(tmbad.sparse_hessian_compress = 1)` in every row (the deterministic state); wall time is `proc.time()` elapsed from the start of the script (library load excluded; the tape build is inside and reported separately).
* **WCPO Laplace uses the deviation map**: one deviation per year (`rdev = "matrix"`, `K_RDEV_MAP = year4`: 67 random effects instead of 268), the configuration that converged. dev has no deviation map, so the **dev rows of the WCPO Laplace fits run on the prototype library with only `rdev = "matrix"` set** (every other option at its default, which D's identity test shows equals dev, and K proved the identity map exact). The WCPO **penalised** rows have no map (268 fixed deviations): dev is upstream dev, rec the prototype.
* **Caps**: io-yft (1) 100 min (not reached: 96.8 min); WCPO (1) 90 min (not reached: 75.8 min); the other WCPO Laplace rows 40 min (reached only by WCPO (2)).
* **Not one job at a time.** To fit the time box the jobs ran in two or three lanes at once (io-yft and WCPO), 4 cores, single-threaded jobs, load average 2.0-3.6. **Timings are comparable between rows only at similar load**; the load (mean over the Laplace gradient calls) is in each row. The load was 2.1-2.8 in every row of the four main configurations of both models, 3.5 in the per-step fast row.

## io-yft (bundled `io_yft_data`, 256 steps)

### Laplace fit (rdev_y random, 256; sigma_R estimated)

Convergence and agreement first.

| config | converged? (nlminb; projected max gradient; raw max) | objective | B0 | final depletion | sigma_R | load (mean) |
|---|---|---|---|---|---|---|
| (1) dev, default | relative convergence; 0.0548; 0.0548 | 14393.149653 | 3,685,938 | 0.32627 | 0.2485 | 2.3 |
| (2) dev, fast | relative convergence + 1 restart; 0.0118; 0.0118 | 14393.149718 | 3,685,881 | 0.32626 | 0.2485 | 2.1 |
| (3) rec, default | relative convergence; 0.0266; 0.0266 | 14393.149653 | 3,685,918 | 0.32627 | 0.2485 | 2.3 |
| (4) rec, fast | relative convergence; 0.0084; 0.0084 | 14393.149719 | 3,685,924 | 0.32627 | 0.2485 | 2.1 |

Agreement (`output/agreement-pairs.csv`; relative = |Δ| / max(|value|, 1); the parameter vector is the 55 fixed effects):

| pair | Δ objective | max abs Δ parameter | max relative Δ | parameters beyond 1e-4 | worst parameter |
|---|---|---|---|---|---|
| (1) vs (3): options, default driver | 3.2e-7 | 1.0e-3 | 1.0e-3 | 2 | `par_sel[28]` |
| (2) vs (4): options, fast driver | -8.7e-7 | 1.3e-4 | 1.3e-4 | 1 | `par_sel[28]` |
| (1) vs (4): everything | -6.6e-5 | 1.2e-2 | 7.7e-3 | 25 | `par_sel[37]` (-0.7345 / -0.7268) |
| (3) vs (4): driver, options on | -6.6e-5 | 1.2e-2 | 7.8e-3 | 27 | `par_sel[37]` |

Objectives of the same driver agree within 1e-6 (**met**); parameter vectors agree to 1e-4 only approximately (1.3e-4 fast, 1.0e-3 default; **not met** at the stated tolerance) and the two drivers stop 6.5e-5 apart in objective and up to 0.012 apart in `par_sel` (a flat direction: the max gradient at every end point is 0.008-0.055, above the 1e-3 criterion, as D reported for the same problem). The option set does not change where either driver stops beyond that.

Times and counts:

| config | wall (min) | of which penalised / Hessian / build (s) | outer iterations | function / gradient calls | s per gradient call (Laplace stage / calls) | peak memory (MB) |
|---|---|---|---|---|---|---|
| (1) dev, default | **96.8** | – / – / 16.8 | 186 | 233 / 187 | 31.0 | 1,402 |
| (2) dev, fast | **31.7** | 17.1 / 5.0 / 13.0 | 86 (85 + 1 restart) | 96 / 87 | 21.4 | 1,529 |
| (3) rec, default | **32.3** | – / – / 10.7 | 183 | 230 / 184 | 10.5 | 863 |
| (4) rec, fast | **13.1** | 11.9 / 2.7 / 8.7 | 84 | 91 / 85 | 9.0 | 944 |

Speed-ups (ratios of wall time): diet at the default driver (1)/(3) **3.00×**; diet at the fast driver (2)/(4) **2.42×**; driver on dev (1)/(2) **3.06×**; driver on rec (3)/(4) **2.46×**; all (1)/(4) **7.39×**. Per gradient call, diet 2.96× (default) and 2.39× (fast); iterations, driver 2.2× (186 → 86 dev, 183 → 84 rec). Gain per measured iteration is not the study's: the study quotes 133 → 13 iterations for this driver on **its** io-yft set-up (`ioyft_study`, not the bundled data; D: not comparable); here the same driver on the bundled data takes 84-86 iterations, so the 10× iteration gain does not carry over to this data set. The earlier measurement (79 min, 133 iterations, opal 361e3e9, loaded machine) is **not needed**: row (1) completed under the cap, at 96.8 min and 186 iterations (b69f483, load 2.3), which is the number to use; the difference to the earlier one (iterations 133 → 186) is a different opal version and start, not examined.

### Laplace fit with per-step selectivity (C's `sel_mult_fya`)

C's multiplier is a data array and the dev loop does not read it, so the reference is the hooked walk with every other option off (K proved it equal to dev's loop; `dyn = "walk"`, no diet), fast driver on both. The model differs from the constant-selectivity one (objective 14390.17), so these rows are compared with each other.

| config | wall (min) | converged? (projected max gradient) | objective | B0 | outer iterations | gradient calls | peak memory (MB) | load (mean) |
|---|---|---|---|---|---|---|---|---|
| walk, fast (reference) | **43.1** | relative convergence + 1 restart; 0.0114 | 14390.165839 | 3,686,058 | 90 | 91 | 1,574 | 2.8 |
| rec, fast | **18.2** | relative convergence; 0.0057 | 14390.165841 | 3,686,048 | 85 | 86 | 1,029 | 3.5 |

Ratio **2.37×** (against 2.42× with constant selectivity at the same driver, and the cap's +15-17 % tape with per-step selectivity that D measured). Agreement: objective 1.5e-6 (just above the 1e-6 criterion), max abs parameter 1.5e-4 (max relative 7.9e-5). The recommended fast fit with per-step selectivity takes 1.39× the time of the constant one (18.2 against 13.1 min) but at load 3.5 against 2.1, so that ratio is **confounded by load** and should not be quoted as a cost of per-step selectivity.

### Penalised fit (fixed-effect deviations; nlminb from the stored start; the bundled model's sigma_R)

| config | wall (min) | iterations | gradient calls | objective | projected max gradient | peak memory (MB) |
|---|---|---|---|---|---|---|
| dev | 0.305 | 243 | 244 | 14406.584799 | 0.0169 | 566 |
| rec | 0.183 | 241 | 242 | 14406.584799 | 0.0190 | 535 |

Ratio 1.67×; objective Δ 3.0e-8, parameter max abs Δ 3.4e-4 (both stop at a projected gradient of about 0.02; the gradients differ at rounding level, so the stopping iteration differs by two).

## WCPO bigeye (`opal_baseline`, weight and length compositions)

### Laplace fit (one deviation per year via the map: 67 random effects; sigma_R estimated in [0.1, 2])

| config | converged? (nlminb; projected max gradient; raw) | objective | B0 | final depletion | sigma_R | load (mean) |
|---|---|---|---|---|---|---|
| (1) dev, default | relative convergence; 0.0076; 0.097 | 4025.864817 | 790,234 | 0.1978 | 0.419 | 2.8 |
| (2) dev, fast | **capped at 40 min**, not converged; 0.590; 0.590 | 4025.860666 | 783,730 | 0.1961 | 0.420 | 2.2 |
| (3) rec, default | relative convergence; 0.0142; 0.096 | 4025.864817 | 790,215 | 0.1978 | 0.419 | 2.2 |
| (4) rec, fast | relative convergence; 0.0079; 0.124 | 4025.859308 | 783,379 | 0.1959 | 0.421 | 2.2 |

The raw gradient (0.1) sits on selectivity parameters at their bounds (the projected value, free parameters, is the one that counts: as in D, three selectivity parameters are at bounds). pdHess was **not** computed here; D found the free-parameter Hessian indefinite for this configuration (-167 minimum eigenvalue), unchanged by anything done here, so none of these is a positive-definite optimum.

| pair | Δ objective | max abs Δ parameter | worst parameter |
|---|---|---|---|
| (1) vs (3): options, default driver | -1.3e-7 | 1.1e-4 (max relative 3.4e-5) | `par_sel[9]` |
| (2) vs (4): options, fast driver | 1.4e-3 (dev capped, not converged) | 4.9e-2 | `par_sel[3]` |
| (1) vs (4): everything | 5.5e-3 | 6.6 | `par_sel[16]` (-6.633 / -0.054) |
| (3) vs (4): driver, options on | 5.5e-3 | 6.6 | `par_sel[16]` |

**The two drivers do not reach the same point**: the fast driver ends 5.5e-3 lower in objective with `par_sel[16]` at -0.054 where the default driver has it at -6.63 (its lower bound); B0 783,379 against 790,215 (-0.9 %), depletion 0.1959 against 0.1978. The objective agrees to 1e-6 only between the options at the default driver (1.3e-7).

| config | wall (min) | of which penalised / Hessian / build (s) | outer iterations | function / gradient calls | s per gradient call | peak memory (MB) |
|---|---|---|---|---|---|---|
| (1) dev, default | **75.8** | – / – / 20.2 | 125 | 197 / 126 | 35.9 | 3,606 |
| (2) dev, fast | **≥ 40.1 (capped)** | 31.1 / 7.4 / 21.5 | – (stopped by the cap) | 94 / 88 | 26.7 | 4,007 |
| (3) rec, default | **31.2** | – / – / 11.8 | 123 | 181 / 123 | 15.1 | 1,523 |
| (4) rec, fast | **19.9** | 14.2 / 3.7 / 8.7 | 93 | 103 / 94 | 12.4 | 1,664 |

Speed-ups: diet at the default driver (1)/(3) **2.43×**; diet at the fast driver (2)/(4) **≥ 2.0×** (a bound: (2) did not finish); driver on rec (3)/(4) **1.57×**; driver on dev: (2) is slower than (1)'s 75.8 min to a worse gradient by the 40 min cap, so no ratio (per gradient call, fast 26.7 s against default 35.9 s); all (1)/(4) **3.81×**. Fixed costs of the fast driver (penalised 14-31 s, Hessian 4-7 s) are 1-3 % of the totals. The WCPO diet's gain per call (2.4×) is below the io-yft one (3.0×) at the default driver, as D's tape ratios (0.44 against 0.38 of dev's joint tape) predicted.

### Penalised fit (268 fixed deviations, no map; nlminb from the stored start; sigma_R fixed at 0.6)

| config | wall (min) | iterations | gradient calls | objective | projected max gradient | peak memory (MB) |
|---|---|---|---|---|---|---|
| dev (upstream b69f483) | 0.318 | 13 | 14 | 4087.164083 | 0.0019 | 867 |
| rec | 0.165 | 13 | 14 | 4087.164083 | 0.0019 | 658 |

Ratio 1.93×; objective Δ 1.4e-10, parameter max abs Δ 5.8e-8: the options give the same fit. The stored WCPO start is already close to the penalised optimum (13 iterations), so this row says little about a fit from a poor start.

## What compounds and what does not

* **Diet × driver compound, but not fully**: io-yft 7.4× against 9.2× from the two alone, WCPO 3.8× against (2.4 × the fast driver's 1.6 =) 3.8× (the same). The diet's per-call gain is steady at the default driver's points (3.0× io-yft, 2.4× WCPO) and smaller at the fast driver's (2.4× io-yft); the driver's gain is iterations (2.2× io-yft, 1.3× WCPO: 125 → 93) and is almost the same with or without the diet.
* **The driver's gain is smaller than the study's**: 2.2× fewer iterations on the bundled io-yft data (study: 133 → 13 on the study's set-up) and 1.3× on WCPO. The driver also stops at different points (above), so part of its gain is stopping earlier on a flat objective.
* **The diet does not change the answer**: same driver, options on and off: objective within 1e-6 (≤ 8.7e-7), parameters within 1.3e-4 (fast) to 1.0e-3 (default, io-yft's flat `par_sel` directions) of each other, WCPO 1.1e-4.
* **WCPO**: the per-year deviation map is what makes the fit run at all (D: 268 deviations do not converge in 52 min); with it, all four configurations finish or nearly finish in under 80 min, and the recommended options with the fast driver take 20 min against 76 for dev with the default driver.
* **Per-step selectivity** keeps the diet's gain (2.37× against 2.42× with constant selectivity at the fast driver; single runs at different loads, so the small difference is not interpreted).

## Limits

One run per row; load 2.0-3.6 (several jobs at once); the load-confounded per-step comparison; no pdHess; the WCPO dev Laplace rows run on the prototype library with the deviation map; WCPO (2) capped; none of the Laplace fits reaches a projected gradient below 1e-3; the options change no result beyond the flat directions but two drivers do.
