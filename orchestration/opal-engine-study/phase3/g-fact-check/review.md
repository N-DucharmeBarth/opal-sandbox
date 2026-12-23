# Fact-check G: phase 3 revision of engine-study-plan.md

Checked: `git diff 5f97599b bf23379c -- orchestration/opal-engine-study/engine-study-plan.md` (branch `claude/opal-engine-study-plan`), new and changed text only. Sources: `sources-index.md` §13, `factual-notes.md` ("Binding user decisions…", "Phase 3"), `phase3/{k,a,b,c,e,d,t,f}/results.md` and their outputs (`d/output/matrix.csv`, `d/output/scaling.csv`, `t/output/summary.csv`, `t/output/agreement-pairs.csv`, `a/05-cap.R`, `a/06-fit.R`, `d/osa-sim.R`, `d/polish2.R`), and milestone-1 issue draft 35 (`origin/claude/opal-milestone-1-orchestrator:orchestration/opal-milestone-1/issue-draft-35-simulate-random-effects.md`). Fork SHAs checked with `git ls-remote` on `N-DucharmeBarth/opal` (read only). No fits rerun, no R needed.

Result: 16 corrections. None changes a conclusion. 3 wrong numbers, 6 missing conditions or labels, 7 wording. Most of the new text checks out: every number in sections 4.1-4.6, 3.3, items 10-14 and 22-23, and section 8, except those listed below.

## Corrections

**1. Section 5.2, last sentence of the driver paragraph (line 260): wrong number (the sign is reversed).**
Quote: "the same fast driver cut iterations 2.2 times (186 to 86), not 10 times, and stopped 6.5e-5 lower in objective than the default driver".
Source: `t/output/summary.csv`: io-yft Laplace dev default 14393.1496532, dev fast 14393.1497178; rec default 14393.1496528, rec fast 14393.1497187. `agreement-pairs.csv`: d_obj (default − fast) = −6.6e-5. On io-yft the fast driver stopped 6.5e-5 **higher** (worse). Only on WCPO did it stop lower (5.5e-3). T's results.md has the same direction wrong in prose ("the default driver stops earlier, at a worse point"). Its table has it right.
Corrected: "…and stopped 6.5e-5 higher in objective than the default driver (on WCPO it stopped 5.5e-3 lower; section 4.6)."

**2. Section 3.1, "Under random states" (line 85): missing condition.**
Quote: "In the state-space inner solve on the first 64 steps of io-yft, started from states 4.5 times too small for a catch 30 times the observed, the solve returned the same mode in 32 Newton iterations against 10 … at 100 times the observed catch the solve failed. The cap reads one step's numbers only…"
Source: `a/05-cap.R` sets no `opal.proto.catch`, so the run used `pope`. That is dev's known-catch rule with its `posfun` penalty and no scalar cap ("the posfun cap is active", script header; A results §"Cap behaviour"). The scalar cap under random states was only *evaluated* at infeasible states: B §7 at joint level on opakapaka, and D `cap-test.R` on the T = 64 prefix. Neither ran an inner solve from an infeasible start. Because the paragraph follows the scalar-cap table, readers will take the 30x and 100x results as results for the scalar cap.
Corrected: "With the current rule (its `posfun` penalty, no scalar cap), the state-space inner solve on the first 64 steps of io-yft … returned the same mode in 32 Newton iterations against 10 …; at 100 times the observed catch it failed. The scalar cap was not run through an inner solve from an infeasible start. It reads one step's numbers only, so the Hessian's sparsity is unchanged (D's 48 state-space cells)."

**3. Item 19 (line 65) and section 3.2 "Fits" bullet (line 106): missing condition.**
Quotes: item 19 "in opal, with the known-catch rule and the cap, it fits and stays banded"; 3.2 "Opakapaka (75 steps): 79 iterations, 159 s … First 128 steps of io-yft: 183 iterations, 503 s, maximum gradient 0.018 …".
Source: `a/06-fit.R` and A's fit table: no `catch` option (dev rule, no scalar cap), sigma_R fixed at 0.6, opakapaka with dev forms. Both fits stopped on nlminb relative convergence. Neither met the 1e-3 gradient criterion: 0.0015, and 0.018 with sigma_N at its lower bound. The scalar cap with random states was checked in D's matrix cells (exact, nnz unchanged, finite) and in D's scaling runs (first Laplace calls), but never in a fit.
Corrected, item 19: "…phase 3 met the first part of the earlier gate: in opal, with the known-catch rule, it fits (relative convergence, maximum gradient 0.0015-0.018, sigma_R fixed at 0.6) and stays banded, and the scalar cap keeps it banded and finite (section 3.2)…". 3.2 Fits bullet: add "sigma_R fixed at 0.6, current catch rule without the scalar cap".

**4. Section 3.2 "Time" bullet (line 103): missing condition.**
Quote: "… and 1.20 (recommended combination, T = 16-128, load 5), against 2.11 and 2.17 for the deterministic state."
Source: D results, scaling table, and `d/output/scaling.csv`. 1.20 is right for T = 16-128 (`factual-notes.md` says 32-128, which is wrong; 32-128 gives 1.18). The load is 4.7-5.9 at the starts (D: "load 4.7-5.9 throughout"; the last row ends at 3.3), not "5". The deterministic 2.17 comes from S's mirror-tiled io-yft series at T = 256-1,024, not from the io-yft prefixes. `sources-index.md` §13 also says "io-yft prefixes", which is wrong.
Corrected: "… and 1.20 (recommended combination, T = 16-128, load 4.7-5.9), against 2.11 (the same prefixes) and 2.17 (recommended combination on S's tiled series, T = 256-1,024) for the deterministic state."

**5. Section 5.5, "What opal's dynamics need" (line 417): wrong number.**
Quote: "One point of that reading was wrong: the index likelihood does need a change, because centring each index on the mean of its predictions couples every state to every other."
Source: A results, diagnostic 3. Phase 2's reading (removed text: "Compositions use catch at age within a year, which keeps the band narrow") was wrong as well. `get_length_like()`/`get_weight_like()` and the lean multinomial multiply all observed years' catch at age in one atomic product, which makes the Hessian dense. The plan's own section 3.2 lists three such pieces of code.
Corrected: "Two points of that reading were wrong: the index likelihood centres each index on the mean of its predictions, and the composition likelihoods multiply the catch at age of all years in one product; both couple every state to every other (section 3.2)."

**6. Section 6, first "Not tested" bullet (line 509): missing condition. This answers flagged item 2.**
Quote: "In phase 3, `opal_osa()`, `simulate()` at the fit and a refit ran on a random-effect fit … gave the same results with and without the options; how that simulation relates to the failure of item 2 was not examined …".
Source: `d/osa-sim.R`. The simulation object is `RTMB::MakeADFun(func = cmb(opal_model, d_full), parameters = <fitted parList>, map = inp$map)` with **no `random` argument**. It is a fixed-effect build with the deviations held at their fitted modes, so it simulates observations conditional on the modes. Draft 35's failure is RTMB's random-effect simulation (`simref` for `rdev_y` used before its `dnorm()`), and that path is never entered here. The two results do not conflict, and item 2 stands.
Corrected: "…gave the same results with and without the options. That simulation held the deviations at their fitted modes (a fixed-effect build, `d/osa-sim.R`), so it does not exercise the random-effect simulation that fails on b69f483b (item 2). The full series was not run (OSA took 868 s for 32 steps)."

**7. Section 4.6, convergence sentence (line 190): missing condition.**
Quote: "no Laplace fit here reached a maximum gradient below 1e-3 (projected values 0.006-0.055 on io-yft and 0.008-0.014 on WCPO's free parameters), and no Hessian was checked."
Source: `t/output/summary.csv`. The io-yft penalised rows also stopped above 1e-3 (projected 0.017 dev, 0.019 rec). Only WCPO penalised reached 0.0019. The WCPO "capped" row stopped at 0.59, which the table labels.
Corrected: add "; the io-yft penalised fits stopped at 0.017-0.019".

**8. Section 3.1, "What keeps it open", penalty bullet (line 89): wrong number (minor).**
Quote: "(1e7 to 1e24 in the cap runs, 1e8 to 1e14 in the combination runs)".
Source: B §7 gives scalar-cap penalties of 4.5e6-6.2e7 under random states (opakapaka). D's results.md "Caps" bullet gives 4.4e6 / 2.9e8 for the state space and 3.9e8 / 9.3e13 for the deterministic model. The 1e8-1e14 is D's own rounded summary.
Corrected: "(about 4e6 to 1e24 in the cap runs, 4e6 to 1e14 in the combination runs)".

**9. Section 3.3, "Exact lean form" (line 125): wording.**
Quote: "equals the plain one: objective within 3.7e-16 and gradient within 5.8e-15 relative, under the hooked loop and the operator walk …".
Source: F, "Exactness". Under `walk`, `baranov_lean` dispatches to B's plain form ("the plain form, a dispatch check"). The lean code runs only under `dyn = "ops"` while taping. The numbers are right.
Corrected: "… under the operator walk (under the hooked loop the option falls back to the plain form) …".

**10. Section 4.2 table, D4 row (line 162): wording.**
Quote: "patch artefact; reports and projections would have been wrong in the deterministic walk too".
Source: D, D4: "Also a reporting bug of `ops` alone". The hooked walk was never affected.
Corrected: "… wrong in the deterministic operator walk too".

**11. Section 4.3, "Same tape as the lean loop" (line 172): wording.**
Quote: "… (io-yft 347,035; WCPO 1,603,223) once it records only what observations read while taping."
Source: E already recorded only what observations read, and it still had the plain walk's tape (E: "The gap to `lean` is the catch hook's plain form"). D2's fix was to set `ctx$lean` for `ops`, so that the walk calls the lean catch form while taping (D, D2: "the operator walk called B's plain catch").
Corrected: "… once its removal uses the lean catch form while taping (D2)."

**12. Summary 3 (line 17): missing condition. This answers flagged item 6.**
Quote: "The per-year fit is therefore a stable stopping point, not yet a verified optimum."
Source: D gives the per-year rerun as "not a positive-definite optimum; not converged" (finite-difference Hessian of the free parameters, eigenvalue −167). T: the default driver reaches the phase 2 point again (4025.864817, dev and rec). The fast driver, with the same options, ends 5.5e-3 lower (4025.859308) with `par_sel[16]` at −0.054 instead of its bound −6.63, and B0 783,379 against 790,215 (`t/output/agreement-pairs.csv`). The point can be reproduced with the default driver, but it is not the lowest point found. "Stable" overstates it.
Corrected: "The per-year fit is therefore a reproducible stopping point of the default driver on a flat objective, not a verified optimum: the fast driver ended 5.5e-3 lower with one selectivity parameter off its bound and B0 0.9% lower (section 5.3)."

**13. Section 5.3, phase 3 bullet (line 330): wording.**
Quote: "Three selectivity parameters were at their bounds in every run".
Source: that holds for D's runs. In T's rec fast-driver run, `par_sel[16]` is −0.054 (off its bound), as the plan's next bullet reports.
Corrected: "… in every run of the integration worker (D) …".

**14. Section 4.6, per-step selectivity bullet (line 201): wording.**
Quote: "these two rows ran at a higher load than the rows above and are not comparable with them."
Source: `t/output/summary.csv`, mean load: walk per-step 2.82 and rec per-step 3.52, against 2.10-2.83 for the main io-yft and WCPO rows. Only the rec row is clearly higher. T calls the per-step rec against constant rec comparison load-confounded (3.5 against 2.1).
Corrected: "the recommended per-step row ran at load 3.5 against 2.1 for its constant-selectivity counterpart, so the two are not comparable".

**15. Summary 6 (line 20): wording.**
Quote: "a scalar cap on fishing mortality is bit-identical when the catch is feasible".
Source: B §1: identity holds "while `1 - h` exceeds about 0.04". A feasible catch with a largest rate above about 0.96 binds the cap. Section 3.1 of the plan says "when slack".
Corrected: "… is bit-identical when it is slack (largest rate below about 0.96) …".

**16. Section 6 caveats (line 533, unchanged line now inconsistent): wording.**
Quote: "The effort figures (… state-space several weeks) are the prototype authors' estimates". Section 3.2 no longer quotes the state-space effort estimate (it was replaced by A's measured +213/−12 lines), so this caveat refers to a figure the plan no longer uses.
Corrected: drop "state-space several weeks", or restore the estimate in section 3.2's "Build the mode" row beside the measured patch size.

## Flagged items

1. **State-space operator-walk cells: 16, not 24.** `d/output/matrix.csv` has 16 cells with `trunc64 / random / ops`: 2 catch x 2 likelihood x 2 form x 2 selectivity. D's "24 state-space `ops` cells" in its §5.1 row is wrong; its D4 row ("16 state-space `ops` cells rerun") is right. The plan gives no count ("the state-space combinations with the operator walk"), so no correction is needed.
2. **`simulate()` for random-effect models.** No conflict. D's simulate was a fixed-effect build with the deviations at their modes (`d/osa-sim.R`, no `random =`), so it never entered the failing path of draft 35. Item 2 ("errors for every such model on b69f483b") stands. Section 6 should say so instead of "not examined" (correction 6).
3. **"load 5" for the 1.20 exponent.** D gives load 4.7-5.9 at the starts (the last row ends at 3.3). Use "load 4.7-5.9". The T range 16-128 in the plan is right (correction 4).
4. **"3-line" fix of the unfished trajectory.** F: "+3/−3 lines in `R/proto-ops.R`". "The fix (3 lines)" is acceptable: three lines were changed. "(+3/−3)" would be more exact. No correction needed.
5. **"roughly halve the cost per call" on WCPO.** Confirmed. K: WCPO Laplace gradient 106.6 s to 47.7 s (0.45). F: 0.46 of dev's Laplace gradient. T, WCPO per-year: 35.9 s to 15.1 s per gradient call (0.42). D: "about half of dev's".
6. **Per-year fit, "a stable stopping point, not yet a verified optimum".** The direction is right: D says no positive-definite optimum and not converged. "Stable" is too generous given T's fast-driver point 5.5e-3 lower (correction 12). On the Hessian conflict: D's −167 comes from `optimHess` with its default step (1e-3) on a Laplace gradient whose noise is about 0.01. That puts entry noise around 5-10, so −167 is probably real. It was taken over the free parameters only, while phase 2's matrix was a Schur-complement Hessian. "The two checks were not reconciled" is a fair statement.

## Other checks

* **Check 1 (numbers):** all other new numbers match their sources. This covers the 4.1 matrix table (verdicts, exactness, 76,188 nnz, gains 80/80, 12/12, 19/20) and the 4.2 failures (235,676 against 38,108; 954,475 against 347,035; 1.7e32 against 67,671; about 2,700; +33/−7). It covers 4.3-4.5 (2e-16 and 3.2e-12; 3-14-line operators; +788/−34; 360,178 and 1,614,794 against 1,614,786; 1.8e-14 and 1.7e-15; 96% and 23x; 5.3e-16; +16.8% to +3.2%, +5.3% to +0.7%) and the 4.6 table and ratios. It also covers 3.1 (+0.5/+1.8/+2.6%, 0.9993, 14393.15, +3 to +57%), 3.2 (0.85-12.3 GB, 13.9 GB, about 16 MB (estimated), 0.70/0.33 s, 4.22/4.28 s, 2.48), 3.3 (816,129, 1,015,977, 9.6/9.5/1.9 s, 35.7/18.6 s, 2,646 s, 36 calls, 73/14.4 s, 1.95, 267 iterations in 27 s, 4/6/about 8 steps (estimated)), the item 10 Dirichlet 0.54/0.66, and the item 11 OSA 2.0e-12. Estimates in the new text are marked "estimated" in words, following the plan's own convention, rather than "(e)".
* **Check 2 (stopped runs):** the T > 192 out-of-memory run, the Baranov 45-min stop, the WCPO non-convergence and the 1e-3 gradient criterion are all stated where they are used. Exceptions are corrections 3, 7 and 12.
* **Check 3 (phase 1-2 text):** every change to earlier text has a cause in phase 3. Summary 3's "two" became "flat" selectivity parameters because three are at bounds. Item 13's old cost figures are superseded by B. Item 14's "converged" was qualified by the phase 3 rerun. Section 5.5's list was replaced by A's measurements. The one side effect is correction 16.
* **Check 5 (items 5, 10-13, 19, 22, 23):** each is supported by the cited sections. Items 3 and 19 have the conditions above. All are consistent with the binding decisions: per-step selectivity is in items 10 and 13, the unfished trajectory is kept in item 10 and section 4.5, and Baranov is in items 12 (interval removal) and 23. Section 6's data-only per-step selectivity hazard (C) is listed.
* **Check 6 (section 8):** the fork branches and commits all match `git ls-remote`: d2306d9, 266057f, d9e9bfe, e100ab6, 664d5cf, b3b4047, 8b1f565. All nine `claude/opal-engine-study-p3*` sandbox branches exist (k, a, b, c, d, e, f, t, plus p3-tape-wcpo). `sources-index.md` §13 gives no SHA for `-e`; D's table and the remote both give 664d5cf.

## Source errors found on the way (not in the plan; for the orchestrator)

* `factual-notes.md`, Phase 3, A: "D's 1.20 (recommended combination, T = 32-128, load 5)". D gives T = 16-128 (32-128 gives 1.18).
* `sources-index.md` §13, scaling row: "deterministic 2.17 (io-yft prefixes)". This is S's tiled series, T = 256-1,024.
* `phase3/t/results.md`: "The default driver stops earlier, at a worse point, than the fast driver: io-yft 6.5e-5 higher objective". On io-yft it is the fast driver that is 6.5e-5 higher; T's own table shows this.
* `phase3/d/results.md`, §5.1 row: "24 state-space `ops` cells". There are 16.

## Not checked

* The phase 2 Schur-complement Hessian of the per-year fit was not recomputed to reconcile it with D's −167. That would need R and a refit or stored parameters.
* F's io-yft and WCPO ADREPORT comparison of lean against plain Baranov after the D3 fix was run on opakapaka only. The plan says so in substance ("opakapaka"); it was not rechecked.
* Timings were not recomputed from logs beyond `t/output/summary.csv` and `d/output/scaling.csv`.
