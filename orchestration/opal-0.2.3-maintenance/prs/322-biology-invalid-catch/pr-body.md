<!-- claude-projects-attribution: {"github_login":"N-DucharmeBarth"} -->
_Requested by **Nicholas** · [project thread](https://claude.ai/code/project/chan_0121rmURzPv1fnme9m4LE8jm?thread=cmsg_0121rmURzPv1fnme9m4LE8jmLFKmUDyBzMQ9qWNT4u78io)_

Report invalid observed catch as its own item instead of setting `max_relative_catch_error` to `Inf`.

* `.opal_diagnose_report()` (`R/opal-validation.R`) computes `max_relative_catch_error` over the valid observed cells (finite, >= 0). With no valid cell it stays `Inf`.
* New check `catch_observations_valid` and result elements `invalid_catch` (data frame: fleet, year, season, step, value, kind) and `warnings`.
* The model removes catch only where it is > 0, so a negative cell (e.g. MFCL's `-1`) is removed as zero. It also lowers its fleet's total, and a fleet whose total is <= 0 is predicted without its catch (`R/model.R`). A negative cell therefore only warns (`passes` ignores it; `opal_check()` emits the message as a warning, fit and MCMC scopes) when setting the fleet's negatives to 0 leaves that status unchanged. When the negatives flip it (positive cells present, total <= 0), the model differs from the one with zeros, `catch_observations_valid` fails, and the message says why.
* NA, NaN and Inf in `catch_obs_ysf` are rejected by `opal_obj()` and `opal_update(data = )` with an error of class `opal_data_catch_invalid` naming fleet, year, season, step and value; the biology check still fails `catch_observations_valid` for them in stored objects.
* The messages are not draw failure reasons in `.opal_check_draws()`; the validation version is unchanged (see notes).

Tests: `tests/testthat/test-biological-validation.R`.

NEWS entry (under development version, Bug fixes / Diagnostics):

* The biology check no longer reports `max_relative_catch_error = Inf` for any invalid observed catch. `opal_diagnose()` and `opal_check()` list each invalid cell (fleet, year, season, step, value, kind) in `invalid_catch`. The model removes catch only where it is positive, so a negative catch (such as MFCL's `-1` missing-catch code) is removed as zero; it only warns when setting the fleet's negative cells to 0 would not change whether the model treats the fleet as having catch. When it would (the fleet's total catch becomes zero or less although other cells are positive), the new `catch_observations_valid` check fails and the message says why. `opal_obj()` (and so `opal_setup()`) and `opal_update(data = )` now stop with an `opal_data_catch_invalid` error for NA, NaN or infinite catch, naming the cells; such data failed before with the engine's unclassed error at the first evaluation, so nothing that worked is newly rejected. `opal_read(rebuild = TRUE)` does not run this check: it rebuilds through `opal_build()`/`opal_rtmb()`, so a stored object with non-finite catch still fails there with the engine's error. `max_relative_catch_error` uses the valid cells (#322). Stored validation records, and `opal_grid(resume = TRUE)` checkpoints, that failed only for a negative catch stay failed until `opal_check()` is re-run.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
