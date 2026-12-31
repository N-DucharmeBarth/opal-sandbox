# Code Review: `opal_grid()` on the `event_walk` Engine (`82a526b7671a..e74f125d`, #301 Part C2)

Reviewed commit `e74f125d` against base `82a526b7671a` on R 4.6.2 (Windows). Test suite run (`filter = "grid|spec-301|opal-gate|opal-compare"`): **1,556 passed, 0 failed, 2 skipped**.

---

## Blocking

### 1. `opal_estimates()` crashes on a random-effect-only scenario from `opal_grid()`
- **Where:** opal-estimates.R (`R/opal-estimates.R:227`), exposed by `.opal_attach_start()` in opal-lifecycle.R (`R/opal-lifecycle.R:168-173`).
- **Failing input & what happens:**
  ```r
  random <- s301_random(s301_config(estimate = "recruitment_deviation", rec_lambda = 1))
  g <- opal_grid(s301_object(s301_config()), list(random = random))
  opal_estimates(g$models$random)
  ```
  Before this branch, no fitted v7 `opal_obj` could have `length(fit$opt$par) == 0L` (`opal_fit()` and `opal_attach_fit()` refuse them). Now `.opal_attach_start()` produces evaluated-and-checked `opal_obj` models for zero-fixed-effect scenarios (`fixed` and `random` in `test-grid-v7.R:89`). When `length(par) == 0L` and `length(fit$random) > 0L`, `asked` is `TRUE`, `RTMB::sdreport()` succeeds, and `summary(sdreport, "fixed")` returns a `0 x 2` matrix with `dimnames = NULL`. At `R/opal-estimates.R:227`, `nrow(est) == length(par)` (`0 == 0`) evaluates to `TRUE`, so `est[, "Std. Error"]` runs outside `tryCatch` and throws:
  `Error in est[, "Std. Error"] : no 'dimnames' attribute for array`.
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Guard `R/opal-estimates.R:227` with `length(par) > 0L`:
  ```r
  if (length(par) > 0L && !ignored && !is.null(est) && nrow(est) == length(par)) {
    se[] <- est[, "Std. Error"]
  }
  ```
  Add `opal_estimates(grid$models$random)` and `opal_estimates(grid$models$fixed)` assertions to test-grid-v7.R.

### 2. `opal_compare(..., parameters = TRUE)` crashes when any grid scenario has zero estimated fixed effects
- **Where:** opal-compare-engines.R (`R/opal-compare-engines.R:170`), exposed by `.opal_attach_start()` in opal-lifecycle.R (`R/opal-lifecycle.R:166-173`).
- **Failing input & what happens:**
  ```r
  fixed <- s301_config(estimate = character())
  fitted_cfg <- s301_lognormal(s301_config(estimate = c("B0", "catchability")), "B0", 800, 0.5)
  g <- opal_grid(s301_object(fitted_cfg), list(fitted = fitted_cfg, fixed = fixed))
  do.call(opal_compare, c(g$models, list(parameters = TRUE)))
  ```
  `.opal_attach_start()` exists specifically *"for a table that has such a model beside fitted ones"*, and `opal_grid()`'s `@examples` passes `grid$models` to `opal_compare()`. For both `fixed` and `random` scenarios, `e[!is.na(e$position) & !is.na(e$parameter), , drop = FALSE]` in `.opal_named_estimates()` has `0` rows. Inside `.opal_of_every_index(e)` (`R/opal-compare-engines.R:170`), `ifelse(is.na(e$also), "", e$also)` evaluates `ifelse(logical(0), "", character(0))`, which returns `logical(0)` in R, causing `strsplit(..., "; ", fixed = TRUE)` to abort with:
  `Error in strsplit(ifelse(is.na(e$also), "", e$also), "; ", fixed = TRUE) : non-character argument`.
- **Status:** Verified (reproduced in R 4.6.2, whether the zero-fixed-effect scenario is the reference or non-reference fit).
- **Suggested fix:** Add `if (!nrow(e)) return(e)` as the first line of `.opal_of_every_index()` (`R/opal-compare-engines.R:170`), and test `opal_compare(..., parameters = TRUE)` on a grid containing `fitted`, `fixed`, and `random` scenarios.

---

## Should-Fix

### 3. `resume = TRUE` misses checkpoints when switching `x` between an unfitted object and `opal_fit(x)` under default `control = NULL`
- **Where:** opal-sensitivity.R (`R/opal-sensitivity.R:219-221, 355-359`) interacting with opal-lifecycle.R (`R/opal-lifecycle.R:282, 454`).
- **Failing input & what happens:**
  ```r
  x <- s301_object(cfg)    # x$control is NULL
  fit <- opal_fit(x)       # fit$control becomes list(eval.max = 10000L, iter.max = 10000L)
  opal_grid(x, list(a = cfg), directory = dir)
  again <- opal_grid(fit, list(a = cfg), directory = dir, resume = TRUE)
  again$summary$reused     # FALSE — refits from scratch
  ```
  `opal_fit()` writes `effective_control` (`list(eval.max = 10000L, iter.max = 10000L)`) onto `fit$control` when `x$control` was `NULL`. Although `opal_grid()` documents `@param x A configured or fitted opal_obj` (and `.opal_grid_check_scenarios()` advises *"Give the fit that was profiled as `x`"*), `key` hashes `candidate$control` verbatim (`NULL` vs `list(eval.max = 10000L, iter.max = 10000L)`), so `resume = TRUE` ignores existing checkpoints even though the optimiser settings are identical. (`test-grid-v7.R:30, 46` did not catch this because `x` had explicit `control = list(iter.max = 77)` and no `directory`.) Likewise, on a zero-estimate scenario, `grid$models[[1]]$control` differs depending on whether `x` was fitted (`list(eval.max = 10000L, iter.max = 10000L)`) or unfitted (`NULL`).
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** On v7, normalise `NULL` control and the unmodified default `list(eval.max = 10000L, iter.max = 10000L)` to the same representation in `key` (or in `.opal_grid_object()`), and test `resume = TRUE` between `x` and `opal_fit(x)` when `x$control` is `NULL`.

### 4. Zero-fixed-effect scenarios bypass `fit_args` validation (accepting invalid values and legacy `opal_fit()` formals) and skip fit-start bias-adjustment warnings
- **Where:** opal-sensitivity.R (`R/opal-sensitivity.R:191-195, 238-241`) and opal-lifecycle.R (`R/opal-lifecycle.R:168-173`).
- **Failing input & what happens:**
  1. *`fit_args` validation:*
     ```r
     opal_grid(x, list(f = fixed),
               fit_args = list(n_passes = "bad", bounds = list(lower = 1, upper = 2), obj = 123))
     ```
     `setdiff(names(fit_args), names(formals(opal_fit)))` allows all 11 legacy `opal_fit(data, obj, opt, ...)` formals (`obj`, `opt`, `bounds`, `estimability`, `diagnostics`, `metadata`, `mcmc`, `mcmc_settings`, `derived`, `makeadfun_args`, `optimizer`) that `opal_fit(opal_obj, ...)` rejects at `R/opal-fit.R:632-637`, and does not validate `n_passes`, `newton_steps`, `verbose`, or `control`. When a grid contains only zero-fixed-effect scenarios, `.opal_attach_start()` ignores everything except `fit_args$check_args`, so invalid/legacy `fit_args` silently succeed (`passes = TRUE`) while entering the checkpoint `key`.
     *(Also, the message at line 193 — `` "`fit_args` has no arguments of opal_fit(): 'n_pass'." `` — is false when valid arguments accompany a typo, e.g. `list(n_passes = 2L, n_pass = 1L)`.)*
  2. *Skipped bias-adjustment warning on Laplace scenarios with all fixed effects held:*
     ```r
     bad_b <- s301_random(s301_config(estimate = "recruitment_deviation", rec_lambda = 1))
     bad_b <- parameter_values(bad_b, "recruitment_bias_adjustment", init = 0.5)
     opal_grid(x, list(a = bad_b))
     ```
     `.opal_attach_start()` does not call `.opal_warn_bias_below_one(x)` (unlike `.opal_optimise()` at `R/opal-lifecycle.R:291`), so `opal_bias_adjust_value` is never emitted (and under `options(warn = 2)` the scenario passes, whereas freeing `B0` in the same model warns/errors).
- **Status:** Verified (both reproduced in R 4.6.2).
- **Suggested fix:** Check `names(fit_args)` against `c("n_passes", "control", "check_args", "newton_steps", "verbose", "start")` with message e.g. `` "Unknown arguments in `fit_args` for opal_fit(): ..." ``, validate `n_passes`/`newton_steps`/`verbose`/`control` upfront, and call `warned <- .opal_warn_bias_below_one(x)` (wrapping `.opal_attach_fit()` in `.opal_muffle_init_note(..., warned)`) inside `.opal_attach_start()`.

### 5. Non-scalar / empty / non-character `directory` values throw raw base R errors, and `NA_character_` scenario names pass validation
- **Where:** opal-sensitivity.R (`R/opal-sensitivity.R:186-188, 274-283`) and opal-fit.R (`R/opal-fit.R:54-60`).
- **Failing input & what happens:**
  1. `opal_grid(x, list(a = cfg), directory = "")` throws `Error in dir.create(...) : zero-length 'path' argument`; `directory = character(0)`, `c(d1, d2)`, `123`, or `TRUE` throw `Error in dir.create(...) : invalid 'path' argument` instead of a clean argument error or `opal_grid_directory` (compare `opal_save()` at `R/opal-io.R:143`).
  2. `g <- opal_grid(x, setNames(list(cfg, cfg), c("fit_2", NA_character_)))`: because `nzchar(NA_character_)` is `TRUE` in R when `keepNA = FALSE` (the default in `.opal_validate_named_list()`), `NA_character_` passes validation, logs `opal_grid(): scenario 'NA' (2 of 2)`, puts `<NA>` in `g$summary$model` and `names(g$models)`, and makes `opal_compare(g$models)` fail with `Fit names must be unique.` (as `NA` is renamed to `"fit_2"`).
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Validate `directory` (`!is.character(directory) || length(directory) != 1L || is.na(directory) || !nzchar(directory)`) before `dir.create()`/`tempfile()`, and reject `anyNA(names(x))` in `.opal_validate_named_list()` (or in `opal_grid()`).

### 6. `opal_grid()` does not check `.opal_obj_same_contract(x)`
- **Where:** opal-sensitivity.R (`R/opal-sensitivity.R:182-185`).
- **Failing input & what happens:**
  ```r
  # r_v8 has scientific_version = "opal_model_contract_v8", read via opal_read(tf, strict = FALSE)
  opal_grid(r_v8, list(a = cfg))
  ```
  `opal_read(..., strict = FALSE)` states *"FALSE permits inspection only; runtime access still rejects an incompatible model"*, and `opal_fit(r_v8)` stops immediately via `.opal_obj_same_contract()`. In `opal_grid()`, `validate_opal_obj(r_v8)` passes, `.opal_is_v7(r_v8)` returns `TRUE` (its regex matches `v7`+), and `.opal_grid_object()` silently builds and fits `opal_model_contract_v7` scenarios without rejecting `r_v8`. On a `0.2.0` object with an older contract (`v5`), `opal_grid()` enters the loop and fails per-scenario inside `opal_build()` instead of stopping on `x` before the first fit.
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Call `.opal_obj_same_contract(x)` immediately after `validate_opal_obj(x)` in `opal_grid()`.

### 7. Two "before the first fit" tests in `test-grid-v7.R` would still pass if the checks ran after fitting scenarios
- **Where:** test-grid-v7.R (`tests/testthat/test-grid-v7.R:53-55`) and test-grid-v7.R (`tests/testthat/test-grid-v7.R:250-254`).
- **Failing input & what happens:** Both tests mock `local_mocked_bindings(opal_fit = function(...) stop("fitted"))` and assert `expect_error(opal_grid(...), class = ...)`. Because `opal_grid()` calls `opal_fit()` *inside* `tryCatch(..., error = function(e) data.frame(..., error = conditionMessage(e)))` (`R/opal-sensitivity.R:210-250`), `stop("fitted")` is caught and swallowed into `rows[[i]]$error` rather than aborting `opal_grid()`. Moving `.opal_grid_check_directory()` after the `for` loop (or checking scenarios per-iteration outside `tryCatch` after fitting `ok = cfg`) executes `opal_fit()` (`fitted_count == 1`) and still throws `opal_grid_directory` / `opal_grid_scenarios`, passing both `expect_error()` assertions. Line 53 also leaves `opal_setup()` unmocked.
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Track invocations with a boolean flag (`called <- FALSE; local_mocked_bindings(opal_setup = function(...) { called <<- TRUE; stop() }, opal_fit = function(...) { called <<- TRUE; stop() })`) and assert `expect_false(called)`.

### 8. Checkpoint reuse on v7 leaves `saved$configuration$setup` stale, and `.opal_grid_write()` leaks an unclassed `file.rename()` warning
- **Where:** opal-sensitivity.R (`R/opal-sensitivity.R:232-235`) and opal-sensitivity.R (`R/opal-sensitivity.R:289-292`).
- **Failing input & what happens:**
  1. Checkpoint `cfg` with `B0` `origin = "data"`, then reuse with `origin = "user"`: `saved$config <- candidate[["config"]]` updates `saved$config$parameters$origin` to `"user"`, while `saved$configuration$setup$b0_origin` stays `"data"` (and `.opal_plot_tables(cfg)` stays from the earlier checkpoint).
  2. Pre-create a directory (or locked file on Windows) at `<directory>/<key>.rds` and run `opal_grid(..., resume = FALSE)`: `saveRDS(saved, temporary)` succeeds (with warnings suppressed), and `file.rename(temporary, path)` fails **without** `suppressWarnings()`, emitting a duplicate `simpleWarning: cannot rename file ...` alongside `opal_grid_checkpoint`. (`test-grid-v7.R:260` unlinked `dir` before `.opal_grid_write()`, so `saveRDS()` errored first and `file.rename()` was never reached.)
- **Status:** Verified (both reproduced in R 4.6.2).
- **Suggested fix:** Set `saved$configuration <- candidate$configuration` alongside `saved$config <- candidate[["config"]]` at line 234, and wrap `suppressWarnings(file.rename(temporary, path))` at line 291.

---

## Nit

### 9. `.opal_attach_start()` builds and checks the runtime redundantly on unbuilt models
- **Where:** opal-lifecycle.R (`R/opal-lifecycle.R:168-173`).
- **Failing input & what happens:** Calling `object <- opal_rtmb(x)` before `.opal_attach_fit(x, ...)` leaves `x$build` `NULL`, so `.opal_attach_fit()`'s `opal_build(x)` tapes a second runtime and runs `.opal_runtime_start_check()` again (costing an extra tape + sparse Hessian build and extra Laplace solves on random-effect scenarios).
- **Status:** Verified (traced on `random` scenario).
- **Suggested fix:** Call `x <- opal_build(x); object <- opal_rtmb(x)` in `.opal_attach_start()` and pass `objective = x$build$objective` to `.opal_attach_fit()`.

### 10. Passing an `opal_setup` object directly as `scenarios` on v7 produces an internal-fields error
- **Where:** opal-sensitivity.R (`R/opal-sensitivity.R:320-332`).
- **Failing input & what happens:** `opal_grid(x, opal_setup(cfg, engine = "event_walk"))` treats the fields of `opal_setup` as a named list of four scenarios (`$config` happens to be an `opal_config`) and aborts with: `opal_grid(): on the new engine every scenario is an opal_config object; 'engine_inputs', 'messages' and 'engine' are not.`
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Handle `inherits(scenarios, "opal_setup")` in `.opal_grid_check_form()` with a direct message telling the user to supply a named list of `opal_config` objects (`list(base = cfg)`).

### 11. `print.opal_grid()` ignores `...` and truncates >60-character errors mid-word with no `...`
- **Where:** opal-sensitivity.R (`R/opal-sensitivity.R:261-269`).
- **Failing input & what happens:** On `bad` (`B0 = -5`), `print(grid)` prints `Parameter 'B0' (version 'stock', element 1) is negative on i` with no truncation marker, and `print(grid, digits = 4)` ignores `digits` (unlike `.opal_print_table()` in `R/opal-compare.R:360`).
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Trim whitespace, append `"..."` when `nchar(e) > 60L` (`paste0(substr(e, 1L, 57L), "...")`), and forward `...` to `print()`.

### 12. Display-only `fit_args$verbose` changes the checkpoint key
- **Where:** opal-sensitivity.R (`R/opal-sensitivity.R:219-220`).
- **Failing input & what happens:** `opal_grid(x, scenarios, directory = dir, fit_args = list(verbose = 1L))` followed by `opal_grid(x, scenarios, directory = dir)` misses checkpoints (`reused = FALSE`), though `opal_fit()` documents `verbose` as display-only (`R/opal-fit.R:540`).
- **Status:** Verified.
- **Suggested fix:** Drop `"verbose"` from `fit_args` when forming `key`.

---

## Design Questions (Non-Blocking)

1. **Length-grid rules in `opal_compare()` on age-only models without a length grid** (opal-compare-engines.R, `dev/ENGINE-SPEC.md` 3.3 & 9.1):
   On a model with no length grid (`s301_no_grid(cfg)`, `engine_inputs$length_bins` is `NULL`), `opal_setup()` suppresses `setup_length_grid_tails` (`R/opal-setup.R:2423`) because no age-length key is built. However, `.opal_rules_of_v7()` always emits `length_grid_tails` (and `length_within_age`) from `inputs$options`, so `opal_compare()` prints `Differ in: length grid tails: renormalise (...); accumulate (...)` for two mathematically identical age-only models (verified in R 4.6.2). Should `.opal_rules_of_v7()` omit or `NA`-mark length-grid rules when `is.null(inputs$length_bins)`?
2. **Documenting `outputs` alongside `phases` in `opal_grid()` once #303 lands** (opal-sensitivity.R, `dev/ENGINE-SPEC.md` R5, R6):
   `key$outputs <- candidate$configuration$outputs_id` already anticipates per-scenario `outputs` (#303). Once `opal_update(x, outputs = ...)` is enabled in #303, `outputs` changed on `x` via `opal_update()` will not propagate to scenario configurations (just like `phases` on `x`). Mentioning `outputs` alongside `phases` in `opal_grid()`'s `@details` when #303 merges will keep the contract explicit.

---

## Checked and Found Clean

- **Default `0.2.0` engine parity (Intended #1):** Fits, summaries, checkpoint keys (`phases` omitted when `NULL`, `outputs` omitted on `!v7`), `settings$scenarios` retention, and `opal_grid_mcmc()` / `opal_grid_draws()` are unchanged on `0.2.0`.
- **Scenario isolation & standalone equivalence (Intended #2):** Verified on both `s301_config()` and imported Opakapaka (`opal_from_legacy()`) models that each scenario gives the identical `fit$opt` and `identity$target` as setting up and fitting its configuration alone; `x` is untouched; `x`'s starts, bounds, map, random effects, and `opal_update(x, phases = ...)` never leak into scenarios; `x$control`, `x$makeadfun_args`, and `x$provenance$metadata` transfer cleanly; v7 scenarios are not duplicated in `grid$settings`.
- **Scenario & profile-point validation (Intended #3):** Non-`opal_config` scenarios on v7, `opal_config` scenarios on `0.2.0`, single `opal_config` inputs, empty/duplicate scenario names, and `x$pinned` profile points fail before fitting with classed `opal_condition` errors and runnable verb examples (`low <- parameter_values(x$config, "steepness", init = 0.7)`).
- **Zero-estimate evaluation & checking (Intended #4):** All-fixed and random-effect-only scenarios evaluate without calling `nlminb()`, run biological/catch checks in `opal_check()` (`nothing <- !length(par) && .opal_is_v7(x)`), fail `passes` when catch is infeasible (`much` test), honour `fit_args$check_args`, and round-trip through `opal_save()` / `opal_read(rebuild = TRUE)`, `init_from()`, `opal_report()`, `opal_diagnose()`, and `opal_phase_records()`.
- **Checkpoint identity, corruption handling & no-build lookup (Intended #5):** `key` covers `candidate$identity` (including `.opal_engine_signature()`), `control`, `fit_args`, `.opal_validation_version`, `phases`, and `outputs_id` without calling `opal_build()` on a cache hit. `.opal_grid_read()` catches corrupted RDS files, tampered objectives/parameters, mismatched keys, and swapped scenario files (even with `saved$key` overwritten, via `identical(saved$model$identity$target, candidate$identity$target)`). Failed scenarios keep `models[[i]] = NULL` with their error recorded while remaining scenarios proceed, and `opal_compare()` identifies `NULL` entries from failed `opal_grid()` scenarios.
- **Condition deduplication (`.opal_say_once()`):** Shared setup messages/warnings are muffled after the first occurrence while unique ones still appear under each scenario's `opal_grid(): scenario '<name>' (i of n)` header; `every = FALSE` during fitting restricts muffling to fit-start classes; `options(warn = 2)` is respected across all scenarios.
- **Design & engine invariants (`dev/DESIGN.md` sections 2, 6, 7; `dev/ENGINE-SPEC.md` R1–R9, R48, R49, R51):** No engine files (`R/engine-*.R`) were modified (R4, R51); tape settings (R8) and map-derived constants (R9) are untouched; `.opal_engine_functions` gate (`opal_grid = "works"`, R2) and `length_grid_tails` in `.opal_rules_v6` (Intended #6, R49) are clean.
