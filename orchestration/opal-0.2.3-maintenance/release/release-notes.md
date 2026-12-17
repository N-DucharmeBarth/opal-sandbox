
- 2026/12/17: Maintenance release (bug fixes) on top of 0.2.2. There is no
  change to the scientific model contract: it stays
  `opal_model_contract_v6`, and fits saved with 0.2.0, 0.2.1 or 0.2.2 read
  unchanged (except a legacy `opal_fit` file with `-Inf` catch; see below).
  No fitted value changes. The fixes below are from the "0.2.3 maintenance"
  milestone: the biology check of invalid observed catch (#322)
  and the failure-path messages of `opal_check()`, `opal_read()` and
  `opal_mcmc()` (#328).

## Bug fixes

- The biology check no longer reports `max_relative_catch_error = Inf` for any
  invalid observed catch (#322). `opal_diagnose()` and `opal_check()` list
  each invalid cell (fleet, year, season, step, value, kind) in
  `invalid_catch`. The model removes catch only where it is positive, so a
  negative catch (such as MFCL's `-1` missing-catch code, which the bundled
  `opal_baseline` and `wcpo_bet` data hold at fleet 12, step 265) is removed
  as zero; it only warns when setting the fleet's negative cells to 0 would
  not change whether the model treats the fleet as having catch. When it
  would (the fleet's total catch becomes zero or less although other cells are
  positive), the new `catch_observations_valid` check fails and the message
  says why. `opal_obj()` and `opal_update(data = )` now stop with an
  `opal_data_catch_invalid` error for NA, NaN or infinite catch, naming the
  cells. NA and NaN failed before with the engine's unclassed error, and
  `+Inf` gave a non-finite objective that stopped `opal_build()`'s start
  check; `-Inf`, which the model treated as no catch for its whole fleet, is
  now rejected too. `opal_read()` of a legacy `opal_fit` file runs the check
  (it goes through `opal_obj()`), so such a file with `-Inf` catch, which
  read before, now stops there. `opal_read()` of an `opal_obj` file does not
  run it: a stored object with NA, NaN or `+Inf` catch still fails when it is
  built, and one with `-Inf` reads and builds, and `opal_diagnose()` and
  `opal_check()` then fail `catch_observations_valid`.
  `max_relative_catch_error` uses the valid cells and compares warning-only
  negative cells with 0. Stored validation records, and
  `opal_grid(resume = TRUE)` checkpoints, that failed only for a negative
  catch stay failed until `opal_check()` is re-run. Reference points and
  sensitivity runs of data with only such a warning no longer fail the
  biology check.
- `opal_check()` and `opal_read()`: failure-path messages are accurate (#328).
  `hessian_error` and the BLAS advice describe the test that decided;
  `opal_read()` advice for unsupported `makeadfun_args` also covers legacy
  fits and builds for objects saved with `profile` or `integrate`; a fit
  check that catches an evaluation error has `status = "check failed"`;
  `opal_mcmc()`'s at-bounds warning no longer cites a missing fit check and
  follows the argument checks. Fit-check records stored under 0.2.2 keep
  their old `status`/`hessian_error` until `opal_check()` is re-run.
- Completes the 0.2.2 entry for #284: `opal_check()` also runs the BLAS check
  and, on a passing check, warns when it finds a fault
  (`check_estimability()` erroring for a reason other than high gradients
  triggers the check); a factorisation error is recorded in the fit metric
  `hessian_error`; `opal_fit(newton_steps > 0, verbose >= 1)` prints the BLAS
  note when the Newton polish stops on a non-positive-definite Hessian.
