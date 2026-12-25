# Pre-PR review: #299, engine core and cap

Reviewed: `git diff 9d7311a5..d4d3b6cb` (engine e619e168 plus the spec author's three test files). Lines are those of d4d3b6cb. "Ran" and "derived" are used only for what I did myself.

**Verdict: the population model is right; two things to do before the PR.** My own implementation of the specification and the engine agree on 400 random models, and the engine agrees with 0.2.0, gradients included, on three models that nobody had tested. What is wrong is the *report* of catch not taken (M1). What is missing are five hand checks (M2).

Counts: 2 must-fix, 2 should-fix, 5 nits, 3 design questions.

## Must-fix

**M1. Catch that a fleet cannot see is dropped, and reported as taken.** `R/engine-walk.R:307` (`not_taken <- catch * (1 - cap)`), `R/engine-removal.R:45`.
When a fleet's selectivity is close to 0 at every age, the 1e-6 in the denominator is no longer small beside the vulnerable numbers. The rate at age then stays low, so the cap is 1 and the default penalty is 0, but little of the catch is removed.

```r
e <- .opal_engine_inputs(engine_config())          # default preset, helper-engine-inputs.R
p <- e$parameters; p$log_B0 <- log(5000)
p$par_sel[1] <- p$par_sel[1] + 9                   # l50 of fleet a far above the largest fish
w <- .opal_engine(p, e, keep_history = TRUE)
a <- e$removals$fleet == "a"
c(sum(e$removals$catch[a]), sum(w$catch[a]), sum(w$catch_not_taken[a]), w$penalty)
# 500   35.4   0   0            .opal_catch_not_taken(w, e): no rows
```

With one removal of 50 from 4 ages of 100 fish: selectivity 1e-8 takes 40, 1e-10 takes 1.9, 0 takes nothing; the report says 0 not taken each time. Under the legacy preset the penalty is 4e19 in the example above, so 0.2.0 does not have this gap. It needs a selectivity of about 1e-9 or less with some thousands of fish, so it is a matter of trial points and odd fits, not of normal estimates.

* *Suggest here:* report what was not taken, `not_taken[i] <- r$catch[i] - catch[i]`. I tried it: the example then gives 464.6 and five rows, and 2e-8 with no row at the start values. Six tests fail with it, because they expect `catch * (1 - cap)` to 1e-10 or exactly 0; the two differ by 1e-6 x the harvest rate. Their expected values need that term. A fleet with less than about 1 unit of vulnerable stock would pass the 1e-6 threshold; see D1.
* The code does what R53 says, so R53 changes with it. Whether the *penalty* should see this case is D1.

**M2. Five of my 34 errors are noticed by no hand-worked test** (list below). I checked that the engine is right in each of the five, so these are missing checks and not faults.

| Error put in | Where | Check that would find it |
|---|---|---|
| The floor's penalty squares the sum of the shortfalls, not each one | `R/engine-walk.R:62` | `.opal_smooth_floor(c(-0.1, -0.2, 0.5))$penalty` is (0.101^2 + 0.201^2) / 0.001 = 50.602 (the error gives 91.204). All tests have one age below the floor |
| The initial state takes the biology of the last step | `R/engine-walk.R:87` | `engine_late_mortality()`: unfished numbers / R0 at the start are exp(-0.2 (0..5)), the last over 1 - exp(-0.2) |
| Biology rows with one growth and two growth variabilities share a key | `R/engine-curves.R:210` | a second `growth_variability` version with a CV of 0.2 in row 2: SD / length is 0.2 there and unchanged in row 1 |
| A given `spawning_potential` is ignored in favour of maturity x fecundity | `R/engine-curves.R:159` | a version with values 2 to 7: potential (0, 3, 4, 5, 6, 7) under the default preset |
| A snapshot has its fleet's selectivity of step 1, not of its own step | `R/engine-records.R:286` | a selectivity that changes at step 3 and a survey sample in step 4: `accumulators$selectivity` is the late version |

## Should-fix

**S1. A process function that returns the wrong length gives wrong numbers without an error.** `R/engine-curves.R:122` and `:183`. R recycles. Ran, on a model with 6 ages:

| The user's function returns | Result |
|---|---|
| M with 12 values | runs; `numbers` has 12 age classes; spawning output 4971.9 instead of 4969.5 in step 2 |
| maturity with 2 or 3 values, weight or selectivity with 2 | runs, values recycled |
| growth without `reference_length` | runs; spawning output NA from step 2 |
| growth as a vector; stock-recruit without its functions; M with one value or 4 | stops or warns, but with R's own message ("$ operator is invalid for atomic vectors", "longer object length is not a multiple ..."), which names neither quantity nor form |

*Suggest:* one check where the engine calls a form: the curve has `length(x)` values, and growth and stock-recruit have the names that `R/opal-forms.R` lists. The message names quantity and form. It reads lengths and names, never values, so it is safe on the tape. If R51 is to keep it out of the engine, it belongs to the registration (#305, #384), and the PR text should say it is still to come.

**S2. A removal method that misnames `catch_at_age` runs with empty compositions.** `R/engine-walk.R:237-247`. A removal that returns `catch` in place of `catch_at_age` gives the right numbers, but a reported catch of 0. Other wrong returns stop with a message about subscripts. ENGINE-SPEC (section 5, R12) says in words what a removal returns; the argument order and the names stand only in `R/engine-removal.R:14-23`, so nobody can write one from the specification. *Suggest:* put the signature and the five names in section 5, and check the names once after the first call or in `.opal_removal_method()`.

## Nits

* **N1.** `R/engine-walk.R:102-103`: `log_F` is read from the inputs and then replaced if the source is `"parameters"`. `held <- list(parameters = parameters, constants = inputs$constants)` before the loop and `held[[r$source[i]]]$log_init_F_f` say it in one line.
* **N2.** `dev/ENGINE-SPEC.md` R15: "Each quantity has one set of arguments, `f(x, par, options)`". Selectivity has `f(x, par)`, with `options` only for a form that has option rows, and `par` as a vector (`R/opal-forms.R:42-44`, `R/engine-curves.R:182-184`). Say so in R15, or see D2.
* **N3.** `pr-draft.md`, "The catch not taken is reported by fleet and step": true only after M1.
* **N4.** `pr-draft.md`, the list of commits and the paragraph on errors: they stop at e619e168. Add the spec tests' commits, and the 52 errors of `test-reconciliation.md` and these 34 beside the 23.
* **N5.** `pr-draft.md`, "A new form ... needs a function and an entry in the form registry": add that a user's own script cannot make that entry yet (#305, #384). Until then the registry is inside the package.

## Design questions (DESIGN sections 2, 6, 7, 8)

* **D1, for #351: should the default penalty see catch that is lost to the 1e-6?** (Invariant 5; section 2, diagnostics first.) Under the default preset an optimiser can move a fleet's selectivity off all fish: its catch goes, for no penalty. The rate `hmax` cannot show it. The penalty could have a second part, on the share 1e-6 / (vulnerable + 1e-6). Decide together with the threshold of R53, which compares a share of the catch: at less than 1 unit of vulnerable stock the 1e-6 alone exceeds it.
* **D2, for #305 and #384: one signature for selectivity and the rest** before users write forms (section 7, "user-registered forms")? Now selectivity gets a vector by slot and others a named list.
* **D3, for stage 7:** `.opal_initial_state()` takes the one `stock_recruit` version and `.opal_walk()` one `stock_recruit`. DESIGN section 7 asks for room for several spawning pools. `settlement$pool` is there and unused. Fine for stage 1b; a list by pool is a small change later.

No conflict with sections 6 and 7 otherwise: partitions and pulses are general, nothing reads `dt`, and no form is chosen by a branch on a parameter.

## Checked and found right

**1. Equations.** I wrote the whole of ENGINE-SPEC 4.2, 4.3 and 5 with explicit loops in plain R before opening the test files, and compared it with the engine on 400 random models: 2 to 9 ages, 1 to 3 partitions with unequal shares, 1 to 5 steps, 1 to 3 pulses in a step, 0 to 4 fleets per event in weight or numbers, 0 to 4 initial F with 1 to 3 applications, deviations with bias adjustment, initial-age deviations in shuffled order, index records in both units, snapshots and catch-weighted accumulators, and both forms of the penalty. The cap acted in 119 models, a floor of the initial state in 37.

| Largest relative difference | |
|---|---|
| Numbers, spawning output, index quantity | 4e-13 |
| Unfished numbers and spawning output, R0 | 1.4e-15 |
| Compositions | 2e-12 |
| Penalty, cap factor, harvest rate | 3e-13 |
| Catch not taken, `catch * (1 - cap)` (absolute) | 2e-13 |

The curves were not part of this. For those I read the code against 3.3 and relied on the comparison with 0.2.0 below and on the hand tests.

**2. Agreement with 0.2.0** on three new models under the legacy preset: growth cessation with a plus group (9 ages), quarterly steps (20 ages, 24 steps), Richards growth with a negative shape and SD growth (7 ages). Each has two fleets in weight and one in numbers, a zero catch, an initial F for every fleet, initial-age deviations and a double normal. Each was run at the start values and with every parameter changed, at two stock sizes (largest harvest rates 0.01 to 0.10).
* Largest difference in any quantity: 2e-15.
* Gradient, every parameter free: worst element 2e-12 relative.
* Two unequal pulses (0.3, 0.7) against `n_season = 2`: 5e-16 in numbers and spawning output; the gradients for B0 and steepness agree to 5e-15.

**3. AD safety.**
* `max()` is safe: I built tapes at one point and evaluated them at others where another age was largest, and 40 gradients agree with central differences (2e-7 of the largest element or better).
* The factor's derivative agrees with central differences at rates of 0.98 to 1.01, where it begins to act.
* Values and gradients are finite at catch 0 and up to a catch of exp(300).
* No branch on a parameter value in the three new files, by reading.

**4. Tests.**
* The expected values are independent of the code. The spec tests write their tables by hand and have the working beside each number; the second walk in `helper-spec-299.R` calls no engine function. The worker's cases are worked in the test too. Where `test-engine-curves.R` compares with `get_growth()`, that is 0.2.0's code and no hand value.
* Of my 34 errors, 27 fail a hand-worked test. Five fail none (M2). One, growth taken from the model's first age instead of `first_growth_age`, fails only where the answer comes from `get_growth()` or 0.2.0 (`test-engine-walk.R:322`); a length by hand at `first_age` 5 would do. One, a selectivity written on catch-weighted accumulators, is found by the records tests only, some of which compare with the adapter; the engine never reads that value.
* Errors found by hand-worked tests: plus-group divisor; initial F applied once; equilibrium from unfished output; initial penalty without the recruitment floor; initial deviations on one state only; largest fleet instead of the sum; cap from the first partition; penalty from capped rates; M over the whole step in an owned interval; survival shared between biologies; interval rounded; unfished recruits from fished output; weights of the deviation map; shares that overwrite; deviation by row number; first fleet's rate in the history; catch always in numbers; last unfished numbers; SD reference class; cessation offset; beta x phi; order of a version's values; K multiplier one age late; legacy initial F 1e-6; spawning record one early; message at 1%; penalty form of the default preset.
* Thin cover, one test each: cap over partitions, owned interval, survival by biology, interval rounding, shares, deviation column, last unfished numbers.
* Tolerances: 1e-7 is right where the 1e-6 of the denominator is left out of the working, and 1e-10 to 1e-12 elsewhere. The gradient limit of 1e-9 with a floor of 1e-8 is justified: I get a worst element of 1.8e-10 on `wcpo_bet`, in an element near 0.

**5. Forms from a user's script.** Written from the table in `R/opal-forms.R`, these worked at once: M falling with age, logistic selectivity, a Ricker curve, a growth curve (on the tape too) and a harvest-rate removal. Wrong ones: S1 and S2.

**6. Readability and sources.** The walk reads like section 4.2. One function per process, equations at the functions, no dead code found. Each new file under `R/` names its sources, and they agree with ENGINE-SPEC section 14.

**Numbers of `pr-draft.md` that I reproduced:** differences from 0.2.0 of 5e-14 at most on the four models; largest gradient difference 9e-13 beside 1,311, and 1.8e-10 relative; the cap's operations, 46,344 on `io_yft` and 85,312 on `opal_baseline`, which are 4.9% and 2.3% of the totals in `notes.md`; the youngest class, 1.2e-7 in numbers and 4.3e-8 in spawning output; eight commits.

## Not run

The extended suite, R CMD check, `document()`, the memory and timing cases, build times, gradient times and peak memory; the 9,966 captures; `test-engine-equality.R` as a file (I used its helpers); the tape of the whole objective with likelihoods; other platforms. The rebase on the final #298 is still to be checked.

## Fix check (head 44123c62 on 3069dc76)

**No must-fix. One should-fix (text), two nits.**

**Should-fix**

* **F1. That `B0` of a stock-recruit form is optional is written only in a comment of `.opal_check_form_value()`** (`R/engine-curves.R`). `R/opal-forms.R` still lists `list(B0, R0, alpha, beta, ...)` as what the function returns, and ENGINE-SPEC does not mention it. The behaviour itself is right: Beverton-Holt with its `B0` taken out gives identical results, and a tape with a gradient. Nothing in `R/` reads that `B0` except the output line of `.opal_engine()`. But the output then has an element named `NA`, and `w$B0` is `NULL` without a message. Say in both places that `B0` is for reporting only, and what the output holds without it (`intersect()` of the names in `.opal_engine()` would drop the nameless element).

**Nits**

* **F2.** `alpha` and `beta` are reported only, too: the engine uses `R0`, `recruits` and `equilibrium`. Yet a form without them stops, so constant recruitment has to invent them (the test of #384 returns `alpha = R0, beta = 0`). Treat them as `B0`, or say why not.
* **F3.** The first lines of `notes.md` still give branch `299-engine-core` and eight commits on 9d7311a5.

**Each finding**

| | Result |
|---|---|
| M1 | Fixed. My example: 464.6 of 500 reported as not taken, five rows. The rule is in R53 and the open point on the penalty in R29 and 13.1. |
| M2 | Fixed. Each of my six errors, put in again one at a time, now fails a test with values worked by hand. Before, five failed none. |
| S1, S2 | Fixed. 21 of my wrong forms and 7 wrong removal functions now stop, nearly all with a message that names the form or the missing part. A negative M still runs, which a check of names and lengths cannot see. |
| N1 to N5 | Done. |
| D1 to D3 | D1 in R29 and 13.1 (#351), D2 in 13.2 (#305 with #384), D3 in 13.2 (stage 7). |

**Expected values changed in 44123c62**, each worked from u = C / (V + 1e-6) and taken = u x cap x V: 266e-6 / 280; 0.21 V x 1e-6 / (V + 1e-6), which is 0.21e-6; and C (1 - cap x V / (V + 1e-6)) for the two fleets (V 140 and 170), the catch of 840 (V 280) and the two-step model. All right. The tolerance of 1e-6 is needed where a difference of two nearly equal catches is compared. No other expectation changed in that commit.

**f2675940** (two tests of #298): right. `R/model.R` gives a fleet without an initial F `log(1e-8)`. The survey is the third row, a constant; without initial rows the legacy preset has three constants and the default preset no row. `pr-draft.md` says it.

**The rebase**

* Range-diff: the specification tests are unchanged commits; two commits are dropped because #298 has them; the others differ by the folded fixes and the new tables. No test of #299 was lost.
* Biology that changes in step 3: events of steps 1 and 2 get row 1, later ones row 2, and unfished survival is exp(-0.2), then exp(-0.3), as given. Two partitions that share it equal one partition exactly.
* Partitions that differ: `.opal_engine_one_biology()` stops and names the step. Partition rows in another order give the same tables.
* Times that differ by 5e-17 or 5e-10 are one time, with the same events in the same order. Times 1e-6 apart stay two.
* One value of M without a basis equals six values; six without a basis stop in setup.
* `first_age`: growth starts at age 1 whatever the model's first age (error 22 is found by hand values).

**Independent implementation again:** 150 random models agree, the largest difference 5e-13 relative (cap active in 46, the initial floor in 13), with catch not taken by the new rule to 6e-14. 12 gradients agree with central differences to 1e-9. The quarterly comparison with 0.2.0: 2e-15 in values, 2e-12 relative in the gradient, 4e-16 with two pulses.

**Later issues:** the row of #301 in section 12 names `.opal_engine_one_biology()` and `.opal_engine_spawning_message()`; #351, #305/#384 and stages 7 and 11a have their rows.

**Tests run at this head:** `spec-299`, `spec-298-tables`, `engine-walk`, `-removal`, `-curves` and `-inputs`: 203 tests, no failure. Not run by me: the extended suite, R CMD check, captures, memory and timing.

## Penalty on lost catch (`tmp-299-lost-catch`, f0ec2099)

**No must-fix. One design point to decide before merging (L1), three should-fix. The log form is right; the code does what the brief says.**

**To decide**

* **L1. When the catch is also more than the fish that the fleet can reach, hiding from the fish is cheaper than facing the penalty on the rate.** That penalty reads `hmax`, which has the 1e-6 in it: `hmax` = C sel / (V + 1e-6), so it falls to 0 as V does. The two terms then pull in opposite directions, and the total has a minimum off the fish. Flat selectivity s, 100 fish:

  | Catch | Penalty at s = 1 | Smallest penalty | at s | d penalty / d log s at 1e-8 |
  |---|---|---|---|---|
  | 50 | 0 | 0 | 1 | -693 (pushes back) |
  | 120 | 40 | 18 | 1e-7 | -693 |
  | 300 | 4,004 | 731 | 1e-8 | +58 (pushes away) |
  | 1,000 | 81,018 | 3,575 | 2e-9 | +19,300 (pushes away) |

  So the condition "a gradient that pushes the selectivity back" holds only where the catch is below about the fish present. At 1e-9 it does push back in all four. It happens in fits: a small model (20 ages, one fleet, a composition, `nlminb()`, 100 starts with 0 < V < 1e-6) with a catch of 1,000 from a biomass of 11,694, where only a curve on the oldest ages meets too few fish:

  | Starts that take the catch | Without the term | Now | With the change below |
  |---|---|---|---|
  | logistic | 46 | 95 | 100 |
  | double Richards | 54 | 86 | 95 |

  The five logistic starts that fail are reported as converged, take half of the catch and are 510 units worse than the best.

  **Proposal:** under the default preset the rate penalty reads the rate that would take the *whole* catch, `max(sum_r(C[r] sel[r] / (V[r] + 1e-24)))`, and the cap keeps reading `hmax`. This demand does not depend on the height of the curve, so only the new term acts on the height and always pushes back. For V of 1 or more the demand changes by 1e-6 relative at most, and only matters where the rate penalty already acts. I tried it only in the small model above; bundled models, a stock at V near 0 (the demand can then be far larger than now) and tape cost still need a check. The alternative is to accept the limit and state it in R29. Either way the present term is much better than none.

**Should-fix**

* **L2. No test notices the cap's `eps` in the new term** (`cap_eps` for `catch_penalty_eps`): both are 0.001. #351 will vary them separately, so one case with two values is needed, as "R29: the engine takes each eps from the options" has for the rate.
* **L3. No test checks `lost_catch_penalty` by fleet.** Reporting the first fleet's value for every fleet passes all tests. One event with two fleets, one of which finds its catch, would do.
* **L4. The starts that still fail are in `STATUS.md` only.** `pr-draft.md` says that with 1e-24 all double Richards starts converge; that is the 150 with V exactly 0. Of the 150 with a tiny V above 0, 6 do not take the catch. Say so in `pr-draft.md` and `notes.md`.

**The four questions**

* **(a) By share, whatever the size of the catch: right.** A curve that finds no fish is wrong for a small fleet too, and a charge by size would leave small fleets free to drift. The charge is mild where little is lost: 1e-9 for a share of 2e-6, about 0.1 for 1%, 11 for 10%. It depends on the unit only through the 1e-6, as the lost catch itself does.
* **(b) A collapsed stock: nothing is charged twice.** With one selectivity of 1 for all fleets, -log(share taken) = L - log(cap) held to rounding in every event I ran, and each factor is charged once. The new term is also negligible there: with B0 cut until V is about 1e-3, the rate penalty is 1e11 to 1e13 and the new term 1e-5 to 1e-3; at a B0 of 1e-6 they are 1e18 and at most 3,050. With several fleets each pays its own term, though the cause is one, which does not matter at that size.
* **(c) The six double Richards starts: reproduced, and it does not matter for this term.** They end on curves with one or two ages and a height of about 1e-8: the descending limb starts right behind the ascending one, and this form is not scaled to a maximum of 1. V is 4e-6 and 79% to 81% of the catch is taken (penalty 42 to 56). There the push of the penalty is balanced by the composition term: a curve wider by a factor of e takes the catch but has an objective above 2,400 against 750 to 1,060, and the optimiser does not cross that. These points are 500 to 810 worse than the best fit, and the message of R53 names the fleet. They come from the form and the start, not from the guard. My proposal in L1 does not change them.
* **(d) Size and random effects.** The term reaches 1.7e6 at V = 0, and about 2 x 2,300 x L per factor of 10 in selectivity, so it outweighs any likelihood (thousands) until the fleet finds its fish; near the solution it is 0. In a model with recruitment as a random effect, the inner optimisation first pays with recruitment: at a selectivity moved off the fish it ends at deviations of up to 57, against 0.01 without the term. All values and gradients were finite, and the fits from six starts (selectivity 0 to 16 SD too far right), penalised and Laplace, all reached the same optimum as without the term, with no warning and 56 to 73 evaluations against 38 to 59. An index does the same to the deviations in the old code (20 at a shift of 6). One small model with five deviations; no larger one was run.

**Checked with my own implementation**

* 300 random models with selectivities scaled down by up to 1e-300 and some catches of 0: penalty, term per fleet and catch taken agree to 4e-14; the term acts in 100, both losses in 18, several partitions in 66. No legacy model has it.
* Gradient of the penalty in the model's parameters: 20 models agree with central differences to their precision. Gradient in the selectivity, two fleets (weight and numbers), two partitions, 1e-6 to 1e-30: equal to my formula to 2e-13.
* V about the limit: exactly 0 at 1 - 1e-9 and above; 2.5e-22 at 1 - 1e-6.
* The four bundled models under the default preset, term on and off, at two points: values and gradients bit-identical. The smallest V of a fleet with catch is 1,002.

**Conditions of the decision:** no change for a model that takes its catch: yes. Smooth: yes; the second derivative jumps at the limit by a negligible amount. Pushes back at 1e-9: yes, except for L1. Not counted twice: yes. Legacy unchanged: yes. Reported: yes.

**Tests:** 19 errors, one at a time, against `spec-299-(lost|cap)` and `engine-(walk|removal)`: 17 noticed, L2 and L3 not. Noticed: share instead of log; no limit; another limit; no `max(0, )`; not squared; guard 1e-30 and 1e-20; catch 0 charged; legacy charged; first fleet only; left out of the total; one V for all fleets; V after the removal; the 1e-6 counted in V; the cap charged again; weighted by catch; first partition only.

**The change of 6985d453's series since my fix check** (F1, F2) is right: `B0`, `alpha` and `beta` may be left out, are then not in the output, and both documents say it.

Not run: the extended suite, R CMD check, captures, the tape cost, MCMC.

## Fixes of the Gemini review (`tmp-299-gemini-fixes`, 1efb2d29)

**One must-fix (a performance gate), three should-fix. The findings are closed in the code, and S5 keeps every case.**

**Must-fix**

* **G1. The memory gate fails on `opaka_setup`.** I installed both heads and ran that one memory case: 15.84 MB at 6985d453 (+8.5% on the committed baseline), 16.07 MB at 1efb2d29 (+10.07%, limit +10%, "FALSE" in `comparison.csv`). The check of B1 makes every curve of the model in `opal_setup()` (`.opal_setup_check_terminal_mortality()` calls `.opal_engine_curves()`), of which it reads only M. Make only what M needs: its curve, and growth with the key when M is at length or its form reads mean length. `notes.md` does not list the memory cases as run.

**Should-fix**

* **G2. A model without compositions and with biology that changes over time stops with "subscript out of bounds".** `.opal_engine_biology_at()` is called with no step there (`compositions$step` is empty), and `id[, 1L]` then has no column. Input: `engine_config_at_age()` with a second maturity version from step 3. Not a fault of these fixes: it came with the partition lookup in the first commit of #299, and neither Gemini nor I had found it. `opal_setup()` refuses such models until stage 8, so nobody meets it today. `if (!length(step)) return(integer())` cures it; with that the model runs.
* **G3. Nothing tests the keys of the store of curves (S5).** Leaving growth out of the key of a biology curve, or growth or growth variability out of the key of a mean over lengths, passes all tests of the curves, the walk, the records and the specification. Such a mistake gives the biology of another step without an error. The code is right (below); one test would keep it so: maturity or weight at length, and M that reads mean length, with growth and its variability changing at different steps.
* **G4. Text.** ENGINE-SPEC section 5 still says that the walk checks names and one element per fleet "at the first removal"; it is every removal, with dimensions. And `pr-draft.md` does not list the changes to existing tests on this branch (below).

**Nits**

* **G5.** Of S1, only `vulnerable` and the recruits are tested. Spawning output cut short, 0 for compositions not walked, and `cap` for the walked events only pass all tests.
* **G6.** `test-spec-299-gemini.R` says that the last two of the six values in `par_sel` "are the mean and SD that place it". They are not: `sel_logistic()` takes mean and SD of the bins, as the header of `R/opal-forms.R` now says. The result is right because the first value is 0.
* **G7.** The test of a form without parameters uses `1 + sum(par)`, which is 1 for `numeric()` and for 0 alike.

**Each finding**

| | Result |
|---|---|
| B1 | Closed. One value of 0, -0.1 or infinite stops, 0.2 passes; -0.1 at age 3 stops under both presets; 0 before the last age passes. Refusing M below 0 or not finite at any age is as ruled. Cost: G1. |
| S1 | Closed. I walked a five-step model with five rows of biology step by step: every record has its full length, each element comes from the step that makes it, and all equal the full walk exactly. The full walk has no NA. |
| S2, S3, S4 | Closed; an error for each case of the review, at every event. |
| S5 | Closed, see below. |
| S6 | Closed, but for G3 and G5. The new hand values agree with my working. |
| N1, N2, N3, N4, N5 | Closed. N3: read, not looked up again. |
| D1, D2, D3 | In 13.2 and the header. The worker is right on D3: `par` has six values for a logistic curve and no mean or SD. |

**S5.** I compared the store with the same code without it, and each biology row with a model that has only that row. All biology and selectivity curves and the walk are bit-identical in 22 models in which one of growth, its variability (CV and SD), M, maturity, length-weight, fecundity, sex ratio or weight changes in step 3; in one in which growth, variability, M, maturity and length-weight change at different steps (five rows); and in three in which M and maturity read mean length at age. The length bins are one table for the whole model and cannot change between steps.

**My implementation again:** 120 random models agree to 5e-13, six gradients to 1e-9.

**Tests changed on the branch.** In the files that existed: `test-engine-records.R`, the deviation map (N2: rows 2 to 5 instead of an entry with NA); `test-spec-299-cap.R`, "R29: one term per removal event" (catches 60, 30, 30, 4 instead of 20, 20, 8, 8; rates and penalties by hand instead of from the engine) and "R53: the factor and the catch not taken" (V and cap by hand). All three are stronger or follow a ruling. No other expected value was changed or removed. None is in `pr-draft.md` (G4).

**Errors put in:** 22 in the changed parts, against `spec-299` and `engine-(walk|removal|curves|records)`. Not noticed: the three of G3; the four of S1 (G5, and removals left out of what the walk has not reached); an empty `par` of 0 (G7); M checked in the first biology only, which matters from stage 8. The other 13 are noticed.

## Penalty on lost catch, second part (ba52831b)

**No must-fix, no should-fix. L1 to L4 are closed.**

* **Never below the exact rate:** 20,000 random events with 1 to 4 fleets, 1 or 2 partitions, selectivities down to 1e-300 and catches of 0. Smallest bound / exact - 1: -4e-16, rounding. Equal for one fleet to 4e-16. With V of 1 or more for every fleet it is above by 5e-8 at most, with V of 0.01 or more by 3e-5. In events with a fleet off the fish it was up to 2.4 times the exact rate, which only makes the charge on an impossible point larger.
* **0 where the catch is taken:** the lost-catch part is exactly 0 from V = 1, the rate part 0 to rounding well below a rate of 1. The four bundled models, default preset, two points each: values bit-identical with and without both parts; gradients differ by 7e-15 relative at most.
* **It pushes back in my cases.** 100 fish, a flat selectivity:

  | Catch | Penalty on the fish | Smallest at any selectivity | d penalty / d log s at 1e-8 |
  |---|---|---|---|
  | 120 | 40.4 | 40.4 | -693 |
  | 300 | 4,004 | 4,004 | -693 (was +58) |
  | 1,000 | 81,018 | 81,018 | -693 (was +19,300) |

  Small model with a catch of 1,000, 100 starts: logistic 100 take the catch (95 before), double Richards 95 (86 before). The other five of double Richards are the kind of (c) above.
* **A collapsed stock.** The rate part now grows down to V = 1e-24 (1.6e20 at V = 1e-6, 1.6e56 at V = 0, catch 400) but stays finite. Fits from B0 of 300 down to 1e-6, penalised and Laplace, all reached the same optimum as with `hmax` in the penalty, without a warning.
* **My implementation** with the bound: 250 random models agree to 4e-14, ten gradients to the precision of central differences.
* **Tests changed:** the four in `test-spec-299-cap.R` and the one in `test-engine-walk.R` are those that `pr-draft.md` lists; the four move by about 1e-8 in the rate, as the rule says. In the author's own new file "both losses in one event add up" changed with the rule (1,002 to 13,717, right by hand). No other value was changed or removed.
* **Errors put in:** 27. All 17 of the first list that still apply are noticed, L2 and L3 among them, and 8 of 10 in the bound. Nit: a guard of 1e-20 or 1e-30 in the bound passes (in the lost-catch term both were noticed).

**For the rebase:** the two branches conflict in `R/engine-removal.R`, `R/engine-walk.R` and `ENGINE-SPEC.md`. Keep `N * (u * sel)` (S3). The check of a method's value should then cover `lost_penalty` too: one value per fleet when it is there; a shorter one would be reported as NA.

Not run by me on either branch: the extended suite, R CMD check, captures, the other memory cases, timing.

## Last check (`tmp-299-combined`, e80a348f)

**No must-fix, no should-fix. G1 to G7 are closed.** 507 tests of `spec-298`, `spec-299`, `engine-*`, `opal-setup*` and `opal-forms` pass.

| | Result |
|---|---|
| G1 | Closed. M alone equals M of all curves bit for bit in 10 models: one to three rows of biology, M at age, at length and from mean length. Memory case `opaka_setup`, whole branch: 12.60 MB, 13.7% below the baseline (1efb2d29: 16.07 MB, +10.07%). |
| G2 | Closed. My case runs; without the new line its test fails. |
| G3 | Closed. Each of the three wrong keys fails the new test. |
| G4 | Closed. ENGINE-SPEC says "at every removal"; `pr-draft.md` lists the changed tests. |
| G5 | Closed. The four errors that passed before all fail now. |
| G6 | Closed. |
| G7 | Closed. An empty `par` of 0 fails. |

An error left over from the last round, M checked in the first biology only, is noticed by `test-engine-inputs.R`, which my list of files had left out then.

**Joined conflicts.** Nothing is lost from either side. Range-diff against 0e5aaed9: every #299 commit is there, seven differ in their context lines only. Against ba52831b: seven of eight commits are equal; the eighth, 18a6648b, has the joined conflicts, and they are right. `N * (u * sel)` is kept (the other order fails 9 tests). `lost_penalty` may be left out, and has one value per fleet when it is there (each half fails a test when it is wrong). The event's penalty is still the total of both parts. My own implementation agrees with the joined code: 250 random models to 4e-14; `catch_not_taken`, a small difference of large numbers, to 7e-7.

**The memory saving.** Old and new `.opal_setup_check_shares()` give the same errors in 20,000 random tables: same ids, texts, order and number. 6,360 of the tables had two or more faults and 13,433 a label with one element. They cover missing labels, empty tables, labels as text, factor, integer and decimal numbers, labels such as "1", "01", "1.0" and "NA", missing quantities and parameters, and every kind of message. By reading: with one element each comparison is of a value with itself, so the old loops could not report anything.

**Nits**

* No test has two labels at fault at once: a first loop that stops after its first label passes all tests. The same held before this branch.
* ENGINE-SPEC, the paragraph after the table of a catch method's value: one line is 138 characters long.

**Note.** Until #301, `opal_setup()` no longer tries the curves other than M, so what a user's form of another quantity returns is not checked there. The engine that runs until then does not use those functions, and the check of spawning output that #301 switches on makes all curves.

**Errors put in:** 16. Noticed: all but the first nit.

Not run: the extended suite, R CMD check, captures, the other memory cases, timing.

## Fixes of Gemini's second review (`tmp-299-final`, 98e8b4e2, 2026-12-25)

**No must-fix. Two should-fix (H1, H2).** 400 tests of `spec-299`, `engine-*` and `opal-setup*` pass.

**Should-fix**

* **H1. The new stop also stops legacy imports that opal 0.2.0 runs.** The triage says that M by length does not exist in 0.2.0. It does: `resolve_bio_vector()` takes `M` with one value per length bin, and `opal_from_legacy()` imports it with basis length. Example: `opaka_quickstart_inputs()` with `M = rep(0.135, 17)` and the length bins moved up to start at 30 cm.
  * `opal_model()` runs it (objective 101,127.9, M of 0.1288 instead of 0.135 at the first age, share about 2e-11).
  * `opal_from_legacy()` and `opal_setup()` run it without the new check, with the same objective, and stop with it.
  * With bins from 25 cm it passes. No bundled model has M by length.

  The number that 0.2.0 uses is wrong, but the legacy preset is there to reproduce it. This needs a ruling: a message instead of the stop under the legacy preset (my choice), or the stop under both, named in the PR text as a change for legacy imports.
* **H2. R29 gives the limit for one fleet only; with several it comes at smaller catches of each.** Text only. With `uA` the demand of the other fleets and `uB` that of the fleet that leaves the fish, all on the same ages, the penalty falls locally from:

  | Other fleets `uA` | 0 | 0.9 | 5 | 7 | 10 | 20 | 43 | 100 |
  |---|---|---|---|---|---|---|---|---|
  | `uB`, falls somewhere below V of 1e-23 | 13.75 | 12.9 | 8.8 | 6.9 | 4.6 | 2.2 | 0.99 | 0.42 |
  | `uB`, off the fish cheaper than on them | 42.4 | 41.5 | 37.6 | 35.9 | 33.4 | 26.6 | 17.0 | 8.3 |

  The engine agrees at 3% (first row) and 2% (second row) on either side of each value. So the first limit is a sum of about 14 while the other fleets are below about 7, and next to a fleet at 43 times its fish a catch equal to the fish is enough. In a fit this needs a stock that has almost collapsed, or another fleet on a narrow curve. Suggested sentence: "With several fleets the demands add: it begins where their sum is about 14, and beside a fleet with a very large demand at a catch below the fish."

**1. S1: keeping 1e-24 is right, and the evidence holds.** My own small model, double Richards, 200 other starts (half with V = 0, half with V below 1e-6), up to 5,000 iterations; starts that end with V of 1 or more:

| Catch over fish | 0.5 | 2 | 5 | 30 | 0.5, other fleet at 0.9 | 0.9, other at 2 | 0.5, other at 43 | 1, other at 60 |
|---|---|---|---|---|---|---|---|---|
| 1e-24 | 192 | 134 | 112 | 74 | 194 | 172 | 129 | 103 |
| 1e-32 | 189 | 118 | 104 | 75 | 187 | 160 | 122 | 99 |
| 1e-40 | 191 | 117 | 106 | 79 | 180 | 160 | 113 | 98 |

* Same picture as the author's. Start by start, 26 end on the fish only with 1e-24 and 9 only with 1e-40 at a catch of 2; 16 and 2 with a second fleet at ordinary catches. At 30 the gain of 1e-40 is small (6 and 11). A limit of 200 iterations gives the same counts at a catch of 2.
* With two fleets 1e-24 is the better one in every case I tried, also where H2 applies.
* The numbers in R29 are right: 361,038, 1,820,045, 1,710,595, 1,717,815 and 1,764,084; 13.75 and 42.45.

**2. S2, `setup_mortality_length_bins`.**

* Passes, with the right M: a grid that ends just above the oldest mean, or at 60 cm with a share of 0.02 left; bins of unequal width; a negative SD; an SD of 0 inside a bin; a mean of 0.5 cm on bins from 0.
* Stops, rightly: a mean length below 0 on bins from 0. An SD of 0 exactly on a bin edge gives NaN and the older message.
* **1e-9 is a sensible line for what it is for:** there the 1e-12 of `get_pla()` makes M 0.1% too low (0.19989 for 0.2 at a share of 1.8e-9). It does not say that M is right. Just above the line a class gets the M of the nearest bin: with M = 10 / length, age 1 (5.5 cm, M 1.82) gets 0.73 at 5.9 SD below the grid, without a message. The comment in the code ("M is 0.1% too low") is true for an M that is the same at all lengths. Worth a clause there and in the row for #304.

**3. N1 to N3, question 2, tests of N4.** N1 and the row on areas say what they should. The messages of N2 are right for a function, a list, a vector and a wrong number. The two conditions removed for N3 were always true. The tests of N4 test what they say.

**Errors put in:** 19 in the changed lines, one at a time; 15 are noticed. Not noticed:

* the share always from the first biology's growth; the check ending at the first biology that stops; no skip of the older checks after the stop (a second, misleading message);
* in N2, a list of the wrong length called "a list" instead of its number (harmless).

**4. The two spec files are right by my arithmetic:** the slope formula, 13.75 at t = 0.54, the demands 200/11, 10 and 20/11, the shares 1.8e-9, 5.3e-10, 1.3e-9, 3.8e-10 and 2.4e-9, and the mean lengths.

**Nits**

* Several biologies with the same growth and M give the same `setup_mortality_length_bins` once each; the older check gives each text once. `opal_setup()` cannot reach this before stage 8.
* `test-spec-299-demand.R`, header: fits with 1e-40 "recovered less often" holds for catches of a few times the fish; at 15 and 30 times they recovered more often (R29 says so).
* R29: "No number in place of 1e-24 changes the second" is true of the demand; the 1e-24 of the lost-catch term would change it.
* Code comment and R29: "42 times the fish" is, as for the 14, 42 times what the curve can reach at full height. For a curve on 2 of 100 fish that is a catch of 85.

Not run: the full suite, R CMD check, captures, memory, timing; the author's own 600 starts.

**H1 and H2 checked again (5a9ee977).** H2 is closed: R29's sentence and its example (0.99 and 17 beside a fleet at 43) agree with the table. H1 is closed but for one case, H3; the tests of `engine-inputs`, `spec-299-demand` and `spec-299-m-grid` pass.

* **H3, should-fix, rare: a legacy import with a negative SD of length still stops.** The class off the bins can then get an M just below 0. Quickstart with M by length, bins from 40 cm, `A1` 5, L1 50 cm, CVs 0.02 and 0.1: 0.2.0 runs it (M of -0.0003 at the first age, objective 131,290.8); setup stops with "Natural mortality at age class 1 is -0.0003189913". Under the legacy preset the check of the younger ages should leave out the classes that the warning names; the one at the oldest age should stay.
* **Legacy result:** 12 other imports (bins from 30, 35 and 40 cm, constant and steep M, wide CVs) give the objective and gradient of `opal_model()` on the original inputs, bit for bit.
* **Message:** right for classes below and above the bins at once (each with its M, both remedies), for six classes (five and "1 more", remedies from all six), and for two equal biologies (once).
* Nit: for a share just below 1e-9 the warning can say "does not get it: ... gets 0.135" where 0.135 was given (0.1347, rounded to three digits).
