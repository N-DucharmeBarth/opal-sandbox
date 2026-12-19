# opal engine study: plan and evidence

2026-12-19. For the project lead and colleagues. The study asked what opal needs so that recruitment deviations can be fitted as random effects (Laplace approximation) and sampled by MCMC at assessment size, and what should be built in which order. The plan comes first (sections 1-3); the evidence behind it follows by question (section 4), then what was not tested (section 5), the figures (section 6) and where each experiment's files are (section 7).

**How to read the numbers.** Every number is measured (printed by a script whose output is stored on a sandbox branch, section 7) unless it is marked *estimated*, in which case its basis is given. Wall times were mostly taken with several jobs sharing a 4-core, 15 GB machine and are good to ±30-50%; iteration counts, call counts, tape sizes and ratios within one experiment are the reliable comparisons. The WCPO lever runs and the state-space prototype ran one job at a time.

**Models.** *io-yft*: Indian Ocean yellowfin, 256 quarterly recruitment deviations, 52-53 other parameters, Dirichlet-multinomial length compositions. *WCPO bigeye*: the bundled `opal_baseline` model, 268 quarterly deviations, 26 other parameters, 1194 weight and 568 length compositions. Opakapaka (75 deviations), NPO swordfish (46) and EPO bigeye (187) were used for cross-checks. WCPO quantities in this document compare formulations of a bundled evaluation model; none is an assessment result.

**Engines.** The first io-yft runs, the engine validation, the bias-adjustment runs, the engine-bug reproductions, the zero-cell checks and the independent review used opal `dev` 361e3e9. The synthetic scaling runs, the WCPO lever runs, the reduced-rank and per-year fits, the WCPO convergence and tape-reduction work and the WCPO MCMC pilot used b69f483b (0.2.3) plus the zero-cell patch. The state-space prototype is a standalone RTMB model, not opal.

**Terms.** *Penalised fit*: deviations estimated as fixed effects with a penalty, sigma_R fixed. *Laplace fit*: deviations integrated out as random effects; the "inner" problem is the solve for the deviations, the "outer" iterations move the other parameters. *Tape*: the recorded sequence of operations that automatic differentiation works on; its length drives time and memory. *k*: the number of recruitment deviations.

## 1. Summary

1. **A handful of computational changes are clear wins.** They were established by prototyping and have little or no downside: restart the final model build from the fitted deviations instead of from zero (#350; this, with the harvest-rate cap, is why the default random-effect fit of io-yft failed after 3.8 h); Hessian compression for the dense Laplace Hessian (io-yft random-effect build 1.4 GB instead of at least 12.8 GB); skipping zero-count composition cells (objective identical, tape -7 to -25%); three rewrites of the likelihood and dynamics code (objective identical, WCPO tape a further -44%, one outer iteration 108 -> 61 s); a fast Laplace driver (io-yft 13 outer iterations and 493 s against 133 and 4764 s); and fast standard errors (about 2 min instead of about 50, estimated). Two caveats belong with them. The zero-cell skip needs a build-purpose argument so that OSA residuals and simulation keep the full likelihood. The fast driver's gain is model-dependent (about 10 times on io-yft, none on WCPO bigeye) and it needs a final gradient check.
2. **With those done, opal is in a reasonably good place computationally for today's models** (about 250-400 recruitment deviations). Cost with dense recruitment random effects grows as about k^2, but at 300-400 time steps one outer iteration is about 50-100 s (estimated, ±30%, before the rewrites), so a fit takes 15 min to 2 h. Future models with several sets of random effects (spatial recruitment, two-dimensional selectivity deviations, time-varying parameters) are where k^2 would bite: in the prototype, four random processes per step cost 15.9 s per iteration at 256 steps and 93 s at 500, against 1.5 s and 4.2 s with one.
3. **WCPO bigeye is an identifiability problem, not a computational one.** With quarterly deviations and sigma_R estimated no Laplace fit converged, and the cause is not the tape size. The data curvature of some within-year contrasts between adjacent quarters is negative, so only the prior keeps the inner problem well posed, and only below a sigma_R of about 0.75-0.8; two selectivity parameters are flat as well. One deviation per year converges with sigma_R estimated, as does every reduced-rank basis tried; priors on, or fixing of, the two selectivity parameters address the second problem.
4. **Bayesian capability is within reach.** io-yft MCMC works today (4 chains x 1500 iterations in 87 min, max R-hat 1.042, 0.95% divergences). The WCPO pilot produced no draws in 2 h, for the same identifiability reason and because 26 of its sampled parameters have no proper prior. What is needed: priors formalised (a proper prior on everything sampled, no optimiser bounds), simulation fixed for models with random effects, and prior sampling, pushforward and prior predictive checks.
5. **Recruitment bias correction must change.** The Methot-Taylor ramp is right for penalised fits only; Laplace and MCMC fits need b = 1; the default for the initial deviations must be aligned with the main one; and the adjustment must follow the deviation structure (a deviation fixed at 0 needs b = 0). On io-yft the three estimation modes then agree: B0 within about 1%, MSY within 2.5%.
6. **Two design questions remain, neither blocking** (section 3): how the harvest-rate cap is handled when catch is conditioned on, and whether to build a state-space mode. For the second it is enough that stage 1b writes the dynamics as a per-step transition with observations indexed by event; the mode can then be added later.

## 2. Work plan

"Now" means a 0.2.x maintenance release or a stage 1a follow-up, with no change to the model contract (v6). "To be filed" means no opal issue exists yet; text is drafted for items 2, 3, 4, 8 and 16 and for the comment on #340 (section 7).

### 2.1 Now: 0.2.x or stage 1a

| # | item | what changes | evidence | downside or cost | depends on | issue |
|---|---|---|---|---|---|---|
| 1 | Attach retry from the fitted modes | `opal_fit()`'s final build starts from the fitted deviations, not from 0 | the io-yft reproduction at the Laplace optimum: NaN from deviations at 0, 12429.26447 from the modes (section 4.1) | none: identical by construction whenever the attach succeeds | | #350 |
| 2 | Simulation for models with random deviations | `simulate()` works when deviations are random effects | it errors for every such model on b69f483b | none known; it is the prerequisite of self-tests of the Laplace approximation and of prior predictive checks | | to be filed |
| 3 | Bias adjustment by estimation mode | a Methot-Taylor helper for penalised fits; random-effect and MCMC fits with a ramp below 1 warn and reset to b = 1; `init_bias_adj_a` default aligned with `bias_adj_y` | the io-yft fits by mode, the independent review's toy model with known truth, and the four models that carry SS3 ramps (section 4.7) | random-effect fits of the four ramped models move B0 by 2-9%; NEWS entry and re-rendered vignettes; penalised fits unchanged unless the helper is used | | to be filed (two drafts) |
| 4 | Zero-count composition cells skipped in estimation builds | cells with zero observed count leave the tape; OSA and simulation always build the full likelihood | the zero-cell checks on five models and the WCPO lever runs: objective identical (relative 3e-15), tape -7 to -25% (section 4.2) | exact only while predicted compositions are renormalised to sum to one (keep a test); needs the build-purpose switch | | to be filed |
| 5 | Fast Laplace driver | warm start from the penalised fit with its deviations as the inner start, scaled `nlminb` with exact bounds, Hessian compression on, a final gradient check on the unscaled problem with a restart | the driver comparison on five models (section 4.2) | gain is model-dependent: io-yft 133 -> 13 iterations, none on NPO swordfish or WCPO bigeye; EPO bigeye stopped early | 1 | #340 (comment to be posted) |
| 6 | Fast standard errors | Schur-complement SEs with a two-gradient correction for variance parameters | the independent review's comparison with sdreport on io-yft: all 53 SEs within 0.89-1.06 | without the correction log sigma_R is 30% too large | 5 | with 5 |
| 7 | Identifiability diagnostic | report the inner Hessian's smallest eigenvalues and each deviation's data curvature | the WCPO convergence work (section 4.3) | would have named the WCPO problem in minutes (estimated; assumes one steady inner Hessian plus a 268 x 268 eigen-decomposition) | 5 | with 5 |
| 8 | MCMC without optimiser bounds | no bounds; a classed error for a sampled parameter without a proper prior; dense metric from the fitted Hessian; the share of draws outside the fit's bounds reported with its effect on B0 and depletion | the io-yft MCMC runs and the WCPO MCMC pilot (section 4.6) | until the harvest cap lands, draws that reach infeasible catch give NaN, which NUTS records as divergences (say so in the output); data-poor selectivity needs priors or fixing first | 1 | to be filed |
| 9 | Priors on, or fixing of, flat selectivity parameters | model set-up, not engine: WCPO bigeye's `par_sel[16]` and `[19]`; fleets without compositions; logistic widths below a bin | the WCPO convergence work and the io-yft MCMC runs | a modelling choice per stock | | none needed |

Until the deviation map of stage 1b exists, the practical advice for a quarterly model whose Laplace fit will not converge is: fix sigma_R, or fit it by profile over a few values, and check the inner Hessian's smallest eigenvalue at each.

### 2.2 Stage 1b (new engine), in this order

| # | item | what changes | evidence | downside or cost | depends on | issue |
|---|---|---|---|---|---|---|
| 10 | Tape-lean observation likelihoods | composition likelihood as one matrix product per fishery with constants built in R; vectorised population loop; batched length-to-age conversion; catch at age only where a composition uses it; the plain form kept as a reference test | the WCPO tape-reduction work: objective identical to 3e-12, WCPO tape -44%, io-yft -58% (section 4.2) | the likelihood rewrite covers the multinomial only; the population-loop rewrite assumes selectivity and weights constant over years. Retrofitting into 0.2.x would give WCPO-size models -44% per iteration two to three months earlier (estimated, from the stage 1b target of end of February) but the loop rewrite would be discarded; only the multinomial rewrite (-25% WCPO tape) is a candidate for 0.2.x if WCPO work cannot wait | | to be filed |
| 11 | Build-purpose argument | estimation, diagnosis or reporting is an explicit argument of the runtime builder and carries the zero-cell skip; Hessian compression is a per-build setting chosen from the Hessian's density | the zero-cell checks; the state-space prototype (first Hessian 20 s with compression off against 1,756 s on at 2,000 steps) | none; protects the invariant that OSA and simulation use the full likelihood | 4 | to be filed |
| 12 | Per-step state transition | dynamics written as N(t) = f(N(t-1), theta), observations indexed by event, process deviations addressable by a density | the state-space prototype (section 4.5); the design document's event walk | none now; it is what keeps the state-space question open (section 3.2) | | part of the stage 1b engine issues |
| 13 | Catch equation with a cap that caps | no harvest rate at or above 1 and no negative numbers at age for any parameter value; target at most 5% tape | the engine-bug reproductions (section 4.1); design question in section 3.1 | the measured candidate costs tape +49% (opakapaka), +28% (bundled io-yft), +9.6% (WCPO), so a cheaper form is needed; slack fits either stay bit-identical or change at rounding level (state which) | catch-equation design | #351 |
| 14 | Recruitment deviation map | `rdev = M z`, with M built in R from the configuration and a density on z: per step (identity), per year (indicator), per event; a window option (chosen deviations tied to a neighbour or year, or fixed at 0); bias adjustment computed from the map (sigma_R^2 diag(M M'); 0 for a deviation fixed at 0) | the WCPO one-deviation-per-year fit (converged with sigma_R estimated); the data-curvature maps (sections 4.3, 4.4) | the random-effect vector changes length and name, so model contract v7 (align with the bump planned for the new engine); which window treatment is best was not compared. Per year is the WCPO fix and should ship first | 12 | to be filed |
| 15 | Composition floor in proportion units | `lf_addtocomp` added after normalisation | found outside this study; listed because it changes the same normalisation step that item 4 relies on | objectives of existing fits change slightly | 10 | #352 |
| 16 | Prior machinery | priors formalised; `opal_prior_sample()`; prior pushforward of B0, depletion, MSY and trajectories with the share of draws in which catch exceeds the stock; prior predictive checks; prior-posterior contraction | the WCPO MCMC pilot (26 parameters without a proper prior) | one dynamics pass per draw | 2, 8, 13, 14 | to be filed |

### 2.3 Later or optional, each behind a gate

| # | item | gate | why optional | issue |
|---|---|---|---|---|
| 17 | Smooth reduced-rank bases (AR(1) eigenbasis, B-spline) as further maps in item 14 | a sigma_R convention and bias adjustment from the map are implemented; projections beyond the series are defined; a simulation test shows B0 unbiased at the chosen rank | not needed for cost at 300-400 steps; at ranks 20-40 they move B0 and lose about half the quarterly variance; AIC says the data like autocorrelation, which an AR(1) density on full-rank deviations would also give, at dense cost | to be filed |
| 18 | MULTIFAN-CL-style penalised polynomial recruitment | wanted for replicating MULTIFAN-CL assessments through the converter | fits in seconds, but a global polynomial tracks recruitment worse than local bases and gives no sigma_R | to be filed |
| 19 | State-space mode (numbers at age as random effects) | a prototype with opal's known-catch harvest rate and the new cap under random states converges and stays banded; simulation and OSA work in it | needed when several random processes per step are wanted; unmeasured main risk (section 3.2) | to be filed |
| 20 | Parallel inner-Hessian columns | measured on io-yft and WCPO first | divides the constant by the core count at best; unmeasured | none |
| 21 | Another back end | a like-for-like compiled-TMB comparison | not tested by anything in this study | none |

## 3. The two design questions

### 3.1 The harvest-rate cap (#351)

**The problem.** opal solves each fishery's harvest rate from known catch and penalises 1 - sum F with `posfun()`. The penalty is added but the capped value is discarded, so when catch demands more than the stock, harvest rates pass 1, numbers at age go negative and the objective is NaN. At io-yft's Laplace optimum with deviations set to 0 the largest harvest rate is 6.66 and 701 numbers at age are negative. Fitted models are not affected (a candidate fix changes none of 25 stored fits; objective difference exactly 0). It matters for inner solves started far from the modes, for MCMC without bounds and for any state-space mode.

**Options.**

| option | what it does | cost or limit |
|---|---|---|
| Per-age smooth cap in the present catch equation (the measured candidate) | rescales fishery rates so the total stays below 1; slack fits bit-identical | tape +49% (opakapaka), +28% (bundled io-yft), +9.6% (WCPO); over the 5% target |
| A cheaper cap in the present catch equation | cap applied more coarsely | meets the target only at the price of rounding-level changes to slack fits; not prototyped |
| Baranov catch with F estimated | survival is an exponential and cannot go negative; the Baranov design already specifies a smooth cap on F and a catch penalty | solves the problem only where F is estimated |
| Baranov catch with catch conditioned on (known catch, F solved) | F is solved from catch each step | an infeasible catch still exists, so the solver needs its own cap or penalty; not prototyped |

**What keeps it open.** The cost of the only measured form; the coupling with the catch-equation choice; whether slack fits must stay bit-identical; and that no form has been tried with catch conditioned on, with or without random states.

**When it must be decided.** With the stage 1b catch-equation design (item 13), and before unbounded MCMC is described as clean or a state-space prototype is run on opal's dynamics. It does not block the "now" items. Until it lands, the prior pushforward (item 16) flags infeasible draws through the share of draws in which catch exceeds the stock, and the MCMC output should say that such draws appear as divergences. Whether any of io-yft's 0.95% divergences are of this kind was not checked.

### 3.2 State-space

**The question.** In a state-space formulation the numbers at age are random effects with process error, so each step depends only on the previous one and the inner Hessian is banded instead of dense. In the prototype the cost is linear in the number of steps (exponent 1.04) where the present form is quadratic (about 2).

**Options.**

| option | what it means now | what it leaves for later |
|---|---|---|
| Keep the door open (recommended) | stage 1b writes the dynamics as a per-step transition N(t) = f(N(t-1), theta) with observations indexed by event (item 12). The per-step tape reuse considered in the tape-reduction work (not tried) wants the same structure | a state-space mode (N as random effect, process error) can be added without another engine rewrite |
| Build the mode in stage 1b | a state array, a second variance (sigma_N) and an initial SD in the configuration; stored fits change layout | a first model behind an option is 300-500 lines changed plus tests; the full change is a multi-PR milestone of several weeks (the prototype author's estimate) |
| Not at all | nothing | several random processes per step stay at k^2 cost with k a multiple of the steps |

**What keeps it open.** The evidence is a prototype with Baranov catch and estimated F, 12 ages and simulated data from one seed. The known-catch case with a cap under random states, which is opal's case, was not prototyped and is the main risk. Bias adjustment by mode would have to be measured again, and MCMC over about 7,200 states (io-yft) was not run.

**When it must be decided.** Only the transition form must be decided now, at the start of the stage 1b engine. At 300-400 steps with recruitment as the only random process there is no cost reason to build the mode; it becomes worth its gate prototype (item 19) when a model with several random processes per step is wanted.

## 4. Evidence by question

### 4.1 Is Laplace fast enough, and for how many random effects?

**Why the default io-yft fit failed** (engine validation; engine-bug reproductions; independent review). From the default start the random-effect fit ran 3.8 h and then failed in the final model build. At the Laplace optimum, the objective evaluated from deviations at 0 is NaN (largest harvest rate 6.66, 701 negative numbers at age); from the fitted modes it is 12429.26447 in about 4 s. `opal_fit()`'s final attach rebuilds from 0. The failure is two engine bugs, not the Laplace approximation: the attach restart (#350) and the harvest-rate cap that adds its penalty but discards its capped value (#351). The 3.8 h run's own end point was not saved, so the failure is reproduced at the optimum, not at its last iterate. From the default start the outer path is slow in any case: after 60 min and 51 gradient calls, log B0 was still 20 SE from the optimum. The cap fix changes none of 25 stored fits (objective difference exactly 0); the attach retry is identical by construction whenever the attach succeeds.

**With a warm start and a scaled optimiser the io-yft Laplace fit takes 13 outer iterations and 493 s** (driver comparison in section 4.2).

**Scaling with the number of deviations k** (synthetic scaling runs: io-yft extended by mirror-tiling its series, costs at fixed parameters, no fits).

| k | tape lines | peak memory GB | steady inner Hessian s | gradient s | outer iteration s |
|---|---|---|---|---|---|
| 256 | 948,691 | 1.43 | 3.9 | 22.9 | 34.5 |
| 512 | 1,842,986 | 2.36 | 14.7 | 109 | 185 |
| 1024 | 3,731,971 | 4.49 | 63.0 | 449 | 675 |
| 2048 | 7,208,136 | 8.35 | 235 | about 1,600 (estimated at k = 2000) | about 2,400 (estimated at k = 2000) |

Exponents over the four sizes: steady Hessian 1.99 (1.87-2.11), first Hessian 2.01, tape 0.98, memory 0.86, build 2.09. The inner Hessian is 97-99% dense, because every deviation affects every later number at age. Inner Newton iterations do not grow with k (11-13). A fit over the smaller range k = 32-256 gives about k^1.5, because the Hessian does not yet dominate there; k^2 is the order to plan with. The state-space prototype's present-form comparison reproduces it on a different, lighter model (exponent 2.03), so the order belongs to the formulation. The zero-cell skip multiplies the outer iteration by 0.76-0.84 at k = 256-1024.

Reading (estimated, from the scaling runs): practical to about k = 500; at 1000 about 2.2 h per fit with 13 iterations; 2000 not practical. These assume iteration counts do not grow with k, and the counts seen range from 13 to 154.

**At the expected horizon of 300-400 steps** (estimated; interpolated between the 256 and 512 points): about 50 s (300) to 100 s (400) per outer iteration on an io-yft-like model, ±30%, before the tape rewrites. A 15-70 iteration fit is then 15 min to 2 h. The rewrites cut an iteration by 31% on io-yft and 44% on WCPO. Cost order is not the binding limit at this horizon; iteration count and well-posedness are.

**Several random processes per step** (state-space prototype's present-form runs, section 4.5): with four random processes (k = 4 T) an outer iteration takes 15.9 s at 256 steps and 93 s at 500, against 1.5 s and 4.2 s with one; a full fit with four took 57 iterations and 741 s. These are times of a light prototype model; in opal the tape per step is about 6 times larger.

Figures here: cost and memory against k (`scaling.png`); memory of the random-effect build with and without compression (`fig2-memory-re-build.png`).

### 4.2 Which levers help, and are they exact?

| lever | exact? | effect | experiment |
|---|---|---|---|
| Hessian compression (`tmbad.sparse_hessian_compress = 1`) | yes: same objective (checked with 40 random deviations) | io-yft random-effect build 1.4 GB instead of at least 12.8 GB; WCPO 2.77 GB, against a failed build without it (9.2 GB resident at the 13 GB address-space cap; killed at 15 GB without the cap) | first io-yft random-effect run; WCPO lever runs |
| zero-count composition cells skipped | yes: objective identical (relative 3e-15), gradient 3e-12 | tape -24% (io-yft, Dirichlet-multinomial), -23% (WCPO), -7 to -15% (other models); WCPO Laplace gradient 46.0 -> 35.0 s, memory 3.82 -> 2.97 GB | engine validation; WCPO lever runs; independent review |
| tape rewrites: composition likelihood as one matrix product per fishery, vectorised population loop, batched length-to-age conversion | yes: objective identical to 3e-12 | WCPO tape 2.86 M -> 1.60 M lines (-44%), io-yft 0.82 M -> 0.35 M (-58%); WCPO objective call 35.9 -> 17.2 s, gradient 72.5 -> 44.0 s, one iteration 108 -> 61 s, memory 3.0 -> 1.6 GB; io-yft iteration 17.5 -> 12.0 s | WCPO tape-reduction work |
| fast driver | same optimum where both converge | io-yft 133 -> 13 iterations; none on NPO swordfish or WCPO | engine validation; WCPO lever runs |
| Schur SEs with the two-gradient correction | within 0.89-1.06 of sdreport's | about 2 min instead of about 50 (estimated) | independent review |
| harvest-cap candidate fix (not adopted) | bit-identical on slack fits | tape +49% opakapaka, +28% bundled io-yft, +9.6% WCPO | engine-bug reproductions |

Timings of the WCPO lever runs and of the tape-reduction work come from different machines (the second is about 2 times slower); compare ratios only.

**Limits of the exact reductions.** The zero-cell skip is exact only while predicted compositions are renormalised to sum to one. In the WCPO tape before the rewrites, weight compositions are 58.6%, length compositions 14.5% and dynamics, growth and selectivity 26.4%; after them the compositions are 90%. About 4 tape lines per composition cell remain, so models with many composition cells stay large. The likelihood rewrite covers the multinomial only; the population-loop rewrite assumes selectivity and weights constant over years. Neither lever changes iteration counts or the k^2 order; together they are worth about half of each Laplace call.

**OSA and simulation under the zero-cell skip** (zero-cell checks; independent review). OSA residuals were checked only for equality with and without the skip, on two composition rows, through the building block of the random-effect branch (`oneStepPredict`) on a fixed-effect model. The build-purpose switch is therefore defensive: it guarantees the invariant instead of relying on that check.

**Laplace drivers** (engine validation; independent review; WCPO row from the lever runs on b69f483b with the zero-cell skip on). *Plain driver*: `nlminb` on the Laplace objective. *Fast driver*: warm start from the penalised fit, `nlminb(scale = 1/SE)` from the penalised Hessian, exact bounds, TMB's inner solver, Hessian compression.

| model | deviations | plain driver: iterations, time | fast driver: iterations, time | reading |
|---|---|---|---|---|
| io-yft | 256 | 133, 4764 s | 13, 493 s | same optimum (parameters within 0.0004 SE), both from the same warm start; the plain run had bounds on 2 of 53 parameters |
| opakapaka | 75 | 60, 29 s | 14, 5.7 s | same optimum |
| NPO swordfish | 46 | 153, 58 s | 154, 49 s | no gain in iterations; ends 0.13 lower; 4-5 parameters at bounds |
| EPO bigeye | 187 | capped at 90 min | 70, 3128 s | fast driver stopped 0.56 above the best objective, max gradient 0.018 |
| WCPO bigeye | 268 | capped at 12 iterations (default driver) | 36, 7330 s, stopped | no optimum (section 4.3) |

The scaling helps where the penalised Hessian is a good guide (io-yft, opakapaka) and not elsewhere. A scaled driver needs a final gradient check on the unscaled problem and a restart or Newton step when it fails. Final gradients of Laplace fits in this study are 0.001-0.03 (one fit 0.10): the Laplace gradient carries noise of about 0.01 from the inner tolerance, so a criterion of 1e-3 is not met without tightening the inner solve.

**Standard errors** (independent review). Schur-complement SEs take seconds and are within 9% of sdreport's for 52 of 53 parameters, but 30% too large for log sigma_R (0.1055 against 0.0814). Replacing that row and column by a central difference of the Laplace gradient (2 gradient calls, 106 s) gives 0.0806, and all 53 SEs within 0.89-1.06 of sdreport's. sdreport took about 50 min (estimated, from the first io-yft run).

**Compression is a per-build choice.** It is needed for the dense Hessian of the present formulation (memory) and harmful for a sparse one: in the state-space prototype the first Hessian took 20 s with compression off against 1,756 s with it on at 2,000 steps.

Figures here: WCPO and io-yft tape share by component, before and after the rewrites (`fig-tape-share-by-component.png`); WCPO time per configuration and memory with and without compression (`fig-time-per-configuration.png`).

### 4.3 Why does WCPO bigeye fail, and what fixes it?

**With the levers, no quarterly fit with sigma_R estimated converged** (WCPO lever runs, idle machine). The penalised refit reproduces the stored fit (objective 4087.164083, sigma_R 0.6 fixed, 75 s). Laplace with sigma_R free, compression and zero-cell skip on: one outer iteration about 3.4 min and 2.8 GB.

| run | iterations, time | Laplace objective | max gradient | inner Hessian smallest eigenvalue | sigma_R at stop |
|---|---|---|---|---|---|
| start (penalised fixed effects) | | 4029.144 | 23.3 | 0.87 | 0.6 |
| fast driver, stopped by judgement | 36, 7330 s | 4022.819 | 2843, growing for 9 calls | 0.0088 | 0.804 |
| default driver, capped | 12, 2917 s | 4025.279 | 7.1 | | |
| fast driver with scales capped at 1, capped | 17, 3007 s | 4024.930 | 10.5 | 0.35 | 0.723 |

At the fast driver's end the analytic gradient (-2843) and a central difference (+306) disagree. None of these points gives an estimate.

**Diagnosis** (WCPO convergence work).

* The smallest inner-Hessian eigenvalues belong to contrasts between adjacent quarters inside a year in mid-series (2004 Q1 against Q2 with loadings 0.73 and -0.67; 2002 Q1-Q3; 1999 Q4-2000 Q3). Their share in the last 8 quarters is 0.00. Data curvature there is negative (0.866 - 1/0.6^2 = -1.9 at the start), so only the prior keeps the inner problem convex.
* A sigma_R scan at the penalised fixed effects: Laplace objective 4031.957, 4030.917, 4031.013, 4031.850 at sigma_R 0.60, 0.65, 0.70, 0.75; smallest inner eigenvalue 0.867, 0.612, 0.440, 0.329; non-finite Hessian at 0.80. The profile minimum (0.65-0.70) lies close to where the inner problem breaks down, so a fit with sigma_R free drifts there.
* The Laplace objective is sharply curved in the fixed effects: a step of 3e-3 along the gradient changes 0.5 log det of the inner Hessian by 0.27; finite-difference checks hold only at h <= 1e-5 (both measured with sigma_R fixed). The cause was not found.
* The fixed-effect Schur complement has two flat directions, `par_sel[16]` and `[19]` (eigenvalues 0.00074 and 0.0029; condition 2.7e6). They are not what stops convergence (the refit with sigma_R alone fixed, below, reached the same objective without them, at its cap).

**Refits that separate the fixes** (WCPO convergence work; fast driver, reduced-tape engine except the first row, run side by side at load 2-6).

| what is held | convergence | objective | B0 | depletion |
|---|---|---|---|---|
| last 8 deviations at 0 | cap, not converged; sigma_R 0.645 | 4029.909 | | |
| last 8 deviations and `par_sel[16]`, `[19]` | cap, not converged; sigma_R 0.714, rising | 4029.366 | | |
| last 8 deviations, `par_sel[16]`, `[19]` and sigma_R = 0.6 | converged: 31 iterations, max gradient 8.7e-4 (2.7e-5 after a Newton step), Hessian positive definite (at h = 1e-5) | 4030.3455 | 775,520 | 0.187 |
| `par_sel[16]`, `[19]` and sigma_R = 0.6; all 268 deviations free | `nlminb` convergence in 28 iterations; projected gradient 3.6e-3; Schur Hessian indefinite (-0.74), one selectivity parameter at a bound | 4027.3260 | 751,290 | 0.1837 |
| sigma_R = 0.6 alone | cap (45 min), gradient 0.36 | 4027.3261 | 751,420 | 0.1838 |

The objective of the third row is not comparable with the last two (8 fewer free deviations). The last two reach the same objective and quantities, so fixing sigma_R is what matters. The claim rests on that agreement, not on strict convergence criteria: only the third row meets them, and it holds eight deviations and two selectivity parameters as well. That row used b = 1 for the 8 deviations held at 0, which puts those recruitments 16.5% below the stock-recruit curve (effect on B0 and depletion not measured). The penalised fit gives B0 872,992 and depletion 0.197.

**One deviation per year converges with sigma_R estimated** (the WCPO one-deviation-per-year fit). Every quarter of a year takes that year's deviation (67 instead of 268), through a year-indicator matrix, because b69f483b does not run `recruitment(deviations = "per_year")`.

* Convergence: `nlminb` code 0 in 70 iterations, 2179 s at load 4-5 (about 31 s per iteration); max gradient 0.0031 (0.0246 after a restart: gradient noise); Schur Hessian positive definite (0.34-4051).
* Inner Hessian at the optimum: smallest eigenvalue 4.06, condition 590, against 0.0088 and 1.2e5 at the quarterly fast-driver stopping point. Tying the quarters of a year removes the near-singular directions that the diagnosis identified; the two experiments agree.
* Fit: objective 4025.865, within the range of the reduced-rank fits (4023.1-4026.9; no converged quarterly fit exists to compare). The within-year contrasts are 17% of the variance of the penalised quarterly deviations.
* Quantities: sigma_R 0.419 (SE 0.123; the SD of annual deviations, not comparable with the quarterly 0.6), B0 790k, depletion 0.198.

**Every reduced-rank basis tried also converged with sigma_R estimated** (60-131 iterations, 7-37 min under load, max gradient 0.001-0.012; section 4.4). Several of those fits have a non-positive-definite fixed-effect Hessian from the flat selectivity direction, which is the second identifiability problem and is addressed by priors or fixing (item 9).

**The converged alternatives side by side.** No free quarterly Laplace fit exists to compare against. Objectives are comparable only within one prior structure.

| fit | sigma_R | convergence quality | objective | B0 | terminal depletion |
|---|---|---|---|---|---|
| penalised quarterly | 0.6 fixed | converged | 4087.164 (joint) | 873k | 0.197 |
| Laplace, quarterly, 8 deviations and 2 selectivity parameters held | 0.6 fixed | strict criteria met | 4030.346 | 776k | 0.187 |
| Laplace, quarterly, 2 selectivity parameters held, all deviations free | 0.6 fixed | optimiser converged; Hessian indefinite | 4027.326 | 751k | 0.184 |
| Laplace, per year | 0.42 estimated | converged; Hessian positive definite | 4025.865 | 790k | 0.198 |
| Laplace, AR(1) basis (correlation 0.5), rank 20 / 40 | 0.60 / 0.52 estimated | converged; positive definite | 4026.9 / 4023.1 | 906k / 871k | 0.195 / 0.195 |
| Laplace, AR(1) basis (correlation 0.5), rank 40 | 0.6 fixed | converged (code 0, 57 iterations); max free gradient 2.6e-4 in one evaluation, no restart; 3 selectivity parameters at bounds; positive definite (0.24-1.4e4) | 4024.767 | 876k | 0.185 |
| Laplace, B-spline rank 40 | 0.46 estimated | converged; positive definite | 4018.5 (best AIC, 8091.1) | 670k | 0.181 |
| Laplace, polynomial rank 20 / 40 | 0.33 / 0.35 estimated | converged; Hessian not positive definite | 4028.2 / 4023.7 | 783k / 787k | 0.206 / 0.199 |
| penalised polynomial rank 20 / 40 | 0.6 fixed | converged; positive definite | joint, not comparable | 739k / 707k | 0.181 / 0.164 |

B0 ranges from 670k to 906k and depletion 0.172-0.233 across the Laplace reduced-rank fits (0.164 with the penalised polynomial). For this stock, the choice of recruitment structure moves B0 by more than the choice of estimation mode did on io-yft.

**How well the data inform each deviation.** Data curvature (inner-Hessian diagonal minus 1/sigma_R^2) is below 1 only at the ends: WCPO steps 1-20 (1952-1956) and 263-268 (2017 Q3-2018 Q4); io-yft the last 4 steps and scattered early ones (one early WCPO contrast, 1954 Q3/Q4, with data curvature about 0.5, is the exception to the ends-only pattern). A count rule (cohorts seen by 20 or fewer composition observations at selectivity above 0.1) picks a terminal window of 6 quarters on WCPO and 7 on io-yft (curvature below 1: 6 and 4) but misses WCPO's early window. These poorly informed deviations are held by the prior and are not the ill-posed directions, which sit where data curvature is largest (block medians 8-17; 22-48 at the largest loadings). A window option therefore addresses poor information, not WCPO's convergence; sigma_R, or tying quarters within a year, addresses convergence.

Figures here: data curvature per recruitment deviation, WCPO (`fig-deviation-informedness.png`); deviation windows by rule (`fig-window-wcpo.png`, `fig-window-ioyft.png`).

### 4.4 What do alternative recruitment parametrisations cost statistically?

The reduced-rank fits write `rdev = M z`, z ~ N(0, sigma_R^2 I), with a k x r matrix M in the data: the leading eigenvectors of an AR(1) correlation (0.5 or 0.9), cubic B-splines with a random-walk prior, orthonormal Legendre polynomials in time, a year-by-season polynomial tensor, and the year indicator of section 4.3. The prototype patch is 7 lines in `R/model.R`.

**Convergence and data fits first.** All io-yft fits that started converged (`nlminb` code 0, 72-117 iterations, max gradient 0.004-0.025, one B-spline rank-20 fit 0.10, Hessian positive definite). On io-yft, index and composition fits are unchanged from rank 20 up: log-CPUE residual RMSE 0.065-0.081 (0.065-0.075 for the AR(1) and spline bases) against 0.066 at full rank (0.097-0.100 at rank 10); composition RMSE 0.0776-0.0778 against 0.0778. WCPO convergence is in section 4.3.

**Computing cost** (load 1-7; the k = 2048 points inflated by up to 2 times).

| | outer iteration at k = 256 | at 1024 | exponent in k |
|---|---|---|---|
| full rank (with the zero-cell skip) | 26 s | 541 s | 2.18 (three sizes, wide interval) |
| rank 20 | 2.0 s | 9.5 s | 1.16 (1.07-1.25) |
| rank 40 | 3.8 s | 21 s | 1.07 (0.58-1.55) |
| rank k/12 | | 43 s | 2.13 (1.88-2.38) |

Cost is about linear in k at fixed rank and returns to k^2 if the rank grows with k. Memory is hardly relieved (7.0 against 8.35 GB at k = 2048) and the model build is not helped (exponent 2.2-2.4).

**What the basis smooths away.** Share of the variance of the full-rank deviations outside the span of M, io-yft, AR(1) basis with correlation 0.5: 0.51 (rank 20), 0.43 (rank 40), 0.23 (rank 80). WCPO, against the penalised deviations: 0.33 (rank 20), 0.24 (rank 40); per year 0.17. The retained part is the low-frequency series; quarter-to-quarter spikes are lost.

**Quantities, io-yft** (full rank: B0 2.305e6 and depletion 0.238 at sigma_R 0.6; 2.261e6 and 0.244 with sigma_R 0.456 estimated).

| basis | sigma_R fixed 0.6: B0 change, rank 20 / 40 | depletion, rank 20 / 40 | sigma_R estimated, rank 40: sigma_R, B0 change, depletion |
|---|---|---|---|
| AR(1), correlation 0.5 | +18% / +9% | 0.174 / 0.205 | 0.46, +2.5%, 0.222 (rank 80: 0.43, -1.2%, 0.244) |
| AR(1), correlation 0.9 | +32% / +17% | 0.170 / 0.184 | 0.29, -3.0%, 0.224 |
| B-spline | +26% / +16% | 0.180 / 0.186 | 0.67, +27%, 0.175 |
| polynomial, random coefficients | +28% / +12% | 0.185 / 0.217 | |
| polynomial, penalised fixed coefficients | +32% / +12% | 0.179 / 0.216 | |

So with sigma_R fixed at 0.6 a basis of rank 20-40 moves B0 by +9-32%; with sigma_R estimated the shift at rank 40 and above is -3% to +27% (the B-spline is the outlier, and gives +148% at rank 20). A rank of 10 is not usable (B0 4.9e6 to 8.7e6).

**Two confounds, not separated.** First, sigma_R changes meaning: AR(1) bases are not variance-preserving (the marginal variance of M z is 0.03-0.27 sigma_R^2 for correlation 0.5 at rank 20, 0.18-0.48 at rank 40), so estimated values (0.29 to 1.18) are not recruitment SDs. Second, all fits used b = 1, which is the right correction only when the marginal variance is sigma_R^2; with a basis it needs sigma_R^2 diag(M M'). Part of the upward B0 shift at fixed sigma_R may be this mismatch. It is not all of it, because the spline and polynomial bases, scaled to unit average variance, shift as much.

**Model choice.** AIC (fixed parameters only) prefers autocorrelated bases at rank 40-80 to independent full-rank deviations on io-yft (AR(1) with correlation 0.5 at rank 80: 24908.6 against 24964.5). This compares priors, not the approximation: it says the data prefer some autocorrelation in recruitment and that rank 10-20 is too small.

**One deviation per year** costs the within-year signal (17% of the variance of WCPO's penalised quarterly deviations) and changes sigma_R to an annual SD; its WCPO objective is within the range of the smooth bases. It has no smoothing across years and needs no new sigma_R convention beyond that.

**MULTIFAN-CL-style polynomials.** MFCL's orthogonal-polynomial recruitment builds monomials on [-1, 1] in year, season and region, orthonormalises their tensor products by Gram-Schmidt, estimates the coefficients as penalised fixed effects (no integration), and adds a penalty of 0.01 times the sum of squared coefficients per level, leaving the year intercept unpenalised. The polynomial basis fitted here spans the same space as MFCL's year basis but differs in its penalty: weight 1/(2 sigma_R^2) = 1.39 on rescaled coefficients, the intercept included, and one dimension over quarterly steps.

* Penalised fixed coefficients fit in 1 s (io-yft) and 6-7 s (WCPO) because there is no inner solve. On io-yft, both at sigma_R 0.6, B0 is within 0-3% and depletion within 0.006 of the random-coefficient fit. On WCPO the random-coefficient fits estimated sigma_R (0.33-0.35), so their 6-10% higher B0 and 0.025-0.035 higher depletion mix the integration with sigma_R.
* A global polynomial follows local recruitment swings worse than local bases: io-yft Laplace objective 12445.1 (polynomial, rank 40) against 12426.4 (AR(1), correlation 0.5) and 12425.2 (spline). It also puts 4-10 times sigma_R^2 of marginal variance at the ends of the series. This carries over to MFCL's form.
* The year-by-season tensor was worse still, but only under the single penalty used here; MFCL penalises each level separately, which was not tried.
* This route gives no marginal likelihood and no estimate of sigma_R.

Figures here: reduced-rank cost against k (`fig-cost-vs-k.png`); recruitment series, full rank against reduced rank, io-yft and WCPO (`fig-recruitment.png`).

### 4.5 Is state-space worth it?

The prototype is a purpose-built RTMB model, not opal: log numbers at age are random effects with process error. Quarterly steps, 12 ages, three fleets, Baranov catch with a random walk in log F, age compositions, simulated data, one seed. The "present form" (deviations random, numbers deterministic) is the same model for comparison.

**Fits.** State-space: 30 iterations, 3.2 s at 256 steps. Present form with four random processes: 57 iterations, 741 s. The state-space fits at 1000 steps and more recover the simulation truth within about 0.15 on the log scale.

**Cost order and sparsity** (one run at a time).

| | state-space | present form |
|---|---|---|
| inner Hessian | block-banded: a 15 x 15 block per step, coupled only to the next step; 0.6% nonzeros at 256 steps | 100% dense |
| steady Hessian exponent in steps T | 1.06 (1.04-1.09) | 2.03 (1.85-2.22) with k = T |
| outer iteration exponent | 1.04 (1.01-1.08), T = 256-4000 | about 2 (objective 1.96, gradient 2.00; outer 1.75, wide interval; T = 256-1000) |
| Cholesky factor nonzeros | proportional to T | k^2 |
| compression | off: first Hessian 20 s at T = 2000; on: 1,756 s | on, needed for memory |

**At 300-400 steps** (measured at 256 and 500; in between estimated, linear). Columns give T = 256 / 500.

| | state-space, log F random, compression off | state-space, F fixed, compression off | state-space at 300-400 (estimated) | present form, one random process (k = T) | present form, four random processes (k = 4T) |
|---|---|---|---|---|---|
| build (`MakeADFun`) | 0.23 / 0.41 s | 0.20 / 0.39 s | 0.3 s | 0.21 / 0.36 s | 0.23 / 0.41 s |
| first Hessian (one-off taping) | 2.2 / 4.4 s | 1.2 / 2.6 s | 2.6-3.5 s | 2.1 / 8.2 s | 11.7 / 53 s |
| steady Hessian | 0.011 / 0.022 s | 0.007 / 0.013 s | 0.013-0.018 s | 0.13 / 0.51 s | 1.19 / 5.85 s |
| outer iteration | 0.11 / 0.23 s | 0.065 / 0.14 s | 0.13-0.18 s | 1.5 / 4.2 s | 15.9 / 93 s |
| peak memory | 0.72 / 1.15 GB | 0.57 / 0.81 GB | 0.8-1.0 GB | 0.37 / 0.48 GB | 0.56 / 1.27 GB |

Set-up cost is small at this horizon if compression is off; with it on, the first Hessian is 21 s at 256 steps and 100 s at 500.

At 300-400 steps the state-space form is roughly 20-30 times cheaper per iteration than the present form with recruitment as the only random process (like for like, fishing mortality fixed in both: 0.065 against 1.5 s at 256 steps, 0.14 against 4.2 s at 500), and over 100 times with four random processes per step (first against last column). These are the prototype's times. In opal the tape per step is about 6 times larger (about 3,700 lines against 600) and the state has 28 or more ages against 12, so a state-space opal would cost several times more per step (estimated), still linear.

**The answer.** Not for recruitment deviations alone at 300-400 steps, where the present form is affordable. Yes, in principle, for several random processes per step, where it is the only route measured here that stays linear. Its evidence is a prototype with a catch equation opal does not have.

**What opal's dynamics would need** (estimated: the prototype author's reading of the b69f483b code; nothing implemented).

1. **Catch.** opal solves each fishery's harvest rate from known catch and penalises 1 - sum F with `posfun()`. With random states this is a steep penalty on a function of the random effects. The prototype used Baranov with estimated F and did not cover the known-catch case; it is the main risk and is tied to #351.
2. **Observation models.** The index likelihood already reads numbers by step. Compositions use catch at age within a year, which keeps the band narrow.
3. **Process variances.** A second variance (survival process error, sigma_N) joins sigma_R; bias adjustment becomes a correction on the mean of the age-0 transition and its behaviour by mode would have to be measured again.
4. **Initial state.** The equilibrium becomes the prior mean of the first state.
5. **Simulation and OSA.** Simulation needs the transition written as a time loop; OSA refits should be cheap with a sparse Hessian (not measured).
6. **MCMC.** Joint sampling faces about 28 x T states (about 7,200 for io-yft) instead of T deviations, with two variance parameters; not run.
7. **Configuration and contract.** A state array, sigma_N and an initial SD; stored fits change layout.

Figures here: state-space cost against steps (`cost-vs-T.png`); sparsity pattern at 256 steps (`sparsity-T256.png`).

### 4.6 Is MCMC viable?

**io-yft: yes, with a dense metric and no optimiser bounds** (first io-yft MCMC run; engine validation; independent review). Joint NUTS over deviations and other parameters, SparseNUTS, sigma_R fixed at 0.6 unless stated.

| run | max R-hat | min bulk / tail ESS | divergences | draws outside optimiser bounds | leapfrog steps per draw | wall time |
|---|---|---|---|---|---|---|
| dense metric, no bounds, 3 x (500 + 1000), default adapt_delta, all 308 parameters | 1.476 (one fishery's selectivity; B0 and depletion 1.001-1.002) | 6 / 16 | 5.2% | 24.5% | 60-64 | 2867 s |
| as above with sigma_R sampled, 4 chains | 1.092 | 31 / 51 | 2.0% | 24.8% | 63 (one chain 127) | 3799 s |
| dense metric from the fitted Hessian, fisheries 14 and 15 fixed, 4 x (500 + 1000), adapt_delta 0.9 | 1.042 | 113 / 63 | 0.95% | 22.7% | 126 | 5211 s |
| same plus five logistic widths fixed (one seed) | 1.090 | 35 | 1.18% | 13.7% | 62-126 | 4035 s |
| `opal_mcmc()` as designed: diagonal (stan) metric with bounds | not finished | | | | | warm-up 100 of 400 after 33 min; about 8 h (estimated) |

* SparseNUTS 1.0.2 refuses bounds with a dense metric, so `opal_mcmc(metric = "dense")` stops today.
* The draws outside the optimiser's box are in `log_lf_tau` of fleets with little composition data (below -9) and logistic selectivity widths (beyond ±7). opal's priors there are proper (normal, SD 2). Keeping only the in-box draws moves B0 and depletion by 0.00-0.02 posterior SD.
* The first run's B0 and depletion agree with the better-mixed third run within 0.21 posterior SD in log B0. Its caveat is the 5.2% divergences.
* No funnel in sigma_R on io-yft: `log_sigma_r` R-hat 1.002, bulk ESS 954. The slow parameters are selectivity (fisheries 5, 14, 15).
* One seed per configuration. No NUTS run on a model with a bias ramp. Log sigma_R has no prior in the sampled model (flat on the log scale).
* Opakapaka for comparison: 4 x 1500 in about 1 min, max R-hat 1.006-1.014.

**Laplace against NUTS on io-yft, same model** (independent review).

| quantity | Laplace | NUTS (mean; SD) | difference |
|---|---|---|---|
| log B0 | 14.6311 (SE 0.0474) | 14.6247; 0.0480 | +0.13 SD from the marginal mode |
| log sigma_R | -0.7853 (SE 0.0814) | -0.7613; 0.0836 | -0.17 SD from the marginal mode |
| terminal depletion | 0.2437 (plug-in) | 0.261; 0.026 (mode 0.259, median 0.260) | 0.6-0.7 SD below |

The Laplace SEs are within 3% of the posterior SDs. The depletion gap is not mode against mean (the posterior is nearly symmetric); it is a nonlinear function evaluated at shrunk deviations. A marginal estimate from a Laplace fit needs `sdreport(bias.correct = TRUE)` or draws. This check rests on one data set; no simulation test of the Laplace approximation was run.

**WCPO bigeye: not yet** (WCPO MCMC pilot). Two chains, dense metric from the penalised Hessian, adapt_delta 0.9, no bounds, sigma_R fixed 0.6: stopped at the 2 h cap with both chains at warm-up iteration 150 of 400 (about 30 s per iteration over the first 50, 42 s on average over 150). There is no R-hat, ESS, divergence or out-of-bounds result.

* Joint gradient 0.023 s alone, 0.042 s inside a chain; so about 1,000-1,200 gradients per warm-up iteration on average (estimated; inferred from wall time, not counted).
* The penalised Hessian is positive definite with condition 5.3e7 (io-yft's metric: eigenvalues 0.59 to 1.0e5).
* 26 sampled parameters (log B0, 4 log q, 21 selectivity) have no proper prior; the model's `priors` list is empty. The posterior may be improper in those directions, and the rule of a proper prior on every sampled parameter would have stopped this run before it started.
* sigma_R was fixed, so the pilot says nothing about a sigma_R funnel on the stock whose Laplace fit fails through sigma_R.

**Cost per draw by size.**

| model | sampled parameters | joint gradient | measured | per iteration and chain (derived) | 4 x 1500 on 4 cores |
|---|---|---|---|---|---|
| opakapaka | 75 deviations plus the other parameters | about 1 ms | about 1 min for 4 x 1500 | about 0.04 s | about 1 min |
| io-yft, default adapt_delta | 308 | 20 ms | 2867 s, 3 chains, 62 leapfrogs | 1.9 s | about 48 min (3 chains) |
| io-yft, adapt_delta 0.9 | 304 | 20 ms | 5211 s, 126 leapfrogs | 3.5 s | 87 min |
| WCPO bigeye, as configured | 294 | 23 ms (42 ms in chain) | 30 s per iteration over the first 50, 42 s average over 150 | 30-49 s in warm-up | not reached; about 12-20 h if the warm-up pace held (estimated); post-warm-up pace not measured |
| WCPO bigeye, if it adapted to io-yft's 126 leapfrogs | 294 | 42 ms | | about 5 s (estimated) | about 2.2 h (estimated); the pilot gives no evidence that it would |

Extensions, none run: with the tape rewrites the WCPO joint gradient falls 23% (31 -> 24 ms). With per-year or reduced-rank deviations the latent vector is 67 or r instead of 268. With a state-space formulation it is about 40 x 268, about 10,700 states (estimated).

**What the prior machinery must provide.** The rule "no optimiser bounds; a proper prior on every sampled parameter; report the share of draws outside the bounds" is supported by the io-yft results and shown to be necessary by the WCPO pilot. It creates a need the package cannot meet today: seeing what the priors imply. The proposal is `opal_prior_sample()`, a prior pushforward of B0, depletion, MSY and trajectories with the share of draws in which catch exceeds the stock, prior predictive checks, and prior-posterior contraction, at one dynamics pass per draw. It depends on the MCMC change (item 8) and on the simulation fix (item 2). The catch-exceeds-stock share is a direct measure of how much unbounded sampling needs the harvest cap (#351).

Figures here: MCMC traces of the slow selectivity parameters (`fig3-trace-slow-parameters.png`) and of sigma_R (`fig4-trace-sigma-r.png`).

### 4.7 What does bias adjustment need?

opal computes recruitment as `BH(SSB) * exp(rdev - b * sigma_R^2 / 2)`; b (`bias_adj_y`) is data, default 1, the same in every estimation mode.

**Diagnostics of the fits compared.** The Laplace fits are those of section 4.2 (13 outer iterations with the fast driver); the NUTS runs are those of section 4.6. The Laplace estimates of log B0 and log sigma_R are within 0.13-0.17 posterior SD of the NUTS marginal modes.

**io-yft quantities by estimation mode** (bias-adjustment runs; independent review).

| fit | sigma_R | bias adjustment | B0 (1e6) | terminal depletion | MSY |
|---|---|---|---|---|---|
| penalised | 0.6 fixed | b = 1 | 2.460 | 0.229 | 99,283 |
| penalised | 0.6 fixed | Methot-Taylor ramp | 2.277 | 0.247 | 91,918 |
| Laplace | 0.6 fixed | b = 1 | 2.305 | 0.238 | |
| NUTS mean | 0.6 fixed | b = 1 | 2.290 | 0.256 | 91,275 |
| penalised | 0.456 fixed | Methot-Taylor ramp | 2.236 | 0.253 | 90,245 |
| Laplace | 0.456 estimated | b = 1 | 2.261 | 0.244 | 91,258 |
| NUTS mean | 0.467 (mean) | b = 1 | 2.249 | 0.261 | 89,105 |

Once sigma_R and bias adjustment are matched the three modes agree: B0 within about 1% and MSY within 2.5% across the ramped penalised fit, the Laplace fit and NUTS. Terminal depletion from penalised and Laplace fits is 3-7% below the NUTS posterior, because it is a plug-in at the modes of 256 shrunk deviations.

**What follows.**

* **Penalised fit: Methot-Taylor ramp.** b = 1 overstates B0 (io-yft +6.7% against the Laplace fit at sigma_R 0.6). A ramp b_y = 1 - SE(rdev_y)^2 / sigma_R^2 from a first fit brings it 1.1-1.2% below the Laplace fit at the same sigma_R; it converged in 1-2 refits. In the independent review's toy model with known truth (300 replicates) the ramp removes the bias of log R0 (+0.067 to -0.015) and reproduces the Laplace estimate to 0.0003. It needs sigma_R to be right, and a penalised fit does not estimate sigma_R.
* **Laplace and MCMC: b = 1.** Four bundled or case-study models carry SS3 ramps (mean b 0.49-0.77) that would be wrong in such fits: correcting to b = 1 at the model's sigma_R moves B0 by +1.9% (NPO swordfish), +2.6% (opakapaka), +7.8% (bundled io-yft) and +9.2% (EPO bigeye; approximate, its fit hit a 60-min cap).
* **The initial-deviation default must be aligned.** `init_bias_adj_a` defaults to 0 while `bias_adj_y` defaults to 1. No current model is affected: each that estimates initial deviations supplies the vector.
* **The adjustment must follow the deviation structure.** A deviation that is held at 0 rather than integrated or sampled needs b = 0 in every mode, as the ramp gives uninformed years in a penalised fit (toy model: mean b 0.011 in uninformed years). This follows from the same theory and is untested here. Under a deviation map the general form is sigma_R^2 diag(M M') (section 4.4). It matters for the window option of item 14.
* The split of the penalised-to-Laplace B0 gap (8.1%, penalised at sigma_R 0.6 with b = 1 against Laplace with sigma_R estimated) into a sigma_R part and a ramp part depends on the order (sigma_R first 4.0% and 5.1%; ramp first 7.4% and 1.7%); neither is the attribution.

Figure here: io-yft recruitment and depletion by estimation mode (`fig1-recruitment-depletion.png`).

## 5. Untested items and caveats

**Data-fit diagnostics are thin.** The study has few residual diagnostics for random-effect fits. What exists: on io-yft the full-rank Laplace fit has log-CPUE residual RMSE 0.066 and composition RMSE 0.0778 (sigma_R fixed 0.6), and the OSA equality check of section 4.2. No OSA residual set of a full random-effect fit was produced.

**Not tested.**

* OSA residuals and simulation for a full random-effect fit. The OSA evidence is two composition rows per method; simulation with random deviations fails on b69f483b. The principle that both work for every model is not yet demonstrated for random-effect models, under any formulation.
* A simulation test of the Laplace approximation; the check is one data set against NUTS.
* Window treatments compared as refits (tied, fixed at 0, tighter prior); only "last 8 at 0" was fitted, with b = 1. The b = 0 point for fixed deviations is an inference from theory.
* A free quarterly WCPO Laplace fit with sigma_R estimated: none converged, so WCPO has no like-for-like benchmark for any alternative, and no Laplace-against-NUTS comparison.
* MCMC on WCPO with proper priors, with sigma_R sampled, or with per-year deviations; NUTS under a bias ramp; more than one seed anywhere.
* The reduced-rank patch with OSA, simulation, projections, MCMC or the configuration layer; the per-year fit through opal's own `recruitment(deviations = "per_year")`.
* State-space with known catch and a harvest cap; with length compositions; at opal's tape size; its MCMC, OSA and simulation.
* The harvest cap with catch conditioned on under Baranov; any cap under random states.
* The tape rewrites for Dirichlet and Dirichlet-multinomial likelihoods and for time-varying selectivity; per-step tape reuse.
* Parallel Hessian columns; CPUE centring; any other back end.
* MFCL's per-level penalties on a year-by-season basis.

**Caveats on what was measured.**

* Wall times are mostly from shared cores (±30-50%). In the synthetic scaling runs the gradient at k = 256 varied 9.6-29.6 s across repeats. The reduced-rank k = 2048 points and all fit times of the reduced-rank fits and of the WCPO convergence work are under load.
* Capped or stopped runs are stopping points, not estimates: the three WCPO lever runs; the WCPO separating refits that ended at a cap (first, second and last rows of the table in section 4.3); EPO bigeye's Laplace fits (flat valley; approximate); NPO swordfish at the sigma_R bound.
* "Converged" for Laplace fits here means `nlminb` code 0 with a final gradient of 0.001-0.03 (one fit 0.10), except the WCPO refit with eight deviations, two selectivity parameters and sigma_R held (2.7e-5 after a Newton step).
* The scaling extrapolations beyond k = 1024 assume iteration counts independent of k; the k = 2048 gradient was not measured.
* The state-space prototype's times are the prototype's (12 ages, about 600 tape lines per step, Baranov); its random-effect count includes states and is not comparable with the k of the scaling runs. One seed.
* Two reduced-rank outputs were lost (io-yft and WCPO, AR(1) correlation 0.5, rank 80) and are quoted from logs without quantities. AIC counts fixed parameters only and compares different priors.
* The per-year fit assumes the first quarter of the series is season 1; its sigma_R is an annual SD.
* The WCPO MCMC pilot measured the pace of warm-up only; the gradients per iteration are inferred.
* The effort figures (reduced-rank feature 3-4 weeks, penalised-polynomial route about 1 week, state-space several weeks) are the prototype authors' estimates, not measurements.
* The WCPO quantities are for comparing formulations of a bundled evaluation model; none is an assessment result.

## 6. Figures to include

Paths are on sandbox branch `claude/opal-engine-study` unless stated; the first four are on `claude/opal-milestone-1-io-yft-re-mcmc`, folder `orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/output/fig/`.

| figure | goes in | path |
|---|---|---|
| cost and memory against k, dense formulation | 4.1 | `orchestration/opal-engine-study/s-scaling/output/scaling.png` |
| memory of the random-effect build with and without compression | 4.1 | io-yft branch, `fig2-memory-re-build.png` |
| WCPO and io-yft tape share by component, before and after the rewrites | 4.2 | `orchestration/opal-engine-study/p3-tape-wcpo/fig-tape-share-by-component.png` |
| WCPO time per configuration and memory with and without compression | 4.2 | `orchestration/opal-engine-study/w-wcpo-levers/fig-time-per-configuration.png` |
| data curvature per recruitment deviation (WCPO) | 4.3 | `orchestration/opal-engine-study/p3-tape-wcpo/fig-deviation-informedness.png` |
| deviation windows by rule, WCPO and io-yft | 4.3 | `orchestration/opal-engine-study/p3-tape-wcpo/fig-window-wcpo.png`, `fig-window-ioyft.png` |
| reduced-rank cost against k | 4.4 | `orchestration/opal-engine-study/p1-reduced-rank/fig-cost-vs-k.png` |
| recruitment series, full rank against reduced rank (io-yft, WCPO) | 4.4 | `orchestration/opal-engine-study/p1-reduced-rank/fig-recruitment.png` |
| state-space cost against steps | 4.5 | `orchestration/opal-engine-study/p2-state-space/output/cost-vs-T.png` |
| state-space sparsity pattern at 256 steps | 4.5 | `orchestration/opal-engine-study/p2-state-space/output/sparsity-T256.png` |
| MCMC traces of the slow selectivity parameters; of sigma_R | 4.6 | io-yft branch, `fig3-trace-slow-parameters.png`, `fig4-trace-sigma-r.png` |
| io-yft recruitment and depletion by estimation mode | 4.7 | io-yft branch, `fig1-recruitment-depletion.png` |

## 7. Where each experiment's files are

Folders are under `orchestration/` on the named sandbox branch. `sources-index.md` and `factual-notes.md` (branch `claude/opal-engine-study`, folder `opal-engine-study/`) list the script and output file behind each number.

| experiment | branch | folder |
|---|---|---|
| first io-yft random-effect and MCMC run | `claude/opal-milestone-1-io-yft-re-mcmc` | `opal-milestone-1/prototypes/io-yft-re-mcmc/` |
| engine validation (five models; driver comparison) | `claude/opal-milestone-1-engine-validation` | `opal-milestone-1/prototypes/engine-validation/` |
| bias-adjustment runs | `claude/opal-engine-study-bias-adj` | `opal-engine-study/` |
| engine-bug reproductions | `claude/opal-engine-study-engine-bugs` | `opal-engine-study/` |
| zero-cell checks with OSA and simulation | `claude/opal-engine-study-zero-cell` | `opal-engine-study/` |
| independent review (reproduced each claim) | `claude/opal-engine-study-review` | `opal-engine-study/r-review/` |
| synthetic scaling runs | `claude/opal-engine-study` | `opal-engine-study/s-scaling/` |
| WCPO lever runs | `claude/opal-engine-study` | `opal-engine-study/w-wcpo-levers/` |
| reduced-rank recruitment fits; WCPO one-deviation-per-year fit | `claude/opal-engine-study` | `opal-engine-study/p1-reduced-rank/` |
| state-space prototype | `claude/opal-engine-study` | `opal-engine-study/p2-state-space/` |
| WCPO convergence and tape-reduction work | `claude/opal-engine-study` | `opal-engine-study/p3-tape-wcpo/` |
| WCPO MCMC pilot | `claude/opal-engine-study` | `opal-engine-study/p4-wcpo-mcmc/` |
| issue drafts ("to be filed") | `claude/opal-engine-study-final` | `opal-engine-study/issue-draft-*.md` |
