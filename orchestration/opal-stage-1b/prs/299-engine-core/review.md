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
