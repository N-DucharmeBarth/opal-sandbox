# opal engine study: plan and evidence

2026-12-19; revised 2026-12-20. For the project lead and colleagues.

The study asked what opal needs so that recruitment deviations can be fitted as random effects (Laplace approximation) and sampled by MCMC at assessment size, and what should be built in which order. Section 1 summarises the whole report. The plan comes next: the work plan (section 2) and the design questions it leaves open (section 3). Section 4 reports whether the stage 1b pieces work together when built inside opal; it tests the plan's design as a whole, so it sits before the evidence for the single levers (section 5). Section 6 lists what was not tested, section 7 the figures and section 8 where each experiment's files are. Conventions, models and terms are in the reading notes after the summary.

## 1. Summary

**In brief.** At the size of today's models opal can fit recruitment deviations as random effects once a handful of computational changes are made, and io-yft can already be sampled by MCMC. WCPO bigeye with quarterly deviations does not fit, for a statistical reason and not a computational one. The pieces planned for the stage 1b engine work together inside opal, and none of the three open design questions blocks the plan.

### 1.1 What was measured, and the main results

1. **A handful of computational changes are clear wins, with little or no downside** (sections 5.1 and 5.2): restarting the final model build from the fitted deviations (#350), Hessian compression (io-yft random-effect build 1.4 GB instead of at least 12.8 GB), skipping zero-count composition cells, three rewrites of the likelihood and dynamics code (objective identical, WCPO tape a further -44%), a fast Laplace driver (io-yft 13 outer iterations and 493 s against 133 and 4764 s) and fast standard errors. Put together inside opal, the tape changes and the fast driver took a Laplace fit of the bundled io-yft data from 96.8 to 13.1 min. The driver's gain is model-dependent, though, and no Laplace fit in that comparison reached a maximum gradient below 1e-3 (section 4.5).
2. **That puts opal in a reasonably good place computationally for today's models** (about 250-400 recruitment deviations; section 5.1). Cost grows as about k^2 in the number of deviations k, but at 300-400 time steps a fit takes 15 min to 2 h (estimated). The k^2 order would bite in future models with several sets of random effects (spatial recruitment, two-dimensional selectivity deviations, time-varying parameters; section 5.5).
3. **WCPO bigeye is an identifiability problem, not a computational one** (section 5.3). With quarterly deviations and sigma_R estimated no Laplace fit converged: the data curvature of some within-year contrasts between adjacent quarters is negative, so only the prior keeps the inner problem well posed, and only below a sigma_R of about 0.75-0.8. Two selectivity parameters are flat as well. One deviation per year lets the optimiser converge with sigma_R estimated, as does every reduced-rank basis tried. The combined-prototype runs showed that per-year fit to be a reproducible stopping point of the default driver on a flat objective, not a verified optimum (the fast driver ended 5.5e-3 lower with B0 0.9% lower; section 4.5), and no WCPO configuration it ran met strict convergence criteria.
4. **Bayesian capability is within reach** (section 5.6). io-yft MCMC works today (4 chains x 1500 iterations in 87 min, max R-hat 1.042, 0.95% divergences). The WCPO pilot produced no draws in 2 h, for the same identifiability reason and because 26 of its sampled parameters have no proper prior. Needed: a proper prior on everything sampled and no optimiser bounds; simulation fixed for models with random effects; and prior sampling, pushforward and prior predictive checks.
5. **Recruitment bias correction must change** (section 5.7). The Methot-Taylor ramp is right for penalised fits only; Laplace and MCMC fits need b = 1, and a deviation fixed at 0 needs b = 0. On io-yft the three estimation modes then agree: B0 within about 1%, MSY within 2.5%.
6. **The stage 1b pieces work together** (section 4). Built as options inside opal, 116 combinations plus 5 deviation-map combinations were run: 79 work, 37 work with a caveat and none conflicts once six failures were fixed. Two of the six were real design conflicts and give rules for the 1b contract. One further bug, in a reported quantity, was invisible to every test of the objective, so the 1b reference tests should compare reported quantities too.

### 1.2 The work plan in brief

Section 2 has the full tables.

* **Now (items 1-9; a 0.2.x release or a stage 1a follow-up, model contract unchanged):** the restart from the fitted deviations, simulation for models with random deviations, bias adjustment by estimation mode, the zero-cell skip, the fast driver with fast standard errors and an identifiability diagnostic, MCMC without optimiser bounds, and priors on, or fixing of, flat selectivity parameters.
* **Stage 1b, the new engine (items 10-16, 22 and 23):** tape-lean likelihoods and loop, a build-purpose argument, the dynamics as an operator walk over an event schedule, a scalar cap on fishing mortality, a recruitment deviation map (one deviation per year first), Baranov catch beside the Pope-type rule, reference tests on reported quantities, the composition floor in proportion units, and the prior machinery.
* **Later or optional, each behind a gate (items 17-21):** smooth reduced-rank recruitment bases, MULTIFAN-CL-style polynomial recruitment, a state-space mode, parallel inner-Hessian columns or another back end.

### 1.3 The design questions and their current answers

All three are narrowed by measurements in opal, and none blocks (section 3).

* **The harvest-rate cap (#351).** Recommended: a scalar cap on fishing mortality, which is bit-identical when slack, finite where the current code gives NaN, and costs 0.5-2.6% of tape. Open: the scale of its penalty for infeasible catch.
* **State-space.** Recommended: keep the door open through the form of the dynamics, and build the mode later. Numbers at age as random effects work inside opal with the known-catch rule and the cap, and the inner Hessian stays sparse, but the memory of the Hessian build stops it at about 192 io-yft steps on a 15 GB machine.
* **Baranov as a second catch equation.** An exact tape-lean form exists and penalised fits with it are fine, but its inner Hessian costs 5.1 times the Pope-type one's and a Laplace fit did not finish in 45 min. Open: whether stage 1b needs it on the Laplace path at once.

### 1.4 What remains untested

Section 6 has the full list. The main gaps:

* **Convergence.** No free quarterly WCPO Laplace fit with sigma_R estimated converged, so WCPO has no like-for-like benchmark for any alternative. No Hessian of the end-to-end fits of section 4.5 was checked.
* **The Laplace approximation.** It was checked against NUTS on one data set; no simulation test was run.
* **Diagnostics.** No OSA residuals or simulation for a full random-effect fit.
* **MCMC.** Nothing on WCPO with proper priors, with sigma_R sampled or with per-year deviations; one seed per configuration.
* **The design questions.** State-space in opal at full length, a Baranov Laplace fit to convergence, and a compressed penalty for infeasible catch.
* **Timings.** Wall times are mostly from shared cores (±30-50%), and the combined-prototype timings are single runs.

## Reading notes: numbers, models, engines, terms

**How to read the numbers.** Every number is measured (printed by a script whose output is stored on a sandbox branch, section 8) unless it is marked *estimated*, in which case its basis is given. Wall times were mostly taken with several jobs sharing a 4-core, 15 GB machine and are good to ±30-50%; iteration counts, call counts, tape sizes and ratios within one experiment are the reliable comparisons. The WCPO lever runs and the state-space prototype ran one job at a time. In the combined-prototype runs, tape lengths, Hessian nonzero counts and exactness differences do not depend on load; the compatibility-matrix timings were taken at load 2-6 and the end-to-end fit times with two or three jobs running at once.

**Models.** *io-yft*: Indian Ocean yellowfin, 256 quarterly recruitment deviations, 52-53 other parameters, Dirichlet-multinomial length compositions. *WCPO bigeye*: the bundled `opal_baseline` model, 268 quarterly deviations, 26 other parameters, 1194 weight and 568 length compositions. Opakapaka (75 deviations), NPO swordfish (46) and EPO bigeye (187) were used for cross-checks. WCPO quantities in this document compare formulations of a bundled evaluation model; none is an assessment result. The combined-prototype runs (section 4 and the parts of section 3 that cite them) used the `io_yft_data` bundled with opal, which is a different data set from the study's io-yft model (its Laplace fit gives B0 3.69e6, the study model 2.26e6-2.31e6): their io-yft objectives, quantities and iteration counts are not comparable with those of section 5.

**Engines.** The first io-yft runs, the engine validation, the bias-adjustment runs, the engine-bug reproductions, the zero-cell checks and the independent review used opal `dev` 361e3e9. The synthetic scaling runs, the WCPO lever runs, the reduced-rank and per-year fits, the WCPO convergence and tape-reduction work and the WCPO MCMC pilot used b69f483b (0.2.3) plus the zero-cell patch. The state-space prototype is a standalone RTMB model, not opal. The combined prototype is opal itself: `dev` b69f483b with every change behind an option that is off by default.

**Terms.** *Penalised fit*: deviations estimated as fixed effects with a penalty, sigma_R fixed. *Laplace fit*: deviations integrated out as random effects; the "inner" problem is the solve for the deviations, the "outer" iterations move the other parameters. *Tape*: the recorded sequence of operations that automatic differentiation works on; its length drives time and memory. *k*: the number of recruitment deviations. *Pope-type catch*: opal's present rule, in which each fishery's harvest rate is solved from known catch and applied at one instant. *Baranov catch*: fishing and natural mortality act together over the step. *Unfished trajectory*: the numbers at age the same recruitment would give without catch, from which dynamic depletion is reported.

## 2. Work plan

This section turns the results into a list of what to build, in three groups by when. The item numbers are cited in the issue drafts and do not change.

"Now" means a 0.2.x maintenance release or a stage 1a follow-up, with no change to the model contract (v6). "To be filed" means no opal issue exists yet; text is drafted for items 2, 3, 4, 8 and 16 and for the comment on #340 (section 8).

### 2.1 Now: 0.2.x or stage 1a

These nine items need no new engine.

| # | item | what changes | evidence | downside or cost | depends on | issue |
|---|---|---|---|---|---|---|
| 1 | Attach retry from the fitted modes | `opal_fit()`'s final build starts from the fitted deviations, not from 0 | section 5.1: at the io-yft Laplace optimum the objective is NaN from deviations at 0 and finite from the modes | none: identical by construction whenever the attach succeeds | | #350 |
| 2 | Simulation for models with random deviations | `simulate()` works when deviations are random effects | it errors for every such model on b69f483b | none known; it is the prerequisite of self-tests of the Laplace approximation and of prior predictive checks | | to be filed |
| 3 | Bias adjustment by estimation mode | a Methot-Taylor helper for penalised fits; random-effect and MCMC fits with a ramp below 1 warn and reset to b = 1; `init_bias_adj_a` default aligned with `bias_adj_y` | the io-yft fits by mode, the independent review's toy model with known truth, and the four models that carry SS3 ramps (section 5.7) | random-effect fits of the four ramped models move B0 by 2-9%; NEWS entry and re-rendered vignettes; penalised fits unchanged unless the helper is used | | to be filed (two drafts) |
| 4 | Zero-count composition cells skipped in estimation builds | cells with zero observed count leave the tape; OSA and simulation always build the full likelihood | section 5.2: objective identical on five models and in the WCPO lever runs, tape -7 to -25% | exact only while predicted compositions are renormalised to sum to one (keep a test); needs the build-purpose switch | | to be filed |
| 5 | Fast Laplace driver | warm start from the penalised fit with its deviations as the inner start, scaled `nlminb` with exact bounds, Hessian compression on, a final gradient check on the unscaled problem with a restart | section 5.2 (driver comparison on five models); section 4.5 (end-to-end fits in the combined prototype) | gain is model-dependent, from about 10 times fewer iterations on the study's io-yft model to none on NPO swordfish or quarterly WCPO bigeye; EPO bigeye stopped early; it can stop at a different point from the default driver | 1 | #340 (comment to be posted) |
| 6 | Fast standard errors | Schur-complement SEs with a two-gradient correction for variance parameters | section 5.2: on io-yft all 53 SEs within 0.89-1.06 of sdreport's | without the correction log sigma_R is 30% too large | 5 | with 5 |
| 7 | Identifiability diagnostic | report the inner Hessian's smallest eigenvalues and each deviation's data curvature | the WCPO convergence work (section 5.3) | would have named the WCPO problem in minutes (estimated; assumes one steady inner Hessian plus a 268 x 268 eigen-decomposition) | 5 | with 5 |
| 8 | MCMC without optimiser bounds | no bounds; a classed error for a sampled parameter without a proper prior; dense metric from the fitted Hessian; the share of draws outside the fit's bounds reported with its effect on B0 and depletion | the io-yft MCMC runs and the WCPO MCMC pilot (section 5.6) | until the harvest cap lands, draws that reach infeasible catch give NaN, which NUTS records as divergences (say so in the output); data-poor selectivity needs priors or fixing first | 1 | to be filed |
| 9 | Priors on, or fixing of, flat selectivity parameters | model set-up, not engine: WCPO bigeye's `par_sel[16]` and `[19]`; fleets without compositions; logistic widths below a bin | the WCPO convergence work and the io-yft MCMC runs | a modelling choice per stock | | none needed |

Until the deviation map of stage 1b exists, the practical advice for a quarterly model whose Laplace fit will not converge is: fix sigma_R, or fit it by profile over a few values, and check the inner Hessian's smallest eigenvalue at each.

### 2.2 Stage 1b (new engine), in this order

These items change the population loop, the likelihood code or the model contract, so they belong with the new engine. A combined prototype built items 10-14, 19 and 23 as options inside opal and ran them in combination (section 4). **The recommended stage 1b combination** is: a deterministic state by default; the operator walk (item 12); a scalar cap on fishing mortality with a bound computed from data (item 13); the lean multinomial, with the Dirichlet-multinomial kept in its plain form (item 10); the tape diet (mapped-out parameters as constants, batched length-to-age conversion, zero-cell skip); and state-space as an option (item 19). **Three decisions of the project lead bind the production population loop**: selectivity may vary by time step; the unfished trajectory is kept; and the loop serves the Baranov catch equation as well as the Pope-type one. Items 22 and 23 come from the combined-prototype runs.

| # | item | what changes | evidence | downside or cost | depends on | issue |
|---|---|---|---|---|---|---|
| 10 | Tape-lean observation likelihoods and loop | lean multinomial (one matrix product per fishery with constants built in R); Dirichlet-multinomial in its plain form with the zero-cell skip; batched length-to-age conversion; catch at age only where a composition uses it; selectivity allowed to vary by step; the plain form kept as a reference test | section 5.2 (the WCPO tape-reduction work); section 4.1 (combined prototype): the recommended combination's tape is 0.38 of the development version's on io-yft and 0.44 on WCPO, and exact in every combination run | a lean Dirichlet-multinomial saves nothing beyond the zero-cell skip, and a lean Dirichlet saves tape but was not in the combinations (section 5.2); lean forms are off in full-likelihood builds. Dropping the unfished trajectory while taping is left out of the plan: it saves nothing on the objective tape (section 4.4). The lean multinomial alone (-25% WCPO tape) remains a candidate for 0.2.x if WCPO work cannot wait | | to be filed |
| 11 | Build-purpose argument | estimation, diagnosis or reporting is an explicit argument of the runtime builder and carries the zero-cell skip and the lean forms; Hessian compression is a per-build setting chosen from the Hessian's density; constants derived from the parameter map at build are recomputed whenever the map changes | the zero-cell checks; the state-space prototype (compression slows a sparse Hessian, section 5.5); the combined prototype: with the recommended combination, OSA residuals, simulated data and a refit equal the unmodified code's (largest residual difference 2.0e-12; first 32 steps of io-yft) | none; protects the invariant that OSA and simulation use the full likelihood. Without the recomputation rule a fit harness silently held sigma_R at 0.6 (section 4.2) | 4 | to be filed |
| 12 | Operator walk over a per-step event schedule | the dynamics are a schedule, built in R, of survival, removal, record, transition, inflow and state operators acting on one step of state; a removal declares whether it is instantaneous or owns an interval; tape-lean outputs are the walk's own taping mode; the terminal state is an explicit record; process deviations are addressable by a density | the combined prototype: exact against the current loop and the same tape as the lean loop (section 4.3); the state-space prototype (section 5.5); the design document's event walk | none; it is what keeps the state-space option open (section 3.2) | | part of the stage 1b engine issues |
| 13 | Catch equation with a cap that caps | a scalar cap on fishing mortality: one factor per step scales every fishery's rate so that the largest harvest rate at age stays below 1; with selectivity varying by step the largest selectivity is replaced by a bound computed from data | section 3.1 (combined prototype): bit-identical when slack, finite where the current code gives NaN, tape +0.5-2.6%, a little more with per-step selectivity; section 5.1 (the engine-bug reproductions) | it caps the largest rate at age, so where it binds it also scales ages below the bound; the penalty for infeasible catch is finite but very large and its scale is to be settled here | catch-equation design | #351 |
| 14 | Recruitment deviation map | `rdev = M z`, with M built in R from the configuration and a density on z: per step (identity), per year (indicator), per event; a window option (chosen deviations tied to a neighbour or year, or fixed at 0); bias adjustment computed from the map (sigma_R^2 diag(M M'); 0 for a deviation fixed at 0) | the WCPO one-deviation-per-year fit and the data-curvature maps (sections 5.3, 5.4); the combined prototype: the identity map is exact (difference 0) and the per-year map carried the WCPO end-to-end fits (section 4.5) | the random-effect vector changes length and name, so model contract v7 (align with the bump planned for the new engine); which window treatment is best was not compared; under state-space the map is inert and a per-year structure belongs on the recruit states (section 4.2). Per year is what lets a WCPO Laplace fit run to a stopping point and should ship first | 12 | to be filed |
| 22 | Reported quantities in the reference tests | the 1b reference tests compare reported quantities (spawning biomass, unfished spawning biomass, depletion and their ADREPORT values) between the plain and the optimised forms, not only objective and gradient | the combined prototype: under the operator walk a Baranov removal skipped natural mortality on the unfished numbers; every objective test passed while reported dynamic depletion was off by up to 96% (section 4.4) | none | 12 | with the stage 1b engine issues |
| 23 | Baranov catch beside the Pope-type rule | Baranov catch with fishing mortality solved from known catch by a fixed number of Newton steps, in its tape-lean form | the combined prototype (section 3.3): the lean form equals the plain one to about 1e-15; tape 2.3 times and inner Hessian 5.1 times the lean Pope-type loop's on io-yft | a Laplace fit on io-yft stopped unconverged at 45 min; penalised fits are fine; the Newton steps needed differ by model | 12, 13 | to be filed (catch-equation design) |
| 15 | Composition floor in proportion units | `lf_addtocomp` added after normalisation | found outside this study; listed because it changes the same normalisation step that item 4 relies on | objectives of existing fits change slightly | 10 | #352 |
| 16 | Prior machinery | priors formalised; `opal_prior_sample()`; prior pushforward of B0, depletion, MSY and trajectories with the share of draws in which catch exceeds the stock; prior predictive checks; prior-posterior contraction | the WCPO MCMC pilot (26 parameters without a proper prior) | one dynamics pass per draw | 2, 8, 13, 14 | to be filed |

### 2.3 Later or optional, each behind a gate

None of these is needed for today's models. The gate is the condition to meet before the item is built.

| # | item | gate | why optional | issue |
|---|---|---|---|---|
| 17 | Smooth reduced-rank bases (AR(1) eigenbasis, B-spline) as further maps in item 14 | a sigma_R convention and bias adjustment from the map are implemented; projections beyond the series are defined; a simulation test shows B0 unbiased at the chosen rank | not needed for cost at 300-400 steps; at ranks 20-40 they move B0 and lose about half the quarterly variance; AIC says the data like autocorrelation, which an AR(1) density on full-rank deviations would also give, at dense cost | to be filed |
| 18 | MULTIFAN-CL-style penalised polynomial recruitment | wanted for replicating MULTIFAN-CL assessments through the converter | fits in seconds, but a global polynomial tracks recruitment worse than local bases and gives no sigma_R | to be filed |
| 19 | State-space mode (numbers at age as random effects) | the memory of the Hessian build is brought down (about 16 MB per composition, estimated; out of memory at io-yft's 256 steps on 15 GB); observation operators are row-local; simulation and composition OSA work in it | shown in the combined prototype: in opal, with the known-catch rule, it fits (relative convergence, maximum gradient 0.0015-0.018, sigma_R fixed at 0.6) and stays banded, and the scalar cap keeps it banded and finite (section 3.2). Needed when several random processes per step are wanted | to be filed |
| 20 | Parallel inner-Hessian columns | measured on io-yft and WCPO first | divides the constant by the core count at best; unmeasured | none |
| 21 | Another back end | a like-for-like compiled-TMB comparison | not tested by anything in this study | none |

## 3. The design questions

The work plan leaves three design questions open. Each is set out in the same way: the question, what was measured, the options, what keeps it open and when it must be decided. Most measurements are from the combined prototype, which built each piece inside opal behind an option; section 4.1 describes that work and the loops named here. None of the questions blocks the "now" items.

### 3.1 The harvest-rate cap (#351)

**The problem.** opal solves each fishery's harvest rate from known catch and penalises 1 - sum F with `posfun()`. The penalty is added but the capped value is discarded, so when catch demands more than the stock, harvest rates pass 1, numbers at age go negative and the objective is NaN. Section 5.1 reproduces this on io-yft and shows that fitted models are not affected. It matters for inner solves started far from the modes, for MCMC without bounds and for any state-space mode, which is why it comes first of the three questions.

**What was measured** (in opal, each form behind an option; tape costs are against the same tape-lean loop without a cap).

| option | what it does | measured |
|---|---|---|
| Scalar cap on fishing mortality (recommended) | one factor per step scales every fishery's rate so that the largest harvest rate at age stays below 1; the penalty is unchanged | objective bit-identical when slack (largest rate below about 0.96; three models); with infeasible catch a finite objective and gradient, largest rate 0.9993, no negative numbers; tape +0.5% (WCPO), +1.8% (opakapaka), +2.6% (io-yft); io-yft Laplace fit unchanged (objective 14393.15 with and without) |
| the same with selectivity varying by step | the largest selectivity per fishery is needed each step | computing the largest selectivity each step, +16.8% tape on io-yft and +5.3% on WCPO (+15-17% across the combinations of section 4.1); with the largest selectivity of each step replaced by a bound computed from data, +3.2% (io-yft) and +0.7% (WCPO), still exact when slack |
| Per-age caps (three forms) | each age's rate is capped | exact when slack; tape +3 to +57% |
| Baranov with catch conditioned on | a catch equation, not a cap (section 3.3) | survivors cannot go negative; an infeasible catch still needs a bound on F and a penalty |
| Baranov with F estimated | survival is an exponential; the Baranov design specifies a smooth cap on F and a catch penalty | not built |

**Under random states** (section 3.2). At trial states that cannot supply the catch, the uncapped rule gives an infinite objective with non-finite gradient entries and the scalar cap a finite objective and gradient (opakapaka; first 64 steps of io-yft). With the current rule (its `posfun` penalty, no scalar cap), the state-space inner solve on the first 64 steps of io-yft, started from states 4.5 times too small for a catch 30 times the observed, returned the same mode in 32 Newton iterations against 10 and the inner Hessian was positive definite at every mode; at 100 times the observed catch it failed. The scalar cap was not run through an inner solve from an infeasible start. It reads one step's numbers only, so the Hessian's sparsity is unchanged (48 state-space cells of the matrix of section 4.1).

**What keeps it open.**

* The penalty's scale. With infeasible catch the objective is finite but very large (about 4e6 to 1e24 in the cap runs, 4e6 to 1e14 in the combination runs), because the penalty is on the uncapped demand while the capped stock keeps shrinking. A compressed penalty was not tried.
* It is a cap on the largest rate at age, not a cap per age: where it binds it also scales ages whose own rate is below the bound.
* The failure point of section 5.1 (largest rate 6.66 on the study's io-yft model) was not rerun; the infeasible points here were made by lowering log B0 on the bundled models.
* Whether any of io-yft's 0.95% MCMC divergences are of this kind was not checked.

**When it must be decided.** The form of the cap waits for nothing. The penalty scale is settled with item 13, before unbounded MCMC is described as clean. It does not block the "now" items. Until it lands, the prior pushforward (item 16) flags infeasible draws through the share of draws in which catch exceeds the stock, and the MCMC output should say that such draws appear as divergences.

### 3.2 State-space

The cap matters most when the numbers at age are themselves random effects. Whether stage 1b should allow for that is the second question.

**The question.** In a state-space formulation the numbers at age are random effects with process error, so each step depends only on the previous one and the inner Hessian is banded instead of dense. In the stand-alone state-space prototype (section 5.5) the cost is linear in the number of steps (exponent 1.04) where the present form is quadratic (about 2). That prototype had Baranov catch with estimated F; whether opal's known-catch rule and cap survive random states was the main risk.

**What was measured** (in opal; first 16 to 192 steps of the bundled io-yft data, 28 ages; a survival process error sigma_N beside sigma_R).

* **It works with the known-catch rule and the cap, and stays sparse.** Nonzeros of the inner Hessian and of its Cholesky factor grow with exponent 1.00 in the number of steps T (2.02 for the deterministic state), and every state-space combination of section 4 kept the same count (76,188 at 64 steps).
* **Time.** Outer-iteration exponent 1.46 (T = 16-192, one job at a time; observation density rises along the series, so the exponent mixes both) and 1.20 (recommended combination, T = 16-128, load 4.7-5.9), against 2.11 (the same prefixes) and 2.17 (recommended combination on a mirror-tiled io-yft series, T = 256-1,024) for the deterministic state. Per iteration the state-space form is the slower one on short series (0.70 against 0.33 s at 64 steps) and equal at 192 (4.22 against 4.28 s).
* **Memory is the limit.** The Hessian build took 0.85, 1.5, 2.9, 5.9 and 12.3 GB at 16, 32, 64, 128 and 192 steps and was killed at 13.9 GB for the full 256 steps on a 15 GB machine: about 16 MB per composition observation (estimated from the three largest sizes). Compression does not help. No full-length io-yft, WCPO or synthetic long-series run with random states exists.
* **It needs row-local observation operators.** Three pieces of observation code coupled every state to every other and made the Hessian dense: the index likelihood centres each index on the mean of its predictions, and the composition likelihoods (plain and lean) multiply the catch at age of all years by the age-to-length matrix in one product.
* **Fits** (sigma_R fixed at 0.6, current catch rule without the scalar cap). Opakapaka (75 steps): 79 iterations, 159 s, maximum gradient 0.0015, positive-definite Hessian (deterministic: 45 iterations, 20 s). First 128 steps of io-yft: 183 iterations, 503 s, maximum gradient 0.018 with sigma_N at its lower bound of 0.005 (deterministic: 92 iterations, 147 s). At these sizes the state-space fit took 3-8 times as long.
* **Around the fit.** Simulation with process error and one refit were run on opakapaka (one replicate); OSA for 30 index observations took 8 s each; composition OSA was not done; an MCMC pilot on opakapaka (3,353 parameters) did not converge (max R-hat 2.48, on log sigma_N).

**Options.**

| option | what it means now | what it leaves for later |
|---|---|---|
| Keep the door open (recommended) | stage 1b writes the dynamics as the operator walk (item 12), whose working state is one step with a slot for a per-step random effect, and makes "row-local, no normalisation across observations" a rule for observation operators | a state-space mode can be added without another engine rewrite |
| Build the mode in stage 1b | a state array, a second variance (sigma_N) and an initial SD in the configuration; stored fits change layout | the prototype patch is +213 -12 lines on the hooked loop; configuration, stored fits, reporting from the states and tests are extra; the memory limit stands |
| Not at all | nothing | several random processes per step stay at k^2 cost with k a multiple of the steps |

**What keeps it open.** Memory per composition in the Hessian build; no run at full length or on WCPO; sigma_N at its bound in the only io-yft fit; bias adjustment under random states (the data's ramp was kept; not measured); reported spawning biomass, which the prototype takes from the predicted numbers and not from the states; composition OSA and MCMC.

**When it must be decided.** Only the form of the walk and the row-local rule must be decided now, at the start of the stage 1b engine. At 300-400 steps with recruitment as the only random process there is no cost reason to build the mode; it becomes worth its gate (item 19) when a model with several random processes per step is wanted.

### 3.3 Baranov as a second catch equation

The third question is the catch equation itself. The project lead's decision is that the stage 1b loop serves Baranov catch as well as the Pope-type rule. The combined prototype built it with catch conditioned on: fishing mortality by fishery is solved from the known catch by a fixed number of Newton steps (4 in the runs here), with a smooth bound on F and a penalty.

* **Exact lean form.** A tape-lean form (active fisheries only, weight applied to the age vector, no reporting arrays on the tape) equals the plain one: objective within 3.7e-16 and gradient within 5.8e-15 relative, under the operator walk (under the hooked loop the option falls back to the plain form), for both build purposes, constant and per-step selectivity, on opakapaka, io-yft and WCPO.
* **Cost on io-yft.** Tape 816,129 lines (plain Baranov 1,015,977; lean Pope-type with the cap 360,178, so 2.3 times); Laplace gradient 35.7 s against 18.6 s (1.9 times); steady inner Hessian 9.6 s against 1.9 s (5.1 times). The lean form does not reduce the inner Hessian time (plain 9.5 s); the suspected cause, the matrix products inside the Newton steps, was not tested. On WCPO only the joint tape was measured: 2,301,557 lines against 1,614,794.
* **Fits.** Penalised: 267 iterations in 27 s (Pope-type: 241 iterations, 18 s). Laplace, started from the Pope-type optimum: 36 gradient calls in 2,646 s (73 s each, against 14.4 s) and stopped at the 45-min cap with a maximum gradient of 1.95. No Baranov Laplace optimum exists, so no quantities are compared; Baranov is a different model and its objective is not comparable with the Pope-type one.
* **Newton steps.** A maximum relative catch residual below 1e-8 takes 4 steps on opakapaka, 6 on io-yft and about 8 on WCPO (estimated by extrapolation); each step adds tape.

**What is open.** Whether stage 1b needs Baranov on the Laplace path at once, or for penalised fits first; whether fewer Newton steps or a non-atomic product bring the inner Hessian down (not run); and Baranov with random states (not run).

## 4. Compatibility with the stage 1b design

Section 5 tests the stage 1b pieces one at a time. This section asks whether they work together, by building all of them inside opal and running them in combination. The subsections give the test and its result, the failures found on the way, the operator walk that carries the design, two checks on reported quantities, and the fit times of the whole.

### 4.1 What was tested, and how

Each piece was built inside opal behind an option that is off by default: the state (deterministic, or numbers at age random); the catch rule (Pope-type, four cap forms, Baranov solved from known catch); the composition likelihood (plain or lean); selectivity constant or varying by step; the population loop (the current loop, a loop with hooks, its tape-lean form, and the operator walk of section 4.3); the recruitment deviation map; and the build purpose (estimation, or the full likelihood for OSA and simulation). With every option off, objective and gradient are bit-identical to the development version on opakapaka, the bundled io-yft data and WCPO bigeye, checked after every change.

Each combination then had to build for both purposes and simulate; give objective and gradient within 1e-10 relative of the same model with the plain forms; keep the inner Hessian's nonzero count under random states; keep each option's tape saving within 20% of its saving alone; and, with the cap, stay finite where the catch is infeasible.

| block | combinations | largest relative difference (estimation / full purpose) | sparse | tape savings kept | cap finite | works / with caveat |
|---|---|---|---|---|---|---|
| io-yft, 256 steps, deterministic: catch (uncapped, scalar cap) x likelihood (multinomial, Dirichlet-multinomial) x form (plain, lean) x selectivity (constant, per step) x loop (hooked, lean, operator walk) | 48 | 6.4e-16 / 6.4e-16 | | 80 of 80 | 24 of 24 | 30 / 18 |
| first 64 steps of io-yft, numbers at age random: the same product | 48 | 3.4e-16 / 1.6e-17 | 76,188 nonzeros in every one | 80 of 80 | 24 of 24 | 30 / 18 |
| first 64 steps of io-yft, deterministic contrasts | 8 | 3.3e-16 / 4.1e-17 | | 12 of 12 | 4 of 4 | 8 / 0 |
| WCPO, deterministic, multinomial: catch x form x loop | 12 | 2.3e-12 / 1.8e-14 | | 19 of 20 | 6 of 6 | 11 / 1 |
| deviation map on the recommended combination (5 more) | 5 | identity map: 0 | unchanged under random states | | finite | not counted |

Of the 116 combinations, 79 work and 37 work with a caveat; none conflicts once the failures of section 4.2 were fixed. Timings were taken at load 2-6 and are not used here. The caveats are three recurring ones: the lean Dirichlet-multinomial has the same tape as the plain form (the zero-cell skip had already taken the saving); the scalar cap cost +15-17% tape with per-step selectivity (less with a bound computed from data, section 3.1); and on WCPO the cap looks relatively dearer in the lean loop (+6.3% against +4.7% alone) only because the same 130,515 lines are added to a smaller tape. Not in the product: Baranov (checked separately), the per-age caps, the Dirichlet, per-step selectivity on WCPO, and random states on WCPO or the full io-yft series (memory). The records of these runs do not say whether the unfished trajectory was on the tape; section 4.4 shows the tape is the same either way.

### 4.2 The six failures before the fixes

"No conflict" describes the code after fixes of 33 added and 7 removed lines. Before them, six combinations failed. Two were real design conflicts; four were artefacts of patches written separately.

| what failed | how it showed | kind | what it teaches for the 1b contract |
|---|---|---|---|
| Baranov under the operator walk | natural mortality applied twice (opakapaka numbers lower by exp(-M); objective 1.7e32 against 67,671) | design conflict: the walk's removal is instantaneous, Baranov acts over an interval | a removal declares whether it is instantaneous or owns the interval to the next event; if it owns it, it applies that interval's mortality and the walk skips the survival step |
| deviation map with random states | the map's parameters stayed free with zero gradient, and the recruitment prior was removed from the wrong vector | design overlap: two parametrisations of recruitment variability | under state-space the recruits are the random effects: the map is inert, and a per-year structure belongs on the recruit states |
| lean composition forms with random states | dense inner Hessian (235,676 nonzeros against 38,108 at 32 steps) | patch artefact, with a design lesson | observation operators are row-local: one observation's prediction reads only its own step's state, with no normalisation across observations |
| operator walk with the tape diet | the walk had the plain loop's tape (954,475 lines, not 347,035) | patch artefact (option read in the wrong place) | tape-lean outputs are the operator walk's own taping mode, not a separate switch |
| operator walk with random states | the terminal state was never recorded; objective off by a factor of about 2,700 | patch artefact; reports and projections would have been wrong in the deterministic operator walk too | the terminal state is an explicit record |
| state-space patch with the lean-likelihood patch | textual merge conflict | patch artefact | none for the model |

A seventh slip was in a fit script, not in opal: mapped-out parameters became constants at build, sigma_R was freed afterwards, and the first "sigma_R estimated" fits were in fact fits at 0.6 (hence the rule in item 11).

### 4.3 The operator walk: event architecture, state and readability

The operator walk (item 12) is the piece the rest of the design hangs on. It writes the dynamics as the design document's sections 5.2 and 5.3 describe them: a schedule table built in R before taping, one row per event with its fraction of the step, and a loop that applies survival over each gap and dispatches removal, record, transition, inflow and state operators. Its working state is one vector of numbers at age.

* **Exact.** Against the development version, relative objective differences are at most 2e-16 and gradient differences at most 3.2e-12 on the three models, and at most 6.4e-16 in every io-yft combination of section 4.1.
* **Same tape as the lean loop**, to the line (io-yft 347,035; WCPO 1,603,223) once its removal uses the lean catch form while taping. Dropping the time-indexed numbers array does not by itself shorten the tape.
* **It reads like the model's timeline.** The schedule is the model's year, each operator is a function of 3-14 lines, and moving the catch to mid-step is a change of schedule, not of code (tried without refitting).

**The design document's section 5.1** says the state has no time dimension; under state-space the history of numbers at age is the random effect. The two do not conflict: "no time dimension" is a property of the operator's working state, not of the parameter vector. The history lives in the parameters and each state operator reads one row. The state-space combinations with the operator walk equal the hooked loop's (within 3.4e-16) with the same Hessian nonzeros. Two consequences for 1b: design the state as one step plus a per-step slot for a random effect, so that both modes share the operators; and, if spawning output is to be recorded from the states and not from the predicted numbers, split the state operator into a survivor part and a recruit part.

**Readability** (design principle 2). The whole set is +788 -34 lines of R against the hooked base (operator walk 271, state-space states 180, lean likelihood forms 114), and each optimised form keeps its plain form beside it as the tested reference. The dynamics still read like the model. The observation side under state-space does not: row-local products, an uncentred index catchability and a second lean multinomial exist only to keep the Hessian banded, which is why that rule belongs in the observation operator's contract.

### 4.4 Reported quantities and the unfished trajectory

The tests above compared objective and gradient. Two checks of what the model reports follow; the first added item 22 to the plan.

* **A bug no objective test could see.** The fix for Baranov under the operator walk skipped the survival step on the unfished numbers as well as the fished ones, so the unfished trajectory lost natural mortality in every step with a removal. Objective and gradient do not read the unfished numbers, and every exactness test passed. Comparing the reported quantities caught it: on opakapaka dynamic depletion was off by up to 96% and unfished spawning biomass by up to a factor of 23. The fix (3 lines) applies survival to the unfished numbers whenever they are not part of the removal; the two loops then agree on every reported value to 5.3e-16 (opakapaka). **Comparison of reported quantities therefore belongs in the 1b reference tests** (item 22).
* **The unfished trajectory costs nothing on the tape.** With it kept, the recommended combination's tape is 360,178 lines on io-yft, the same as without it, and 1,614,794 against 1,614,786 on WCPO; Laplace gradient, inner Hessian and memory are within noise. Its reported values equal the development version's to 1.8e-14 (io-yft, 1,028 values) and 1.7e-15 (WCPO). Dropping it is left out of the plan.

Two further measurements on the recommended combination are reported with their design questions: the cap with per-step selectivity in section 3.1 and the lean Baranov form in section 3.3.

### 4.5 End-to-end fit times

The last test is of whole fits, with the unfished trajectory kept. "Recommended" is the combination of section 2.2 with a deterministic state; the fast driver is that of item 5, its time including the penalised fit and Hessian. Convergence first: **no Laplace fit here reached a maximum gradient below 1e-3** (projected values 0.006-0.055 on io-yft and 0.008-0.014 on WCPO's free parameters; the io-yft penalised fits stopped at 0.017-0.019), and no Hessian was checked.

| fit | development version, default driver | development version, fast driver | recommended, default driver | recommended, fast driver |
|---|---|---|---|---|
| io-yft Laplace, 256 deviations, sigma_R estimated | 96.8 min (186 iterations) | 31.7 min (86) | 32.3 min (183) | 13.1 min (84) |
| WCPO Laplace, one deviation per year (67), sigma_R estimated | 75.8 min (125) | capped at 40 min, not converged | 31.2 min (123) | 19.9 min (93) |
| io-yft penalised | 0.305 min | | 0.183 min | |
| WCPO penalised (268 deviations) | 0.318 min | | 0.165 min | |

* io-yft: 7.4 times overall. The tape savings alone give 3.0 times and the driver alone 3.1; together they give less than the product (9.2): the tape saving per gradient call is 3.0 times at the default driver's points and 2.4 at the fast driver's, for a reason not isolated. WCPO: 3.8 times (tape 2.4, driver 1.6). Penalised fits: 1.7 and 1.9 times. Peak memory on WCPO is 0.42 of the development version's.
* With the same driver the options do not change the answer (objective within 1e-6). The two drivers stop at different points: on io-yft 6.5e-5 apart in objective, on WCPO 5.5e-3 apart with B0 783,379 against 790,215 and one selectivity parameter at -0.054 against its bound of -6.63. Part of the fast driver's saving is therefore a different stopping point on a flat objective.
* With per-step selectivity the io-yft fit took 18.2 min against 43.1 for the hooked loop without the diet (2.4 times); the recommended per-step row ran at load 3.5 against 2.1 for its constant-selectivity counterpart, so the two are not comparable.
* Caveats: one run per configuration, two or three jobs at once (load 2.0-3.6); the WCPO "development version" Laplace rows ran on the prototype with only the deviation map switched on, because the development version has no map.

A separate io-yft fit with a Newton step and a Hessian agrees: the recommended combination reached the unmodified code's optimum (objective 14393.1497, positive-definite Hessian) in 0.44 of the time at a similar load, with a remaining gradient of 5.6e-3 that the Newton step did not remove. OSA, simulation and a refit through opal's own objects equalled the unmodified code's (item 11). A two-chain MCMC pilot did not converge (R-hat 1.06-1.08; 5 ms per gradient, but 264-471 leapfrog steps per iteration with a diagonal metric). WCPO is in section 5.3.

## 5. Evidence by question

This section gives the evidence for each lever, one question at a time. The questions build on each other: the cost of a Laplace fit, the levers that reduce it, why WCPO bigeye fails all the same, what the recruitment parametrisations that fix it cost, then state-space, MCMC and bias adjustment. Results of the combined prototype (section 4) are cited where they qualify a result.

### 5.1 Is Laplace fast enough, and for how many random effects?

The rest depends on this question: can the present formulation, with one random effect per recruitment deviation, be fitted at assessment size at all?

**Why the default io-yft fit failed** (engine validation; engine-bug reproductions; independent review). From the default start the random-effect fit ran 3.8 h and then failed in the final model build. The failure is two engine bugs, not the Laplace approximation: `opal_fit()`'s final attach rebuilds from deviations at 0 (#350), and the harvest-rate cap adds its penalty but discards its capped value (#351). At the Laplace optimum, the objective evaluated from deviations at 0 is NaN (largest harvest rate 6.66, 701 negative numbers at age); from the fitted modes it is 12429.26447 in about 4 s. The 3.8 h run's own end point was not saved, so the failure is reproduced at the optimum, not at its last iterate. Fitted models are not affected: the cap fix changes none of 25 stored fits (objective difference exactly 0), and the attach retry is identical by construction whenever the attach succeeds. From the default start the outer path is slow in any case: after 60 min and 51 gradient calls, log B0 was still 20 SE from the optimum. With a warm start and a scaled optimiser the same fit takes 13 outer iterations and 493 s (section 5.2).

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

**Several random processes per step** are where the k^2 order would bite. One and four random processes per step were compared with the state-space prototype's present form (section 5.5). Those are times of a light prototype model; in opal the tape per step is about 6 times larger.

Figures here: cost and memory against k (`scaling.png`); memory of the random-effect build with and without compression (`fig2-memory-re-build.png`).

### 5.2 Which levers help, and are they exact?

Section 5.1 gave the cost of the present formulation; this section lists the changes that reduce it without changing the model.

| lever | exact? | effect | experiment |
|---|---|---|---|
| Hessian compression (`tmbad.sparse_hessian_compress = 1`) | yes: same objective (checked with 40 random deviations) | io-yft random-effect build 1.4 GB instead of at least 12.8 GB; WCPO 2.77 GB, against a failed build without it (9.2 GB resident at the 13 GB address-space cap; killed at 15 GB without the cap) | first io-yft random-effect run; WCPO lever runs |
| zero-count composition cells skipped | yes: objective identical (relative 3e-15), gradient 3e-12 | tape -24% (io-yft, Dirichlet-multinomial); -23% (WCPO) and -7 to -15% (other models) from the patch's simpler density, not from skipping (correction below); WCPO Laplace gradient 46.0 -> 35.0 s, memory 3.82 -> 2.97 GB | engine validation; WCPO lever runs; independent review |
| tape rewrites: composition likelihood as one matrix product per fishery, vectorised population loop, batched length-to-age conversion | yes: objective identical to 3e-12 | WCPO tape 2.86 M -> 1.60 M lines (-44%), io-yft 0.82 M -> 0.35 M (-58%); WCPO objective call 35.9 -> 17.2 s, gradient 72.5 -> 44.0 s, one iteration 108 -> 61 s, memory 3.0 -> 1.6 GB; io-yft iteration 17.5 -> 12.0 s | WCPO tape-reduction work |
| fast driver | same optimum where both converge | io-yft 133 -> 13 iterations; none on NPO swordfish or WCPO | engine validation; WCPO lever runs |
| Schur SEs with the two-gradient correction | within 0.89-1.06 of sdreport's | about 2 min instead of about 50 (estimated) | independent review |
| harvest-cap candidate fix (not adopted) | bit-identical on slack fits | tape +49% opakapaka, +28% bundled io-yft, +9.6% WCPO | engine-bug reproductions |

Timings of the WCPO lever runs and of the tape-reduction work come from different machines (the second is about 2 times slower); compare ratios only.

**Correction (2026-12-24, from the review of #296; see #364).** The figures for multinomial models in the zero-cell row are right as measured, but the saving is not from skipping cells. opal 0.2.0 adds `lf_addtocomp` to the observed proportions as well as the predicted ones, so no multinomial cell of the bundled models is exactly zero and none is skipped: the reduction came from the patch's simpler way of writing the density, on plain numbers. This covers WCPO bigeye (tape -22.7%, and the Laplace gradient and memory figures beside it) and the other multinomial models. The Dirichlet-multinomial figures stand: its counts are integers with true zeros.

**Limits of the exact reductions.** The zero-cell skip is exact only while predicted compositions are renormalised to sum to one. In the WCPO tape before the rewrites, weight compositions are 58.6%, length compositions 14.5% and dynamics, growth and selectivity 26.4%; after them the compositions are 90%. About 4 tape lines per composition cell remain, so models with many composition cells stay large. In the single-lever runs the likelihood rewrite covered the multinomial only and the population-loop rewrite assumed selectivity constant over years. The combined prototype lifts both: lean forms exist for the Dirichlet-multinomial (no saving beyond the zero-cell skip), the Dirichlet (io-yft tape 0.54 of the unmodified tape against 0.66 without it; not in the combinations of section 4) and an estimated length-at-age key, and the loop takes selectivity that varies by step (sections 2.2 and 4). Neither lever changes iteration counts or the k^2 order; together they are worth about half of each Laplace call.

**OSA and simulation under the zero-cell skip** (zero-cell checks; independent review). OSA residuals were checked only for equality with and without the skip, on two composition rows, through the building block of the random-effect branch (`oneStepPredict`) on a fixed-effect model. The build-purpose switch is therefore defensive: it guarantees the invariant instead of relying on that check.

**Laplace drivers** (engine validation; independent review; WCPO row from the lever runs on b69f483b with the zero-cell skip on). *Plain driver*: `nlminb` on the Laplace objective. *Fast driver*: warm start from the penalised fit, `nlminb(scale = 1/SE)` from the penalised Hessian, exact bounds, TMB's inner solver, Hessian compression.

| model | deviations | plain driver: iterations, time | fast driver: iterations, time | reading |
|---|---|---|---|---|
| io-yft | 256 | 133, 4764 s | 13, 493 s | same optimum (parameters within 0.0004 SE), both from the same warm start; the plain run had bounds on 2 of 53 parameters |
| opakapaka | 75 | 60, 29 s | 14, 5.7 s | same optimum |
| NPO swordfish | 46 | 153, 58 s | 154, 49 s | no gain in iterations; ends 0.13 lower; 4-5 parameters at bounds |
| EPO bigeye | 187 | capped at 90 min | 70, 3128 s | fast driver stopped 0.56 above the best objective, max gradient 0.018 |
| WCPO bigeye | 268 | capped at 12 iterations (default driver) | 36, 7330 s, stopped | no optimum (section 5.3) |

The scaling helps where the penalised Hessian is a good guide (io-yft, opakapaka) and not elsewhere. A scaled driver needs a final gradient check on the unscaled problem and a restart or Newton step when it fails. Final gradients of Laplace fits in this study are 0.001-0.03 (one fit 0.10): the Laplace gradient carries noise of about 0.01 from the inner tolerance, so a criterion of 1e-3 is not met without tightening the inner solve. On the bundled io-yft data in the combined prototype the same fast driver cut iterations 2.2 times (186 to 86), not 10 times, and the two drivers stopped at slightly different points (section 4.5).

**Standard errors** (independent review). Schur-complement SEs take seconds and are within 9% of sdreport's for 52 of 53 parameters, but 30% too large for log sigma_R (0.1055 against 0.0814). Replacing that row and column by a central difference of the Laplace gradient (2 gradient calls, 106 s) gives 0.0806, and all 53 SEs within 0.89-1.06 of sdreport's. sdreport took about 50 min (estimated, from the first io-yft run).

**Compression is a per-build choice.** It is needed for the dense Hessian of the present formulation (memory) and harmful for a sparse one (section 5.5), hence the per-build setting of item 11.

Figures here: WCPO and io-yft tape share by component, before and after the rewrites (`fig-tape-share-by-component.png`); WCPO time per configuration and memory with and without compression (`fig-time-per-configuration.png`).

### 5.3 Why does WCPO bigeye fail, and what fixes it?

The levers of section 5.2 make each WCPO bigeye call cheaper, but the quarterly fit still does not converge. This section diagnoses the cause and separates the changes that do let a fit converge.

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

**How well the data inform each deviation.** Data curvature (inner-Hessian diagonal minus 1/sigma_R^2) is below 1 only at the ends: WCPO steps 1-20 (1952-1956) and 263-268 (2017 Q3-2018 Q4); io-yft the last 4 steps and scattered early ones (one early WCPO contrast, 1954 Q3/Q4, with data curvature about 0.5, is the exception to the ends-only pattern). A count rule (cohorts seen by 20 or fewer composition observations at selectivity above 0.1) picks a terminal window of 6 quarters on WCPO and 7 on io-yft (curvature below 1: 6 and 4) but misses WCPO's early window. These poorly informed deviations are held by the prior and are not the ill-posed directions, which sit where data curvature is largest (block medians 8-17; 22-48 at the largest loadings). A window option therefore addresses poor information, not WCPO's convergence; sigma_R, or tying quarters within a year, addresses convergence.

**Refits that separate the fixes** (WCPO convergence work; fast driver, reduced-tape engine except the first row, run side by side at load 2-6).

| what is held | convergence | objective | B0 | depletion |
|---|---|---|---|---|
| last 8 deviations at 0 | cap, not converged; sigma_R 0.645 | 4029.909 | | |
| last 8 deviations and `par_sel[16]`, `[19]` | cap, not converged; sigma_R 0.714, rising | 4029.366 | | |
| last 8 deviations, `par_sel[16]`, `[19]` and sigma_R = 0.6 | converged: 31 iterations, max gradient 8.7e-4 (2.7e-5 after a Newton step), Hessian positive definite (at h = 1e-5) | 4030.3455 | 775,520 | 0.187 |
| `par_sel[16]`, `[19]` and sigma_R = 0.6; all 268 deviations free | `nlminb` convergence in 28 iterations; projected gradient 3.6e-3; Schur Hessian indefinite (-0.74), one selectivity parameter at a bound | 4027.3260 | 751,290 | 0.1837 |
| sigma_R = 0.6 alone | cap (45 min), gradient 0.36 | 4027.3261 | 751,420 | 0.1838 |

The objective of the third row is not comparable with the last two (8 fewer free deviations). The last two reach the same objective and quantities, so fixing sigma_R is what matters. The claim rests on that agreement, not on strict convergence criteria: only the third row meets them, and it holds eight deviations and two selectivity parameters as well. That row used b = 1 for the 8 deviations held at 0, which puts those recruitments 16.5% below the stock-recruit curve (effect on B0 and depletion not measured). The penalised fit gives B0 872,992 and depletion 0.197.

**One deviation per year converges with sigma_R estimated** (the WCPO one-deviation-per-year fit; qualified by the combined-prototype rerun at the end of this section). Every quarter of a year takes that year's deviation (67 instead of 268), through a year-indicator matrix, because b69f483b does not run `recruitment(deviations = "per_year")`.

* Convergence: `nlminb` code 0 in 70 iterations, 2179 s at load 4-5 (about 31 s per iteration); max gradient 0.0031 (0.0246 after a restart: gradient noise); Schur Hessian positive definite (0.34-4051).
* Inner Hessian at the optimum: smallest eigenvalue 4.06, condition 590, against 0.0088 and 1.2e5 at the quarterly fast-driver stopping point. Tying the quarters of a year removes the near-singular directions that the diagnosis identified; the two experiments agree.
* Fit: objective 4025.865, within the range of the reduced-rank fits (4023.1-4026.9; no converged quarterly fit exists to compare). The within-year contrasts are 17% of the variance of the penalised quarterly deviations.
* Quantities: sigma_R 0.419 (SE 0.123; the SD of annual deviations, not comparable with the quarterly 0.6), B0 790k, depletion 0.198.

**Every reduced-rank basis tried also converged with sigma_R estimated** (60-131 iterations, 7-37 min under load, max gradient 0.001-0.012; section 5.4). Several of those fits have a non-positive-definite fixed-effect Hessian from the flat selectivity direction, which is the second identifiability problem and is addressed by priors or fixing (item 9).

**The converged alternatives side by side.** No free quarterly Laplace fit exists to compare against. Objectives are comparable only within one prior structure.

| fit | sigma_R | convergence quality | objective | B0 | terminal depletion |
|---|---|---|---|---|---|
| penalised quarterly | 0.6 fixed | converged | 4087.164 (joint) | 873k | 0.197 |
| Laplace, quarterly, 8 deviations and 2 selectivity parameters held | 0.6 fixed | strict criteria met | 4030.346 | 776k | 0.187 |
| Laplace, quarterly, 2 selectivity parameters held, all deviations free | 0.6 fixed | optimiser converged; Hessian indefinite | 4027.326 | 751k | 0.184 |
| Laplace, per year | 0.42 estimated | converged; Schur-complement Hessian positive definite (combined-prototype rerun: indefinite by finite differences) | 4025.865 | 790k | 0.198 |
| Laplace, AR(1) basis (correlation 0.5), rank 20 / 40 | 0.60 / 0.52 estimated | converged; positive definite | 4026.9 / 4023.1 | 906k / 871k | 0.195 / 0.195 |
| Laplace, AR(1) basis (correlation 0.5), rank 40 | 0.6 fixed | converged (code 0, 57 iterations); max free gradient 2.6e-4 in one evaluation, no restart; 3 selectivity parameters at bounds; positive definite (0.24-1.4e4) | 4024.767 | 876k | 0.185 |
| Laplace, B-spline rank 40 | 0.46 estimated | converged; positive definite | 4018.5 (best AIC, 8091.1) | 670k | 0.181 |
| Laplace, polynomial rank 20 / 40 | 0.33 / 0.35 estimated | converged; Hessian not positive definite | 4028.2 / 4023.7 | 783k / 787k | 0.206 / 0.199 |
| penalised polynomial rank 20 / 40 | 0.6 fixed | converged; positive definite | joint, not comparable | 739k / 707k | 0.181 / 0.164 |

B0 ranges from 670k to 906k and depletion 0.172-0.233 across the Laplace reduced-rank fits (0.164 with the penalised polynomial). For this stock, the choice of recruitment structure moves B0 by more than the choice of estimation mode did on io-yft.

**The combined prototype does not change the picture** (recommended combination of section 2.2, whose WCPO tape is 0.44 of the development version's; several jobs at once). No WCPO configuration met strict convergence criteria.

* Quarterly deviations, sigma_R estimated: stopped after 25 gradient calls and 52 min with the objective still falling (4024.007) and the gradient oscillating between 2.9 and 174; sigma_R 0.79 at the best point.
* Quarterly deviations, sigma_R fixed at 0.6: a plateau at 4027.326 (B0 751,474, depletion 0.184), the objective of this section's refits with sigma_R fixed, with the gradient at about 0.1 for 30 calls and an indefinite Hessian of the free parameters (eigenvalue -15.4).
* One deviation per year, sigma_R estimated: the point of this section's per-year fit (objective 4025.865, B0 790,209, depletion 0.198, sigma_R 0.419) at about 15 s per gradient call, with a projected gradient of 0.004 on the free parameters. A finite-difference Hessian of the Laplace gradient over the free parameters has an eigenvalue of -167, where that fit's Schur-complement Hessian was positive definite; the two checks were not reconciled.
* Three selectivity parameters were at their bounds in every run of the combined-options rerun (section 4), and the holds of this section's strictly converged refit (eight deviations and two selectivity parameters) were not repeated.
* The end-to-end per-year fits stopped at projected gradients of 0.008-0.014, and the two drivers ended at different points in objective and B0 (section 4.5).

The convergence problem is a property of the model and its information. The engine options roughly halve the cost per call and leave it as it was.

Figures here: data curvature per recruitment deviation, WCPO (`fig-deviation-informedness.png`); deviation windows by rule (`fig-window-wcpo.png`, `fig-window-ioyft.png`).

### 5.4 What do alternative recruitment parametrisations cost statistically?

Section 5.3 showed that tying or smoothing the deviations lets WCPO fits converge; this section asks what that costs. The reduced-rank fits write `rdev = M z`, z ~ N(0, sigma_R^2 I), with a k x r matrix M in the data: the leading eigenvectors of an AR(1) correlation (0.5 or 0.9), cubic B-splines with a random-walk prior, orthonormal Legendre polynomials in time, a year-by-season polynomial tensor, and the year indicator of section 5.3. The prototype patch is 7 lines in `R/model.R`.

**Convergence and data fits first.** All io-yft fits that started converged (`nlminb` code 0, 72-117 iterations, max gradient 0.004-0.025, one B-spline rank-20 fit 0.10, Hessian positive definite). On io-yft, index and composition fits are unchanged from rank 20 up: log-CPUE residual RMSE 0.065-0.081 (0.065-0.075 for the AR(1) and spline bases) against 0.066 at full rank (0.097-0.100 at rank 10); composition RMSE 0.0776-0.0778 against 0.0778. WCPO convergence is in section 5.3.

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

### 5.5 Is state-space worth it?

A state-space formulation is the other way out of the k^2 order of section 5.1. This section reports a stand-alone prototype; what was measured inside opal is in section 3.2.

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

At 300-400 steps the state-space form is roughly 20-30 times cheaper per iteration than the present form with recruitment as the only random process (like for like, fishing mortality fixed in both: second against fourth column), and over 100 times with four random processes per step (first against last column). These are the prototype's times. In opal the tape per step is about 6 times larger (about 3,700 lines against 600) and the state has 28 or more ages against 12, so a state-space opal would cost several times more per step (estimated), still linear.

**The answer.** Not for recruitment deviations alone at 300-400 steps, where the present form is affordable. Yes, in principle, for several random processes per step, where it is the only route measured here that stays linear. The combined prototype removes the doubt about the catch equation: the mode works inside opal with the known-catch rule and the cap (section 3.2).

**What opal's dynamics need** is measured in opal and listed in section 3.2. A reading of the code alone misses two points, both in the observation code: the index likelihood and the composition likelihoods each couple every state to every other. Still unmeasured are bias adjustment under random states, sampling of io-yft's 7,196 states and composition OSA.

Figures here: state-space cost against steps (`cost-vs-T.png`); sparsity pattern at 256 steps (`sparsity-T256.png`).

### 5.6 Is MCMC viable?

Sections 5.1-5.5 concern the Laplace fit; this section asks the same of sampling.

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

**What the prior machinery must provide.** The rule "no optimiser bounds; a proper prior on every sampled parameter; report the share of draws outside the bounds" is supported by the io-yft results and shown to be necessary by the WCPO pilot. It creates a need the package cannot meet today: seeing what the priors imply. That is the prior machinery of item 16, which depends on the MCMC change (item 8) and on the simulation fix (item 2). Its share of draws in which catch exceeds the stock is a direct measure of how much unbounded sampling needs the harvest cap (#351).

Figures here: MCMC traces of the slow selectivity parameters (`fig3-trace-slow-parameters.png`) and of sigma_R (`fig4-trace-sigma-r.png`).

### 5.7 What does bias adjustment need?

The last question applies to every estimation mode above: what should the lognormal bias correction of recruitment be in each mode and under each deviation structure? opal computes recruitment as `BH(SSB) * exp(rdev - b * sigma_R^2 / 2)`; b (`bias_adj_y`) is data, default 1, the same in every estimation mode.

**The fits compared.** The Laplace fits are those of section 5.2 and the NUTS runs those of section 5.6. The Laplace estimates of log B0 and log sigma_R are within 0.13-0.17 posterior SD of the NUTS marginal modes.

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
* **The adjustment must follow the deviation structure.** A deviation that is held at 0 rather than integrated or sampled needs b = 0 in every mode, as the ramp gives uninformed years in a penalised fit (toy model: mean b 0.011 in uninformed years). This follows from the same theory and is untested here. Under a deviation map the general form is sigma_R^2 diag(M M') (section 5.4). It matters for the window option of item 14.
* The split of the penalised-to-Laplace B0 gap (8.1%, penalised at sigma_R 0.6 with b = 1 against Laplace with sigma_R estimated) into a sigma_R part and a ramp part depends on the order (sigma_R first 4.0% and 5.1%; ramp first 7.4% and 1.7%); neither is the attribution.

Figure here: io-yft recruitment and depletion by estimation mode (`fig1-recruitment-depletion.png`).

## 6. Untested items and caveats

This section collects what the study did not test and the caveats on what it measured, so that no result above is read as firmer than it is. The open points of the three design questions are also listed with them (sections 3.1-3.3).

**Data-fit diagnostics are thin.** The study has few residual diagnostics for random-effect fits. What exists is the io-yft residual RMSEs of the full-rank Laplace fit (section 5.4) and the OSA equality check of section 5.2. No OSA residual set of a full random-effect fit was produced.

**Not tested.**

* OSA residuals and simulation for a full random-effect fit. The OSA evidence of section 5.2 is two composition rows per method; simulation with random deviations fails on b69f483b (item 2). In the combined prototype, `opal_osa()`, `simulate()` at the fit and a refit ran on a random-effect fit of the first 32 steps of io-yft (1,989 residual rows) and gave the same results with and without the options. That simulation held the deviations at their fitted modes (a fixed-effect build), so it does not exercise the failing case. The full series was not run (OSA took 868 s for 32 steps).
* A simulation test of the Laplace approximation; the check is one data set against NUTS.
* Window treatments compared as refits (tied, fixed at 0, tighter prior); only "last 8 at 0" was fitted, with b = 1. The b = 0 point for fixed deviations is an inference from theory.
* A free quarterly WCPO Laplace fit with sigma_R estimated: none converged, so WCPO has no like-for-like benchmark for any alternative, and no Laplace-against-NUTS comparison.
* MCMC on WCPO with proper priors, with sigma_R sampled, or with per-year deviations; NUTS under a bias ramp; more than one seed anywhere.
* The reduced-rank patch with OSA, simulation, projections, MCMC or the configuration layer; the per-year fit through opal's own `recruitment(deviations = "per_year")`.
* The open points of the three design questions (sections 3.1-3.3) and the options left out of the combination matrix (section 4.1). Beyond those lists: state-space simulation beyond one opakapaka replicate, and a Baranov Laplace fit from a cold start or on WCPO.
* Selectivity that varies by step given as a data-only array: the lean loop would then silently fall back to the plain one (a hazard read from the code, not reached by any run). Per-step tape reuse beyond one standalone measurement (tape 0.39 of the plain form's, but Laplace gradient and inner Hessian about 2 times slower: not worth it for the Laplace path).
* A Hessian check of the end-to-end fits of section 4.5; a refit with catch at mid-step.
* Parallel Hessian columns; CPUE centring; any other back end.
* MFCL's per-level penalties on a year-by-season basis.

**Caveats on what was measured.**

* Wall times are mostly from shared cores (±30-50%). In the synthetic scaling runs the gradient at k = 256 varied 9.6-29.6 s across repeats. The reduced-rank k = 2048 points and all fit times of the reduced-rank fits and of the WCPO convergence work are under load.
* Capped or stopped runs are stopping points, not estimates: the three WCPO lever runs; the WCPO separating refits that ended at a cap (first, second and last rows of the table in section 5.3); EPO bigeye's Laplace fits (flat valley; approximate); NPO swordfish at the sigma_R bound.
* "Converged" for Laplace fits here means `nlminb` code 0 with a final gradient of 0.001-0.03 (one fit 0.10), except the WCPO refit with eight deviations, two selectivity parameters and sigma_R held (2.7e-5 after a Newton step).
* The scaling extrapolations beyond k = 1024 assume iteration counts independent of k; the k = 2048 gradient was not measured.
* The state-space prototype's times are the prototype's (12 ages, about 600 tape lines per step, Baranov); its random-effect count includes states and is not comparable with the k of the scaling runs. One seed.
* Two reduced-rank outputs were lost (io-yft and WCPO, AR(1) correlation 0.5, rank 80) and are quoted from logs without quantities. AIC counts fixed parameters only and compares different priors.
* The per-year fit assumes the first quarter of the series is season 1; its sigma_R is an annual SD.
* The WCPO MCMC pilot measured the pace of warm-up only; the gradients per iteration are inferred.
* The effort figures (reduced-rank feature 3-4 weeks, penalised-polynomial route about 1 week) are the prototype authors' estimates, not measurements.
* As the reading notes say, no WCPO quantity is an assessment result, and the io-yft fits, quantities and iteration counts of section 4 are not comparable with those of section 5, because section 4 used the io-yft data bundled with opal, a different data set.
* The combined-prototype timings are single runs: combination-matrix and pipeline runs at load 2-6, end-to-end fits at load 2.0-3.6. The per-step selectivity pair of section 4.5 ran at a higher load than the constant-selectivity rows. No combined-prototype Laplace fit met a 1e-3 gradient criterion.
* "No conflict" in section 4 is the state after the fixes. The fix for the unfished trajectory under Baranov is in a separate prototype build; the build that ran the combination matrix still has the bug (section 8).
* The state-space exponents in opal (1.20-1.46) mix the number of steps with an observation density that rises along the series; the 16 MB per composition is an estimate from three sizes.

## 7. Figures to include

The combined prototype produced no figures; its tables are in the result files listed in section 8. Paths are on sandbox branch `claude/opal-engine-study` unless stated; the first four are on `claude/opal-milestone-1-io-yft-re-mcmc`, folder `orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/output/fig/`.

| figure | goes in | path |
|---|---|---|
| cost and memory against k, dense formulation | 5.1 | `orchestration/opal-engine-study/s-scaling/output/scaling.png` |
| memory of the random-effect build with and without compression | 5.1 | io-yft branch, `fig2-memory-re-build.png` |
| WCPO and io-yft tape share by component, before and after the rewrites | 5.2 | `orchestration/opal-engine-study/p3-tape-wcpo/fig-tape-share-by-component.png` |
| WCPO time per configuration and memory with and without compression | 5.2 | `orchestration/opal-engine-study/w-wcpo-levers/fig-time-per-configuration.png` |
| data curvature per recruitment deviation (WCPO) | 5.3 | `orchestration/opal-engine-study/p3-tape-wcpo/fig-deviation-informedness.png` |
| deviation windows by rule, WCPO and io-yft | 5.3 | `orchestration/opal-engine-study/p3-tape-wcpo/fig-window-wcpo.png`, `fig-window-ioyft.png` |
| reduced-rank cost against k | 5.4 | `orchestration/opal-engine-study/p1-reduced-rank/fig-cost-vs-k.png` |
| recruitment series, full rank against reduced rank (io-yft, WCPO) | 5.4 | `orchestration/opal-engine-study/p1-reduced-rank/fig-recruitment.png` |
| state-space cost against steps | 5.5 | `orchestration/opal-engine-study/p2-state-space/output/cost-vs-T.png` |
| state-space sparsity pattern at 256 steps | 5.5 | `orchestration/opal-engine-study/p2-state-space/output/sparsity-T256.png` |
| MCMC traces of the slow selectivity parameters; of sigma_R | 5.6 | io-yft branch, `fig3-trace-slow-parameters.png`, `fig4-trace-sigma-r.png` |
| io-yft recruitment and depletion by estimation mode | 5.7 | io-yft branch, `fig1-recruitment-depletion.png` |

## 8. Where each experiment's files are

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
| combined-prototype plan and interface contract | `claude/opal-engine-study` | `opal-engine-study/phase-3-plan.md`, `opal-engine-study/phase3/README.md` |

**Combined prototype.** Every worker's folder is copied to `claude/opal-engine-study` under `opal-engine-study/phase3/<letter>/` (`results.md`, scripts, `output/`); each also has its own sandbox branch `claude/opal-engine-study-p3<letter>`. The engine code is on throwaway branches of the fork `N-DucharmeBarth/opal`, all based on upstream `dev` b69f483b; they are deleted only when the project lead says so.

| combined-prototype experiment | folder (`opal-engine-study/phase3/`) | fork branch (commit) |
|---|---|---|
| K: option contract, base with hooks, identity test | `k/` | `tmp-engine-proto` (d2306d9) |
| A: state-space states | `a/` | `tmp-engine-proto-a` (266057f) |
| B: catch forms and caps, plain Baranov | `b/` | `tmp-engine-proto-b` (d9e9bfe) |
| C: lean likelihood forms, per-step selectivity, tape reuse | `c/` | `tmp-engine-proto-c` (e100ab6) |
| E: operator walk | `e/` | `tmp-engine-proto-e` (664d5cf) |
| D: integration, compatibility matrix (`d/output/matrix.md`, `matrix-summary.md`, `matrix.csv`), pipeline checks | `d/` | `tmp-engine-proto-int` (b3b4047) |
| T: end-to-end fit timings | `t/` | uses `tmp-engine-proto-int` (b3b4047) |
| F: lean Baranov, unfished trajectory, data bound for the cap; fix of the unfished-trajectory bug | `f/` | `tmp-engine-proto-f` (8b1f565) |
