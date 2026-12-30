# Hand-worked tests of #301: brief for the author

You write tests for code that does not exist yet, from what it must do. You are the check on the
people who write it, so you must not know how they do it.

**Read:** `design.md` (this folder); `dev/ENGINE-SPEC.md`, `dev/CONFIG-SPEC.md` and `dev/DESIGN.md` in
opal (`/home/user/opal`, branch `read-300`); the help (`man/`) and `NAMESPACE`; the test helpers
`tests/testthat/helper-*.R`. You may run opal's public functions from `/opt/lib300`.

**Do not read:** `R/engine-*.R`, any other file in `R/` whose text you would need to guess an
expected value, tests of the engine (`test-engine-*.R`, `test-spec-299*`, `test-spec-300*`),
`checks/` in this folder. If something cannot be tested without looking, write the question down.

**Rules.** Expected values come from arithmetic written in the test, or from a property of the
model, never from running opal. `expect_equal()` compares absolutely when the expected value is
smaller than the tolerance: give a scale. Every test names the rule it checks (for example R6).
Each fits in a few seconds; small models of your own (3 to 5 ages, 5 to 12 steps). A test that a
wrong program could pass is not finished: say in a comment which mistake it notices.

**Files:** `tests/testthat/test-spec-301-<topic>.R`, with helpers in `helper-spec-301.R` (names
`s301_*`). Give them in `spec-tests/` of this folder and do not push to opal.

## Topics

1. **Two engines side by side.** `engine =` accepts its two values and refuses others; default
   `"0.2.0"`; what each setup holds; an object says which contract it has; a configuration that
   0.2.0 cannot run says how to run it.
2. **The object.** It stores the tables; changing one number of a table, one element of the inputs, a
   parameter, a bound changes the identity; changing `outputs`, phases (the table or the object's), `control` or metadata does not (design, section 4).
   Identity is the same in two sessions and after saving and reading.
3. **`opal_update()`** (R6): each refused argument, its class, the verb in the message; the ones
   that stay keep a fit.
4. **A fit by hand.** A model small enough that the optimum is known on paper (for example B0 or
   catchability from an exact index with everything else fixed: estimate, objective at the optimum,
   SE from the second derivative). Penalised, and one with random deviations whose marginal
   likelihood is known in closed form or by integration in the test.
5. **Order and bounds.** A shared parameter, a fixed element in the middle, a random effect: each
   estimated value gets its own bound and its own name.
6. **Phases and profile** (R9): a deviation held by its phase counts as estimated in the bias
   adjustment and under `prior_mapped_only`; a profile's objective at the estimate is that of the
   fit; the profile of a quadratic is the quadratic.
7. **Global settings** (R8): all fields of `RTMB::TapeConfig()` and of `TMB::config(DLL = "RTMB")` are
   the same after a build, a failed build and a fit; the value and gradient with random effects are
   those without the compression.
8. **Check and diagnose:** each check of section 6 passes in a sound model and fails in one made to
   fail it, alone where possible. Catch not taken (R53): the share by hand.
9. **Save and read:** same values; a file with a changed table is noticed; the reason named when the
   inner optimisation fails.
10. **MCMC:** a one-parameter model with a known posterior (mean and SD within the Monte Carlo error
    that you calculate, fixed seed); with random effects the joint density at a point by hand.
11. **`opal_estimates()` and `opal_data_weights()`** without `cfg`: same table as with it; another
    `cfg` is refused.
12. **Gate:** each function in the two tables of section 3, with an object and, where it takes one,
    with its runtime (`opal_rtmb(x)`): works or stops with `opal_engine_unsupported`. Every other export
    that takes an object is a failure of the test. None gives a value made from missing data.
    `init_from()`: a configuration given its own start values does not change.
13. **Messages** of section 7, one test each: given when true, not given when false, and with
    `engine = "0.2.0"` as today.

## Return

`spec-tests/`, and `spec-tests/README.md`: what each file checks, what could not be derived, and every
place where the specification or the design is unclear or contradicts itself. Those are as valuable as
the tests. Check that every file parses and that every configuration sets up with today's opal where
it does not need the new argument.
