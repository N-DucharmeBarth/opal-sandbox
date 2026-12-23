## 8b. State-space formulation: banded random-effect Hessian (P2 prototype; measured, with estimates marked)

Worker P2 (`orchestration/opal-engine-study/p2-state-space/`; scripts, logs and data in that folder). Question: does making log N_{a,t} a random effect with process error (N_t depends only on N_{t-1}) give a sparse random-effect (RE) Hessian and a Laplace cost roughly linear in the number of time steps T, where opal's current formulation (log R deviations random, N deterministic) is dense and k^2 (S, `s-scaling/results.md`)? Statuses: **measured** (a number from `output/`), **estimated** (extrapolated or reasoned, not run).

### Plain answer

* **Yes, in the prototype. The state-space RE Hessian is block-banded and every Laplace cost is linear in T (measured, T = 256-4000).** With compression off (`tmbad.sparse_hessian_compress = 0`), steady Hessian T^1.06 (95% interval 1.04-1.09), one outer iteration (fn + gr, ten reps per size) T^1.04 (1.01-1.08), inner solve T^1.13 (1.05-1.21), tape T^1.00, first Hessian (including the one-off taping of the sparse Hessian) T^1.07 (1.03-1.12), peak memory T^0.84 (0.74-0.94). At T = 4000 (k = 60,000 random effects) one outer iteration is 2.0 s and the peak memory 7.2 GB.
* **The same model in the current formulation is dense and k^2 (measured, T = 256-2000, k = 4T = 1024-8000).** Steady Hessian T^2.37 (2.16-2.58), first Hessian T^2.23 (2.09-2.37); with the fishing mortality removed from the random effects (k = T, directly comparable with S's k) steady Hessian T^2.03 (1.85-2.22), outer iteration T^1.75 (0.35-3.16; three sizes). This reproduces S's k^2 with a different, lighter model, so the exponent belongs to the formulation, not to opal's particular code.
* **Sparse path confirmed (measured).** `obj$env$spHess(random = TRUE)` is a `dsCMatrix` with 0.6% nonzeros at T = 256 (0.04% at T = 4000); TMB's Newton solver holds a supernodal Cholesky factor (`obj$env$L.created.by.newton`, class `dCHMsuper`, fill-reducing permutation) whose nonzeros grow as T^1.00 (115,160 at T = 256; 1,799,960 at T = 4000; 2.5 times the lower-triangle Hessian nonzeros at every size). In the current formulation the Hessian is a dense `dsCMatrix` and the factor is dense (nnz(L) = k^2 exactly).
* **The setting that matters is `tmbad.sparse_hessian_compress`, and its best value is the opposite of S's.** S ran with compression on (needed for a dense Hessian: off needs about k^2 memory, 5.8 GB at k = 512 and 1.7 GB at k = 256 for the current form, which would be about 23 GB at k = 1024, estimated). For a sparse Hessian compression on is harmful: the first Hessian at T = 2000 took 1,756 s on (a one-off cost growing as T^2.13) against 20 s off, and the steady Hessian 2.4-2.9 times longer, in return for half the memory (1.6 against 3.8 GB at T = 2000). **Compression should be off for a state-space opal and on for the dense one** (measured, below).
* **Two full Laplace fits converge, in seconds.** State-space, T = 256 (k = 3,840): 30 nlminb iterations, 3.2 s. T = 1000 (k = 15,000): 77 iterations, 30 s (T = 2000: 59 iterations, 45 s; T = 4000: 67 iterations, 104 s). The current formulation at T = 256 (k = 1024): 57 iterations, 741 s (230 times longer than the state-space fit at the same T). All converged (code 0, relative convergence). The ss fits at T >= 1000 recover the simulation truth within about 0.15 on the log scale; at T = 256 the second index's log q is off by 0.47 (few index points), the rest within 0.15.
* **Caveat that bounds the claim.** This is a purpose-built prototype with Baranov catch and a log-F random walk, not opal's Pope-type harvest-rate method, and its per-step tape is about 600 lines against 3,700 in io-yft (S: 948,691 / 256), with 12 ages against opal's io-yft 28. The exponents transfer; the absolute times do not. The change opal would need is listed in the last subsection.

### Prototype (not opal)

`scripts/model.R`, simulated data `scripts/00-simdata.R` (T = 4000 simulated once, seed 1; smaller T are its first T steps, so the data density per step is the same at every size).

* Quarterly steps, ages 0-11 (11 = plus group; **a smaller age range than io-yft, stated**), natural mortality 0.05 per step, three aggregated fleets with logistic selectivity (fixed effects), Beverton-Holt recruitment on SSB_{t-1} (steepness 0.75, fixed).
* State-space ("ss"): log N_{a,t} (12 T random effects) with process error: age 0 ~ N(log BH(SSB_{t-1}), sigma_R), survivors and plus group ~ N(log of the survivors, sigma_N); initial ages around the unfished equilibrium (sd 0.5). sigma_R and sigma_N estimated.
* Current formulation ("cur"): eps_t (T random effects, sigma_R) drive recruitment; N is deterministic (recursion over t, so the tape and the Hessian see all earlier steps).
* Fishing mortality: log F_{f,t} (3 fleets) a random walk (sd 0.1) in both formulations, **counted in k** (k = 15 T for ss, 4 T for cur). A second set removes it (F fixed at the simulated values, constants): k = 12 T (ss) and T (cur).
* Observations (identical code in both formulations): catch by fleet (lognormal, sd 0.05; Baranov), two indices (lognormal, q estimated, sd estimated), age compositions (multinomial, effective size 50) for fleets 1-2 in about 60% of steps and fleet 3 in 25% (366 compositions and 256 + about 64 index values at T = 256). Age rather than length compositions: no age-length key.
* 12 fixed effects (log R0, log sigma_R, log sigma_N, three selectivity a50 and slopes, two log q, log sigma_I).
* Simulation operating model: AR(1) log F around 0.05/0.04/0.03 per step, process error as in the ss model (sigma_R 0.5, sigma_N 0.1); SSB ranges 860-13,600 (mean exploitation moderate).

### Machine and method

4 cores, 15 GB, R 4.6.2, RTMB 2.0, TMB 1.9.25. One R process per run and **one run at a time** (load average 1.0-1.5 at every run's start; `output/table.csv`, `load_start`). Each run (`scripts/01-measure.R <ss|cur> T Frand compress reps`): build (`MakeADFun`), tape lines (`GetTape(obj)$print()`), first RE Hessian (`env$spHess(par, random = TRUE)`, including taping), steady Hessian (median of 1-3 reps at perturbed random effects), inner Newton from the truth and from the default start (log N at the equilibrium mean, F 0.04, eps 0; trace captured), then fn (inner solve at jittered fixed effects, previous mode as start) and gr (3 reps; 10 for the compression-off ss series), peak resident memory (`VmHWM`). Exponents: log-log least squares of cost on T, 95% interval of the slope (`scripts/02-analyse.R`, `output/exponents.csv`). Intervals on three-point fits (fn, gr, outer iteration of the dense series) are wide and say little alone. Total compute about 2.5 h.

### Cost table (measured; k includes log F; compression on for cur, off for ss unless marked)

| form | T | k | tape lines | first Hessian s | steady Hessian s | RE Hessian nonzeros (full) / density | nnz(L) | inner its (truth / default) | outer iteration s (fn+gr) | peak mem GB |
|---|---|---|---|---|---|---|---|---|---|---|
| ss | 256 | 3,840 | 151,763 | 2.2 | 0.011 | 88,200 / 0.0060 | 115,160 | 8 / 12 | 0.11 | 0.72 |
| ss | 500 | 7,500 | 295,747 | 4.4 | 0.022 | 0.18 M / 0.0031 | 224,960 | 8 / 12 | 0.23 | 1.15 |
| ss | 1000 | 15,000 | 591,143 | 9.7 | 0.046 | 0.36 M / 0.0015 | 449,960 | 9 / 12 | 0.49 | 1.98 |
| ss | 2000 | 30,000 | 1,190,566 | 20.3 | 0.099 | 0.72 M / 0.00077 | 899,960 | 9 / 13 | 0.97 | 3.76 |
| ss | 4000 | 60,000 | 2,386,787 | 40.5 | 0.202 | 1.44 M / 0.00038 | 1,799,960 | 9 / 13 | 1.99 | 7.23 |
| cur | 256 | 1,024 | 128,218 | 11.7 | 1.19 | 1.05 M / 1.000 | 1,048,576 | 10 / 12 | 15.9 | 0.56 |
| cur | 500 | 2,000 | 249,752 | 53.2 | 5.85 | 4.0 M / 1.000 | 4,000,000 | 12 / 13 | 93 | 1.27 |
| cur | 1000 | 4,000 | 499,162 | 262 | 33.5 | 16 M / 1.000 | 16,000,000 | 11 / 17 | 388 (2 reps) | 3.12 |
| cur | 2000 | 8,000 | 1,006,520 | 1,124 | 150 (1 rep) | 64 M / 1.000 | not run | not run | not run | 10.5 |
| ss, F fixed | 256 / 500 / 1000 | 3,072 / 6,000 / 12,000 | 146 k / 285 k / 570 k | 1.2 / 2.6 / 5.3 | 0.007 / 0.013 / 0.025 | density 0.0052 / 0.0027 / 0.0013 | 85,806 / 167,790 / 335,790 | 8 / 10 | 0.065 / 0.14 / 0.84 | 0.57 / 0.81 / 1.43 |
| cur, F fixed | 256 / 500 / 1000 | 256 / 500 / 1000 | 123 k / 239 k / 478 k | 2.1 / 8.2 / 36 | 0.13 / 0.51 / 2.1 | 1.000 | k^2 | 10 / 10-11 | 1.5 / 4.2 / 15.9 | 0.37 / 0.48 / 0.70 |

Notes. (1) The cur T = 2000 run stopped after the steady Hessian: the inner solve from the truth would have taken about 25 min (11 Newton steps of 150 s) and one outer step about 1 h, past the budget. (2) T = 4000 for cur was not run (estimated: first Hessian about 80 min, peak memory about 28 GB at the fitted T^1.41, over the 15 GB machine). (3) ss at T = 4000 with F random is the largest run; the next (T = 8000) would need about 13 GB (estimated at T^0.84, about 13 GB) and was not tried. (4) fn depends on how far the previous mode is from the new one (the cur T = 1000 fn was 129-140 s, gr 243-249 s), so single outer-iteration numbers are ±30%; the ss series with ten reps (median) is smoother. (5) The ss T = 256-1000 timings with compression on are in `output/table.csv`; its T = 2000 outer iteration (2.3 s) is below T = 1000's (3.6 s) because of rep-to-rep noise at three reps (fn 0.8 to 1.6 s).

### Exponents (time ~ a T^b; measured; 95% interval)

| cost | ss, compress off (F random; T 256-4000, 5 sizes) | ss, compress on (T 256-2000) | cur, compress on, F random (T 256-2000; outer: 256-1000) | cur, F fixed (k = T; T 256-1000) |
|---|---|---|---|---|
| tape lines | 1.00 (1.00-1.01) | 1.00 (0.99-1.01) | 1.00 (0.99-1.01) | 1.00 (0.99-1.01) |
| first Hessian | 1.07 (1.03-1.12) | 2.13 (1.93-2.33) | 2.23 (2.09-2.37) | 2.09 (1.68-2.50) |
| steady Hessian | 1.06 (1.04-1.09) | 0.97 (0.93-1.01) | 2.37 (2.16-2.58) | 2.03 (1.85-2.22) |
| inner solve from truth | 1.13 (1.05-1.21) | 1.06 (0.99-1.14) | 2.26 (1.21-3.31) | 2.02 (1.90-2.14) |
| fn | 1.04 (1.01-1.08) | 0.98 (-1.74-3.71) | 2.33 (wide, 3 pts) | 1.96 (1.77-2.15) |
| gradient | 1.05 (1.02-1.09) | 1.13 (-0.46-2.73) | 2.89 (wide, 3 pts) | 2.00 (1.68-2.32) |
| outer iteration | **1.04 (1.01-1.08)** | 1.07 (-0.75-2.90) | **2.35 (0.19-4.50)** | 1.75 (0.35-3.16) |
| peak memory | 0.84 (0.74-0.94) | 0.71 (0.48-0.93) | 1.41 (1.04-1.78) | 0.47 (-0.09-1.04) |
| nnz of RE Hessian / of L | 1.00 / 1.00 | 1.00 / 1.00 | 2.00 / 2.00 | 2.00 / 2.00 |

The k = 4T cur exponent for the steady Hessian (2.37) is above 2 because k grows with T and the tape per random effect is not constant (random effects add 3 F per step to the 1 eps); with k = T it is 2.03, as in S (1.99). In the ss series k = 15 T and every quantity is proportional to T, so the exponent against k is the same.

### Sparsity (figure `output/sparsity-T256.png`; `output/sparsity-T256.csv`)

Ordered by time step, the state-space RE Hessian at T = 256 is block-banded: a 15 x 15 block (12 ages + 3 F) per step on the diagonal, and coupling only to the next step (**maximum time distance between coupled random effects: 1 step**, measured), 88,200 nonzeros of 14.7 M (0.60%). In the file's natural order (all F, then log N column-major) the bandwidth looks large (3,077), which is only the ordering; with F fixed it is 13 (12 ages + 1: bandwidth measured 13 at every T) and nnz(L) = 28 T. The current formulation is 100% dense (1,048,576 of 1,048,576), with the maximum time distance 255 steps (every earlier deviation affects every later N).

### TMB settings (measured; T = 256-2000 sparse, T = 64-128 dense)

* `tmbad.sparse_hessian_compress`: **sparse case, off is far better** (first Hessian 2.2 / 4.4 / 9.7 / 20.3 s at T = 256 / 500 / 1000 / 2000, on: 21 / 100 / 385 / 1,756 s; steady 0.011-0.099 s, on: 0.032-0.24 s; outer iteration 0.11-0.97 s, on: 0.30-3.6 s, noisy), memory about 1.9-2.3 times higher with off (0.72 against 0.38 GB at T = 256; 3.76 against 1.6 at T = 2000). **Dense case, on is needed** for memory: current form T = 128 (k = 512): off 5.8 GB, steady 0.17 s, first Hessian 31 s; on 0.35 GB, 0.33 s, 3.1 s; T = 64: 1.67 GB against 0.29 GB; off needs about k^2 memory (estimated 23 GB at k = 1024, not run). So on is a memory trade of a factor of 2 in time for a dense Hessian, and a pure loss for a sparse one.
* The first-Hessian cost is **a one-off tape build**, paid once per R session per model object; with compression on it grows as T^2.1-2.2 for both formulations, so at T = 2000 it is 29 min, which would dominate an io-yft-size state-space fit if compression were left on.
* Not varied: `tmbad.atomic_sparse_log_determinant` (default 1; the Laplace determinant uses the sparse Cholesky atomic), `optimize.instantly`, `tape.parallel`/`nthreads`. The sparse path needed no other setting.
* Inner Newton iterations do not grow with T (8-9 from the truth, 12-13 from the default start for ss; 10-12 and 12-17 for cur).

### Fits (measured; `scripts/03-fit.R`, `output/fit-*.rds`, `logs/fit-*.log`)

Start: fixed effects away from the truth (log R0 = log 500, sigma_R 0.8, sigma_N 0.3, a50 3/5/4, q 5e-4, sigma_I 0.4); random effects at the equilibrium (ss) or 0 (cur); nlminb with the Laplace gradient, `iter.max` 300, cap 45 min each.

| model | T | k | nlminb iterations (fn / gr evals) | time | convergence | max abs gradient | log R0 (true 6.91) | log sigma_R (true -0.69) |
|---|---|---|---|---|---|---|---|---|
| ss | 256 | 3,840 | 30 (44 / 30) | 3.2 s | 0, relative (4) | 0.008 | 6.82 | -0.77 |
| ss | 1000 | 15,000 | 77 (98 / 78) | 30 s | 0, relative (4) | 0.074 | 6.93 | -0.76 |
| ss | 2000 | 30,000 | 59 (69 / 60) | 45 s | 0 | 0.063 | 6.93 | -0.75 |
| ss | 4000 | 60,000 | 67 (82 / 68) | 104 s | 0 | 0.199 | 6.89 | -0.72 |
| cur | 256 | 1,024 | 57 (69 / 58) | 741 s | 0, relative (4) | 0.008 | 6.97 | -0.65 |

The other ss estimates at T >= 1000 are within 0.15 of the truth (a50 4.0/6.0/3.0, slopes 1.0/1.2/0.8, log q -6.9/-7.1, log sigma_I -1.6, log sigma_N -2.23 against -2.30), as is log sigma_R (-0.72 to -0.76 against -0.69). The objective values of ss and cur are not comparable (different models). The cur fit's `log_sigN` moves freely because the parameter is not used by that form. One fit per size, one seed: no estimate of sampling variability. No sdreport (not asked).

### What opal would need to change (assessment from upstream `dev` b69f483b code; estimated, not implemented)

The prototype is not opal; these points come from reading `R/dynamics.R`, `R/recruitment.R`, `R/model.R`, `R/likelihoods.R`, `R/opal-residuals.R`, `R/opal-mcmc.R`.

1. **Catch equation and the harvest cap (#351).** opal does not use Baranov: `do_dynamics()` treats catch as known and solves each fishery's harvest rate from it (catch over vulnerable biomass or numbers plus 1e-6; `get_harvest_rate()` is the same rule), then caps 1 - sum F with `posfun` (penalty added to `lp_penalty`). That rule survives in a state-space model: with N_{y,s,.} a random state, the harvest rate is a function of the current state and the catch data, and the transition N_{t+1} | N_t is still Markov (so the banded structure should hold; **not measured**, my prototype used estimated F and Baranov). The `posfun` is then a penalty on a function of a random effect; when a trial state makes 1 - sum F small the penalty is steep in the states, so the inner optimiser needs the same care as the #351 discussion on the dense form. This is the largest modelling risk and should be prototyped (Pope, known catch, state-space) before committing; I did not do so.
2. **Observation models by event.** `get_cpue_like()` already looks up `number_ysa[y, s, ]` by time step per observation row, so it needs no change. The composition likelihoods take `catch_pred_fya` (catch at age summed over the seasons of a year), a function of the states of that year's steps: the coupling stays inside a year (a few steps), which keeps the band narrow. The forward loop over years and seasons in `do_dynamics()` stays as the place where predicted catch and harvest rates are computed, but the states are read from the random array instead of recursed.
3. **Bias adjustment.** With N random, the recursive meaning of `bias_adj_y` (the factor on -sigma_r^2/2 inside `get_recruitment()`) becomes a correction on the mean of the age-0 transition density (log mean = log BH - b sigma_R^2/2). The role is the same, but the estimation-mode issues A measured (by-mode bias, issue drafts 2 and 6) would have to be re-measured: the correction no longer shifts a deterministic recursion but the prior mean of a state, and sigma_R and sigma_N interact (both are process variances). Derived `rdev` (log N_0 - log BH) would be a report.
4. **Initial conditions.** `get_initial_numbers()` (equilibrium with optional initial F and `init_rdev_a` deviations) becomes the prior mean of the first state; `init_rdev_a` is replaced by the first-state random effects with an initial sd. No new function needed beyond reusing its output as a mean.
5. **Selectivity, growth, weights, M.** Computed outside the dynamics loop and passed as arguments (`sel_fya`, `weight_fya`, `M_a`, `spawning_potential_a`, age-length `pla`); unchanged.
6. **OSA residuals and simulation.** `opal_osa()` uses RTMB `oneStepPredict` with the random effects integrated; with a sparse Hessian each one-step refit becomes cheap (not measured). Simulation from the model needs process errors drawn recursively (RTMB's `%~%` simulation works for a Markov chain only if the prior is written as a time loop, not a vectorised statement, because the mean of step t+1 depends on the simulated step t). Projections start from the last state; the existing projection code probably needs only the final state.
7. **MCMC.** Joint sampling (SparseNUTS via `opal_mcmc()`, `laplace = FALSE` default) would face about 28 states x T parameters instead of T deviations (estimated k about 7,200 for io-yft at 28 ages, against 256 now). SparseNUTS exploits a sparse metric, which is what the banded posterior offers; the funnel in sigma_R and sigma_N probably needs a non-centred parametrisation or fixed sigma (issue 4). Not measured here (no MCMC run).
8. **Config and contract.** The random-effect block changes from `rdev_y` (one per step) to a state array (age x step), plus a sigma_N parameter, `init_sd`, and new bounds and phases (`config-parameters.R` row "recruitment_deviation", `opal-phases.R`, the bounds in `parameters.R`); stored fits (`opal_read()`) change layout, so a contract bump (v7) and a refit message like the v5 -> v6 one. Whether this is compatible with the DESIGN.md invariants (§2, 6, 7) I did not check against the merged document.

**Effort (estimate, with reasons; not from a measurement):** a first working state-space `opal_model()` behind an option (random-state array, transition prior, reuse of the existing observation likelihoods): about 300-500 lines of R changed or added (`dynamics.R` about 150-250, `recruitment.R` about 50, `model.R` about 100, parameter/config/phase/random-effect plumbing in `parameters.R`, `config-parameters.R`, `opal-phases.R` and `opal-fit.R` about 150-200), plus tests (a Markov-structure and sparsity test, a recovery test on simulated data, an equivalence test against the current form in the limit of small process error: about 300-500 lines). The cheapest honest first step is a Pope-type known-catch prototype as in 1; the full change (OSA and simulation with process error, MCMC settings, config/contract bump, vignette and a refit of the stored fits) is a multi-PR milestone of the size of one of the engine milestones (several weeks for one developer; the contract bump alone touches every stored fit and case study). Reasons for the uncertainty: the Pope/posfun behaviour with random states (item 1) is unmeasured, and opal's io-yft state is 28 ages (against 12 here), so the Cholesky blocks are about 5 times larger per step (linear in T, but a larger constant, estimated).

### Caveats

* Prototype, not opal (Baranov with log-F random walk against opal's known-catch harvest rate; 12 ages against 28; age against length compositions; 12 fixed effects against 54; about 0.6 k against 3.7 k tape lines per step). The exponents come from the structure of the dependency graph and should transfer; the constants do not (estimated: a state-space opal would cost more per step than this prototype by about the tape ratio of 6 and the block-size ratio, still linear in T).
* One simulated data set and one seed; one run at a time on the 4-core machine, so the timings are not under the load that hit S (load 1.0-1.5), which is a difference from S's 1.7-4.6.
* The first Hessian of the compress-on runs is dominated by tape construction; steady-state costs are what a fit pays per iteration.
* The dense series stops at T = 2000 (the inner solve and outer steps were not run at 2000) and the ss series at T = 4000; larger T are not measured.
* The current-formulation exponents in the F-random case mix two effects (k = 4 T and k^2 scaling); the F-fixed series (k = T) is the like-for-like comparison with S.
