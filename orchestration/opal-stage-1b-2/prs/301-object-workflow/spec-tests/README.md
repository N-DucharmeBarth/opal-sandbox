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
| `test-spec-301-fit.R` | 8 | B2 | fits by hand: q, prior on q, weight units, B0, penalised, Laplace |
| `test-spec-301-order.R` | 5 | B2, last test B3 | each value at its own bound; shared, fixed, random; row order |
| `test-spec-301-phases-profile.R` | 5 | B2 phases, C profiles | constants kept by phases and profiles |
| `test-spec-301-settings.R` | 3 | B2 | TapeConfig and TMB settings after builds, failed builds, fits |
| `test-spec-301-check.R` | 9 | B2; the message D | the checks, one failing at a time; catch not taken |
| `test-spec-301-estimates.R` | 7 | B3 | estimates, data weights, `init_from()`, `opal_compare()` |
| `test-spec-301-grid.R` | 5 | C | grids of configurations, checkpoints, jitter, multistart |
| `test-spec-301-mcmc.R` | 6 | C | known posteriors, joint density at a point, `laplace = TRUE` |
| `test-spec-301-gate.R` | 8 | C | both tables of section 3; every export has a place |
| `test-spec-301-messages.R` | 12 | D | section 7, given and not given |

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

## Unclear or contradictory, most important first

1. **Prior of a value held by its phase.** ENGINE-SPEC section 12 (#281) says the first phase
   "leaves out priors of elements that are not free yet (under `prior_mapped_only`)", and R9 has the
   constants recomputed when the map changes, "phases included". `design.md` section 5 and the
   brief keep the constants of the fit. The tests follow the design: the prior of a held B0 counts.
2. **Unit of catchability before #302.** R37 gives "uncentred" as the default, but the setting comes
   with #302. The tests assume the centred form under both presets (`s301_centred()`).
3. **Fixed deviations.** Until #361, are they in the recruitment density or not (R33)? Most tests
   set the weight of recruitment to 0 to stay clear of this.
   `test-spec-301-order.R` has one fixed deviation, but its value does not enter an expectation.
4. **Two checks cannot fail.** `harvest` tests the largest rate after the cap, which is below 1 by
   construction, and `catch_observations_valid` is always TRUE. Should `harvest` read the rate
   before the cap, or be described as always true?
5. **`fit_catch_not_taken` is in part D, the catch checks are in B2.** Three tests of
   `test-spec-301-check.R` need D. The rounding of the percentage is not given either; the tests
   accept any number of decimals.
6. **Class of the first-table functions before their part is in.** The design refuses them until
   then. The gate file assumes that C is in.
7. **`makeadfun_args`** "stays" in `opal_update()`, but it is in the identity, so the fit is
   dropped. Neither text says so.
8. **`random` in `opal_update()`.** The error has to name the verb. There is none that sets `random`
   for recruitment deviations (the tests edit the table), and none for `data`.
9. **Functions of the old class.** The table names the class `opal_fit`, not its functions. The
   tests expect `opal_engine_unsupported` from the seven that take an object. `read_opal_fit()`
   takes a file and is only classified.
10. **A start that is not finite.** Is that "the inner optimisation fails"
    (`opal_read_inner_failed`)? The test uses an SD of 1e-200 with random deviations and assumes
    yes. The classes of the errors for a changed file or object are not given; the tests ask for
    an error only.
11. **`engine` argument.** Is a part of a name ("event") an error, or matched as by `match.arg()`?
    The test expects an error.
12. **Identity and row order.** Invariant 8 says order does not change the model. Is the identity
    the same for turned rows, and for another `share` label? Not stated, so not tested; the values
    are tested.
13. **`cfg$legacy` is left out of the hash.** It can hold what the tables do not (storage modes,
    stored fields). Can two different models then have one identity?
14. **`setup_mortality_length_bins`: "enough digits that the two numbers differ".** Which two: the
    mean length and the end of the bins, or the share and its limit?
15. **R35 and MCMC.** Does sampling a penalised fit use b = 1 now, or from #361 on?
16. **How the forms are shown (#384).** "Names the forms" has no text. The test looks for
    "logistic" and "double_normal".

## Not derived

* `setup_partition_biology`: two partitions stop at a stage message today, so no configuration
  reaches it through `opal_setup()`.
* `setup_mortality_length_bins`: point 14.
* A changed `outputs` table in the identity: skipped until #303 lets it set up.
* The checks `population`, `mortality`, `selectivity`, `recruitment`, `spawning_output` and
  `depletion` one at a time: no accepted configuration was found that fails one of them alone.
* `opal_grid_draws()` gets no known values; the gate file only checks that it is not refused.
* The import case of `setup_share_conflict` (one prior term per element) and the help texts.
