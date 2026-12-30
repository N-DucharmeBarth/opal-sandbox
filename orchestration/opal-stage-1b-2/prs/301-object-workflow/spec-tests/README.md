# Tests of #301 from the specification

Written on 2026-12-25 before the code, from `design.md`, ENGINE-SPEC, CONFIG-SPEC and the help
pages. No engine code, no test of the engine and nothing in `checks/` was read. All expected values
are arithmetic in the test, a property of the model, or an own bare RTMB tape.

## Files

`helper-spec-301.R` holds the small configuration, the same model in plain R (`s301_walk()`) and as
a bare RTMB objective (`s301_joint()`, `s301_tape()`), and `s301_centred()`, the one switch for the
unit of catchability (point 2 below).

| File | Tests | Part | Checks |
|---|---|---|---|
| `test-spec-301-engine.R` | 7 | B1 | the argument `engine`, its errors, contract names, what `print()` says |
| `test-spec-301-object.R` | 8 | B1 | stored tables; what changes the identity and what does not; same in another session |
| `test-spec-301-update.R` | 5 | B1, B2 | refused and accepted arguments of `opal_update()` |
| `test-spec-301-save.R` | 5 | B1, B2 | save and read, changed files, `opal_read_inner_failed` |
| `test-spec-301-fit.R` | 9 | B2 | fits by hand: q, prior on q, weight units, B0, penalised, Laplace |
| `test-spec-301-order.R` | 5 | B2, last test B3 | each value at its own bound; shared, fixed, random; row order |
| `test-spec-301-phases-profile.R` | 5 | B2 phases, C profiles | constants kept by phases and profiles |
| `test-spec-301-settings.R` | 3 | B2 | TapeConfig and TMB settings after builds, failed builds, fits |
| `test-spec-301-check.R` | 10 | B2 | the checks, one failing at a time; catch not taken |
| `test-spec-301-estimates.R` | 7 | B3 | estimates, data weights, `init_from()`, `opal_compare()` |
| `test-spec-301-grid.R` | 5 | C | grids of configurations, checkpoints, jitter, multistart |
| `test-spec-301-mcmc.R` | 6 | C | known posteriors, joint density at a point, `laplace = TRUE` |
| `test-spec-301-gate.R` | 8 | C | both tables of section 3; every export has a place |
| `test-spec-301-messages.R` | 13 | D | section 7, given and not given |

## What was checked

* Every file parses.
* Every configuration sets up with today's opal, called without `engine`. Exceptions, all expected:
  a changed `outputs` table (#303) and weight samples out of use without `length_weight` (section 7
  removes that error).
* The hand model and its optimum were checked with plain R and the bare tape only.
* The tests have **not** been run against an engine. Tests of a new message or class fail today, as
  they should. Column and field names come from today's 0.2.0 objects.
* The MCMC tests have a fixed seed and limits of 4 Monte Carlo standard errors. Their run time is
  not known.

## Questions, all settled

Rulings of 2026-12-25 in `design.md` section 11, same numbers. The tests follow them.

1. **Settled.** Does a phase keep the prior of a value it holds? Yes: a phase keeps the constants of
   the fit. ENGINE-SPEC section 12 (#281) and R9 are corrected with B2.
2. **Settled.** Unit of catchability: centred under both presets until #302 (`s301_centred()`).
3. **Settled.** Until #361 every deviation is in the recruitment density, fixed and shared ones too.
   Tested in `-fit.R` (one fixed deviation of 0.4) and `-order.R` (objective and slope).
   **To change with #361.**
4. **Settled.** `harvest` and `largest_harvest_rate` read the rate before the cap. Tested at 0.999,
   1.001, 1.25 and with two fleets at 0.6 each. `catch_observations_valid` stays always TRUE.
5. **Settled.** `fit_catch_not_taken` is in B2, its percentage has two significant digits.
6. **Settled.** A first-table function stops with `opal_engine_unsupported` until its part is in.
   The gate file comes with C.
7. **Settled.** A change of `makeadfun_args` drops the fit. Tested in `-update.R`.
8. **Settled.** The message for `random` names the column `random` of `cfg$parameters`, the one for
   `data` names `opal_config()`.
9. **Settled.** The seven functions of the old class that take an object are refused with the
   gate's class.
10. **Settled.** A start that is not finite because the inner optimisation fails is
    `opal_read_inner_failed`. A changed file is an error without a class of its own.
11. **Settled.** `engine` is matched exactly.
12. **Settled.** The identity depends on row order and `share` labels, values do not. The values are
    tested in `-order.R`, the identity is not.
13. **Settled.** `cfg$legacy` is not hashed: what the engine uses of it is in `engine_inputs`.
14. **Settled.** The two numbers are the M given and the M the class gets. Tested in `-messages.R`:
    M of 0.4 at all lengths and a share of 0.9e-9 give 0.39956; today's text says "gets 0.4".
15. **Settled.** The bias adjustment in sampling changes with #361, not here.
16. **Settled.** Forms are shown by their registry names (`logistic`, `double_normal`).

## Not derived

* `setup_partition_biology`: two partitions stop at a stage message today, so no configuration
  reaches it through `opal_setup()`.
* A changed `outputs` table in the identity: skipped until #303 lets it set up.
* The checks `population`, `mortality`, `selectivity`, `recruitment`, `spawning_output` and
  `depletion` one at a time: no accepted configuration was found that fails one of them alone.
* `opal_grid_draws()` gets no known values; the gate file only checks that it is not refused.
* The import case of `setup_share_conflict` (one prior term per element) and the help texts.
