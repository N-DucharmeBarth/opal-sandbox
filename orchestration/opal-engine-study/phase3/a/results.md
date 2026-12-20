# A: state-space random states in opal (phase 3)

Worker A, 2026-12-20. Fork branch `tmp-engine-proto-a` (from `tmp-engine-proto` d2306d9; commits A1 d3785eb, A2 b45ab5d, A3 d4a2cba, A3b 266057f). R 4.6.2, RTMB 2.0, TMB 1.9.25, one 4-core 15 GB container, one job at a time. All numbers **measured (m)** unless marked **estimated (e)**; harness and raw output in `a/` (`common.R`, `03-limit.R`, `04-cost.R`, `05-cap.R`, `06-fit.R`, `07-simulate.R`, `08-mcmc.R`, `output/`).

## Diagnostics first (what a reader must not miss)

1. **The full patch is feasible and works** (`opal.proto.state = "random"`): log N_{y,s,a} are random effects, recruits ~ BH(SSB) x bias correction with sigma_R, survivors with sigma_N, initial ages around the equilibrium; harvest rates still from the known catch and the current state with the `posfun` cap. Markov. With options off the objective and gradient are bit-identical to dev (identity test PASS after every push).
2. **Sparsity survives opal's known-catch rule and cap (m).** The inner Hessian is block-banded: nnz and nnz(L) grow exactly linearly with T (exponent 1.00, five sizes, T = 16-192; nnz(L) = 152,348 at T = 128, 228,508 at T = 192; deterministic engine k(k+1)/2, exponent 2.02).
3. **But the state-space form only works if three pieces of shared code stop coupling all states** (all were found by the first io-yft run running out of memory; each is a place where opal's code, not the model, makes the Hessian dense). Without them the sparse-Hessian build needs more than 14 GB at T = 256 (m, OOM) and, for opaka (75 steps), does not finish in 10 minutes:
   * `get_cpue_like()` centres each index on the **mean of its predictions** (`centre <- log(mean(exp(cpue_log_pred[rows])))`, `log q` is the mean level): every state at an observation time then couples to every other. P2 said "needs no change"; that was wrong for opal. State mode uses `log q` uncentred (the same model, q' = q / mean prediction; start values from the deterministic run; equality of the predictions 1.9e-15 relative, m). The change is gated by an attribute on `cpue_data` that only the state set-up writes.
   * `get_length_like()` / `get_weight_like()` multiply the catch at age of **all observed years** by the age-to-length matrix in one atomic product (`.opal_matmul`): every predicted composition depends on every year. State mode uses row-local products (one `RTMB::ADjoint` linear map per observation, value `t(B) x`, adjoint `B dy`; B constant, which needs the contract's `fixed` option; plain `X %*% B` is the fallback and the reference).
   * K's lean multinomial (`.opal_proto_multinom_lean`, C's file) has the same two atomic products; state mode has a row-local twin (`.opal_proto_multinom_lean_rows`, dispatched from `.opal_proto_comp()` with a two-line edit in C's file; exact against the plain form, 3e-16 relative, m).
4. **Memory, not time, limits the state-space form here (m).** The sparse-Hessian build needs 0.85, 1.5, 2.9, 5.9, 12.3 GB at T = 16, 32, 64, 128, 192 (compression off); io-yft at T = 256 (all 1,114 compositions) was killed at 13.9 GB (m). On this 15 GB machine the largest io-yft prefix is about T = 192. Observation density rises along the series (15 compositions in the first 16 steps, 721 in the first 192, 1,114 in 256), so memory per step grows; memory per composition is about 16 MB (e, from the three largest sizes). Compression on does not help (first Hessian 62 s against 16 s at T = 64, memory 1.8 against 2.4 GB). The T = 256 io-yft state-space fit and the synthetic S series (k = 512-2048) were therefore **not run**; the sizes are io-yft prefixes (T = 16-192), not S's tiled series.
5. **Time: linear-ish, with a steeper exponent than P2, and a crossover near T = 192 (m).** Outer iteration (fn + gr): state 0.11, 0.30, 0.70, 2.17, 4.22 s; deterministic 0.018, 0.10, 0.33, 1.30, 4.28 s. Exponents (T = 16-192): state 1.46 (last three sizes 1.63), deterministic 2.11 (2.29). The state-space exponent is above P2's 1.04; the data density rising with T (above) is part of it and is confounded with T here (S's tiled series would not be). At T = 192 the two are equal; the deterministic io-yft at T = 256 costs 19.2 s per outer iteration (m); the state-space form at 256 would be about 7 s (**e**, T^1.6 from 192, not run, needs more than the machine's memory).
6. **The Laplace fit converges (m)** on opaka (all 75 steps, 44 ages) and on the io-yft prefix T = 128; it does not reach max gradient < 1e-3 on the prefix (0.018, because sigma_N sits at its lower bound 0.005 there; the data have no survivor process error), see the fit table.
7. **The cap behaves (m, T = 64):** the inner solve returns the same mode from states too small for the catch (30 times the observed catch, states 4.5 times too small: penalty 149 at the start, 32 iterations against 10); the inner Hessian is positive definite at every mode; at 100 times the observed catch the inner solve fails (NaN after one iteration; penalty 2.2e6 at the start, the deterministic trajectory itself is far into the cap).
8. **Not done:** the T = 256 io-yft fit and WCPO (memory); OSA of a composition fleet (index OSA done, below); simulation on io-yft (opaka only); MCMC on io-yft (opaka only, 2 x 500 iterations, not converged).

## What changed in opal (lines against d2306d9; 4 files, +213 -12)

| file | lines | what |
|---|---|---|
| `R/proto-state.R` (A's file) | +180 -2 | values `random`; `.opal_proto_state()` (slots 11, 12: prior of the states, plus the removal of the sigma_R-dependent prior terms of the now-fixed `rdev_y` and `init_rdev_a`); `.opal_proto_recruit()` (slot 10: BH mean with the bias correction; unfished: BH only); `opal_proto_state_setup()` (slot 14: `log_sigma_N`, `logN_ta`, maps, random, CPUE start values); `.opal_proto_matmul()` and `.opal_proto_multinom_lean_rows()`; full-purpose reports of the prior means and sds |
| `R/likelihoods.R` (shared; **outside the contract**) | +5 -5 | one gated line in `get_cpue_like()` (`centre`); three `.opal_matmul(catch_ya, ...)` calls become `.opal_proto_matmul(..., proto)` (identical when state is not random) |
| `R/proto-lik.R` (C's file; **outside the contract**) | +4 -1 | one branch in `.opal_proto_comp()` and one globals entry |
| `tests/testthat/test-proto-state.R` | +30 | data part equals the deterministic engine at the same trajectory (opaka, 1e-10); inner Hessian density < 5% |

Does the dynamics still read like the model? **Yes for the walk** (K's hooks are used as placed: `n_end -> .opal_proto_state(..., "step"/"year") -> N_{t+1}`; the model equations are in `.opal_proto_state()`'s header and three lines: `mu = log(N_pred)`, `sd = sigma_R or sigma_N`, `nll = -sum(dnorm(log N, mu, sd))`). **No for the observation side**: the three code changes above exist only to keep opal's observation code from coupling all states, and `.opal_proto_matmul()` carries its reference (`X %*% B`) and the reason in one comment block. Example of what a reader meets: `get_cpue_like()` gains `centre <- if (isFALSE(attr(cpue_data, "opal_centre"))) 0 else log(mean(...))`, a flag set by a set-up function in another file. A stage 1b design should put "no cross-observation normalisation, row-local linear maps" in the observation operator's contract rather than patch it afterwards.

Other facts about the walk that a reader of the contract needs: (a) the walk computes `spawning_biomass_y[y + 1]` from the **predicted** numbers (`N_next`, before the state hook), so in state mode the reported `spawning_biomass_y`, `static_depletion_y` (and `dynamic_...`) for years after the first are the pre-process-error values; the harness computes SSB from `number_ysa` (the states) instead. A hook after the state (or computing SSB from the returned state) is needed in `proto-dynamics.R` (K's/D's). (b) The recruitment hook is the BH mean; the recruits' log-density is centred on `log BH - b sigma_R^2 / 2` with b = `bias_adj_y[y]`. With `bias_adj = "one"` this is the mean-preserving form; the data's ramp is kept in all runs here (the ramp is not meaningful for a random-effect state; to be decided with issue draft 2, not measured).

## Limit check (step 3; `03-limit.R`; m)

io-yft, deterministic engine at random `rdev_y` (sd 0.3, seed 1), then the state-space model with `logN_ta` set to that trajectory (survivor and recruit means then equal the states exactly):

| sigma_N | data part (CPUE + length comp. + penalty), deterministic | state-space | relative difference | nll(state) - nll(det) | survivor constant n(log sigma_N + 0.5 log 2 pi), n = 256 x 27 |
|---|---|---|---|---|---|
| 0.001 | 14667.1020078 | 14667.1020078 | 0 (< 1e-13) | -41399.806 | -41394.701 |
| 0.01 | 14667.1020078 | 14667.1020078 | 0 | -25484.338 | -25479.233 |
| 0.1 | 14667.1020078 | 14667.1020078 | 0 | -9568.870 | -9563.765 |

The data part equals the deterministic engine at every sigma_N (the states carry the whole trajectory). The total differs by the survivor constant plus -5.105 (the initial state: 28 ages with sd 0.5 against dev's prior of the 28 zero initial deviations, 28(log 0.5 + 0.919) - 28(log 0.6 + 0.919) + removal of the sigma_R-dependent `init_rdev_a` prior term; the same at every sigma_N). The recruit prior equals dev's `lp_rec` exactly. The deterministic limit **of the posterior** (sigma_N -> 0, estimated states) is the deterministic engine with `rdev_y` random: seen in the T = 128 fit, where the estimated sigma_N goes to its lower bound 0.005 and B0 and depletion are within 13% and 0.6% of the deterministic fit.

## Cost and sparsity (step 4; `04-cost.R`, `output/cost.csv`; m)

io-yft prefixes (n_season = 1, 28 ages), the same tape diet in both columns (`fixed`, `sel = batched`, `zero_cells`, `dyn = lean` with `dyn_skip0`, `lik = lean`; state-space uses the row-local twin), sigma_R fixed 0.6 as in the model's map, 54 fixed effects (9 free). Compression off for the state-space form, on for the deterministic (contract). Load average at start 0.7-1.0.

| T | form | random effects | joint tape lines | inner Hessian nnz | nnz(L) | first Laplace fn (incl. Hessian build) s | steady inner Hessian s | Laplace fn + gr (outer iteration) s | peak memory MB |
|---|---|---|---|---|---|---|---|---|---|
| 16 | state | 476 | 40,127 | 19,068 | 19,068 | 2.2 | 0.013 | 0.108 | 850 |
| 16 | det | 16 | 33,426 | 121 | 121 | 0.09 | 0.001 | 0.018 | 440 |
| 32 | state | 924 | 58,206 | 38,108 | 38,108 | 6.3 | 0.035 | 0.298 | 1,490 |
| 32 | det | 32 | 45,345 | 497 | 497 | 0.22 | 0.008 | 0.100 | 450 |
| 64 | state | 1,820 | 94,370 | 76,188 | 76,188 | 15.5 | 0.091 | 0.703 | 2,867 |
| 64 | det | 64 | 69,190 | 2,017 | 2,017 | 0.53 | 0.028 | 0.333 | 488 |
| 128 | state | 3,612 | 174,741 | 152,348 | 152,348 | 35.5 | 0.186 | 2.169 | 5,864 |
| 128 | det | 128 | 124,584 | 8,129 | 8,129 | 3.6 | 0.184 | 1.296 | 550 |
| 192 | state | 5,404 | 313,476 | 228,508 | 228,508 | 74.3 | 0.356 | 4.217 | 12,342 |
| 192 | det | 192 | 239,364 | 18,337 | 18,337 | 8.1 | 0.518 | 4.281 | 700 |
| 256 | det (full io-yft) | 256 | 347,035 | 32,641 | 32,641 | 19.1 | 1.388 | 19.18 | 804 |
| 256 | state (full io-yft) | 7,196 | 445,592 (joint) | not obtained | | **OOM at 13.9 GB** | | | |

Exponents against T (log-log least squares, T = 16-192, five points; the last three points in brackets): nnz and nnz(L) **1.00** (state) against **2.02** (det); steady inner Hessian 1.30 (1.22) against 2.46 (2.66); outer iteration 1.46 (1.63) against 2.11 (2.29); first Laplace function call 1.38 (1.40) against 1.85 (2.51); peak memory 1.05 (1.30) against 0.17 (0.31). **Caveats:** observation density is not constant along T (above), so the exponents mix T and data density; an interval on five points is not given; the deterministic first-call and memory figures use compression, whose own cost the state-space column does not carry. The tape is larger with states (random effects add 28 x T parameters and the density of the state prior; joint tape 1.3 times the deterministic at T = 192). The joint gradient is cheap in both (0.001-0.007 s at T = 16-128).

## Cap behaviour (step 5; `05-cap.R`, `output/cap-trunc64.csv`; m)

io-yft T = 64, states started at the deterministic trajectory (which itself obeys the cap) with the catch multiplied by k, and also with log N shifted by -1.5 (4.5 times too few fish for the catch):

| catch x | start log N | max harvest rate at the mode | penalty at the start | Newton iterations | penalty at the mode | inner Hessian PD | inner gradient at the mode |
|---|---|---|---|---|---|---|---|
| 1 | trajectory | 0.005 | 0 | 5 | 0 | yes | 1e-11 |
| 1 | -1.5 | 0.005 | 0 | 8 | 0 | yes | 9e-13 |
| 3 | trajectory / -1.5 | 0.017 | 0 | 5 / 6 | 0 | yes | 1e-11 / 2e-10 |
| 10 | trajectory / -1.5 | 0.064 | 0 | 5 / 13 | 0 | yes | 3e-10 / 7e-10 |
| 30 | trajectory | 0.253 | 0 | 10 | 0 | yes | 1e-9 |
| 30 | -1.5 | 0.253 | **148.9** | **32** | 0 | yes | 9e-9 |
| 100 | trajectory / -1.5 | (fails) | 2.2e6 / 4.7e7 | 1 | | | NaN returned |

Reading: the cap is not active at any mode of these prefixes (the early io-yft series is lightly fished; the late high-catch years are not in a prefix), it is active only at trial states; where it is, the inner Newton solve recovers the same mode in about three times the iterations, and a catch 100 times the observed (far beyond the model's range) makes the inner problem fail (the exploitation rate demanded exceeds one at every step of the start). The harvest-rate cap acting on random states did **not** break the Hessian structure or positive definiteness. The late-series, high-exploitation behaviour of the full io-yft and WCPO was **not measured** (memory).

## Laplace fits (step 6; `06-fit.R`, `output/fit.csv`; m)

nlminb with the Laplace gradient (iter.max 300), 9 fixed effects plus `log_sigma_N` (state), sigma_R fixed at 0.6, tape diet as above (opaka: dev forms), bounds only on `log_sigma_N` in [log 0.005, log 1.5]; "max |g|" is the maximum absolute gradient at the end (no Newton polish was run); pdHess from `optimHess` of the fixed effects.

| model | form | iterations (gr calls) | time | convergence | objective | max abs gradient | pdHess | B0 | final depletion (SSB from the states) | sigma_N |
|---|---|---|---|---|---|---|---|---|---|---|
| opaka (75 steps) | state | 79 (98) | 159 s | relative (4) | 1862.14 | 0.0015 | yes | 4,060 | 0.692 | 0.097 |
| opaka | det | 45 (149) | 20 s | relative (4) | 1878.67 | 0.0071 | yes | 4,379 | 0.690 | |
| io-yft T = 128 | state | 183 (294) | 503 s | relative (4) | 3241.52 | 0.018 | yes | 9.30e6 | 0.941 | 0.005 (at the bound) |
| io-yft T = 128 | det | 92 (201) | 147 s | relative (4) | 3252.28 | 0.0022 | yes | 1.06e7 | 0.947 | |

The state-space fits converge but cost 3-8 times the deterministic fit at these sizes (the crossover is at T = 192, above). Objectives are not comparable (different models; the T = 128 state-space minimum is 11 lower with 3,484 more random effects). Fit to the full io-yft (T = 256) and the study's sigma_R 0.6 reference (B0 2.305e6, depletion 0.238, `s02b`) **not run** (memory; the bundled io-yft is also a different data set). On opaka the state-space B0 is 7% below the deterministic one at the same depletion.

## Simulation, refit, OSA (step 7; `07-simulate.R`, `output/sim-opaka.log`; m, opaka, one replicate)

* **Simulation with recursive process error** (purpose "full"): the state prior means and sds are reported by the state hook (`mu_ta`, `sd_ta`) and each row is drawn from its own row's mean given the row before (76 rows x 44 ages, sigma_N = 0.1, init sd 0.3): 2.1 s; observations are then simulated by `obj$simulate()` from the joint object (states as parameters). Two limits: RTMB's own random-effect simulation (`simref`) does not go through these hooks (the hook reads a subset of a `simref`, which fails), so the states are drawn by the model's own report, not by `obj$simulate()` on the Laplace object; and the drawn series had final depletion 0.893 (B0 8,103).
* **Refit of the simulated data**: converged (36 iterations, 61 s, max gradient 0.021): B0 5,315 against 8,103 (log B0 8.58 against 9.00), final depletion 0.800 against 0.893, sigma_N 0.121 against 0.100, correlation of log SSB with the simulated truth 0.984. One data set: no estimate of the sampling variability; a 35% low B0 from one replicate is not evidence about bias.
* **OSA** (RTMB `oneStepPredict`, `oneStepGaussian`, purpose "full", Laplace over 3,344 states): index 1, first 30 observations, 243 s (8 s per observation): residual mean -0.006, sd 0.77, Shapiro p 0.84. **Composition-fleet OSA not done** (the multinomial OSA path goes through opal's residual code, `opal_osa()`, which needs an opal object; not attempted in the time box).

## MCMC pilot (step 8; `08-mcmc.R`, `output/mcmc-opaka-sparse.*`; m)

opaka (75 steps, 3,353 parameters: 3,344 states + 9 fixed effects), SparseNUTS, `metric = "sparse"`, joint density (`laplace = FALSE`), the optimiser inside `sample_snuts()` (marginal mode; Q 95.6% sparse), 2 chains x 500 iterations (250 warm-up), 2 cores; bounds not allowed with the sparse metric (log_sigma_N unbounded). Total 361 s including the optimisation; joint gradient 3 ms; **mean leapfrog steps 92 (59 and 126 per chain), tree depth about 5.5**; step size 0.007 and 0.017; 9 divergent transitions in total (the sampler's own count after warm-up: 0); max R-hat 2.48 and minimum bulk ESS 2.5, both for `log_sigma_N` (it drifts to -4.8, about 0.008, the funnel of the issue 4 draft); median R-hat 1.12, median ESS 15. **Not converged**; a pilot of the cost only: about 0.28 s per iteration, mostly the leapfrog count. The diagonal metric was not run. No io-yft MCMC.

## What D must know to combine A with B and C

* A needs `fixed` (constant `pla`) for the row-local linear map, otherwise the plain product (slow and memory-hungry: a second tape per observation); is much smaller with the lean options on (joint tape 445,592 lines with `fixed`, `sel`, `zero_cells`, `dyn`, `lik` lean against 1,053,701 with `fixed` only, T = 256, m); works with `sel = batched`, `dyn = lean`, `dyn_skip0`, `zero_cells` (all used in every A run). `purpose = "full"`: the state hook adds `mu_ta`/`sd_ta` reports; the lean forms are off.
* **C**: any lean composition form must be row-local when `state = "random"` (a one-line branch is in `.opal_proto_comp()`; Dirichlet and DM forms need the same). C's `.opal_proto_multinom_lean()` is untouched.
* **B**: the catch module is read-only in A; every B form must read only the step's state and its inputs. B's Baranov solve with fixed iterations is compatible in principle (not run). The posfun penalty enters the Hessian structure as a function of one step's states; nothing else changed.
* **Hooks needed (K/D)**: SSB after the state (above); `lp_rec` and `lp_init_rec` still enter the objective with the fixed zero deviations (A cancels them inside the state hook, one weighted term each; a cleaner solution is skipping them when `state != deterministic`).
* `tmbad.sparse_hessian_compress = 0` for the state form (harness `set_compress()`); compression on was slower at T = 64 and saved only 25% of the memory.
* The memory limit is the practical bound: about 16 MB per composition observation in the sparse-Hessian build (e). A lighter observation form for the Hessian build (fewer tape lines per composition) is more valuable for state-space than for the deterministic engine; this is where C's work matters most.
* Unmeasured here: the unfished trajectory under state mode (BH at R0, no correction), the "year" hook's use of the predicted SSB, WCPO (weight compositions), `opal_obj()`/`opal_rtmb()` plumbing (only the harness path via `opal_proto_state_setup()`), stored-fit contract v7, the DESIGN §5.1 tension (state without a time dimension against the N history as the random effect: in this patch the states are the full N history as the random effect, and the walk reads only the previous row).
