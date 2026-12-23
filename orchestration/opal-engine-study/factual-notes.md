# Engine study: factual notes for the synthesis

Known caveats per run, things a reader could misread, and where sources disagree. Paths and branches are in `sources-index.md`. "Superseded" means a later source replaces the number; use the later one.

## Binding user decisions for the production lean population loop (2026-12-20, via the parent)

These constrain every recommendation and every timing of "recommended options" from phase 3 on:
* **Time-varying (per-step) selectivity is allowed**: the lean loop must not assume selectivity constant over time (P3's `p3-dyn` assumption and C's guard are not acceptable as production behaviour).
* **The unfished trajectory is kept**: no `skip0` (`opal.proto.dyn_skip0` / `opal.p3_skip0` off); gains quoted with skip0 on are not production gains.
* **Baranov as well as Pope**: the lean loop must work with the Baranov catch equation as well as the Pope-type known-catch harvest rate.

## Engines and patches (they differ between runs)

* Phase 1 (RUN, V, A, B, Z, R) ran on opal upstream `dev` **361e3e9** (B and R also on 8ee5dd9, with identical files and numbers). S, W and phase 2 (P1, P3, P4, PY) ran on **b69f483b** (0.2.3) plus `dm-zero-cell.patch`; P1 adds `p1-basis.patch`, P3 its `p3-*.patch`. P2 is a standalone RTMB model, not opal.
* No run used the harvest-cap patch (0001) except B's own tests and timings. The attach retry (0002, #350) was not in any later engine.
* The zero-cell patch is switched by an option; W, S and P-runs state when it was on. V Task 4's numbers (tape -7 to -25%) are on 361e3e9; W's WCPO -22.7% is on b69f483b.

## Load and timing (most wall times are noisy)

* Phase 1 ran several workers on 4 shared cores (load 2-6): wall times are about ±30-50%; iteration counts, call counts and tape sizes are the reliable comparisons. A container restart around 22:43 on 2026-12-18 killed some A and B runs, which were rerun.
* S: 4 shared cores, load 1.7-4.6 (2.0 at k = 2048); the same k = 256 gradient varied 9.6-29.6 s across repeats; timings ±30%. Exponents are fitted over a factor of 8 in k and are steadier.
* W: idle machine, load about 1.0, one job at a time (the most reliable WCPO timings). P2: one run at a time, load 1.0-1.5.
* io-yft per-iteration time measured by S (35-41 s at k = 256 from fn + gr) agrees with the io-yft fits (36-38 s per iteration).

## Stopped, capped or partial runs (read as lower bounds or stopping points)

* RUN's default random-effect fit: 3.8 h, then the attach error; its own end point (`opt$par`) was not saved, so the failure is reproduced at the Laplace optimum, not at its last iterate (R).
* V Task 2 part A: 60 min cap from the default start (51 gradient calls, not converged).
* EPO bigeye Laplace: variant (a) capped at 90 min; variant (d) stopped on relative convergence in a flat valley 0.56 above (b, c); A's fixed-sigma ramp fit capped at 60 min. Its numbers are approximate.
* NPO swordfish's sigma-estimated Laplace fit sits at the sigma_R lower bound.
* The stan-metric MCMC with bounds reached warm-up 100 of 400 in 33 min; "about 8 h" is an extrapolation.
* S at k = 2048: build, tape, memory, both Hessians and the inner solve measured; gradient, outer iteration and the zero-skip variant **not** measured (estimated; the gradient estimate, about 27-32 min, sits at the stop rule). k = 1000 and 2000 fit times are extrapolations that assume iteration counts do not grow with k.
* W: no WCPO Laplace fit converged. (d) was stopped by W's judgement after 36 iterations (2.0 h) with its gradient growing for 9 calls; the default driver stopped at its 12-iteration cap; d' hit its 50-min cap. B0, depletion, sigma_R and MSY at those points are not estimates. W's MSY uses catch-share fleet weights chosen by W.
* P2: the current-formulation run at T = 2000 stopped after the steady Hessian; T = 4000 not run for it. One seed, one data set.

## Things a reader could misread

* **Scaling exponent.** "About k^1.5" (R `s12`, k = 32-256) is superseded by "about k^2" (S, k = 256-2048): the smaller range is before the Hessian dominates. Report-revision.md was updated; early drafts and the first devlog entry (2026-12-18) still say k^1.5.
* **"About 1000 random effects workable"** was withdrawn; S gives k about 500 practical, 1000 only with the fast driver (about 2.2 h, estimated).
* **Depletion differences** between penalised/Laplace and MCMC are plug-in at the modes vs marginal posterior, not "mode vs mean".
* **Methot-Taylor ramp** targets the Laplace mode (1.1-1.2% below it on io-yft), not the NUTS mean; "within 0.5% of the NUTS mean" was two offsets cancelling (R).
* **Decomposition of the B0 shift** into sigma_R and ramp is order-dependent (sigma first 4.0/5.1%; ramp first 7.4/1.7%).
* **MCMC reversals after review**: out-of-bounds draws (22.7%) move B0 and depletion by at most 0.02 posterior SD; the earlier MCMC's B0 and depletion are usable (R-hat 1.001-1.002) with a 5.2% divergence caveat. V had said the opposite on both.
* **Schur SEs**: 30% too large for log sigma_R only; the 2-gradient correction gives 0.0806 vs sdreport 0.0814.
* **Driver (d)**: io-yft's variant (a) had bounds on only 2 of 53 parameters (names matched unexpanded), so "(a) vs (d)" there is also "almost unbounded vs bounded". (d) cut io-yft from 133 to 13 iterations but gave no gain on NPO swordfish and none on WCPO bigeye (W), and stopped early on EPO bigeye.
* **Compression setting depends on the Hessian**: on is required for the dense (current) formulation (memory); P2 shows off is far better for a sparse (state-space) Hessian (first Hessian 20 s vs 1,756 s at T = 2000). Do not carry "compression on by default" into a state-space engine.
* **P2's absolute times are the prototype's**: Baranov catch with log-F random walk, 12 ages, about 600 tape lines per step (io-yft about 3,700). Exponents transfer; times do not (estimated several times larger per step in opal, still linear). Pope/known-catch with posfun under random states was **not** prototyped and is P2's flagged main risk.
* **P2's state-space k counts states**: k = 15 T (12 ages + 3 F per step), so "60,000 random effects at T = 4000" is not comparable to S's k (deviations).
* **WCPO's (d) gradient at its end point is not trustworthy**: analytic -2843 vs central difference +306, in a region with inner Hessian minimum eigenvalue 0.0088.
* **Per-year deviations (PY)** are an engine-level equivalent (year-indicator basis in P1's patch, prior once per year), because b69f483b does not run `recruitment(deviations = "per_year")`.
* **Bias adjustment of a fixed deviation**: a deviation fixed at 0 has variance 0, so its bias adjustment should be b = 0 in every mode (the Methot-Taylor b at SE = sigma_R). P3 stage 3 used b = 1 on its 8 held deviations, which puts those recruitments about 16.5% below the stock-recruit curve (fact-check F).
* **init_bias_adj_a** default 0 vs bias_adj_y default 1 is latent: every model with free initial deviations supplies its own values (draft 6).

## Where sources disagree (and which to use)

| topic | earlier | later | use |
|---|---|---|---|
| Laplace cost exponent | k^1.5 (R `s12`) | k^2 (S) | S, over 256-2048 |
| WCPO fit time | 2-3 h estimated (V diagnostic) | not converged in 2 h (W) | W |
| WCPO cause | big tape, well conditioned at the start (V) | iteration count and an ill-posed region (W); adjacent-quarter contrasts (P3) | W and P3; V's start diagnostics still hold |
| out-of-bounds MCMC draws | distort results (V) | <= 0.02 SD (R) | R |
| earlier MCMC usability | unusable (V) | B0/depletion usable (R) | R |
| ramp vs NUTS | close to the NUTS mean (second-opinion review; A's first reading) | targets the Laplace mode; the closeness was two offsets cancelling (R) | R |
| SEs without sdreport | Schur SEs proposed as they are | log sigma_R 30% too big; 2-gradient fix (R) | R |

## Phase 2 runs

* **P2** (state-space prototype): see "Things a reader could misread" (prototype times, k counts states, compression off, Pope/posfun untested). Load 1.0-1.5, one run at a time; one seed.
* **P4** (WCPO MCMC pilot): **no draws**. Stopped at the 2 h cap with both chains at warm-up iteration 150 of 400 (load about 3 with 2 chains). No R-hat, ESS, divergences, out-of-bounds or #351-region numbers; the wide-prior rerun was not done. The "250-700 gradients per warm-up iteration" is inferred from wall time and the in-chain gradient time (0.042 s), not counted. A 1-chain 30 + 10 probe (all 10 draws divergent, step 0.0039, 41 leapfrogs) is too short to adapt and not representative. sigma_R was fixed at 0.6 (as in `opal_baseline_map`), so the sigma_R funnel was not exercised. 26 sampled parameters (log_B0, 4 log_cpue_q, 21 par_sel) have no proper prior (`priors` empty), so the posterior may be improper in those directions. The fixed-effect metric came from the penalised Hessian with condition 5.3e7.

* **P3** (WCPO convergence and tape diet):
  * The converged WCPO fit (stage 3) holds the last 8 deviations at 0, `par_sel[16]` and `[19]` at their penalised values and sigma_R at 0.6: it is **not** the free Laplace fit. Which of the three holds is necessary was not separated in the main run (follow-up pending). Its B0 775,520 and depletion 0.187 are at sigma_R 0.6.
  * The stage 2-3 fits ran three at a time (load 3-6): their wall times (2764 s for stage 3) are not quiet-machine times; per-iteration time alone is about 65 s on the reduced engine.
  * All fits except stage 1 used the reduced (tape-diet) engine; objective identical to 1e-12, so same problem.
  * "Converged" passes the gradient check only at h <= 1e-5 and the finite-difference Hessian is positive definite only at h = 1e-5 (indefinite at 1e-4): the Laplace objective is very curved; the cause (0.5 log det jumping by 0.27 for a 3e-3 step) was not found.
  * The sigma_R scan is at one set of fixed effects (the penalised optimum).
  * Terminal deviations are not among the near-singular directions; mapping them to 0 does not remove the small eigenvalues. This corrects the earlier expectation (parent's and the P3 brief's) that terminal or early deviations were the ill-posed directions.
  * Tape timings: this container's Laplace gradient on the base engine (72.5 s) is twice W's (35 s); compare ratios within P3 only. `p3-lik` covers the multinomial likelihood only (both datasets use it), not Dirichlet or DM; `p3-dyn` assumes time-invariant selectivity and weights.
  * MakeTape per step (in the brief) was not tried: the vectorised loop already leaves the population part at 8.7% of WCPO's tape.
  * **Follow-up (deviation window, separating fits)**: stage 4 (par_sel 16/19 and sigma_R fixed, all deviations free) is "converged" by nlminb code 0 but its projected gradient is 3.6e-3 (raw 0.105, `par_sel[6]` at a bound) and its Schur Hessian is indefinite (-0.74); stage 5 (sigma_R alone) hit the 45-min cap with gradient 0.36 at the same objective (4027.3261) and B0. So "sigma_R is the fix" rests on both reaching the same point, not on the strict criteria. They ran side by side (load 2-3). Stage 3 and stages 4-5 objectives are different problems (8 fewer free deviations) and not comparable.
  * Not run: tied-to-neighbour vs mapped-to-0 vs tighter-prior treatment comparison for the end deviations; only mapping the last 8 to 0 (stages 1-3) was fitted. So the issue has a rule for which deviations, not evidence for which treatment.
  * The window rule's two forms: data curvature < 1 (both ends) and n_comp <= 20 composition observations at selectivity > 0.1 (terminal end only). On WCPO the first 20 quarters have low curvature although 45-53 weight observations "see" them (only at old ages), so the count overstates early information. io-yft's early low-curvature steps are scattered, not a window. "Selectivity > 0.1" uses the penalised point's time-constant selectivity.
  * End deviations with low data curvature are held by the prior; they are not the near-singular inner directions (those are mid-series, where data curvature is 8-17). A window option addresses poor information, not WCPO's convergence; sigma_R (or tying quarters within a year, PY) addresses convergence.

* **P1 polynomial bases vs MULTIFAN-CL** (from the parent's reading of the MFCL source, `src/recinpop_orth.cpp`, `myorth.cpp`): P1's `pol` basis is MFCL's year basis up to sign (QR of Legendre polynomials at equally spaced points spans the same space, in the same degree order, as MFCL's Gram-Schmidt of monomials). It differs from MFCL in four ways: (a) columns scaled by sqrt(k/r), which changes only the penalty weight; (b) the intercept is penalised, where MFCL leaves the year intercept unpenalised; (c) the penalty weight comes from sigma_R = 0.6, where MFCL sets a weight per level; (d) `pol` runs over quarterly steps as one dimension. `pty` is MFCL's year x season tensor at full season degree, but without per-level penalties. So "a global polynomial follows local recruitment swings worse than local bases" carries over to MFCL; "the seasonal tensor is not worth it" holds only under P1's penalty choices.

* **P1** (reduced-rank bases):
  * Three or four R jobs ran at once (load 3-7): timings ±30-50%; the k = 2048 cost points are inflated by up to about 2x. Exponents come from four sizes (wide intervals for r = 40).
  * Final gradients 0.001-0.03, not below 1e-3 for most fits (P1 attributes this to Laplace gradient noise from the inner tolerance; a restart did not reduce it, no polish). The full-rank io-yft reference by the review's driver has 0.012, so "converged" here is nlminb code 0 at that level.
  * pdHess "no" for several WCPO fits: a flat fixed-effect direction (the selectivity ones), not the basis.
  * Lost outputs: io-yft ar5 r = 80 (sigma_R 0.6) and WCPO ar5 r = 80 are quoted from logs, without B0, depletion or pdHess. Not completed: the WCPO unscaled-driver ablation and part of the second queue. Correction (fact-check F): the WCPO B-spline r = 40 fit ran in the second queue and finished (B0 670k), so P1's "not completed" for it is wrong. `output/fit-wcpo-ar5-040-fixed-sc.rds` (sigma_R 0.6) also finished: code 0 in 57 iterations, positive definite, B0 876k, depletion 0.185; its gradient 2.6e-4 is a single evaluation without restart and 3 `par_sel` sit at bounds, so it is not better converged than the others. The io-yft pty r = 20 fit failed to start (NaN inner solve).
  * The sentence "best WCPO AIC is the B-spline r = 40 (8091.1)" sits inside P1's io-yft model-choice paragraph; it refers to the WCPO table.
  * P1's io-yft B0 summary (+9-18% at sigma_R 0.6) covers ar5 only; across bases it is +9-32% at sigma_R 0.6, and with sigma_R estimated the B-spline gives +27% (r = 40) and +148% (r = 20) (fact-check F).
  * AIC compares different priors (autocorrelated vs iid deviations); it is a model comparison, not a test of the approximation. AIC counts fixed parameters only.
  * **sigma_R changes meaning** under a basis: AR(1) bases are not variance-preserving (marginal variance 0.03-0.27 sigma_R^2 for ar5 r = 20), so estimated sigma_R values (e.g. 0.30-0.33 for ar9 and pol on WCPO, 1.18 for a B-spline on io-yft) are not recruitment SDs, and bias adjustment needs diag(B B').
  * Smoothing loss ("frac_lost") is measured against different references: io-yft against the full-rank Laplace deviations (sigma_R estimated; r = 10 against the sigma 0.6 reference), WCPO against the penalised deviations (no converged full-rank Laplace exists).
  * Reduced-rank B0 vs full rank on io-yft: with sigma_R fixed 0.6 the bias is upward (+9-18% at r = 20-40); with sigma_R estimated within about 3-5% at r >= 40. On WCPO the comparison is with W's unconverged stopping points and the penalised fit only.
  * The build-effort figures (3-4 weeks; about 1 week for the penalised-fixed route) are P1's estimates; the patch touched only `R/model.R` and did not test OSA, simulation, projections, MCMC or config.
* **PY** (one deviation per year, run by P1):
  * Engine-level equivalent (year-indicator basis, prior once per year), not opal's `recruitment(deviations = "per_year")`, which b69f483b does not run; quarter 1 of the series assumed to be season 1.
  * Ran at load 4-5 (2179 s; about 31 s per outer iteration). Max gradient 0.0031 after the fit, 0.0246 after a restart (noise). sigma_R 0.419 (SE 0.123) is the SD of annual deviations, not comparable to the quarterly 0.6.
  * Its objective (4025.865) is about that of ar5 r = 20-40: within-year contrasts add little likelihood. 17% of the penalised quarterly deviations' variance is within-year.
* **P3 vs PY on the ill-posed directions** agree: P3 finds the near-singular inner directions are within-year contrasts; tying quarters within a year (PY) removes them (smallest eigenvalue 4.06 vs 0.0088) and the fit converges with sigma_R estimated, which P3's quarterly stage fits did not.

## Phase 3 (opal itself, option-gated; see sources-index §13)

* **K**: the fit harness `k/fit.R` was written but not run to convergence by K; D found harness artefact H1 (with `fixed = TRUE` it froze sigma_R at 0.6, freed after re-stamping); opal's object path (`.opal_runtime_data()`) re-stamps correctly. Stored fits warn "implementation checksum differs" on the prototype engine (warning only).
* **A**: three changes outside the contract (CPUE log q centring removed, atomic matrix product in the composition likelihoods, lean multinomial) are needed for a sparse Hessian; D made "row-local observation operators" a contract rule (D1). Memory, not time, limits state-space in opal: 12.3 GB at T = 192, out of memory at T = 256 (about 16 MB per composition in the Hessian build, estimated); no full-length io-yft, WCPO or S-series random-state run exists. A's exponent 1.46 (walk, T = 16-192) vs D's 1.20 (recommended combination, T = 16-128, load 4.7-5.9; 32-128 gives 1.18): different combinations and loads. The io-yft T = 128 fit ended at gradient 0.018 with sigma_N at its bound; MCMC pilots (A on opaka, D on io-yft) did not converge. Composition OSA not done.
* **B**: the infeasible-catch penalty is finite but huge (1e7-1e24 in B; 1e8-1e14 in D): an open design item. With per-step selectivity the scalar cap costs +15-17% tape (D), not +3-4%. Baranov is a catch equation, not a cap; B could not run a Laplace fit with A's random states (NaN, out of memory in B's container).
* **C**: single runs. DM lean adds nothing beyond the zero-cell skip. C's per-step selectivity is guarded; the hazard (lean walk silently off when selectivity is a data-only 3-D array) was not reached by D's matrix (D used an AD multiplier). C edited `R/likelihoods.R` (X_prop) outside its slot. C's WCPO rows for per-step selectivity and the random-state check were not done by C (D covered random states).
* **E**: the dispatch hook is in the same commit as the walk; with `ops` the lean saving needed D's D2 fix; Baranov x ops applied M twice until D's D3 design change (a removal declares whether it owns an interval).
* **D**: matrix timings at load 2-6 (tape lines, nnz and exactness are load-free). The product excludes Baranov (only the D3 check), per-age caps, Dirichlet and state-space on WCPO. "0 conflict" is at the branch tip after D's fixes (+33/-7 lines); before them there were 2 real design conflicts and 4 patch artefacts. D does not state whether `skip0` was off in its cells; the binding decision (unfished trajectory kept) is applied in T. WCPO did not converge in any configuration D ran (sigma_R estimated: still falling after 52 min; sigma_R 0.6 and per-year: plateau, indefinite Hessian): a model-information property, as phase 2 found, not solved by the engine options. io-yft's recommended fit reaches the options-off optimum but its last gradient (5.6e-3) is not removed by one Newton step. **Lean Baranov was not built by D**: follow-up F2 (pre-approved by the user).
* **T** (end-to-end timings): 2-3 jobs ran at once (load 2-3.6), not one at a time as briefed, so wall times carry load noise; the per-step selectivity comparison (43.1 vs 18.2 min) is load-confounded against the constant-selectivity rows. No Laplace fit reached max gradient < 1e-3 (projected 0.006-0.055); no pdHess computed. Options vs dev agree to 1e-6 in objective for the same driver, but the fast driver stops at a different point from the default (WCPO 5.5e-3 lower objective, `par_sel[16]` -0.054 vs its bound -6.63; io-yft 6.5e-5); io-yft parameter agreement 1.3e-4 to 1e-3. The fast driver gave 2.2x fewer iterations here, not the study's 133 -> 13 (different data set: bundled `io_yft_data`, not the study model). WCPO "dev" Laplace rows used the prototype library with only `rdev = matrix` on (dev has no deviation map). "rec" = D's recommended set with `dyn_skip0 = FALSE` (binding decision).
* **F** (lean Baranov, unfished trajectory, per-step cap): started by the parent from its own brief (`orchestration/opal-milestone-1/prs/engine-synthesis/brief-p3f-lean-baranov.md`), plus the orchestrator's two additions; A's random states with lean Baranov were **not run** (F: the lean form touches only the removal). F found a bug in D's D3 fix (under ops + Baranov the unfished N0 lost M: depletion and its ADREPORTs wrong, objective right) and fixed it on `tmp-engine-proto-f`, so D's `tmp-engine-proto-int` (b3b4047) still has it. The Baranov Laplace fit was stopped unconverged at its 45-min cap: no Baranov optimum exists. Lean Baranov's inner Hessian costs the same as plain Baranov's (9.6 vs 9.5 s) despite a 20% smaller tape (atomic matrix products in the Newton steps). Fits on bundled `io_yft_data`, load 0.9-1.3.
* **Errors in worker texts (fact-check G)**: T's `results.md` prose says the default driver stopped 6.5e-5 higher on io-yft; its own table (`t/output/summary.csv`) shows the fast driver is 6.5e-5 higher (14393.14972 vs 14393.14965); only on WCPO did the fast driver end lower (5.5e-3). D's §5.1 row says 24 state-space `ops` cells; `matrix.csv` has 16. D's deterministic exponent 2.17 is from S's mirror-tiled series (T = 256-1,024), not the io-yft prefixes. D's `simulate()` check was a fixed-effect build with deviations at their modes, so it does not touch the random-effect simulation failure of milestone-1 draft 35. A's random-state cap test (30x catch recovers, 100x fails) and its state-space fits used dev's catch rule with its penalty, not the scalar cap, and sigma_R fixed 0.6.
