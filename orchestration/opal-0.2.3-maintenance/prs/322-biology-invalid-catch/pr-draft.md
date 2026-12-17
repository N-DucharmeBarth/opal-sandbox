# Biology check: report invalid observed catch by cell

Report invalid observed catch as its own item instead of setting `max_relative_catch_error` to `Inf`.

* `.opal_diagnose_report()` (`R/opal-validation.R`) computes `max_relative_catch_error` over the valid observed cells (finite, >= 0). With no valid cell it stays `Inf`.
* New check `catch_observations_valid` and result elements `invalid_catch` (data frame: fleet, year, season, step, value, kind) and `warnings`.
* A negative cell (e.g. MFCL's `-1`) is fished as zero by the engine (`catch_obs_ysf > 0`), so it warns and does not fail: `passes` ignores it, and `opal_check()` emits the message as a warning (fit and MCMC scopes). NA/NaN stop the evaluation and Inf makes the objective non-finite, so they fail `catch_observations_valid`.
* The warning is not a draw failure reason in `.opal_check_draws()`; the validation version is unchanged (see notes).

Tests: `tests/testthat/test-biological-validation.R`.

NEWS entry (under development version, Bug fixes / Diagnostics):

* The biology check no longer reports `max_relative_catch_error = Inf` for any invalid observed catch. `opal_diagnose()` and `opal_check()` list each invalid cell (fleet, year, season, step, value) in `invalid_catch`; a negative catch (such as MFCL's `-1` missing-catch code, which the model fishes as zero) now only warns, while NA, NaN and Inf fail the new `catch_observations_valid` check. `max_relative_catch_error` uses the valid cells (#322).
