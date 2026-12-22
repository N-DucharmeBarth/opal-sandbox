# io-yft random effects and MCMC on the current engine: results (issue #340 Part A prototype)

Measured 2026-12-18 on opal upstream dev 361e3e9 (DESCRIPTION 0.2.0), R 4.6.2, RTMB 2.0, TMB 1.9.25 (the version `renv.lock` pins; the improved sparse-Hessian compression is in 1.9.18 or later, so it is available), SparseNUTS 1.0.2. Machine: Intel Xeon 2.3 GHz, 4 cores, 15 GB (`output/machine.txt`). Up to four R jobs ran at once on the 4 cores, so wall times carry contention of perhaps 10-40% (stated where it matters). Engine code was not changed anywhere; the only non-default setting is one TMB option (below). Nothing was pushed to opal.

Model: the opal 1a "first model from the defaults" of the io-yft article (`io_yft_obs`, `dt = 0.25`, `catch_method = "harvest_rate"`, `biology()` as in the article, Dirichlet-multinomial compositions, default priors): 256 steps, 31 ages, 16 fisheries + 1 index, 308 estimated parameters, of which 256 are recruitment deviations (`rdev_y`; the last, `rdev_y[256]`, sits at its prior mean in the MLE: no information) and 52 are not. Built by `scripts/00-setup.R` (`cfg1`). This is not the bundled C2 fit (319 parameters, multinomial) that the derived-uncertainty prototype used; it is the documented 1a route. Random effects are reachable from 1a (`random = TRUE` on the `recruitment_deviation` rows, `estimate = TRUE` on `sigma_r`), so no legacy path was needed.

## Summary

1. **The fixed-effect fit works** (95 s from the default start, `opal_fit(newton_steps = 5L)`: objective 12396.87, max gradient 1.5e-10, Hessian positive definite).
2. **The random-effect build fails on this model as shipped: out of memory.** `MakeADFun(random = rdev_y)` dies with `std::bad_alloc` in `MakeADHessObject2` at a 14 GB cap (and was OOM-killed at 12.8 GB twice). The random-effect Hessian is **dense** (256 x 256, 99.6% of the lower triangle non-zero), so TMBad's sparse Hessian tape is large. **One TMB option, `TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")`, fixes it**: peak memory 1.4 GB, same objective, gradient and Hessian (identity check below). opal sets no such option today.
3. **The Laplace fit is slow, not broken, once built**: one inner Newton iteration costs about 4 s (a dense 256-column Hessian), one objective call 16-36 s and one gradient 29 s (against 7.5 ms and 20 ms for the fixed-effect model). `opal_fit` from the default start ran 3.8 h and then **failed** (non-finite objective at `opt$par`, an inner-optimisation failure). Started from the fixed-effect optimum, `nlminb` converged in 133 iterations, 79 min (180 objective and 134 gradient calls). So the default route to a Laplace fit of this model is not usable today; a warm start works.
4. **sigma_R**: estimated 0.456 (Laplace; log-scale SE 0.081), against the fixed 0.6 of fit 1. MCMC marginal of the same model: mean 0.467, median 0.461, sd 0.042. The Laplace estimate and the MCMC marginal agree.
5. **NUTS with a dense metric from the Hessian converges** on both models (3 x 1000 and 4 x 1000 draws after 500 warm-up), in 48 and 63 min wall time with 3-4 chains on 4 cores sharing the machine. R-hat at most 1.48 (fixed) and 1.09 (RE), driven by a handful of selectivity parameters (`par_sel[14]`, `[15]`, `[31]`); everything else has R-hat < 1.01 and bulk ESS in the hundreds to thousands. 157 of 3000 (fixed) and 80 of 4000 (RE) transitions diverged, concentrated near those selectivity parameters, not near `sigma_R` (no funnel seen: `log_sigma_r` R-hat 1.002, bulk ESS 954).
6. **The MLE is not the posterior mean here**: terminal depletion 0.229 (MLE, fixed) against 0.255 (NUTS, fixed) and 0.244 against 0.261 (Laplace against NUTS, RE); B0 2.46e6 against 2.29e6; MSY (fleet weights = catch share of the last 40 steps) 99.3k against 91.3k. Both models' NUTS posteriors give about the same MSY (91.3k, 89.1k) and terminal B/B_MSY (0.88, 0.90).
7. **Where the time goes** (Bottlenecks): the model tape (1.02 million operations; 47% of it is the length-composition likelihood) is cheap to evaluate (20 ms gradient). The cost is multiplied by 256 for the Laplace Hessian, and the **R-side taping costs 16-20 s per build, 57% of it in element-wise `[<-` on large AD arrays**.

## Task 1 and 2: three fits compared

Table sources: fixed: `scripts/01a-fit-fixed.R`, `01b-summarise-fixed.R` -> `output/01-summary-fixed.rds`; RE: `02b-re-warm.R` (fit), `02d-summarise-random.R` -> `output/02-summary-random.rds`; NUTS: `03a-mcmc.R`, `03d-mcmc-re.R`, `03b-analyse-mcmc.R` -> `output/03-mcmc-*-analysis.rds`. Units: B0 and MSY in the model's biomass units (tonnes, as in `io_yft_obs`), R0 in numbers, depletion = static spawning biomass in the terminal step / unfished, deviations on the log scale. "MSY" is `opal_msy()`'s algorithm (copy in `scripts/common.R`, `msy_at()`), fleet weights = share of the last 40 time steps' catch, reference step = last, `u_max = 1`, grid 201. SEs of the two point fits are delta-method (`sdreport`); for NUTS the SD of the draws. NUTS columns: B0 and depletion over all draws (3000 and 4000); everything else over a random 300 draws (R seed 7, `set.seed(7)` in `03b-analyse-mcmc.R`).

| quantity | fit 1: fixed (MLE) | fit 2: RE (Laplace) | NUTS, fixed-sigma model (mean ± sd) | NUTS, RE model (mean ± sd) |
| --- | --- | --- | --- | --- |
| objective | 12396.87 (joint, penalised) | 12429.26 (Laplace marginal; not comparable) | | |
| B0 | 2.460e6 ± 1.42e5 (log SE 0.058) | 2.261e6 ± 1.07e5 (log SE 0.047) | 2.290e6 ± 1.34e5 | 2.249e6 ± 1.08e5 |
| R0 | 24130 | 22176 | 22444 ± 1346 | 21953 ± 1103 |
| sigma_R | 0.6 (fixed) | 0.456 (log SE 0.081) | 0.6 (fixed) | 0.467 ± 0.042 |
| terminal depletion | 0.229 ± 0.025 | 0.244 ± 0.025 | 0.255 ± 0.027 | 0.261 ± 0.026 |
| rdev, step 1 | -0.074 (SE 0.57) | -0.048 (SE 0.44) | -0.112 ± 0.62 | -0.036 ± 0.43 |
| rdev, step 64 | -0.275 (SE 0.45) | -0.215 (SE 0.37) | -0.309 ± 0.48 | -0.214 ± 0.36 |
| rdev, step 128 | -0.390 (SE 0.42) | -0.264 (SE 0.34) | -0.423 ± 0.42 | -0.239 ± 0.34 |
| rdev, step 192 | 0.370 (SE 0.27) | 0.332 (SE 0.26) | 0.435 ± 0.30 | 0.330 ± 0.26 |
| rdev, step 256 (last; no information) | 0 (prior mean; SE = prior 0.6) | 0 (SE 0.456) | | -0.037 ± 0.46 |
| mean of the 256 deviations | 0.010 | 0.030 | 0.006 ± 0.036 | 0.009 ± 0.027 |
| MSY | 99283 | 91258 | 91275 ± 5632 | 89105 ± 4565 |
| B_MSY | 7.13e5 | 6.55e5 | 6.67e5 ± 3.98e4 | 6.53e5 ± 3.28e4 |
| U_MSY | 0.1113 | 0.1113 | 0.1103 ± 0.0025 | 0.1094 ± 0.0015 |
| terminal B / B_MSY | 0.789 | 0.840 | 0.875 ± 0.092 | 0.897 ± 0.091 |
| wall time of the fit | 95 s (default start) | 79 min (`nlminb`, warm start from fit 1); `opal_fit` default start: 3.8 h then failed | 48 min, 3 chains in parallel (500 warm-up + 1000 draws) | 63 min, 4 chains in parallel (same) |
| inner/outer evaluations | n/a | 180 objective, 134 gradient calls, 133 `nlminb` iterations | 337k gradient evaluations in total (116k, 109k, 111k per chain, including warm-up) | 513k in total (186k, 115k, 107k, 105k) |

Figure: `output/fig/fig1-recruitment-depletion.png` (deviations with 90% bands, terminal depletion intervals). The MSY quantities of the two point fits have no SE in the table: `opal_msy()` is a grid search outside the tape and was not put in the model (the derived-uncertainty prototype does that; its solver is not used here), so their uncertainty is the NUTS spread only. The depletion SE of fit 1 is from `sdreport` (reported series `static_depletion_y`).

Things not to over-read: the NUTS SDs of the RE model are smaller than those of the fixed-sigma model because sigma_R is smaller than 0.6, i.e. the data support a tighter recruitment distribution; the models differ in the prior on the deviations, not just in method. Fit 1's `rdev_y[256]` and the "n=256" quantities include a deviation with no data; the MSY block uses the equilibrium without deviations (`opal_msy()`'s definition).

### Laplace diagnostics (task 2)

* Inner optimisation: no failed inner solves during the warm-started fit (no non-finite objective was seen in the trace; the fit did not log inner failures, so this is "none observed"). The inner Newton takes 8 iterations from the start values and 4 per call thereafter (trace of `silent = FALSE`, `scripts/05b-re-eval.R`); inner max gradient 2.8e-13 at the last inner iteration of a call, and at the optimum the outer max gradient is 0.0087 (`sdreport`'s `gradient.fixed`) with a positive definite outer Hessian. From the default start, `opal_fit` failed after 3.8 h with "`obj` returned a non-finite objective at `opt$par` ... the inner optimisation failed there" (`output/02-fit-random-error.rds`); I did not find which iterate triggered it (the run logs nothing).
* Check of the Laplace approximation: **no `checkConsistency()` run.** Each Laplace fit takes 79 min even warm (one simulate-and-refit is already longer than the 1 h budget for the whole check), and the model has no `simulate` path for the deviations. What I did instead is the comparison with the MCMC marginal of the same model (below). Reduced version not run: a `checkConsistency` on a 40-deviation subset would be feasible (n_random = 40: gradient 0.65 s, `output/05d-compress-identity.rds`), but it needs the model to simulate the observations and the other 216 deviations, which it does not.
* Laplace against the MCMC marginal (same model, joint NUTS): sigma_R 0.456 (log SE 0.081) against posterior mean 0.467, median 0.461, sd 0.042 (log-scale posterior mean -0.761, sd 0.084; Laplace -0.785, SE 0.081): the mode is 0.3 posterior SD below the mean, as expected for a skewed log-scale posterior. B0: Laplace 2.261e6 (log SE 0.047) against 2.249e6 ± 1.08e5. Terminal depletion: 0.244 (SE 0.025) against 0.261 ± 0.026 (Laplace mode 0.7 SE below the posterior mean). The Laplace marginal is close to the MCMC marginal for sigma_R and B0, and the difference in depletion is mode against mean, not a Laplace failure that I can attribute from these numbers.

## Task 3: NUTS

Scripts: `03a-mcmc.R` (fixed-sigma model: joint density, 308 parameters), `03d-mcmc-re.R` (RE model sampled jointly: 309 parameters with `log_sigma_r` free and the 256 deviations as parameters), `03b-analyse-mcmc.R`, `03c-stan-metric.R`. Sampler: `SparseNUTS::sample_snuts`, `metric = "dense"`, `Qinv` = inverse Hessian at the optimum (fixed model: the `SparseNUTS` default from its own optimisation + `sdreport`, 30 s; RE model: `obj$he()` of the joint density at the Laplace optimum plus the conditional modes, 7 s, positive definite with eigenvalues 0.34 to 8.0e4), `init = "last.par.best"`, seed 20261218, `adapt_delta` and `max_treedepth` at SparseNUTS's defaults (max_treedepth 10). Draws post-warm-up: 1000 per chain. Draws (12 MB and 15 MB compressed) are committed in `output/`.

| | fixed-sigma model | RE model |
| --- | --- | --- |
| chains x (warm-up + draws) | 3 x (500 + 1000) | 4 x (500 + 1000) |
| wall time (whole call; per chain, warm-up + sampling) | 2867 s; 2800, 2687, 2727 s (1248+1552, 1137+1551, 1242+1485) | 3799 s; 3761, 2741, 2621, 2470 s |
| step size (chains) | 0.055, 0.063, 0.062 | 0.047, 0.058, 0.071, 0.060 |
| mean tree depth / mean leapfrog steps | 5.97, 5.95, 5.81 / 63.9, 62.2, 59.8 | 6.91, 5.98, 5.95, 5.99 / 126.7, 63.9, 62.6, 62.9 |
| transitions at max tree depth (10) | 0 | 0 |
| divergences (post warm-up, per chain) | 23, 31, 103 (157 of 3000) | 24, 17, 30, 9 (80 of 4000) |
| R-hat: max / parameters above 1.01 | 1.476 / 6 | 1.092 / 5 |
| bulk ESS: min / median | 6.0 / 1874 | 31 / 2980 |
| tail ESS min | 16 | 51 |
| parameters with bulk ESS < 400 | 5 (`par_sel[14]`, `[31]`, `[15]`, `[22]`, `[5]`) | 5 (`par_sel[15]`, `[14]`, `[22]`, `[5]`, `[21]`) |
| pairs with posterior correlation above 0.9 | 1 (`par_sel[17]`-`par_sel[34]`, 0.920) | 1 (same pair, 0.920) |
| quantities computed from | all 3000 draws for B0 and depletion; 300 random draws for MSY etc. (`opal_msy`'s algorithm, 0.76 s per draw on one core) | all 4000 draws; 300 for MSY etc. |

Interpretation. Convergence is good except for a few selectivity parameters (`par_sel[14]`, `[15]`, `[31]`, `[5]`, `[22]`) that mix slowly; quantities that matter (B0, depletion, recruitment, sigma_R, MSY) are well sampled. The first chain of the RE run took twice as many leapfrog steps (126.7 against about 63), which is where the wall time goes (3761 s against about 2600 s for the others); I did not find why. Mean tree depth of 6 (about 63 gradient evaluations per draw) with the dense metric is the same for both models. The posterior correlation structure, 308 parameters with one pair above 0.9, is mild: the difficulty of the default metric (below) is scale, not correlation. Where the divergences are: standardised means of the divergent draws are largest for `par_sel[14]` (1.27 SD), `par_sel[31]` (1.04) in the fixed model and `par_sel[27]` (0.56), `par_sel[29]` (0.46) in the RE model (`03b-fixed.log`, `03b-random.log`): selectivity parameters near a flat or bounded region, not `sigma_R` and not the deviations. Traces: `output/fig/fig3-trace-slow-parameters.png` (fixed model), `fig4-trace-sigma-r.png` (RE model).

**Default metric (opal's, `metric = "stan"`, diagonal)**, fixed-sigma model, 2 chains x (150 + 150), `timeout 1800` (`03c-stan-metric.R`, `output/03c.log`): after 30 min chain 1 was at iteration 90 of 300 and chain 2 at iteration 110, both still in warm-up. No draws. This agrees with the earlier prototype (not finished at 2 x 150 in 25 min). The dense metric run above does 1500 iterations per chain in 45-47 min, that is 25-30 iterations per minute against about 4 per minute for the stan metric in warm-up, and the stan metric's first 150 iterations are not yet adapted.

## Task 4: default MCMC settings (recommendation)

* **When a fit exists with a positive definite Hessian, use a dense metric from it** (`metric = "dense"`, `Qinv` from the stored Hessian, `skip_optimization = TRUE`) for models up to a few hundred parameters. Here: 308 parameters, 4 chains x (500 warm-up + 1000 draws) in 48-63 min on shared cores; with the earlier prototype's 2 x (250 + 500) it was 200 s, so the time scales with draws and chains, not with the metric. A shorter warm-up (250 instead of 500) is likely enough with a dense metric (SparseNUTS says 150), not tested here.
* **Without a Hessian (no fit or not positive definite): do not use the stan diagonal metric at this size as a default.** It had not left warm-up after 30 min. Run a fit first (`opal_fit`), or fall back to `metric = "diag"` from the fit's Hessian diagonal (not tested), and warn that the unadapted stan metric can take hours.
* **For models with random effects**, sample the joint density (`laplace = FALSE`, the default of `opal_mcmc` today) from a Laplace optimum (warm start; see "Bottlenecks" for how to get one) with a dense metric from the joint Hessian (`obj$he()` of the model without `random`, at the fixed optimum and conditional modes, 7 s). Sparse metrics (`metric = "sparse"`) need the joint precision from `sdreport(getJointPrecision = TRUE)`, which on this model was NULL after a successful `sdreport` (see Bottlenecks) and costs the same as one outer Hessian (about 50 min); I did not get `"sparse"` to run.
* Settings: `adapt_delta` raised to 0.9 would reduce the divergences (157 and 80 of 3000 and 4000 here; not tested).
* Documented default for the article/cache: 4 chains x (500 + 1000), dense metric, about 1 h for this model.

## Bottlenecks (task 5)

Everything here is measured unless marked estimated; scripts and outputs as named. Times have the contention noted at the top.

### a. Evaluation cost, tape size, evaluations per fit and per draw

| item | fixed-effect model | RE model (compress = 1) |
| --- | --- | --- |
| tape (RTMB `GetTape(obj)$print()` lines, last variable index 1021464) | about 1.02 million operations | same tape plus the Hessian tape for 256 random effects (built on first use) |
| `MakeADFun` (R-side taping) | 16-21 s (median over 4 variants and 3 runs) | 18-19 s |
| objective, median of 20 / one call | 7.5 ms | 16-36 s (4-8 inner Newton steps) |
| gradient, median of 20 / one call | 19.5 ms (6-20 ms depending on the likelihood parts) | 29 s (4 inner steps then the outer derivative) |
| first `spHess` (random-effect Hessian) | n/a | 38.7 s; peak memory 1.4 GB |
| gradient evaluations per fit | fit 1: not counted (95 s) | 134 gradient, 180 objective (`nlminb`, warm start) |
| gradient evaluations per NUTS draw | 62-64 (tree depth about 6) | 63 (126 in the slow chain) |
| peak memory of the build | 0.8 GB | 1.4 GB with compress; >= 14 GB (failed) without |

Sources: `scripts/05a-cost.R` (fixed, `output/05a-cost-fixed-c1.rds`; the RE case of this script was stopped after about 15 min because it timed 20 objective calls at 16-36 s each and replaced by the single-call `05b-re-eval.R`, `output/05b-re-eval.rds`), `05c-components.R` (`output/05c-components.rds`).

### b. RE fit: inner solves, Hessian sparsity, memory

* **Sparsity.** `obj$env$spHess(random = TRUE)`, n = 256, non-zeros 32641 of the 32896 lower-triangle entries: **99.2% dense** (`nnz/n^2` = 0.498 as stored, i.e. one triangle; I measured only at the starting values, not at the optimum; the dense structure is a property of the model: every deviation feeds forward into biomass and so into every later observation). RTMB reports the Hessian as sparse (`dgCMatrix`) but there is nothing to exploit.
* **Where the time and memory go (verdict).** Neither the dynamics tape nor the Hessian tape alone: the dynamics tape is small (20 ms gradient), and the **cost is the dense random-effect Hessian, which costs about n_random x the gradient**: 256 x 20 ms = 5 s, measured at about 4 s per inner iteration (fn at a warm start: 16.3 s for 4 inner iterations). The **memory** blow-up is the Hessian tape (bad_alloc inside `MakeADHessObject2`, after the 19-44 s build of the ordinary tape had finished and used 0.85 GB): Hessian-tape bound.
* **Memory with and without compression** (peak resident, `/proc/self/status` VmHWM, `scripts/05b-re-eval.R`, `05d-compress-identity.R`, the first-attempt logs): without `tmbad.sparse_hessian_compress`, three attempts all died: OOM-killed at 12.8 GB (kernel log), at about 12.3 GB RSS while polling, and `std::bad_alloc` at an `ulimit -v` of 14 GB (build reached 44 s). With compress = 1: 0.85 GB after the build, 1.4 GB after the first `spHess`, 1.47 GB steady during the fit (`ps`). `output/fig/fig2-memory-re-build.png` (the without-compress bar is a lower bound: it did not finish).
* **Identity check of the option** (`scripts/05d-compress-identity.R`; only the last 40 deviations random, the other 216 fixed at the fit-1 values, so that both settings can be built; `output/05d-compress-identity.rds`): objective difference 0 (absolute and relative), random-effect Hessian difference 0 (maximum absolute and relative), gradient difference 1.4e-12 absolute (8.5e-15 relative to the largest gradient element). Cost at n = 40 (4-core machine with three other jobs running): first `spHess` 27.6 s (compress 0) against 4.6 s (compress 1), build 26 s against 31 s, objective 0.39 s against 0.65 s, gradient 0.65 s against 2.2 s (median of 5; noisy). So at 40 random effects compression makes the Hessian faster to build and slows evaluation a few-fold; at 256 the uncompressed Hessian does not fit in memory, so no comparison of speed is possible there. Peak memory at n = 40 without compress: 3.7 GB.
* **Other side effects.** Fixed-effect build with compress = 1: 21 s, 0.81 GB, gradient 19.5 ms: not changed measurably (no run with compress = 0 on the same load; I did not measure it). `sdreport()` runs with it on (the RE `sdreport` completed, about 50 min for 53 fixed parameters, 133 gradient calls of 29 s each, estimated) but its `jointPrecision` came back NULL although `getJointPrecision = TRUE` was requested (`output/02b-re-warm-sd.rds`; I did not find why). SparseNUTS ran with it on (both runs here used a model built under compress = 1; the RE run used the joint density without random effects, so the Hessian tape was not involved there).
* **Inner iterations per outer step.** 4 Newton steps per call warm, 8 from the start values; inner time about 4 s per step (Hessian-dominated); an outer gradient is the inner solve plus about 13 s (29 s total against 16 s for the objective at 4 inner steps). Not measured: a fixed number of inner steps or a different inner tolerance (`inner.control`); the 133-iteration `nlminb` run had no failed inner solves.
* **A cheaper route to Laplace estimates**: warm starts (fit 1's optimum as start) cut the 3.8 h failed default-start run to 79 min; time per gradient call dominated (about 35 s including the objective calls, 134 gradient and 180 objective calls). Stopping rule: 12 gradient calls with less than 0.01 objective gain (`02c-re-warm-ckpt.R`, stopped manually after the other run converged; not used for any number).

### c. MCMC: divergences, funnels, correlations

* High tree depth: none at the maximum (10); mean depth 5.8-6.9. Divergences and slow mixing are in `par_sel[...]` (above). Standardised divergent-draw means for the largest-deviation parameters: fixed model `par_sel[14]` 1.27, `par_sel[31]` 1.04, `par_sel[30]` 0.52, `par_sel[5]` 0.43; RE model `par_sel[27]` 0.56, `par_sel[29]` 0.46, `rdev_y[230]` 0.38 (this statistic is crude; it says where divergent draws sit, not why).
* **No funnel in sigma_R**: `log_sigma_r` has R-hat 1.002 and bulk ESS 954, tail ESS 1692 in the RE run; divergences are not concentrated at small sigma_R in the standardised-mean statistic (not among the top 10 parameters). So **no non-centred recruitment-deviation test was made**: there is nothing to cure. What it would take if needed (estimated): the deviation enters the model as `rdev_y` with a penalty `dnorm(rdev, 0, sigma_r)` in `lp_rec`; non-centring means sampling `z ~ N(0,1)` and using `rdev = sigma_r * z` in `do_dynamics`, a few lines in the model, but it also changes the penalty bookkeeping (`lp_rec`, bias adjustment of `get_recruitment`) and the stored-fit contract.
* Correlations above 0.9: one pair, `par_sel[17]`-`par_sel[34]` (0.920) in both models. (`03b-*.log`.)

### d. Profile of the taping and of a gradient

* The gradient is a C++ sweep of a 1.02 million operation tape (20 ms): `Rprof` of it would show only `.External`. What `Rprof` shows is the **taping**, `MakeADFun` at 16.4 s (`scripts/05c-components.R`, `output/05c-build.prof` summary in `05c-components.rds`):
  * 57% of the build time (9.3 s of 16.4 s) is `NextMethod` under **`[<-.advector`**, the element-wise assignment into AD arrays inside `do_dynamics`; the self time of `do_dynamics` (4.4 s, 27%) is the loop itself;
  * `get_selectivity` 2.8 s (17%, total), `get_length_like` 1.3 s (8%, total), `RTMBdist::ddirmult` 0.6 s (4%).
* Why the assignment is expensive (estimated from the code, not measured as a separate experiment): `do_dynamics` writes `number_ysa[y, s+1, ] <-`, `hrate_ysfa[y, s, , ] <-`, `catch_pred_fya[f, y, ] <-` and similar into arrays of 256 x 1 x 31, 256 x 1 x 20 x 31 (159k elements), 20 x 256 x 31 elements, once per step (and once per fishery for `F_f`, `h_rate_fa`, `catch_pred_*`), and each `[<-.advector` call copies the whole array through `NextMethod`, so the work per build grows with steps x array size (`R/dynamics.R:238-315`, `:385-393`).

### e. Cheapest changes, each with an estimate

| change | what it would do | status |
| --- | --- | --- |
| `TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")` before any build with random effects | makes the RE build possible at all (14+ GB to 1.4 GB), identical results | **measured** (this run); opal should set it when `random` is non-empty |
| warm start for a random-effect fit from the fixed-effect optimum (the phases mechanism exists in opal: a random row free before the last phase is a penalised fixed effect until the last phase, `R/opal-setup-stage.R:225`) | from a failed 3.8 h default-start run to 79 min | **measured** for the warm start by hand; whether `opal_fit`'s phases do the same was not tested |
| build tapes once per session, not per call (`opal_rtmb(fresh = TRUE)` re-tapes 16-20 s each) | each `msy`/report/MCMC helper call that rebuilds the object costs 16-20 s of taping | **measured** (taping time), saving estimated |
| assemble per-step results as a list/matrix and bind once instead of element-wise `[<-` on 3- and 4-D advector arrays in `do_dynamics` (`R/dynamics.R:240-315`, `:385-393`) | up to half of the 16-20 s taping time (57% is `[<-.advector`), no effect on evaluation time (the tape would be the same) | **estimated** from the profile |
| length-composition likelihood (47% of the tape: 0.47 of 1.02 million operations, about two thirds of the gradient time: 13 ms of 20 ms) is the hot part of the evaluation: dynamics only 540k lines, 3 / 6 ms (fn / gr); + CPUE 554k, 3 / 7 ms; + length compositions 1.012 million, 7 / 20 ms (`05c-components.R`) | a leaner age-to-length transformation or fewer length bins would shrink evaluation (and the Laplace cost n_random x gradient) roughly in proportion | **measured** (components), saving **estimated**; not tried |
| exploit that the random-effect Hessian is dense and moderate (n = 256): use a dense Cholesky inner solve and `obj$he()` with a compressed tape, instead of the sparse machinery; or reduce `n_random` by random walks / splines of the deviations; or Newton steps with ADMB-style hessian stepping (#314) | the 4 s inner step is the dense Hessian (256 reverse sweeps); a TMB-compiled equivalent gives the same asymptotics, a lower constant | **estimated**, not tested |
| vectorising loops over age and fishery, `TapeConfig` options, an atomic or compiled hot section | not tried here; the profile says taping (R) not tape evaluation dominates the build, and the length-composition likelihood dominates evaluation. An atomic for the age-to-length matrix product would be the first candidate | **not measured** |
| MCMC metric: dense from the Hessian | from "not finished in 30 min" to 48-63 min for 1500 iterations x 3-4 chains | **measured** |
| `adapt_delta` 0.9, shorter warm-up with a dense metric (250) | fewer divergences and about 15-20% less time | **estimated**, not tested |

Scaling to bigger models (estimated from the measurements): the tape grows with steps x ages x fisheries x length bins (1.02 million operations here, 540k of them the dynamics); evaluation and sampling time are proportional to it. The Laplace Hessian costs n_random x the gradient (256 x 20 ms = 5 s here), so doubling the series length doubles the tape and the number of deviations: the Hessian cost grows about fourfold; the dense Hessian tape memory (about 14+ GB uncompressed here) grows likewise or faster. A model twice as long would not run the RE build in 15 GB even with compression unless the deviations are structured (random walk, splines) or the Hessian made sparse by a state-space formulation.

## Plan changes for #340 Part A

1. Add to the plan: set `tmbad.sparse_hessian_compress = 1` when building objects with random effects (otherwise the RE build of the io-yft model runs out of memory), and test its identity on the small case in the extended tier (the `05d` check, 40 deviations).
2. The documented RE fit route should be a warm start from the fixed-effect optimum, or an explicit instruction; the default `opal_fit` on this model ran 3.8 h and failed. Time the RE fit at 79 min on this machine, so it must be cached; the Laplace evaluation in the extended smoke test must be on a reduced model (the 40-deviation case: gradient 0.65 s) or a few evaluations, not a fit.
3. The cache and article numbers should use 4 chains x (500 + 1000), dense metric, as above (about 1 h).
4. `checkConsistency()` is not available for this model as it stands; the Laplace check in Part A should be the comparison with the MCMC marginal (done here: sigma_R, B0, depletion agree within posterior SD), or a reduced-size simulation test.
5. Part B (new engine): the comparison table above is the reference (point estimates, NUTS means and SDs, wall times); in particular the dense Laplace Hessian (4 s per inner step) is the figure the new engine should beat.

## Not done / uncertain

* `checkConsistency()` (see above); no inner-tolerance / fixed-inner-steps test; no non-centred test; no `adapt_delta` or shorter-warm-up test; `metric = "sparse"` not run (the joint precision from `sdreport` was NULL, and a Hessian by finite differences costs about 50 min).
* The MSY draws are 300 of the 3000/4000, not all; the MSY block has no delta-method SE (outside the tape).
* The NUTS runs of the fixed-sigma and RE models share the same data and the same configuration except for `sigma_r` (fixed at 0.6, or free) and the Laplace/joint treatment; the "RE" NUTS samples the joint density (random effects as parameters), which is the same posterior as the Laplace target only up to the Laplace approximation of the marginal likelihood.
* The wall times are on a machine with several of my own jobs running; the RE fit used 1 core.
* The 03c stan-metric run did not finish, so there is no R-hat or ESS for it.
* The fixed-model analysis (`03-mcmc-fixed-dense-analysis.rds`) was run before I corrected a column name in `03b-analyse-mcmc.R` (`rdev_250` to `rdev_256`): its 300-draw table has an empty (NA) column for the deviation at step 256, which is why that cell of the comparison table is blank for the fixed-sigma NUTS. The script in `scripts/` is the corrected one; the fixed-model analysis was not re-run (about 8 min).

## Files

* `scripts/`: `00-setup.R` (config, `make_cfg_re()`, the compress option), `common.R` (summaries, MSY), `01a-fit-fixed.R`, `01b-summarise-fixed.R`, `02a-fit-random.R` (default-start `opal_fit`, failed), `02b-re-warm.R` (warm-start Laplace fit), `02c-re-warm-ckpt.R`, `02d-summarise-random.R`, `03a-mcmc.R`, `03b-analyse-mcmc.R`, `03c-stan-metric.R`, `03d-mcmc-re.R`, `05a-cost.R`, `05b-re-eval.R`, `05c-components.R`, `05d-compress-identity.R`, `06-figures.R`.
* `output/`: `*.rds` results (draws: `03-mcmc-fixed-dense.rds` 12 MB, `03-mcmc-random-dense.rds` 15 MB), `fig/*.png`, `machine.txt`, logs of the long runs.
* Seeds: fits are deterministic; NUTS seed 20261218; draw subsample seed 7 (`set.seed(7)`); the joint-normal draws of fit 1 (`01b`) `set.seed(1)` and are not used in the table.
