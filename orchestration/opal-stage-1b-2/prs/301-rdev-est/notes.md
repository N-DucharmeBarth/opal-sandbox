# Rename `rdev_y` to `rdev_est` on the new engine: notes for the brief

Decided by the project lead on 2026-12-30: after #301 B3, before part C; imports translate; `"rdev_y"` in a call on the new engine stops and names `rdev_est`; today's engine keeps `rdev_y` until #309.

Tried in a copy by the reviewer of B3 (`../301-names/review-design-and-break.md`, "The rename"), at 8bee2ff3:

1. First: `.opal_parameter_spec` has one column of engine names for both engines. It needs one per engine, or today's engine loses the deviations and stored fits and `opal_from_legacy()` stop.
2. Then five lines: `R/config-parameters.R:36`, `R/engine-objective.R:175` and `:177`, `R/engine-walk.R:145`, `R/bias-adjustment.R:733`; the old name in B3's table of old names.
3. Breaks without a word otherwise: message `opal_setup_bias_adjustment` (`.opal_bias_blocks`, `R/bias-adjustment.R:14`); `R/lambdas.R:154-158` is made the same way.
4. `phases = list(rdev_y = )` says "unknown parameters": must name `rdev_est`. A stored `opt` does not attach to a new object: translate the names there.
5. Test: a fit stored before the rename (estimates, start values, comparison), and the messages of 3 on both engines.
* The table `.opal_former_names` of B3 (tried with `c(rdev_est = "rdev_y")`: stored fits keep labels and values) can serve points 3 and 4 too.

# What was done (worker, 2026-12-31)

Branch `301-rdev-est` from e17dec35, on the fork as `tmp-301-rdev-est`. `R/` +77 lines net.

1. **One table.** `.opal_former_names` is `c(rdev_est = "rdev_y")`. `.opal_parameter_spec$engine` stays 0.2.0's name, and
   the new engine takes `.opal_present_name()` of it, so no second column is needed. `.opal_former_name()` is the way back,
   for what both engines share (`.opal_bias_blocks`, the bounds of `get_bounds()`, the message on bounds of random effects).
2. **The engine:** `config-parameters.R`, `engine-inputs.R`, `engine-objective.R`, `engine-walk.R`, `bias-adjustment.R`.
3. **Silent breaks.** Of those named above: `opal_setup_bias_adjustment` and the warning of `.opal_bias_below_one()` read the
   inputs through `.opal_bias_engine_inputs()`, which gives 0.2.0's names. `R/lambdas.R:154` is on the initial deviations
   only, whose name stays. Found besides: `get_bounds()` of a runtime lost the bounds -5 and 5 without a word; now kept.
4. **Calls.** `rdev_y` in `opal_phases()`, in `phases`, `parameters`, `map`, `random` or `bounds` of `opal_update()`, and in
   those of `opal_obj(setup)` is an error that says "On the new engine `rdev_y` is `rdev_est`." A stored optimum is
   translated by `opal_attach_fit()` and as `opal_fit(start = )`.
5. **Stored fits.** `opal_read()` and `opal_save()` give a fit of the new engine the present name in every place, with new
   identities and checksums, in the step that already does this for old checksums (`.opal_obj_migrate()`). It first checks
   that the object is as it was stored. Tried with three fits made and saved by e17dec35 (small penalised, small with random
   effects, Opakapaka): report, estimates, comparison, start values, check, refit and `opal_rtmb()` work, and values are equal.

**Not covered.** An object taken out of the file with `readRDS()`, past `opal_read()`: estimates, comparison of names and
start values work through B3's `.opal_stored_names()`, but report and runtime stop with "This object was made with another
version of opal's new engine". `opal_save()` and `opal_read()` mend it.
Seen, not changed: the message on an estimated `sigma_r` (`opal_fit_sigma_r_estimated`) is silent on the new engine, because
it reads the data list. It was before.

**No result changes.** Objective and gradient at the start of six models (small, small with random effects, Opakapaka,
`opal_baseline`, `io_yft`, `wcpo_bet`), and the fits with their standard errors and terms of the first three, are identical
to e17dec35 to the last bit.

**Tests.** In the existing tests only the name changes, no expected value; where a test compares the engines, `engine_vector()`
gives the new engine's name of a vector. Two comparisons went over the names that both engines have, and would have
left out the deviations without a word: `walk_both()` and the gradients in `test-engine-objective.R`; both now have them.
New: `test-rdev-est.R` (12 s). 22 mistakes on purpose: 17 noticed at first, 4 after additions to the tests, and one
changed nothing, so that code went.

**Checks on a8839b36** (`upstream/dev` at a04317d4): whole suite 201 files, 53,402 passed, 0 failed, 44 skipped; extended
10 files, 3,101 passed, 0 failed or skipped (`test-names-models-v7.R`, `test-engine-equality.R` and
`test-engine-objective.R` among them); reference 0.2.1, 336 passed; `R CMD check` 0 errors, 0 warnings, the 2 known notes.
The default engine's results and messages are identical to c8b95748, as for B3. A fit stored with c8b95748 reads and works.

# After the review of a8839b36 (triage.md, 2026-12-31)

* `opal_from_legacy()` stops at a name in `random` that is no vector of 0.2.0; for `rdev_est` it names `rdev_y`. A vector
  of 0.2.0 that the model does not have is still no error.
* An object of the new engine with a former name, from `readRDS()`, stops wherever its runtime or its names are needed, and
  the message gives `opal_save()` and `opal_read()` in place of a new fit (class `opal_engine_inputs_changed`, as before).
  Estimates and start values used to work on such an object; now it is the same answer everywhere.
* Cut: the hint in errors of arguments that are refused anyway, `.opal_stored_names()`, and the second of the two helpers
  (`.opal_vector_name(name, engine)` is both). `R/` is now +72 lines against e17dec35.
* The parts above on calls (4), on `readRDS()` and on the two helpers (1) are replaced by this. 4 more mistakes on purpose, all noticed.

**Checks on ec643924:** whole suite 201 files, 53,411 passed, 0 failed, 44 skipped; extended 10 files, 3,101 passed, and
reference 336 passed, 0 failed or skipped; `R CMD check` 0 errors, 0 warnings, the 2 known notes. Default engine identical to
c8b95748, new engine to e17dec35 (the six models and three fits above, made again); the three fits saved by e17dec35 read and work.

## Gemini's review of ec643924 (head 978853a8, dev 925b6f48 merged)

* **B1:** the check of the names is once in `validate_opal_obj()`, after the identity, so an object changed by hand is still told that; `opal_read()` migrates and
  then validates. `opal_data_weights()` validates an object of the new engine first. `init_from()` checks the names only: it takes a fit whose values
  were changed (`test-compare-v7.R` does), so the whole validation would have refused more than before.
* **S1:** only `parameters`, `map`, `random`, `bounds`, `phases`, `build`, `fit`, and of the engine's inputs `priors` and `version_values` are renamed.
* **S2, S3, N2:** one helper for both directions of the hint. `opal_from_legacy()` checks the names in `parameters`, `map`, `random` and `phases` (both forms); an
  unnamed `map` is an error too. `init_from()` with a list gives the hint as well.
* **S4:** the stored fit in the tests has another signature, a prior on a deviation and two phases; without the renaming of priors or phases the test fails.
* Fits saved by e17dec35 itself (penalised with a prior and phases; random) were read with `rebuild = TRUE`: terms and estimates identical, the check is
  still valid, and the object from `readRDS()` is refused by `opal_check()`.
* 14 mistakes on purpose, 13 noticed at first, 1 after an addition (the names of the random effects in a comparison).
* **When this is merged into C1, C2 and C3:** `.opal_check_present_names()` is no longer called in `.opal_check_engine_inputs()` or `.opal_names_context_v7()`.

**Checks on 978853a8:** whole suite 202 files, 53,662 passed, 0 failed, 44 skipped; extended 10 files, 3,101 passed; reference 336 passed, 0 failed or
skipped; `R CMD check` 0 errors, 0 warnings, the 2 known notes. Default engine as at c8b95748, but for the row `length_grid_tails` of #437 in
the configurations that `init_from()` returns.
