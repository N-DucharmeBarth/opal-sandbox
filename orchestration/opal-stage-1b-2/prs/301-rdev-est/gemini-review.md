# Code Review: `tmp-301-rdev-est` (`e17dec35...ec643924`)

Reviewed against R 4.6.2 and rules R33 and R48 of ENGINE-SPEC.md. All claims below were reproduced against both `ec643924` and real `.rds` fixtures generated from `e17dec35`.

---

## Blocking

### B1. Pre-rename `event_walk` objects read via `readRDS()` bypass `.opal_check_present_names()` in multiple functions — and `opal_check()` overwrites their valid fit check with a failure while mutating names in memory
- **Location:** R/opal-names-v7.R:45-51, R/opal-object.R:219-279, R/opal-lifecycle.R:47-116, R/opal-lifecycle.R:1010-1126, R/opal-phases.R:450-460, R/opal-compare.R:275-287, R/opal-compare.R:406-443, R/opal-data-weights.R:75-81
- **Status:** **verified** (reproduced in R 4.6.2 on real `e17dec35` fits)
- **Failing inputs and what happens:**
  Because `.opal_check_present_names()` is called only in `.opal_check_engine_inputs()`, `.opal_names_context_v7()`, and `.opal_init_elements()`, an object `raw <- readRDS("fit_before.rds")$object` saved on `e17dec35` fails to stop (or stops with the wrong error/corrupts state) across several supported `v7` entry points, violating Intended #2:
  1. **`opal_check(raw)`** (`stop_on_failure = FALSE` by default): `tryCatch()` at R/opal-lifecycle.R:1021-1114 catches `opal_engine_inputs_changed`, **replaces the passing `validation$fit` record with `passes = FALSE`** (`error = "This object was made with an earlier version..."`), and then `.opal_obj_seal(x)` calls `.opal_obj_migrate(x)`, which renames `x` to `rdev_est` in memory and warns `"The fit check failed; results are retained..."`, returning a migrated object whose valid check was destroyed.
  2. **`opal_update(raw, ...)`**:
     - `opal_update(raw, control = list(iter.max = 100))` (or `metadata =`, `phases =`) succeeds without error and silently migrates `raw` in memory via `.opal_obj_seal()` -> `.opal_obj_migrate()`.
     - `opal_update(raw, makeadfun_args = list(ridge.correct = FALSE))` succeeds, clears `build`/`fit`, **skips** migration in `.opal_obj_migrate()` because mutating `makeadfun_args` first makes `.opal_obj_identity_matches(x)` `FALSE` at R/opal-object.R:81, and seals a brand-new valid `identity` over `parameters` that still hold `"rdev_y"`.
  3. **`opal_phases(raw, ...)`**: `opal_phases(raw, rdev_est = 2)` errors with `"Unknown parameters: rdev_est."` (no `opal_read()` remedy), whereas `opal_phases(raw, rdev_y = 2)` **succeeds** and returns `list(rdev_y = ...)`.
  4. **`opal_phase_records(raw)` and `opal_compare(a = fit, b = raw, what = "phases")`**: `opal_compare()` returns early for `what = "phases"` at R/opal-compare.R:286 before line 296's `.opal_check_engine_inputs()`; both succeed and emit `"rdev_y"` in `free`, `par`, and `active`.
  5. **`summary(raw)` / `print(raw)`**: succeed, print `rdev_y` in `phases`, and degrade `at_bounds_labelled` from `"recruitment_deviation[2003] 0.5 (rdev_est[3])"` to bare `"rdev_y[3]"` because `.opal_sel_label_bounds()` (R/opal-estimates.R:881-883) catches and muffles `opal_engine_inputs_changed`.
  6. **`opal_data_weights(raw_rnd)`** on a random-effect fit from `readRDS()` aborts at R/opal-data-weights.R:75-81 with `opal_weights_fit` (`"fits with random effects (rdev_y) are not supported yet"`) instead of `opal_engine_inputs_changed`; similarly `.opal_check_estimates_any()` (R/opal-lifecycle.R:346-356) aborts with `fit_nothing_estimated` before `opal_build()` if no fixed effects are estimated; `opal_derived(raw, name)` and `validate_opal_obj(raw)` also succeed without stopping.
- **Suggested fix:** Move `.opal_check_present_names(x)` into `validate_opal_obj()` (R/opal-object.R:263), immediately **after** the `.opal_obj_identity_matches(x)` check (so hand-modified objects still report `"Model state was modified directly"`), and in `opal_read()` (R/opal-io.R:286-288) run `.opal_obj_migrate(x, payloads = TRUE)` before `validate_opal_obj(x, results = TRUE)` (matching `opal_save()` at R/opal-io.R:135-136; `.opal_obj_migrate()` already checks `.opal_is_v7(x)` and `.opal_obj_identity_matches(x)`). Also call `validate_opal_obj(fit)` before line 75 in `opal_data_weights()`. The separate `.opal_check_present_names()` calls in R/opal-names-v7.R:15 and R/opal-object-v7.R:300 can then be removed.

---

## Should-Fix

### S1. `.opal_obj_migrate()` applies `.opal_with_present_names()` to user metadata and non-parameter tables, corrupting user strings and breaking rebuilds if a user identifier is `"rdev_y"`
- **Location:** R/opal-object.R:84-86, R/opal-names-v7.R:55-70
- **Status:** **verified** (both cases reproduced in R 4.6.2)
- **Failing inputs and what happens:**
  `.opal_obj_migrate()` runs `.opal_with_present_names()` over `k <- setdiff(names(x), c("mcmc", "mcmc_history", "validation", "derived"))`, which includes `provenance`, `configuration`, `control`, `makeadfun_args`, and every table of `engine_inputs`:
  1. A pre-branch object saved with `opal_obj(..., metadata = list(par = "rdev_y", tag = "rdev_y[1]"))` and read via `opal_read()` has `provenance$metadata` silently mutated to `list(par = "rdev_est", tag = "rdev_est[1]")`.
  2. A pre-branch object whose `cfg` had a fleet/version named `"rdev_y"` keeps `"rdev_y"` inside `x$config` (skipped via `inherits(x, "opal_config")`), while `x$engine_inputs` (`removals$fleet`, `versions$name`, etc.) and `x$configuration$setup$fleets` are rewritten to `"rdev_est"`. Calling `opal_read(file, rebuild = TRUE)` then aborts with `opal_engine_inputs_changed` (`"this version makes other inputs of its configuration"`) because recomputing from `x$config` yields `"rdev_y"` while `x$engine_inputs` now holds `"rdev_est"`.
- **Suggested fix:** Restrict migration to the fields where engine parameter names actually live:
  ```r
  k <- c("parameters", "map", "random", "bounds", "phases", "build", "fit")
  x[k] <- present(unclass(x)[k])
  x$engine_inputs[c("priors", "version_values")] <-
    present(x$engine_inputs[c("priors", "version_values")])
  ```
  leaving `provenance`, `configuration`, `control`, `makeadfun_args`, and non-parameter columns of `engine_inputs` untouched.

### S2. `opal_from_legacy(random = )` appends the false sentence ``On the engine of opal 0.2.0 `NA` is `NA`.`` when `random` contains `NA_character_`
- **Location:** R/opal-legacy.R:130-138
- **Status:** **verified** (reproduced in R 4.6.2)
- **Failing input and what happens:**
  ```r
  opal_from_legacy(src$data, list(first_year = 1, dt = 1), src$parameters, src$map,
                   random = c("rdev_est", NA_character_))
  ```
  `is.character(random)` is `TRUE`, `unknown` is `c("rdev_est", NA)`, `former` is `c("rdev_y", NA)`, and `k <- former != unknown` evaluates to `c(TRUE, NA)`. Indexing `unknown[k]` and `former[k]` with `NA` yields `NA_character_`, producing:
  > ``opal_from_legacy(): unknown parameter(s) in `random`: rdev_est and NA. On the engine of opal 0.2.0 `rdev_est` is `rdev_y`. On the engine of opal 0.2.0 `NA` is `NA`.``
- **Suggested fix:** Guard against `NA` (`k <- !is.na(unknown) & former != unknown`, or share `.opal_former_name_text()` with `present %in% known`; also reject `anyNA(random)` with `"opal_from_legacy(): `random` must be parameter names."`).

### S3. `opal_from_legacy()` silently ignores `rdev_est` (and any unknown name) in `map` and `phases` when set up on `engine = "event_walk"`
- **Location:** R/opal-legacy.R:127-143, R/opal-legacy.R:646-678
- **Status:** **verified** (reproduced in R 4.6.2)
- **Failing inputs and what happens:**
  `opal_from_legacy()` checks `names(parameters)` and `random` against `.opal_legacy_parameter_order`, but does not check `names(map)` or parameter names in `phases`, and `.opal_legacy_parameters()` iterates only over `names(parameters)`:
  1. `cfg <- opal_from_legacy(data, list(first_year = 1, dt = 1), parameters, map = list(rdev_est = factor(rep(NA, n))))` followed by `opal_setup(cfg, engine = "event_walk")`: `map$rdev_est` is silently lost and every recruitment deviation is estimated instead of fixed.
  2. `cfg <- opal_from_legacy(data, list(first_year = 1, dt = 1), parameters, map, phases = list(rdev_est = rep(2L, n)))` (or explicit phase sets naming `rdev_est`) followed by `opal_setup(cfg, engine = "event_walk")`: `phases$rdev_est` is silently lost (`engine_inputs$phases` is `NULL`, so `rdev_est` is estimated in phase 1).
  (Even on `engine = "0.2.0"`, once any parameter edit triggers table recomputation in `.opal_adapter()`, those `map`/`phases` entries disappear silently too.)
- **Suggested fix:** Validate `names(map)` and supplied parameter names in `phases` against `.opal_legacy_parameter_order` in `opal_from_legacy()` with the same `rdev_est -> rdev_y` hint as `random` (and add the `rdev_est -> rdev_y` hint to the `names(parameters)` check at R/opal-legacy.R:139-143 for consistency).

### S4. Stored-fit tests in `test-rdev-est.R` still pass when `engine_inputs` and `phases` migration are completely omitted, and never exercise `.opal_check_engine_inputs()`'s signature-mismatch path
- **Location:** tests/testthat/helper-names-v7.R:98-116, tests/testthat/test-rdev-est.R:92-170
- **Status:** **verified** (reproduced in R 4.6.2)
- **Failing input and what happens:**
  1. In `test-rdev-est.R`, `rdev_config()` has neither a prior on `recruitment_deviation` (`engine_inputs$priors$parameter`) nor `phases` (`x$phases` and `x$fit$diagnostics$optimisation$phases`), and `names_former(fit)` leaves `stored$model$signature` equal to `.opal_engine_signature()`.
  2. Replacing `k` in `.opal_obj_migrate()` (R/opal-object.R:84) with `c("parameters", "map", "random", "bounds", "build", "fit")` — omitting `"engine_inputs"` and `"phases"` — **still passes all 111 assertions in `test-rdev-est.R`**. Yet on a real model with a prior on `recruitment_deviation`, leaving `"rdev_y"` in `engine_inputs$priors$parameter` causes `.opal_prior_term()` (R/engine-objective.R:153) to look up `parameters[["rdev_y"]]` (`NULL`), silently evaluating that prior term to `0` (or failing `.opal_check_engine_inputs()`).
  3. Because `stored$model$signature` matches `.opal_engine_signature()`, `opal_read(file, rebuild = TRUE)` in `test-rdev-est.R:143` returns early at R/opal-object-v7.R:301, never running lines 302-316 (`.opal_same_values()` against recomputed inputs), which **every real pre-branch saved object** hits because this branch changed `.opal_engine_signature()`.
- **Suggested fix:** In `names_former(x)`, set `x$model$signature <- "00000000000000000000000000000000"` before recomputing `x$identity`, and include both a prior on `recruitment_deviation` (`priors()`) and a 2-phase plan (`opal_phases(..., rdev_est = 2)`) in the stored-fit round-trip test.

---

## Nit

### N1. `opal_read(file, rebuild = TRUE)` on a real pre-branch fit emits the same checksum warning three times
- **Location:** R/opal-io.R:289, R/opal-object.R:1326, R/opal-object.R:579
- **Status:** **verified** (reproduced in R 4.6.2)
- **Failing input and what happens:** Calling `opal_read("fit_before.rds", rebuild = TRUE)` on a real `e17dec35` fit runs `.opal_obj_compatible(x)` in `opal_read()`, again in `opal_rtmb()`, and a third time in `.opal_obj_make_runtime()`, signalling `"The model implementation checksum differs from the saved object."` three times in one call (hidden in `test-rdev-est.R` by `s301_quiet()` and same-signature `names_former()`).
- **Suggested fix:** Deduplicate `.opal_obj_compatible(x)` across `opal_read(rebuild = TRUE)` -> `opal_rtmb()` -> `.opal_obj_make_runtime()`.

### N2. Simplifications in `R/` (~25 net lines removable)
- **Location:** R/opal-names-v7.R:31-77, R/opal-legacy.R:130-138, R/objective-terms.R:220-221, R/opal-object-v7.R:300
- **Status:** **verified** (by inspection)
- **Details and suggested fix:**
  1. Parameterize `.opal_former_name_text(unknown, known = .opal_legacy_parameter_order, engine = "event_walk")` so both `opal_phases()` / `.opal_phase_sets()` (`"On the new engine ..."`) and `opal_from_legacy()` (`"On the engine of opal 0.2.0 ..."`) share one 5-line helper instead of duplicating formatting in R/opal-legacy.R:131-137.
  2. `.opal_vector_name()` (R/opal-names-v7.R:31-40) can be 4 lines:
     ```r
     .opal_vector_name <- function(name, engine = "event_walk") {
       map <- if (engine == "0.2.0") .opal_former_names else
         stats::setNames(names(.opal_former_names), .opal_former_names)
       replace(name, name %in% names(map), map[name[name %in% names(map)]])
     }
     ```
  3. `.opal_random_parameters()` (R/objective-terms.R:220-221) translates both arguments to `"event_walk"`; `match(.opal_vector_name(fit$random, "0.2.0"), .opal_parameter_spec$engine)` translates once.
  4. Centralizing `.opal_check_present_names()` in `validate_opal_obj()` (per B1) drops the scattered calls in `R/opal-names-v7.R` and `R/opal-object-v7.R`.

### N3. Minor stale comments and cross-referenced help text
- **Location:** R/opal-object-v7.R:18, R/opal-legacy.R:2178, R/opal-object.R:420 (man/opal_obj.Rd:111), R/opal-fit.R:585 (man/opal_fit.Rd:209)
- **Status:** **verified** (by inspection)
- **Details and suggested fix:**
  - Comments at `R/opal-object-v7.R:18` (`"The values have 0.2.0's names..."`) and `R/opal-legacy.R:2178` (`"the same names, other places and scales"`) predate `rdev_est` ("mostly 0.2.0's names").
  - `man/opal_phases.Rd` was updated to note `rdev_est` on `event_walk` and directs users to `opal_obj()` (for explicit phases) and `opal_fit()` (for random-effect hyperparameters), where `man/opal_obj.Rd:111` (`list(rdev_y = 2)`) and `man/opal_fit.Rd:209` (`log_sigma_r for rdev_y`) still mention only `rdev_y`.

---

## Design Questions

1. **Should `opal_attach_fit(x, opt, diagnostics = )` also translate `rdev_y` in a supplied `diagnostics$optimisation`?**
   R/opal-fit.R:802 translates `names(opt$par)` when attaching a stored optimum to a fresh `event_walk` object, but if a caller also passes `diagnostics = stored_diagnostics` (e.g. saved separately from an `opal_obj`), `diagnostics$optimisation` (`gradient`, `kkt_masked`, `passes[[i]]$par`, `phases[[k]]$free`) keeps `rdev_y` and will never be migrated on save because `x$parameters` already has `rdev_est`.
2. **Should `init_from(cfg, par_list)` give a targeted hint when `par_list` comes from `opal_rtmb(x)$env$parList()` on `event_walk`?**
   `fit$fit$parameters` carries `attr(..., "engine") = "event_walk"` and gets a dedicated message advising `init_from(cfg, fit)` (R/opal-legacy.R:2179-2182), whereas RTMB strips that attribute on `opal_rtmb(x)$env$parList()`, which then errors with `"init_from(): unknown parameter(s) rdev_est."` at R/opal-legacy.R:2208-2211.

---

## Checked and Found Clean

- **Test suite (`R 4.6.2`):** `devtools::test(filter = "rdev-est|names-v7|compare-v7|object-v7|opal-legacy")` passed (`2206 PASS, 0 FAIL, 0 WARN, 1 SKIP`).
- **Bit-for-bit numerical and message equivalence (Intended #1):** Verified against `e17dec35` on both `"0.2.0"` and `"event_walk"` (Opakapaka and `s301` fixed-effect, random-effect, and phased models): `opal_setup()` conditions, `opt$objective`, `unname(opt$par)`, `opal_report()`, and `opal_estimates()` numeric columns are `identical()` to the last bit.
- **Real pre-branch saved fits via `opal_read()` (Intended #2):** Verified on real `e17dec35` `.rds` files (unfitted built object, penalised phased fit with prior on `recruitment_deviation`, supplied `start`, and parameter at bound, and Laplace random-effect fit): `opal_read(file, rebuild = TRUE)` renames `rdev_y` -> `rdev_est` across `parameters`, `map`, `random`, `bounds`, `phases`, `build$active_names`, `engine_inputs$priors`, `fit` (`opt$par`, `parameters`, `last_par_best`, `estimability`, `diagnostics$optimisation`), and `validation$fit` (`kkt_masked`, `at_bounds$parameter`), keeps `.opal_validation_current(back, "fit") == TRUE`, reproduces `opal_report()`, `opal_estimates()`, `opal_compare(..., parameters = TRUE)`, and `init_from()` identically, and a second `opal_save()` -> `opal_read()` is `identical()` to the first read. Hand-modified `e17dec35` payloads are still rejected by both `opal_read()` and `opal_save()`.
- **Phases, stored `opt`, and `start` on both engines (Intended #3):** `opal_phases()` and `opal_update(phases = )` (both cumulative and explicit forms) reject `rdev_y` on `event_walk` with `"On the new engine `rdev_y` is `rdev_est`."` and say nothing about the new engine for other names or on `0.2.0`. `opal_attach_fit()` and `opal_fit(start = )` (both bare vector and single-element named list forms) translate `rdev_y` -> `rdev_est` on `event_walk` runtimes only (`opal_fit(data, obj, opt)` and `0.2.0` objects do not accept `rdev_est`).
- **Configuration labels and downstream readers (Intended #5):** Labels (`recruitment_deviation[2003]`, `at_bounds$label`, `opal_estimates()$label`, `opal_compare()$largest_diff_label`), `get_bounds()`, `.opal_setup_message_bias_adjustment()`, `.opal_setup_message_random_bounds()`, `.opal_bias_below_one()`, `.opal_random_parameters()`, `.opal_term_data_v7()`, `opal_rtmb()$simulate()` (including `simref` variable lookup for `rdev_est` in `.opal_engine_terms()`), and `.opal_gate()` for not-yet-ported functions (`opal_bias_adjust`, `opal_tune_sigma_r`, `opal_mcmc`, `opal_profile`, `opal_jitter`, `opal_multistart`) all behave cleanly.
