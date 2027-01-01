# Independent Code Review: `tmp-303-outputs` (`a04317d4...d2559143`, Issue #303)

**Environment:** R 4.6.2 (`--no-init-file`). Target test suite (`outputs-v7|object-v7|values-v7|spec-301-object|outputs-by-name`): **1,053 passed, 0 failed, 0 warnings, 2 skipped**. Every finding below was reproduced and verified in R 4.6.2.

---

## Blocking

### B1. Colliding `.opal_output_name()` labels overwrite `ADREPORT()` vectors and shift standard errors onto the wrong rows and quantities

- **Where:** R/engine-outputs.R:15-23, R/engine-outputs.R:49-67, R/opal-outputs.R:229-244
- **Status:** Verified
- **Failing input and what happens:**
  `.opal_adreport_outputs()` registers each reported row via `eval(call("ADREPORT", as.name(row$name)), value)`. In `RTMB`, calling `ADREPORT()` twice with the same symbol name **overwrites** the earlier entry rather than appending, so `RTMB::sdreport(...)$sd` returns fewer elements than `nrow(table)`. `.opal_output_se()` does not check `length(se) == nrow(table)` before passing `se` to `.opal_output_valid_se(se, table$value)`, where vector recycling misaligns standard errors across rows and quantities:
  1. **Under default R options (delimiter collision):** Define two valid index series `"idx"` (5 observations in `"1000s"`) and `"idx, by partition"` (3 observations in `"t"`), and request `outputs` with:
     - `vulnerable_biomass`, `target = "idx"`, `by_partition = TRUE`
     - `vulnerable_biomass`, `target = "idx, by partition"`, `by_partition = FALSE`
     - `static_depletion`, `by_partition = FALSE` (6 steps)
     Both `vulnerable_biomass` rows get `.opal_output_name() == "vulnerable_biomass, idx, by partition"`. `sdreport()$sd` has length `3 + 6 = 9` instead of `5 + 3 + 6 = 14`. In `opal_derived(fit, "outputs")`, rows 1–3 of `"idx"` (`value` 70–95 in `"1000s"`) receive the `"t"`-scale SEs of `"idx, by partition"` (`126.5`–`130.0`), rows 5–8 receive `static_depletion` SEs (`0.029`–`0.152`), and `static_depletion` at step 1 (`value = 1`, which no parameter moves and must have `se = NA`) receives step 6's finite SE (`0.151`).
  2. **Precision / R-option dependence in `format()`:** `.opal_output_name()` formats `age_lower` and `age_upper` with bare `format()`, which uses ~7 digits by default and depends on session `options(digits = , scipen = , OutDec = )` (also contrary to `ENGINE-SPEC R4`). Two distinct `numbers` rows such as `(age_lower = 1, age_upper = 2.00000001)` and `(age_lower = 1, age_upper = 2.00000002)` under default options—or `(1, 10)` and `(1, 10.25)` on a quarterly model under `options(digits = 2)`—produce identical names `"numbers, ages 1 to 2"` / `"numbers, ages 1 to 10"`, dropping the first vector and shifting every subsequent SE.
- **Suggested fix:**
  1. Format ages in `.opal_output_name()` independently of global R options (e.g., `sprintf("%.15g", ...)`), and run `make.unique()` over the names in `.opal_engine_outputs()` so distinct rows never share an `ADREPORT` symbol while non-colliding names stay unchanged (`ENGINE-SPEC R45`).
  2. In `.opal_output_se()`, check `length(se) == nrow(table)` before calling `.opal_output_valid_se()` (treating any length mismatch as an `sdreport()` failure rather than recycling).

---

### B2. `.opal_hessian_target()` omits data, weights, priors, fixed inputs, `makeadfun_args`, and `last_par_best`

- **Where:** R/opal-outputs.R:110-117, R/opal-estimates.R:607, dev/ENGINE-SPEC.md:1723-1725
- **Status:** Verified
- **Failing input and what happens:**
  `.opal_hessian_target(x)` hashes only `engine`, `estimates` (`x$fit$opt$par`), `parameters` (`x$fit$parameters`), `map`, `random`, and `bounds`. On `v7` objects, observations (`index_obs`, `comp_obs`, `removals$catch`, `sd_log`), likelihood and prior weights (`cfg$likelihood$lambda`, `cfg$parameters$prior_lambda`), priors, biological constants (`M`, `maturity`, `lw_a`, `lw_b`), and `bias_adjustment` live in `x[["engine_inputs"]]` / `x[["config"]]`, not in `x$fit$parameters`:
  1. **Wrong SEs at a valid optimum (weights):** Fit `cfg1 <- outputs_config()` (`fit1`) and `cfg2 <- cfg1` with `cfg2$likelihood$lambda <- cfg1$likelihood$lambda * 4` (`fit2`). Both share the identical MLE `opt$par`, `fit$parameters`, `map`, `random`, and `bounds`, while `fit2`'s true Hessian is `4 * fit1$fit$hessian$hessian` (true SEs are half `fit1`'s). Setting `fit2$fit$hessian <- fit1$fit$hessian`, `.opal_hessian_current(fit2)` returns `TRUE`, and `opal_update(fit2, outputs = outputs_table(cfg2))`, `.opal_fixed_covariance(fit2, "f")`, and `.opal_estimates_sdreport(fit2)` all return standard errors that are **2× too large** (`got$se / true$se == 2` across all rows).
  2. **Spurious finite SEs far from the optimum (data):** Take `cfg3 <- cfg1` with `cfg3$data$indices$sd_log <- cfg1$data$indices$sd_log / 2` and attach `fit1$fit$opt$par` with `check = FALSE`. At that point `max|gradient| = 6.78` on `cfg3` (not at its optimum, so true SEs are `NA`). Copying `fit3$fit$hessian <- fit1$fit$hessian` makes `.opal_hessian_current(fit3)` return `TRUE`, so `fit1`'s `valid = TRUE` mark is accepted and `opal_update(fit3, outputs = ...)` returns finite SEs with no `outputs_no_se` message.
  3. `x$fit$last_par_best` (random-effect modes) and `x$makeadfun_args` are likewise excluded.
- **Suggested fix:**
  Key `.opal_hessian_target(x)` on `.opal_engine_signature()` together with `.opal_obj_identity(x)` (which recomputes `target`—covering `engine_inputs` and `config` via `.opal_obj_hash_kept()` while excluding `outputs`, `phases`, and `legacy`, plus `data` on `v6`, `parameters`, `map`, `random`, `makeadfun_args`, and `bounds`—and `fit`, covering `opt`, `parameters`, and `last_par_best`), and update `R62` in dev/ENGINE-SPEC.md:1723-1725 to match:
  ```r
  .opal_hessian_target <- function(x) {
    .opal_obj_hash(.opal_one_form(list(
      engine = .opal_engine_signature(), identity = .opal_obj_identity(x))))
  }
  ```

---

## Should-Fix

### S1. Standard errors are not withheld when `opal_check()` ended in an error, and all-`NaN` `sdreport()$sd` gives no `outputs_no_se` message

- **Where:** R/opal-lifecycle.R:1096, R/opal-outputs.R:165-174, R/opal-outputs.R:213-239
- **Status:** Verified
- **Failing input and what happens:**
  Under `#388` (R/opal-estimates.R:128-130, 244-248, 276-282), standard errors are withheld with a message when (1) the fit's current `opal_check()` ended in an error (`!is.null(.opal_estimates_check_error(fit))`), or (2) `RTMB::sdreport()` yields no finite standard error:
  1. In `opal_check()`, `if (.opal_is_v7(x)) x$fit$hessian <- .opal_hessian_record(...)` runs at line 1096 *inside* `tryCatch({...}, error = ...)`. When a later step in `opal_check()` errors (reproduced by mocking `.opal_model_diagnosis` to `stop("diagnosis crashed")` on `outputs_fit()`), `x$validation$fit$error` is `"diagnosis crashed"`, yet `x$fit$hessian$valid` remains `TRUE`, and `opal_update(x, outputs = outputs_table())` and `.opal_fixed_covariance(x, ...)` return finite SEs and covariance with no message (whereas `opal_estimates()` on the same condition withholds all SEs with `estimates_no_se`).
  2. In `.opal_output_se()`, `RTMB::sdreport()` is wrapped in `suppressWarnings(...)`. When `sdreport()` returns `sd = rep(NaN, nrow(table))` without throwing an R error (e.g. a failed `sqrt(diag.cov)` inside `TMB::sdreport`), `.opal_output_valid_se()` converts every entry to `NA_real_` **silently** (0 messages emitted), whereas Intended #4 and `CONFIG-SPEC §9.4` (`outputs_no_se`) require a message explaining why standard errors are missing. (Note: `se == 0` for unmoved quantities satisfies `is.finite(0) == TRUE`, so `!any(is.finite(se))` cleanly separates `NaN` failures from zero-derivative outputs.)
- **Suggested fix:**
  Assign `x$fit$hessian` only when `opal_check()`'s `tryCatch` succeeds (or include `is.null(.opal_estimates_check_error(x))` in `.opal_output_se()` and `.opal_fixed_covariance()`), and in `.opal_output_se()` emit `say("RTMB::sdreport() gave no finite standard error", "Check the fit with opal_check().")` when `any(is.finite(table$value)) && !any(is.finite(se))`.

---

### S2. `by_partition = FALSE` and `by_partition = TRUE` together on an unsplit model (or a partition named `"all"`) produce duplicate rows in `opal_derived(fit, "outputs")`

- **Where:** R/opal-structure.R:719-720, R/opal-outputs.R:260-278, R/opal-structure.R:749-790
- **Status:** Verified
- **Failing input and what happens:**
  Adding `by_partition` to the key of `cfg$outputs` allows requesting both total (`by_partition = FALSE`) and per-partition (`by_partition = TRUE`) rows in one table. On every model `opal_setup()` accepts today, the single default partition in `cfg$partitions` is named `"all"` (`sex = NA, area = NA, morph = NA`). Running `opal_update(fit, outputs = rbind(fit$config$outputs[1, ], transform(fit$config$outputs[1, ], by_partition = TRUE)))` produces 12 rows where rows 1–6 and rows 7–12 are **identical across all 14 columns** (`partition = "all"`, no `by_partition` column), breaking `ENGINE-SPEC R61` (*"`partition`: name of the partition, which with the table's other keys names a row"*) and computing the same `ADREPORT` derivatives twice. The same collision will occur in multi-partition models (stage 11) if one of `cfg$partitions$partition` is named `"all"`, which `.opal_check_partitions()` currently permits.
- **Suggested fix:**
  Reject `by_partition = TRUE` (or having both `TRUE` and `FALSE` for the same row) when the model has one partition named `"all"` (e.g. in `.opal_stage_check_partitions` or `.opal_setup_check_outputs`), and forbid `"all"` as a row name in `cfg$partitions` when `nrow(partitions) > 1L` in `.opal_check_partitions()`.

---

### S3. `opal_derived(x, "outputs")` never checks `record$settings$outputs_id`

- **Where:** R/opal-posterior.R:16-25, R/opal-outputs.R:206-207
- **Status:** Verified
- **Failing input and what happens:**
  `.opal_store_outputs()` records `list(outputs_id = .opal_outputs_id(x[["config"]]))` in `record$settings` because `x$identity` excludes `cfg$outputs` (`ENGINE-SPEC R5`), but `opal_derived()` never reads `record$settings$outputs_id`. For `x1 <- opal_update(fit, outputs = outputs_table())` (`47` rows) and `x2 <- opal_update(fit, outputs = transform(outputs_table(), adreport = FALSE))` (`0` rows), `x1$identity` and `x2$identity` are identical; setting `x2$derived$outputs <- x1$derived$outputs` passes `opal_derived(x2, "outputs")` without error and returns all 47 rows despite `x2$config$outputs` having `adreport = FALSE`.
- **Suggested fix:**
  In `opal_derived()`, when `identical(name, "outputs") && .opal_is_v7(x)`, include `!identical(record$settings$outputs_id, .opal_outputs_id(x[["config"]]))` in the staleness check at line 20.

---

### S4. `opal_update(fit, outputs = )` emits a false error on stage-3 `fishing_mortality_*` rows with ages/targets, and crashes on `data.table` inputs after `sdreport()`

- **Where:** R/opal-outputs.R:57-75, R/opal-setup.R:98-100
- **Status:** Verified
- **Failing input and what happens:**
  1. **False message on reserved `fishing_mortality_*` rows:** In `opal_setup()`, `.opal_stage_check_new_outputs` runs in phase `"engine"` and `.opal_setup_check_outputs` runs in phase `"inputs"` (skipped if `"engine"` fails). In `.opal_config_with_outputs()`, both run in one phase `"outputs"`. Giving `opal_update(fit, outputs = ...)` a valid stage-3 row (`quantity = "fishing_mortality_average", age_lower = 2, age_upper = 3`, per `CONFIG-SPEC §5.11`) reports two errors, the second of which is false: `` `outputs` row (fishing_mortality_average, NA, 2, 3) has ages, which only "numbers" takes; set `age_lower` and `age_upper` to NA. `` (Likewise for a fleet `target` on `fishing_mortality_*`.)
  2. **`data.table` non-portable pointer:** `CONFIG-SPEC §1` specifies *"Tables are `data.frame`s (a `data.table` or tibble is accepted and stored as a `data.frame`)."* `.opal_config_with_outputs()` (and `opal_setup(engine = "event_walk")`) only strips `spec_tbl_df` via `.opal_drop_readr()`, leaving tibbles as `tbl_df` and leaving `data.table`'s `.internal.selfref` external pointer attached. Calling `opal_update(fit, outputs = data.table::as.data.table(outputs_table()))` passes validation, runs `opal_rtmb()` and `RTMB::sdreport()` in full, and then fails at R/opal-lifecycle.R:167 with ``Error: `opal_obj` contains non-portable state.``
- **Suggested fix:**
  1. Split `.opal_stage_check_new_outputs` and `.opal_setup_check_outputs` into two phases in `.opal_config_with_outputs()` (matching `opal_setup()`), or skip `startsWith(row$quantity, "fishing_mortality")` in `.opal_setup_check_outputs()`.
  2. Convert data-frame subclasses (`data.table`, `tbl_df`) to plain `data.frame`s (e.g. in `.opal_drop_readr()` or `.opal_plain_tables()` after checking column structure), matching `CONFIG-SPEC §1`.

---

### S5. False unit description for `vulnerable_biomass` in `?opal_update`, and missing `"t"` unit on `spawning_biomass` under `preset = "legacy"`

- **Where:** R/opal-lifecycle.R:55-57, man/opal_update.Rd:88-90, R/opal-outputs.R:304-314, R/opal-names.R:62
- **Status:** Verified
- **Failing input and what happens:**
  1. **`?opal_update` help text:** R/opal-lifecycle.R:55-57 documents `"vulnerable_biomass"` as *"what the index named in `target` sees at the time of each of its observations, **in the unit of the index**"*. With indices recorded in `units = "lb"` and `units = "n"` under default model settings (`mass_units = "kg"`, `count_units = "1000s"`), `.opal_output_value()` and `.opal_output_unit()` return values and units in **`"t"`** and **`"1000s"`** (the model's biomass and count units, matching `CONFIG-SPEC §5.11` *"in weight or numbers as the index"*), not `"lb"` or `"n"`.
  2. **`preset = "legacy"` spawning biomass unit:** `.opal_output_unit()` calls `.opal_spawning_is_biomass(cfg)` (R/opal-names.R:62), which checks `all(fecundity$origin %in% "default")`. Under `opal_config(dat, biology = biology(fecundity = NULL), preset = "legacy")` (and `opal_from_legacy()` when `data$fecundity` is absent), `opal_config()` rewrites `"default"` origins to `"preset"` (`CONFIG-SPEC §5.3`). Even though `biology()` derived `fecundity` from `length_weight` as mature biomass, `.opal_spawning_is_biomass()` returns `FALSE` and `.opal_output_unit()` reports `NA_character_` instead of `"t"`.
- **Suggested fix:**
  1. Update R/opal-lifecycle.R:55-57 and man/opal_update.Rd:88-90 to state *"in the model's biomass or count unit, as the index is in weight or numbers"*.
  2. For `v7` outputs (leaving `0.2.0` untouched), accept `fecundity$origin %in% c("default", "preset")` when `is.null(cfg$legacy$fecundity)` alongside the existing numerical equality check against weight.

---

## Nit

### N1. Non-spawning partitions (e.g. males in a female-SSB model) get `NaN` rather than `NA_real_` for depletion `value`

- **Where:** R/engine-outputs.R:80-81, R/opal-outputs.R:275
- **Status:** Verified
- **Failing input and what happens:**
  In `parts_config()` with `values$a50[3:4] <- 0` (zero spawning potential for male partitions), `by_partition = TRUE` on `static_depletion` and `dynamic_depletion` divides `0 / 0`, producing `NaN` in `table$value` while `table$se` is `NA_real_`. (`RTMB::sdreport()` handles constant `0 / 0` cleanly without affecting female or non-depletion SEs.)
- **Suggested fix:**
  In `.opal_output_table()` (plain R numeric pass, off the AD tape), normalize `NaN` in `value` to `NA_real_`.

---

### N2. Simplifications and minor edge cases without changing results

- **Where:** R/engine-walk.R:231-243, 330-336, R/opal-outputs.R:20-24, R/opal-outputs.R:57-75, R/opal-outputs.R:246-255, R/opal-outputs.R:279-286, R/opal-outputs.R:298-301
- **Status:** Verified
- **Concrete cases and suggested simplifications:**
  1. **Duplicate `numbers` list in `.opal_walk()` (R/engine-walk.R:231-243, 330-336):** Because `keep_outputs` is `TRUE` whenever `keep_history` is `TRUE`, `.opal_walk()` appends `list(N)` to both `kept$numbers` and `records$numbers` at every step of every numeric pass. Passing `records$numbers` into `.opal_walk_history()` drops `kept$numbers` altogether.
  2. **0.92 s full-config re-validation in `.opal_config_with_outputs()` (R/opal-outputs.R:57-75):** `validate_opal_obj()` has already verified `x`'s configuration hash, yet `.opal_config_with_outputs()` re-runs `.opal_setup_check_format` (re-validating all of `cfg$data` via `opal_data()`) and `.opal_setup_check_structure` (re-resolving `.opal_version_lookup()` across every quantity/step/partition), adding **0.92 s** per `opal_update(fit, outputs = ...)` on `io_yft`. Validating only `cfg$outputs` takes < 1 ms with the same error behaviour.
  3. **Empty-table self-recursion (R/opal-outputs.R:279-286):** When `nrow(asked) == 0`, fabricating a dummy `spawning_biomass` `cfg$outputs`, computing all steps, and subsetting `[0L, ]` can be replaced by returning the 0-row `.opal_data_frame(...)` schema directly.
  4. **`.opal_inform_many_outputs()` (R/opal-outputs.R:248):** `extra <- !(table$quantity %in% default) | table$partition != "all"` treats `by_partition = TRUE` rows as default rows when the sole partition is named `"all"`. Counting from `asked <- cfg$outputs[cfg$outputs$adreport, , drop = FALSE]` (`!(asked$quantity %in% default) | asked$by_partition`) is exact.
  5. **`.opal_output_times()` (R/opal-outputs.R:299) & plural grammar (R/opal-outputs.R:21):** `new_year <- last$step_in_year == max(steps$step_in_year)` evaluates to `TRUE` instead of `FALSE` on a sub-year slice (`steps[1:2, ]` with `dt = 0.25` labels `2001.5` as `year = 2002`); `last$step_in_year == round(1 / last$dt)` is always right. In `.opal_stage_check_new_outputs()`, `"of the fleet %s"` prints `"of the fleet 'f1' and 'f2'"` when two fleets are given.

---

### N3. Test gaps in `test-outputs-v7-fits.R`

- **Where:** tests/testthat/test-outputs-v7-fits.R:67-80, tests/testthat/test-outputs-v7-fits.R:180-196, tests/testthat/test-outputs-v7-fits.R:234-235, tests/testthat/test-outputs-v7-fits.R:269
- **Status:** Verified
- **What happens and suggested fix:**
  - Line 69 sets a mock `fit$mcmc <- structure(list(target_id = ...), class = "opal_mcmc")` without `payload_id`/`samples`, so calling `opal_derived(x, "outputs")` or `opal_save(x, ...)` on `x` in that test would fail `validate_opal_obj(x, results = TRUE)`. Use a valid portable MCMC payload and assert `opal_derived(x, "outputs")` succeeds.
  - Lines 180–196 omit `data`, `weights`, `priors`, `constants` (`M`), `makeadfun_args`, and `last_par_best` from `changes` (which let `B2` pass).
  - Line 235 checks the regex `opal_fit\(x, n_passes = 5\)` without executing that advice on `random` (unlike fixed effects at line 221), and line 269 overrides `env$opal_fit <- function(x) opal_fit(x, newton_steps = 5)` rather than running the copied advice verbatim with a ~`1e-4` tolerance and checking `any(is.finite(...$se))`.

---

## Design Questions (Never Blocking)

1. **Settlement delays, sub-step spawning, and multiple spawning pools (`DESIGN.md §5.2, §5.4, §7`; `ENGINE-SPEC R13, R34, R44`; `CONFIG-SPEC §5.11`):**
   - In R/engine-outputs.R:114-120, `.opal_output_recruits()` groups `walk$records$recruits` by `inputs$settlement$step == s`. Per `ENGINE-SPEC §3` and `R34`, `settlement$step` is the **spawning** step, whereas `CONFIG-SPEC §5.11` defines `"recruitment"` as *"the recruits of each step when they enter"* (which differs once `delay > 0` in stage 7); also, if a step has no settlement event (e.g. annual recruitment on quarterly steps, `DESIGN.md §5.2`), `Reduce("+", list())` returns `NULL` rather than `numeric(n_partition)`. Should `.opal_output_recruits()` index by the settlement event's step (`inputs$events$step[match(inputs$settlement$event, inputs$events$event)]`) with an initial zero vector `numeric(nrow(inputs$partitions))` now?
   - In R/opal-outputs.R:290-301, `.opal_output_times()` assumes every quantity other than `vulnerable_biomass` has `n_step + 1` step-boundary rows. Stage 3 (`fishing_mortality_*`: `n_step` step rates, no post-terminal instant) and stage 7 (mid-step spawning at `fraction < 1`, or multiple spawning pools per `DESIGN.md §7`) will have different row counts/times; spawning quantities could read their event times from `inputs$events[inputs$events$kind == "spawning", ]` just as `vulnerable_biomass` reads `index_records$event`, and multiple spawning pools will need either `pool` in the table (`ENGINE-SPEC R44`) or `target = <pool>`.
2. **`unit` vs `units` column name across `R44` output tables (R/opal-outputs.R:275, dev/ENGINE-SPEC.md:1668):**
   `opal_derived(fit, "outputs")` uses `unit` (matching `opal_estimates()`), whereas `opal_data()` and `ENGINE-SPEC R44`'s `get_catch()` specify `units`. Should all `R44` long output tables standardize on one name before `#311` is implemented?
3. **Partial-step `.opal_walk()` for projections (`ENGINE-SPEC R46`, R/engine-walk.R:235-305):**
   `.opal_walk()` supports walking a subset of future steps (`#310`) and pads unreached `SB`, `SB0`, `vulnerable`, and `compositions` entries with `NA`, whereas `records$spawning_output[[ref]]`, `records$vulnerable[[ref]]`, and `records$recruits[[i]]` leave earlier unreached slots as `NULL` (on which `.opal_by_partition()` returns `NULL` because `x[[1L]]` is `NULL`). Will projections (`#310`) and `get_*()` (`#311`) read `walk$records` on partial event slices?
4. **Skipping `ADREPORT` delta-method cost inside `opal_estimates()` (R/opal-estimates.R:613):**
   When `#301 B3` enables `opal_estimates()` on `v7` fits, `.opal_estimates_sdreport()` calls `RTMB::sdreport(obj, ...)` on `opal_rtmb(fit)` (where `model$report()` is already `TRUE`), which would re-tape and differentiate all `cfg$outputs` series even though `opal_estimates()` only reads `summary(sdreport, "fixed")` and `"random"`. Passing `skip.delta.method = TRUE` (or `getReportCovariance = FALSE`) when `#301 B3` lands will avoid paying `cfg$outputs`'s cost in `opal_estimates()`.

---

## Checked and Found Clean

- **Bit-for-bit invariance (Intended #1):** Verified against a clone checked out at `a04317d4` in R 4.6.2:
  - `engine = "0.2.0"` (`v6`) fitted objects are bit-for-bit identical (apart from timestamps), with no `fit$hessian` or `derived$outputs` added.
  - `engine = "event_walk"` (`v7`) fits with default `outputs` (both fixed-effect and Laplace random-effect models) produce bit-for-bit identical `fit$opt`, `fit$parameters`, `fit$last_par_best`, `engine_inputs`, `opal_report()`, and `opal_diagnose()`, and do not run `.opal_store_outputs()`.
- **Objective, gradient, and Hessian tape isolation (Intended #2, `ENGINE-SPEC R25`):** Verified on `io_yft` and `outputs_config()` (fixed and random effects) that `.opal_objective_for_reports()` keeps reported quantities off `MakeADFun`'s objective tape, `spHess`, `fn()`, `gr()`, and `he()` (bit-for-bit identical `he()` on `io_yft`), activating them only on `RTMB::sdreport()`'s internal re-tape.
- **Model identity and runtime caching (Intended #3, `ENGINE-SPEC R5, R6`):** `cfg$outputs` is excluded from `.opal_identity_target_v7()` and `engine_inputs`, hashed separately in `configuration$outputs_id`, included in `.opal_obj_runtime_id()`, and checked against direct in-place mutation by `validate_opal_obj()`. `opal_update(fit, outputs = )` preserves `fit`, `validation`, and `mcmc` without re-optimising fixed effects, starts Laplace evaluation at the fitted random-effect modes, and aborts with `opal_update_outputs_objective` (whose copied code runs and produces valid estimates/SEs) when the stored objective does not match.
- **Saved `dev` `.rds` compatibility:** Verified by saving both fixed-effect and random-effect `v7` fits on `a04317d4` and reading/updating them on `d2559143` (`opal_read(..., rebuild = TRUE)` and `opal_update(..., outputs = )` both compute the missing `fit$hessian` on demand and match fresh `d2559143` outputs).
- **Values, delta-method SEs, partitions, ages, and refusals (Intended #4–#7, `ENGINE-SPEC R45, R51`):**
  - Penalised and Laplace random-effect SEs match independent finite-difference Kass–Steffey calculations (`helper-outputs-v7.R`) and `0.2.0` on Opakapaka; `vulnerable_biomass` excludes the `1e-6` likelihood guard.
  - When no estimated parameter moves any output (e.g., only `catchability` estimated), `ADREPORT` on plain numeric vectors succeeds and `.opal_output_valid_se()` sets `0` SEs to `NA_real_`.
  - Parameter-at-bound, non-PD/singular Hessian, and `> 0.01` SE distance from the optimum all withhold SEs and emit `opal_outputs_no_se`.
  - Depletion with `by_partition = TRUE` divides by each partition's own unfished equilibrium (`R0 * colSums(unfished_per_recruit * spawning_potential)`) or dynamic unfished output; `fishing_mortality_*`, fleet `vulnerable_biomass`, and ages on non-`numbers` quantities are refused in both `opal_setup()` and `opal_update()`.
