# Engine options for random effects and MCMC at io-yft size: independent review (2026-12-18)

Reviewed: the #340 Part A measurement run (sandbox branch `claude/opal-milestone-1-io-yft-re-mcmc`, `results.md`, scripts and RDS files), opal's engine at dev 361e3e9, DESIGN.md §2 and §5-8, and the two earlier notes (`backend-feasibility-2026-12.md`, `lanczos-note-2026-10.md`). I did not run the original measurements. My own experiments are in `engine-review/scripts/` with outputs in `engine-review/output/` and console logs in `engine-review-logs.md`. Same machine class as the run (Xeon 2.3 GHz, 4 cores, 15 GB), same package versions (R 4.6.2, RTMB 2.0, TMB 1.9.25, SparseNUTS 1.0.2), opal 361e3e9 installed locally. Engine changes were made only in a local copy. Nothing was pushed to opal.

Every finding is marked **measured (run)** (the measurement run, checked against its RDS files), **measured (review)** (my experiments, script named) or **estimated**.

## Summary for assessment scientists

1. The random-effect (Laplace) fit of the io-yft model does not need 79 minutes. From the same warm start, two changes in how the fit is driven reach the same optimum (objective equal to six decimals, parameters within 0.0003 SE) in **4.5 minutes** (measured). No engine or back-end change is involved.
2. Scaling the outer optimiser by the covariance of the penalised fit does most of it (133 iterations become 7; 7.0 minutes with TMB otherwise untouched). Reusing the previous Hessian factor in the inner solve (one Hessian per objective call instead of 4 to 10) gives the rest.
3. The random-effect Hessian is dense because of the model, not the software: each recruitment deviation changes all later biomass. Sparse, banded and Lanczos methods have nothing to gain at 256 deviations.
4. The MCMC problems come from the model specification. Two fleets have one and zero length samples but freely estimated selectivity, so the posterior of those parameters is their prior. Fixing them removes the R-hat of 1.48 and halves the divergence rate (measured).
5. The length-composition likelihood spends about half of its tape on cells with zero counts (87% of cells), which contribute exactly nothing. Skipping them cuts the tape by 24% and the gradient time by 28%, with the same objective (measured).
6. sigma_R can be found in about 3 minutes from penalised fits alone (0.455 against 0.456), but B0 from that route is 4% above the Laplace estimate.
7. Exact Laplace on RTMB is adequate to roughly a thousand coupled random effects on a tape a few times larger (hours). At several thousand and beyond, the Hessian evaluation (number of random effects x tape) is the limit, on any back end.
8. The earlier notes' conclusion stands: stay on RTMB. The 17-fold gain here came from the algorithm, in R. A back-end change would buy a constant factor at best and would not change the scaling.
9. Six numbers or statements in `results.md` do not match the files or my measurements; none changes its conclusions except the memory extrapolation (item 6 of the list below).

## Check of `results.md` against the RDS files

Reproduced from the files (script `v1-verify-mcmc.R` and direct reads): the three-fit table (B0, R0, sigma_R, depletion, deviations, MSY block), fit times and evaluation counts, every row of the NUTS table (R-hat 1.476 and 1.092, parameters above 1.01, bulk and tail ESS, divergences per chain, step sizes, leapfrog steps, gradient totals), the tape size (1,021,465 lines) and component split, the compression identity check, and the timings in `05a` to `05d`.

Mismatches and omissions:

1. Summary item 2 says the Hessian is 99.6% dense. The file gives 32,641 of 32,896 lower-triangle entries, 99.2% (the body text says 99.2%).
2. Plan item 2 quotes a gradient of 0.65 s for the 40-deviation case. That is the time without compression. With the option the plan requires it is 2.18 s (`05d-compress-identity.rds`).
3. The sigma_R posterior summary in the text (mean 0.467, median 0.461, SD 0.042) is from the 300-draw subsample. All 4000 draws give mean 0.469, median 0.466, SD 0.039.
4. The NUTS runs passed no bounds to the sampler (`03a-mcmc.R`, `03d-mcmc-re.R`), while `opal_mcmc()` passes the object's bounds (-7 to 7 on selectivity). Draws go below -7 (1% quantiles down to -8.1). The runs are therefore not what `opal_mcmc(metric = "dense")` would produce. `results.md` does not say this.
5. `05d` records the same peak memory (3727 MB) for both settings because both ran in one process. The figure is valid for the uncompressed case only.
6. "A model twice as long would not run the RE build in 15 GB even with compression" is not supported. The compressed Hessian adds 0.34, 0.44 and 0.55 GB at 64, 128 and 256 random effects (measured (review), `t6-scale.R`), so memory grows slowly. Time is the constraint (Q4).

Not checkable from the files: the 3.8 h default-start failure (only the error message is stored), the out-of-memory attempts without compression (logs only), and the taping profile's function names (the stored table has no row names in the saved structure I read; the percentages match).

## Q1. Random effects

### What drives the cost

Quiet-machine timings, one core:

| quantity | value | source |
| --- | --- | --- |
| joint gradient (309 parameters) | 20-22 ms | measured (run; review) |
| one random-effect Hessian evaluation (256 x 256, compressed) | 3.5-4.1 s | measured (review, `t5`) |
| first Hessian call (tapes it) | 38.7 s | measured (run) |
| TMB objective after a step of 0.03 SE per parameter | 15.4 s, 5 inner Newton iterations | measured (review) |
| TMB objective after a step of 0.3 SE per parameter | 36.6 s, 10 inner Newton iterations | measured (review) |
| TMB gradient straight after the objective at the same point | 15.5 s | measured (review) |
| the fit: 133 `nlminb` iterations, 4764 s | 36 s per iteration | measured (run) |

So the cost has three factors.

* **The Hessian evaluation**, about 0.75 of a gradient per random effect (256 x 15 ms). This is close to the floor for automatic differentiation of a dense Hessian. Without compression it is 2.2 times faster per evaluation (0.27 s against 0.59 s at 64 random effects) but needs about 70-90 MB per random effect (6.5 GB at 64; measured (review), `t6`), so compression is the right default.
* **The number of Hessian evaluations per objective call.** TMB's inner Newton recomputes the Hessian at every inner iteration and its step control (`smartsearch`) takes 5 to 10 iterations even for small outer steps. Turning `smartsearch` off gives a non-finite objective. Loosening the tolerance saves 2 of 10 iterations. `inner.method = "BFGS"`, `"CG"` or `"L-BFGS-B"` is no faster and leaves the inner gradient at 1e-5 (measured (review), `t2`, `t2b`).
* **The number of outer iterations.** 133 iterations for 53 parameters from a warm start means the outer problem is badly scaled, not hard.

The outer gradient costs about three Hessian evaluations beyond the inner solve. I could not reduce it (an attempt to time its parts by wrapping `spHess` broke the gradient, and those timings are discarded).

### What brings a fit to minutes

**Measured (review), `t5-fast-laplace.R`.** Same model, same warm start as the run's 79-minute fit (the penalised optimum with sigma_R = 0.6):

* Inner solve: Newton steps with the Cholesky factor of the last accepted point's Hessian (a chord iteration, each step one joint gradient of about 30 ms, with a line search and a refresh of the factor when progress is slow), then one new Hessian for the log-determinant and one true Newton step. On single calls it returns TMB's value to 3e-10 and 5e-9 with one Hessian instead of 5 and 10.
* Outer optimiser: `nlminb` in coordinates scaled by the fixed-effect block of the inverse joint Hessian of the penalised fit (sigma_R's SD set to 0.1).
* Outer gradient: TMB's own, started from the converged inner solution.

Result: convergence in 7 iterations (9 objective and 8 gradient calls, 24 Hessian evaluations), **271 s** after the build, including the 40 s taping of the Hessian and with another job on the machine. Objective 12429.264473 against 12429.264473; largest parameter difference 0.0003 SE; sigma_R 0.45598. The objective was within 0.03 of the optimum after 4 gradient calls (189 s).

**Outer scaling alone** (TMB's inner solver unchanged, public `obj$fn` and `obj$gr` only; `t8-scaled-outer.R`): **measured (review)**: the same 7 iterations to the same optimum (objective 12429.264473, largest difference 0.0003 SE) in **422 s** on an otherwise idle machine. So the scaling gives most of the gain (79 min to 7.0 min) with no reliance on TMB internals, and the reused factor takes it from 7.0 to 4.5 min (the 4.5 min was measured with another job running, so the quiet difference is larger).

From the defaults the route is then: penalised fit (95 s, measured (run)), build with random effects (about 25 s plus 40 s for the Hessian tape), Laplace fit (about 4.5 min): about 7-8 minutes in total (estimated as the sum of measured parts). I did not diagnose the 3.8 h failure from the default start, and I did not test whether `opal_fit`'s phases already give this warm start.

Classification of the options:

| change | kind | effect | status |
| --- | --- | --- | --- |
| `tmbad.sparse_hessian_compress = 1` | TMB option | makes the build possible; memory +0.55 GB instead of >14 GB | measured (run), scaling measured (review) |
| warm start from the penalised fit | setting (phases) | failed 3.8 h run becomes a fit | measured (run) |
| outer scaling from the penalised fit's covariance | fit code (R, public API) | 133 iterations to 7; 79 min to 7.0 min | measured (review) |
| inner solve reusing the factor | fit code (R, uses TMB's `env$f`, `env$spHess`, `last.par.best`) | one Hessian per objective call instead of 4-10; with the scaling, 7.0 min to 4.5 min | measured (review) |
| skip zero-count composition cells | engine code | tape -24%, gradient -28% (Q3); multiplies every Hessian and every NUTS gradient | measured (review) |
| standard errors from the joint Hessian (Schur complement) | fit code | 8 s instead of about 50 min; within 0.91-1.00 of `sdreport` for 52 of 53 parameters, 1.30 for log sigma_R | measured (review), `t7-schur.R` |
| sigma_R by profile over penalised fits | workflow | about 30 s per sigma_R value; minimum at 0.455; but B0 2.36e6 against 2.26e6 (Laplace) | measured (review), `t4-sigma-profile.R` |
| annual deviations with a seasonal split; log recruitment as the random effect | parameterisation | 4 times fewer Hessian columns; possibly banded Hessian (below) | estimated, changes the model |
| `inner.control` tolerances, `inner.method`, OpenMP `autopar`, `TapeConfig(vectorize = "enable")` | settings | no gain (OpenMP: 20 ms against 22 ms; vectorize: slower, 35.5 ms against 25.5 ms under the same load) | measured (review) |

### Is the dense Hessian intrinsic

Yes, for this parameterisation. **Measured (review), `t1-tape.R`**: in the recruitment-deviation block of the joint Hessian at the penalised optimum, the entries scaled to a correlation matrix have median absolute value 0.71 at lag 1, 0.17 at lag 16, 0.11 at lag 62, 0.065 at lag 100, 0.012 at lag 150 and 0.001 at lag 200. 67% of all entries exceed 0.01. Truncating to a band of 31, 62 or 124 steps gives a matrix that is not positive definite and a log-determinant wrong by 22 to 62 units. So the density is numerical, not just structural.

The sources in the code (estimated from reading it): recruitment depends on spawning biomass, so each deviation changes all later recruitment (`get_recruitment` in `do_dynamics`); the harvest rate is catch over vulnerable biomass, so each cohort changes the survival of the others; the plus group; and the index centring `log(mean(exp(pred)))` in `get_cpue_like`, which couples all index observations.

What follows:

* **Sparse machinery has nothing to exploit.** TMB stores a 99%-dense matrix in sparse format. At n = 256 the factorisation is negligible either way; the cost is the 256 columns.
* **Compression** is needed for memory (above), at a 2.2-fold cost in evaluation time.
* **Lanczos-type methods lose at this size (estimated).** The block's eigenvalues run from 1.5 to 4055 with only 15 of 256 near the prior precision, so a stochastic Lanczos log-determinant would need some hundreds to thousands of Hessian-vector products against 256 exact columns, and it gives an approximate objective. They become relevant when the number of coupled random effects is far above the number of products needed (several thousand and up; Q4).
* **A banded Hessian needs a different random effect (estimated).** With log recruitment itself as the random effect, numbers at age depend only on the cohorts alive, and the stock-recruit penalty couples each recruitment to the previous n_age steps. The bandwidth would be about 2 x n_age (62 of 256 here), which compression could turn into a gain of at most about 4. It changes bias adjustment and the stored-fit contract, and the index centring and plus group would still add fill. Not tested.

## Q2. MCMC

### What explains the R-hat and the divergences

**Measured (review), `v1-verify-mcmc.R`**, from the run's draws. All 17 selectivities are logistic with two parameters: `par_sel[k]` for k = 1..17 is the inflection (in SDs of the length grid) of fishery k, and k = 18..34 the log width of fishery k - 17.

* **Fisheries 14 and 15 are informed by their priors only.** Fishery 14 has one length sample of 5 fish; fishery 15 has none. Their four selectivity parameters are estimated with the default normal prior of SD 2. Posterior SDs are 2.2 and 2.4 for fishery 14 (`par_sel[14]`, `[31]`) and 1.2 and 2.1 for fishery 15. In length terms the 5-95% interval of fishery 14's length at 50% selection is -210 to 246 cm.
* **The metric is wrong for exactly these parameters.** The Hessian at the mode gives an SD of 0.16 for `par_sel[14]`; the posterior SD is 2.25, 14 times larger (4 times for `par_sel[15]`; within 0.7-1.7 for the other 32). A dense metric from the mode cannot represent a narrow mode on a broad prior shelf, so the chains move through it by a slow random walk: bulk ESS 6 and R-hat 1.48, with chain means of -3.2, -2.7 and -0.2.
* **Divergences sit where fishery 14 selects only the largest fish.** 58% of the divergent draws have `par_sel[14]` above 0 (12% of all draws do); the divergence rate is 41% where it exceeds 2. There the vulnerable biomass is small and the harvest rate meets the `posfun` penalty in `do_dynamics` (the mechanism is read from the code, not isolated by an experiment).
* **Logistic widths below one length bin.** For fisheries 1, 2, 3, 10 and 12 the posterior probability that the 95% width is under 5 cm (one bin) is 77% to 99.9%. Below a bin the likelihood is flat, so the log width has a one-sided tail limited only by its prior (posterior SDs 1.1 to 1.4). These mix (R-hat at most 1.006) but they are the same defect the catch-method prototype found (devlog 2026-12-11).
* **Fishery 5** is weakly informed (81 samples, 189 fish in total): inflection and width correlate at 0.86 and are skewed.
* No funnel in sigma_R, and one pair above 0.9 correlation: confirmed from the draws.

**Test, measured (review), `m1-nuts-fix-sel.R`**: the fixed-sigma model with the four selectivity parameters of fisheries 14 and 15 fixed at their estimates (304 parameters), otherwise as the run, 3 x (300 + 500). Largest R-hat 1.11 (was 1.48), now on fishery 5; divergences 39 of 1500, 2.6% (was 5.2%); step size and tree depth unchanged (0.058-0.066; 62 leapfrog steps). The run is shorter than the original, so the ESS values are not comparable.

### What would fix it

1. **Do not estimate selectivity for a fleet without enough compositions (default and setup message).** Mirror it to a similar fleet or fix it. Today the default takes the start values for such a fleet from all fleets' compositions and then estimates them. Measured effect above.
2. **Bound or inform the logistic width at the bin scale** (for example a lower bound near one bin width, or a prior centred there). This answers DESIGN §11's open question on logistic slopes with evidence from a second model. Estimated effect: removes the one-sided tails; not tested.
3. **Run with the bounds** as `opal_mcmc()` does, before changing anything else. The run's samples were unbounded; with bounds at -7 and 7 the two prior-only parameters are truncated but still prior-dominated. Not tested.
4. `adapt_delta` 0.9 to 0.95 for the remaining 2-3% of divergences. Estimated, not tested.
5. Not needed: non-centring of the deviations (no funnel, and a dense metric is unaffected by a linear reparameterisation), a different metric type, or a manual step size.

### Default settings for full-size models (recommendation)

* Fit first. With a positive definite Hessian use `metric = "dense"` with the inverse of the joint Hessian (7 s here by `obj$he()`), `skip_optimization = TRUE`, initial values at the fitted point. For a random-effect model sample the joint density with the Hessian at the Laplace optimum and the conditional modes. (Measured (run): 48-63 min for 3-4 chains x 1500 iterations; the diagonal stan metric did not leave warm-up in 30 min.)
* 4 chains, 500 warm-up, 1000 draws, `adapt_delta` 0.9 (the last estimated).
* Before sampling, report parameters whose posterior will be the prior. A cheap screen is the share of the prior precision in the Hessian diagonal (0.71 and 0.54 for the widths of fisheries 14 and 15, measured (review)); it misses `par_sel[14]`, whose curvature at the mode is large, so the screen must also flag fleets with few or no composition samples.
* Without a usable Hessian, stop with a message instead of starting the diagonal metric at this size.
* Up to about a thousand parameters the dense metric is affordable (its Hessian costs about 1.5 gradients per parameter; estimated). Beyond that see Q4.

## Q3. The tape

**Where the operations are, measured (review), `t1b-ops.R`** (operation counts with and without the length-composition likelihood):

| part | operations | share | gradient time |
| --- | --- | --- | --- |
| dynamics, selectivity, growth, priors | 540,081 | 53% | 6 ms (run) |
| index likelihood | 13,553 | 1% | 1 ms (run) |
| length compositions | 467,831 | 46% | 13 ms (run) |
| total | 1,021,465 | | 20 ms |

The composition part is 192k additions, 80k multiplications, 47k subtractions, 45k divisions and 53k `lgamma` calls, about 10 operations for each of the 45,224 observed cells (1241 samples; 1114 of them on a second bin scheme, so each also passes through a rebinning product). The dynamics part is about 276k multiplications and 254k additions: for each of the 3642 fishery-steps with catch, selectivity x numbers, x weight, the sum, the harvest rate at age and its sum over fisheries.

Tape memory is small: the R process grows by 68 MB for the 1.02 million operations, with a transient of about 250 MB during taping (measured (review)).

**Taping time**: 16-21 s per build (25-35 s under load in my runs), 57% of it in `[<-` on large AD arrays (measured (run)). I did not rework the old engine's loop: stage 1b replaces it, and the P1 prototype reports `MakeADFun` 5 to 9 times faster on the large models (devlog 2026-12-15; not re-measured here).

### Optimisations, with gain and cost to readability

| optimisation | gain | readability cost | status |
| --- | --- | --- | --- |
| Dirichlet-multinomial: evaluate only cells with a non-zero count, and use sum(alpha) = exp(log_lf_tau) | tape 1,021,465 to 773,448 (-24%); gradient -28% (17.5 against 24 ms and 21 against 29.5 ms under the same load); objective differs by 3e-11 to 7e-11, gradient by 5e-9 on 4000 | small: about 8 lines in `get_length_like` and the same in `get_weight_like`, with a comment giving the identity lgamma(0 + alpha) - lgamma(alpha) = 0 and an equality test against `RTMBdist::ddirmult`. The plain call must stay for the OSA and simulation paths | **measured (review)**, `t3-dm.R`; 87% of cells are zero |
| the same for the multinomial (x log p is zero for empty cells) | similar share of that likelihood's operations | small | estimated |
| write the per-step fishery sums as matrix products (vulnerable biomass = (selectivity x weight) %*% numbers; harvest rate at age = F %*% selectivity), with the atomic product already used for the age-length key | perhaps 30-35% of the tape; gradient gain uncertain (1.2 to 1.5 times) | low, arguably negative: the matrix form is the mathematics; it follows DESIGN §2 only if benchmarked first | estimated from the counts; the earlier atomic prototype cut tapes 28-68% (devlog 2026-12-10) |
| multiply time-invariant selectivity by weight once, not at every step | about 113k multiplications, 11% of the tape | low: one line before the loop (DESIGN §2: parameter-free work before the loop) | estimated |
| batch compositions after the walk, not per event | 1.5 to 1.7 times the gradient time if done per event | none | measured by P1 (devlog 2026-12-15) |
| avoid element-wise `[<-` on 3-D and 4-D AD arrays | up to half of the taping time; no effect on evaluation | low if results are collected per step and bound once | estimated (run) |
| `TapeConfig(vectorize = "enable")` | none: 1.39 million lines, gradient 35.5 against 25.5 ms | none | measured (review): not worth it |
| OpenMP (`TMB::openmp(4, autopar = TRUE)`) | none in this build: 20 against 22 ms | none | measured (review) |

R-level vectorisation by itself does not shrink the tape: operations are recorded per scalar. What shrinks it is not doing work (zero cells), moving parameter-free products out of the loop, and atomic matrix products.

Only the first row is worth doing on today's engine. It is exact, small, and its gain multiplies into the Laplace Hessian and every NUTS gradient. The others belong in the 1b engine's design, each with a benchmark as DESIGN §2 requires.

## Q4. Scale

Cost model from the measurements (one core, 2.3 GHz), T = tape operations in millions, n = coupled random effects:

| quantity | cost | basis |
| --- | --- | --- |
| joint gradient | about 20 ms x T | measured |
| random-effect Hessian, compressed | about 15 ms x n x T | measured at n = 64, 128, 256 (9, 10, 15 ms per column; the smaller cases use only the last deviations) |
| taping the Hessian | about 0.1-0.15 s x n x T | measured at the three sizes; scaling with T assumed |
| a Laplace fit driven as in Q1 | 50 to 150 Hessian evaluations | measured here: 24 Hessians and 8 gradients of about 3.5 Hessians each |
| memory: tape | about 70 MB x T | measured |
| memory: compressed Hessian | +0.34, +0.44, +0.55 GB at n = 64, 128, 256 | measured; grows slowly |
| memory: uncompressed Hessian | 70-90 MB x n x T | measured at n = 40 (run) and 64 |
| dense factorisation | n^3 / 3 operations: under a second at 1000, minutes at 20,000, 3 GB of storage at 20,000 | estimated |
| NUTS, dense metric | 60-130 gradients per draw, independent of n | measured (run) |

Every random effect that enters the dynamics is coupled to all later observations, so region x step recruitment deviations, movement deviations and selectivity deviations will give dense Hessians as here (estimated; a sparse prior such as a 2D AR1 does not help when the data Hessian is dense).

Extrapolation (all estimated):

| case | n | T | one Hessian | Laplace fit | NUTS, 4 chains x 1500 on 4 cores |
| --- | --- | --- | --- | --- | --- |
| io-yft today | 256 | 1 | 4 s | 4.5 min (measured) | about 1 h (measured) |
| 4 regions, region x step deviations | 1000 | 4-5 | about 70 s | 1-3 h | about 4 h |
| plus 2D selectivity and movement deviations | 5000 | 5-10 | about 10 min | 9 h to a day; Hessian taping alone over an hour | 5-10 h |
| length partitions, tens of thousands of deviations | 20,000 | 20 | about 1.7 h | days to weeks | about a day; the dense metric itself becomes costly |

So:

* **Exact Laplace on RTMB/TMB is adequate to roughly 1000 coupled random effects** at a few million tape operations, given the changes in Q1. It stops being adequate somewhere between 1000 and 5000: the limit is the n dense Hessian columns per evaluation. It is not memory (with compression) and not the factorisation. This refines the Lanczos note, which expected Hessian-tape memory to fail first; that holds without compression only.
* **Joint NUTS scales better than Laplace**, because its cost per gradient does not depend on n. The risks at scale are different: variance parameters of weakly informed deviations will form funnels (none here for sigma_R), and the dense metric needs an n x n Hessian and matrix-vector products that become comparable to the gradient near 20,000 parameters.
* **Above a few thousand random effects** the options are penalised likelihood with variances profiled (Q1: one log-determinant per variance value instead of 50 or more Hessians per fit) and Hessian-vector-product methods for that log-determinant (Lanczos), where hundreds to thousands of products are far fewer than n columns. The Lanczos note's first uses (variance profiles over penalised fits) are the right ones; the measured sigma_R profile here shows that route works for the variance and is biased for B0.
* **R-side taping** is the other place RTMB could run out: 16-25 s per million operations on today's engine is 5-8 minutes at 20 million, paid by every worker of a profile, retrospective or chain. The 1b prototype's 5-9 fold reduction is what makes that tolerable, and it needs to be re-measured on the first multi-region tape.

## Q5. Back end

The earlier conclusions hold, with more support.

* **Stay on RTMB.** The largest gain available at this size (79 min to 4.5 min) is in how the Laplace fit is driven, in R, on top of TMB. The next (24-28%) is an exact rewrite of one likelihood. Neither needs another back end.
* **A back-end change does not change the scaling.** The Hessian costs n reverse sweeps of the tape on any reverse-mode system. TMB evaluates opal's tape in compiled code already; a C++ template or another language would mainly remove R-side taping time and perhaps a constant factor in the sweeps. Forward-mode systems (the Julia option in the note) are worse for 300 to 20,000 inputs.
* **"Measure first" was right, and two of the note's suggestions are now measured.** `TapeConfig` vectorisation: no gain. Vectorising R loops: no fewer operations. An atomic or compiled hot section: plausible for the fishery sums (Q3), not measured.
* **The Lanczos note** is confirmed on the diagnosis (the earlier memory failure is the Hessian tape; the Hessian is effectively dense; keep the joint likelihood a pure function of one parameter vector with a standard `random =`). The last point matters more now: the fast inner solve in Q1 also needs exactly that (joint value, joint gradient, random-effect Hessian). Its expectation that the method helps at today's size is not supported; its use at 1b sizes is.

What would show that a back-end change is necessary:

1. After the Q1 and Q3 changes, a profile of a 1b-size fit shows the time is in tape sweeps (not in R, not in the number of inner iterations), and the target needs more than about 10 times fewer sweep-seconds than TMB delivers.
2. Taping time or memory in R, not evaluation, limits the largest model (tens of millions of operations), after the 1b engine's taping improvements.
3. A method opal needs (parallel or GPU Hessian-vector products, checkpointed tapes) cannot be had in TMBad. OpenMP gave nothing in this build; whether a build with working tape parallelism does is open.

The cheapest experiment for that evidence, in two parts:

* On the first multi-region tape the 1b engine can produce (no fit needed): time `MakeADFun`, one gradient, the Hessian taping and one Hessian evaluation at two sizes of n, and insert them in the table of Q4. About an hour of machine time. If the fit estimate is within the working budget, the question is closed for that stage.
* Only if it is not: time one Hessian-vector product of a hand port of the dynamics kernel (about 200 lines, one module) in the candidate system against RTMB's on the same inputs. If the ratio is under about 5, a rewrite cannot pay for the tooling it would have to rebuild (Laplace, `sdreport`, OSA residuals, simulation, the sampler interface).

## Ranked changes

| rank | change | expected gain | readability and effort | stage |
| --- | --- | --- | --- | --- |
| 1 | Set `tmbad.sparse_hessian_compress = 1` whenever `random` is non-empty | build possible (1.4 GB instead of >14 GB) | none; one line and a test | #340 Part A |
| 2 | Random-effect fits start from the penalised optimum and scale the outer optimiser by its fixed-effect covariance | 79 min to 7.0 min (measured): 133 iterations become 7 | none in the engine; about 20 lines in the fit code, public API only | #340 Part A |
| 3 | Inner solve that reuses the Hessian factor (one Hessian per objective call) | with rank 2: 7.0 min to 4.5 min (measured); more at larger n | none in the engine; about 40 lines that rely on TMB internals (`env$f`, `env$spHess`, `last.par.best`), so it needs an equality test against `obj$fn` and a fallback. Worth asking upstream for an inner-solver option | #340 Part A, or 1b with #314 |
| 4 | Default: no free selectivity for fleets with few or no composition samples (mirror or fix), with a setup message | R-hat 1.48 to 1.11, divergences halved (measured) | none; defaults and setup | 1a follow-up |
| 5 | `opal_mcmc()`: dense metric from the fit's Hessian when one exists; stop instead of running the diagonal metric at this size; `adapt_delta` 0.9 | finishes in about 1 h instead of not leaving warm-up (measured (run)) | none; settings | 1a follow-up / #340 Part A |
| 6 | Skip zero-count cells in the Dirichlet-multinomial (and multinomial) | tape -24%, gradient -28% (measured), on every fit, Hessian and draw | small; 8 lines per likelihood, comment and equality test | 1a follow-up (exact, so golden tests hold to rounding) or 1b |
| 7 | Bound or inform logistic widths at the bin scale | removes prior-limited tails in 15 of 17 fleets (estimated) | none; defaults | 1a follow-up (DESIGN §11) |
| 8 | Quick standard errors from the joint Hessian (Schur complement), `sdreport` kept for final results | 8 s instead of about 50 min; within 9% except variance parameters (measured) | none in the engine; about 10 lines | #340 Part A |
| 9 | Matrix-product form for the per-step fishery sums; time-invariant products before the loop; results collected per step | about 30-45% of the tape and half the taping time (estimated) | low if benchmarked first (DESIGN §2) | 1b engine |
| 10 | sigma_R (and later other variances) by profile over penalised fits, as a documented fallback for models too large for Laplace | 3 min here; B0 differs by 4% from Laplace | none | 1b and later |
| not worth doing | `TapeConfig` vectorisation, OpenMP in this build, quasi-Newton inner optimisers, banded or Lanczos approximations at this size, non-centred deviations | none or negative (measured, except Lanczos: estimated) | | |

## What would change my view

* If outer scaling and the reused factor fail on other models (stiffer inner problems, parameters at bounds, a cold start), the 4.5 minutes is specific to io-yft from a good warm start. It was tested on one model, one start and without bounds on the outer step. The first check is the same script on the EPO bigeye and NPO swordfish models.
* If the default-start failure (3.8 h) has a cause other than the inner solve far from the optimum, the "penalised fit first" route may not be enough as the default.
* If the 1b tape's Hessian evaluation is far from 15 ms x n x T (for example movement makes the tape much denser per step), the adequacy limit of about 1000 random effects moves.
* If a stage needs exact marginal likelihoods for several thousand coupled random effects (not penalised fits, not MCMC), TMB's exact Laplace will not deliver them in a working day, and Hessian-vector-product methods or a state-space formulation with a sparse Hessian become requirements. That would be a design decision about the model (process error on the state), before it is a back-end decision.
* If a TMB build with working tape parallelism gives near-linear speed-up of the Hessian columns (they are independent sweeps), the limits in Q4 move up by the core count.
* If sampling with bounds, as `opal_mcmc()` does, changes the picture for the prior-only parameters, ranks 4 and 7 need re-testing.

## Not done

* No full Laplace refit by the measured route, no `sdreport` of the fast fit (the optimum is the same point, so the run's `sdreport` applies).
* The fast fit was run once; its 271 s includes contention from another job, and the outer-scaling-only fit (422 s) ran on an idle machine, so the two are not timed under the same load.
* No test of bounds, `adapt_delta` or a width bound in NUTS; the one NUTS test is shorter than the original run.
* The matrix-product form of the dynamics and the multinomial zero-cell change were not implemented.
* The Hessian-tape scaling with tape size (T) is assumed linear; only the scaling with n was measured.
* The cause of the 3.8 h default-start failure and of the slow first chain of the random-effect NUTS run were not investigated.
* My timings of gradients and Hessians under load are 20-80% above the quiet values; each comparison in this note is between runs under the same load, or is marked quiet.

## Files

* `engine-review/scripts/`: `v1-verify-mcmc.R` (check of the NUTS tables, selectivity layout), `t1-tape.R` (tape, joint Hessian structure, eigenvalues, vectorised tape), `t1b-ops.R` (operation counts), `t2-laplace.R`, `t2b-gr.R` (single Laplace evaluations, inner options, chord inner solve), `t3-dm.R` (zero-cell Dirichlet-multinomial, with the patch below), `t4-sigma-profile.R`, `t5-fast-laplace.R` (the 271 s fit), `t6-scale.R` (Hessian time and memory against n), `t7-schur.R`, `t8-scaled-outer.R`, `m1-nuts-fix-sel.R`. The scripts read the run's outputs from `/home/user/work/s/out` and source its `00-setup.R`.
* `engine-review/output/`: small RDS results. `engine-review-logs.md`: console output of each script.
* The local patch for row 6 (in `get_length_like`, Dirichlet-multinomial branch; `counts_i` are the integer counts of the sample):

```r
nz <- which(counts_i > 0)
alpha_sum <- exp(log_lf_tau[f])            # predictions sum to one
alpha_nz <- pred[nz] * alpha_sum
lp[idx] <- -(lgamma(n_int_i + 1) - sum(lgamma(counts_i[nz] + 1)) +
             lgamma(alpha_sum) - lgamma(n_int_i + alpha_sum) +
             sum(lgamma(counts_i[nz] + alpha_nz) - lgamma(alpha_nz)))
```
