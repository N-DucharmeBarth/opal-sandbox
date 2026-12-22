## P4: WCPO bigeye NUTS pilot (opal b69f483b + dm-zero-cell.patch, 4 cores, 2 h cap)

**Outcome: no draws.** The 2-chain run (200 warm-up + 200 draws, dense metric from the penalised Hessian, adapt_delta 0.9, no bounds, sigma_R fixed 0.6, rdev_y sampled) was stopped by me at the cap with both chains at warm-up iteration 150/400 after ~106 min (load average ~3). So there is no R-hat, ESS, divergence, bounds or #351-region result, and the wide-prior rerun was not done.

Measured:
- Penalised fit (SC22 bounds): objective 4087.164083, 294 active parameters (268 rdev_y, log_B0 1, log_cpue_q 4, par_sel 21), 96 s (load ~0.5-0.9).
- One joint gradient: median 0.023 s of 20 (range 0.020-0.027, load 0.85); a function call is negligible. Inside a running chain the gradient took 0.042 s (2 chains + load ~3).
- Dense Hessian: 17.3 s, positive definite, eigenvalues 7.4e-4 .. 3.9e4 (condition 5.3e7). Tape: 2,863,869 lines. RSS peak ~1.3 GB (build 21 s).
- Pace of NUTS (measured, wall): ~10-30 s per warm-up iteration early on (50 iterations in ~25 min; 150 in ~106 min). That is roughly 250-700 gradient evaluations per iteration at 0.042 s, i.e. deep trees, in warm-up. Post-warm-up cost per draw and leapfrog steps per draw were not measured.
- A 1-chain probe with 30 warm-up + 10 draws (too short to adapt): 382 s, all 10 draws divergent, step 0.0039, mean 41 leapfrog (not representative).

Priors (listing from the model): sampled without a proper prior: log_B0 (1), log_cpue_q (4), par_sel (21); `priors` in the data is empty. rdev_y has the N(0, 0.6) prior; sigma_R is fixed at 0.6 as in opal_baseline_map. Whether draws escape was not observed.

Viability (estimate): at ~0.04 s per gradient and a few hundred leapfrogs per iteration, 400 iterations per chain costs well over 2 h on this container; adaptation did not get fast within 150 iterations. As configured, a pilot of this size is not feasible in 2 h; a cheaper pilot needs a better-adapted start (e.g. fewer deviations via the Laplace route, or a longer budget). Scripts: `scripts/12-14`; `15-analyse.R` is written but unrun.
