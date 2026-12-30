# Third review of ENGINE-SPEC (#296): the fixes after the Gemini review

Head 7f5e1dd5, compared with 14d5618c, on `upstream/dev` 2156b980. Read in full: `dev/ENGINE-SPEC.md`; DESIGN sections 5.8, 6, 8.1, 9, 11; the CONFIG-SPEC passages cited; `R/` where a rule quotes it. Scripts and output, my own code: `review-3-checks/`. "(run)" marks what was executed. Line numbers are those of 7f5e1dd5.

**Verdict: 0 blocking, 9 should-fix, 5 nits, and one question for the user (D1). B1, B2, S1 and S2 are right.**

## Question for the user

**D1. A Dirichlet fit to real data with empty bins overstates its theta (run: `b4-dirichlet.R`).** R54 fixes the simulation, so that simulated data follow the fitted density. The same test shows what happens to observed data, where setup puts the constant in place of a zero:

| n, true theta | constant | tails | simulated by R54: theta / true | data as observed, constant added: theta / true | SD (true 1.80) |
|---|---|---|---|---|---|
| 200, 10 | 1e-8 | empty | 1.52 | 2.05 | 1.82 |
| 200, 10 | 1e-3 | empty | 1.01 | 2.39 | 1.80 |
| 30, 10 | 1e-3 | empty | 1.00 | 2.78 | 1.79 |
| 30, 10 | 1e-8 | empty | 1.12 | 0.03 | 4.20 |
| all four n and theta | 1e-8 to 1e-3 | pooled | 0.98 to 1.03 | 0.99 to 1.09 | 1.80 to 1.82 |

The last-but-one row is not an odd run: all 25 data sets gave an SD of 4.15 to 4.23. The constant stays on both sides, as decided, and the text respects that. But a self-test by R54 passes while a fit to observed data with empty bins gives the sample 2 to 4 times its weight, or a wrong SD. Options:

* A (recommended): the constant stays; setup says when a Dirichlet sample has empty bins and advises `tails = "pool"`; the help says why. No change of the likelihood.
* B: pooled tails are the default for the Dirichlet under the default preset.
* C: say nothing more than R54 does.

The Dirichlet is not a default, so this need not hold up the pull request. Until it is answered, add to 13.2: "Observed Dirichlet samples with empty bins: the constant replaces the zeros and theta comes out 2 to 4 times too high, or the fit fails (`review-3`, D1). A message, or pooled tails by default? | project lead, before #300".

## Should-fix

**T1. R36 (856) with 4.2: under the legacy preset `simulate()` redraws fixed deviations (run: `b1-simulate.R`).** R36 keeps a fixed deviation as a column of z that is not estimated, and a tied one in the map. When z is random, RTMB draws the whole vector where its density is evaluated: an element pinned at 0.1 by the map came out as 0.38, 0.02, -0.44, 1.26, and two tied elements came out different (-0.34 and -0.51). `io_yft_map` fixes 28 initial-age deviations, so this happens as soon as those are random. The default preset is right, because its fixed and shared rows are handled by M and `r0`. Replace the second sentence of R36:

> A deviation fixed in the `parameters` table has a zero row in M and its value in `r0`, and tied ones share a column, as under the default preset, so that `simulate()` neither redraws nor separates them. What differs is the density: the terms 0.2.0 counts for fixed values, and the further copies for tied ones, are added after the density of z, so the penalty still runs over every step. In penalised fits a fixed deviation keeps its ramp value.

Checked for a pinned element: same Laplace objective and gradient (difference 0). Also change "M is the identity over every step" (856) and the row of R49 (1133) to "every step has its own column unless fixed or tied", and extend the #300 or #361 row: "`simulate()` leaves fixed deviations at their value and tied ones equal, under both presets".

**T2. R35 (809-816) and R36: b of a fixed deviation in a legacy fit with random effects or MCMC is given twice (read).** R36 gives it "in penalised fits, its ramp value". For the other modes the reader has three answers: 1 (first row of the table, "under both presets"), 0 or the row (rows 3 and 4), or 0 (`diag(M M')` over the *estimated* columns, 829). Add to R36: "In fits with random effects or MCMC a fixed deviation follows the last two rows of the table in R35." And in R35: "In the first row b is `diag(M M')`; it does not apply to fixed deviations."

**T3. R35, `init_from()` (814, 820-824): not implementable as written (read in `R/opal-legacy.R`).**
* "`init_from()` with `estimate = FALSE`": the function has the arguments `cfg` and `fit` only; fixing is a separate step.
* It also accepts a plain parameter list, which carries no b.
* It would write b for every deviation, so a ramp in the configuration is lost when its deviations stay estimated: after a Laplace fit the next penalised fit runs with b = 1 and nothing says so.

Replacement for 814: "fixed at another value (for example `init_from()`, then `estimate = FALSE`)". For 820-824: "So `init_from()` given a fitted object also writes the b that the fit used into [...] (1 after a Laplace fit), and says when this replaces a ramp; `opal_bias_adjust()` gives a new one. Given a plain parameter list it leaves those rows alone and says so."

**T4. R9 (189-197) contradicts R35 on profiles (read).** R9 recomputes the prior rows, the deviation map and b "whenever the map [...] changes". A profile changes the map, and R35 says column, density, prior and b stay. R9 has the exception for phases only. Add after "counts as estimated (R33)": "A profile pins its parameter in the map, but these constants stay those of the fit (R35)."

**T5. R48 (1086-1092): the rule for a rebuilt fit needs a criterion and a test.** It is consistent with invariant 5: the fit is rebuilt, the differences are reported, and it is not passed off as an optimum of the new model. Open for the implementer: when has "the gradient changed"? And what happens to draws that are not from the posterior of the new model? Replace "If the gradient changed (...)" by:

> If the gradient at the stored estimates is no longer within the convergence limit of `opal_check()` (another b, another integer n, a cap that acts), the fit is kept for its estimates and marked as not at the optimum of the new model [...]. Draws are kept and evaluated with their own b; when the objective changed by more than a constant they are marked as draws from the 0.2.x model.

The #309 row tests neither. Add: "a v6 fit with random effects and a ramp is marked, has no `sdreport()`, and a function that needs the Hessian asks for a refit; its draws are marked".

**T6. Section 12, order (1166-1180): three forward dependencies (read).**
* The #301 row (step 4) tests `opal_osa()`, which #312 ports in step 7. Move "after `opal_osa()` on fractional data the fit's objective is unchanged" to the #312 row.
* The #301 row also asks for profiles, and the #361 row (step 5) uses one, but R47 gives sensitivity to #312. In step 4 write "`opal_check()`, `opal_diagnose()` and `opal_profile()`"; `opal_profile()` calls `opal_diagnose()` itself.
* The #311 row (step 6) asks that "every plot runs", and `get_*()` reads stored projections, whose form #310 makes in step 7 (R46). Write in the #311 row "every plot except `plot_projections()`", and in the #310 row "`get_*(source = )` and `plot_projections()` read a stored projection".

**T7. `constant_added` (731) breaks CONFIG-SPEC.** Section 1 there makes extra columns an error and section 3.4 lists those of `compositions`. The precedence table (section 1) has no row for it. Add: "| 3.4 | columns of `compositions` | R54: `constant_added` *(proposed, #363)* |". Say also what R54 leaves out: its type (lgl), its default (NA or absent = FALSE), and that a marked sample skips both additions under the legacy preset, where the Dirichlet otherwise gets the constant twice.

**T8. R54, the limit of 0.01 (737-745): the number and the reason are right, but the consequence is missing (run).** The smallest double is 2.2e-308, and a draw with concentration c falls below it with probability of about (2.2e-308)^c: 0.08% at 0.01, 49% at 0.001. My runs with another theta agree: theta / true is 1.00 to 1.01 at 0.02 and above, 1.07 at 0.003, 1.16 at 0.002, and at 2e-6 the refit fails (0.06, SD 2.5). So the limit depends on the concentration, not on theta. At the default constant an empty bin reaches 0.01 only when n x theta is 1e6, so the message comes for every model with an empty bin, and theta can also come out far too low. Replace "At the default constant, 1e-8, empty bins are far below that (theta = 14.2), and pooling the tails cures it (10.2)." by "At the default constant, 1e-8, every empty bin is far below that: theta was 14.2 here, and with a true theta of 1 the refit failed. Pooling the tails cures both, so recovery is tested with pooled tails or a = 1e-3." Put the same in the #363 row.

**T9. Section 14 (1310) and 645: Thorson et al. (2017) are credited with the linear form only.** They describe two parameterisations; the brief asks that they stay credited. Candy (2008) for the saturating form is supported by a second search, again through a later paper's sentence, "using either saturating (Candy, 2008) or linear parameterizations (Thorson et al., 2017)"; nobody here has read Candy. Replacement for 1310, original source: "Thorson et al. (2017), who describe a linear and a saturating form; the saturating form goes back to Candy (2008), as cited by later papers (not read)". In 645 write "(SS3 `CompError` 2; section 14)".

## Nits

* **N1. Rules without a test (section 12).** R34: `index` and `years` under `"per_year"`, `step_in_year` an error (#361). R35: the messages when a ramp is set aside and when the two b differ (#361). R45: `recruitment` with ages or `target`, and `vulnerable_biomass` of a fleet, are rejected (#303). R46: `n_proj` in steps, and the pulses of a step in the second place of the catch array (#310). R36: a legacy Laplace fit gets b = 1 (#361).
* **N2. DESIGN section 9** has 14.1% and 1.6% for the cap's tape; R28 now has 14.0% and 1.5%. Update DESIGN in this pull request, as is done for the q prior.
* **N3. R35 is hard to follow.** Its second paragraph (816-831) holds eight rules: imported ramps, fixing at an estimate, profiles, `init_from()`, initial ages, `diag(M M')`, `opal_mcmc()` and the mode per vector. A list with one rule per item would do, with T2 to T4 written in.
* **N4. 837-840** has a broken line after "stored data). Everything". The same in R48, "The calendar sets labels / and table units only".
* **N5. Section 13.2, first row** still names only the cap's scale and sharpness for #351. Section 12 takes the MCMC test in step 5, after #299 and #300 are done with `eps` = 0.001: say that `eps` may change until then, so the stored reference values of the cap are not final.

## Checked and right

* **B1 (run).** With a map that has a fixed row and two shared pairs, and random initial-age deviations: density after use, `simulate()` stops, for z and for the initial ages alike; density before, it works, with the same Laplace objective. SDs of the draws 0.59 to 0.61 for a true 0.6; steps with a shared deviation move together. T1 is the one gap.
* **B2 (run).** For `eps` 0.001, 0.02 and 0.05 and `hmax` 0, 1e-17 to 1e200: the cap lies in (0, 1], `hmax * cap` never falls and stays below 1 (it reaches `hlim` to 2e-16), and value, gradient and Hessian of the surviving numbers' logarithm are finite, with gradients equal to finite differences. The numbers of R26 and R29 repeat: first difference from 1 at 0.9695 (`eps` 0.001); 1e-10 at 0.609 (`eps` 0.02); cuts of 0.025% and 0.30% at 0.9 and 0.95. The tape figures of R28 were read in the worker's log, not repeated.
* **S1 (run).** A slice of the flat vector marked once has the class `simref` in `simulate()` and `osa` in `oneStepPredict()`; totals of the samples are kept and all 11 residuals tested are finite.
* **S2 (run, 300 random cases).** Multinomial against `RTMB::dmultinom()` 3e-14; Dirichlet-multinomial against `RTMBdist::ddirmult()` on whole counts 3e-12; against SS3's form on fractions 2e-12 (written from the formula, SS3 itself was not run). Zero cells skipped: value identical, gradient 1e-14.
* **R33, R35 and the decisions in 13.1.** Fixed at 0, fixed at another value, held by a phase, profiled, shared: they agree with the decisions, apart from T2 to T4. For an indicator M the starting formula for shared deviations is the 0.2.4 formula, as stated.
* **Marks.** Every "decided" of 2026-12-22 has its entry in `STATUS.md`. Section 13.2 holds only open questions, and the text marks the legacy rule for simulated data (B3) as open wherever it is used.
* **DESIGN and CONFIG-SPEC.** No other contradiction found. DESIGN 8.1 still asks for data and residuals equal to 0.2.1's; 13.2 says so.

## Not checked

The issues themselves (no API access to upstream in this session); the counts of changed samples in R49; the walk against `opal_model()` with the new cap (worker's log read); any fit, Laplace or MCMC run of a real model; the papers of section 14. No report number was found for Mace and Doonan (1988).
