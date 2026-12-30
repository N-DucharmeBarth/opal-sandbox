# Code Review: `tmp-301-object` (`96d9bf53...643c1c17`)

Reviewed commit `643c1c17` against base `96d9bf53` (53 files changed) alongside `dev/DESIGN.md` (§2, §6, §7) and `dev/ENGINE-SPEC.md` (§2, §3, §4, §11), with interactive reproduction and the requested `devtools::test()` run under **R 4.6.2 (2026-10-29 ucrt)**.

---

## Blocking

### 1. Classed list containers bypass `.opal_gate()`, returning partial answers or internal errors instead of `opal_engine_unsupported`
- **Location:** [R/opal-gate.R:105-108](R/opal-gate.R) (with callers [R/opal-compare.R:104-106](R/opal-compare.R) and [R/plots.R:14-17](R/plots.R))
- **Status:** Verified (R 4.6.2)
- **Failing input & what happens:**
  `.opal_has_new_engine(x)` only inspects list elements when `!is.object(x)` is `TRUE`. However, `.opal_compare_inputs()` (`!inherits(fits[[1L]], "opal_obj")`) and `.opal_plot_is_model_list()` (`!inherits(x, c("opal_obj", "opal_fit"))`) accept any list carrying an S3 class other than `opal_obj`/`opal_fit` (such as `structure(list(a = x), class = "list")`, `tibble::lst(x)`, or a user container class), for which `is.object(x)` is `TRUE`:
  ```r
  xb <- opal_build(opal_obj(opal_setup(s301_config(estimate = c("B0", "catchability")),
                                       engine = "event_walk")))
  r <- opal_rtmb(xb, fresh = TRUE)
  xb$fit$opt <- list(par = r$par, objective = as.numeric(r$fn(r$par)), convergence = 0L)
  xb$fit$last_par_best <- r$env$last.par.best
  xb$fit$parameters <- r$env$parList(par = r$env$last.par.best)
  xb <- opal:::.opal_obj_seal(xb)

  m <- structure(list(a = xb), class = "list")
  opal_compare(m, parameters = TRUE)
  # -> Bypasses .opal_gate() and returns an <opal_comparison> data.frame
  #    (with largest_diff_label = NA because v7 labelling waits for #301 B3).

  plot_cpue(m)
  # -> Bypasses .opal_gate() and errors inside .opal_data_of():
  #    Error: internal: an object of the new engine (contract v7) has no `data`.
  ```
- **Suggested fix:** Replace `!is.object(x)` in `.opal_has_new_engine()` with `!inherits(x, c("opal_obj", "opal_fit", "opal_config", "opal_setup", "opal_data", "data.frame"))`, and recurse with `.opal_has_new_engine` (rather than `one`) if nested lists are possible.

---

### 2. `opal_setup(cfg, engine = "event_walk")` silently drops `composition_no_catch` and `setup_truncate_tails` under `preset = "legacy"`
- **Location:** [R/opal-setup.R:162-164](R/opal-setup.R) and [R/engine-records.R:361-395](R/engine-records.R)
- **Status:** Verified (R 4.6.2)
- **Failing input & what happens:**
  Under `preset = "legacy"`, the new engine preserves both of 0.2.0's potentially biasing composition conventions, but drops both setup warnings that alert the analyst:
  1. **Compositions in zero-catch steps (`composition_no_catch`):** Under `preset = "legacy"`, `.opal_engine_accumulators()` ([R/engine-records.R:412-415](R/engine-records.R)) assigns `form = "catch_weighted"` to every fleet with catch in any step (`ENGINE-SPEC` R18) rather than calling `.opal_engine_composition_form()`. Samples in zero-catch steps therefore do **not** emit `setup_composition_snapshot` and are still compared with a flat uniform composition (`open = NA`), yet `R/opal-setup.R:162-164` skips `.opal_warn_compositions_without_catch()` whenever `new` is `TRUE`:
     ```r
     cfg_yft <- setup_legacy_config("io_yft")
     opal_setup(cfg_yft, engine = "0.2.0")$messages$id
     # [1] "composition_no_catch"   (69 of 1114 length samples in zero-catch steps)
     opal_setup(cfg_yft, engine = "event_walk")$messages$id
     # character(0)
     ```
  2. **Truncated tails (`setup_truncate_tails`):** Under `preset = "legacy"`, `.opal_engine_composition_records()` ([R/engine-records.R:361](R/engine-records.R)) maps `tails = "truncate"` to `"truncate_predicted"` (observed fish outside `[min_size, max_size]` pooled into end bins, predicted fish outside dropped; `ENGINE-SPEC` R49 and §12 `#301`: *"the warning `setup_truncate_tails` is given for the legacy preset only"*). Commit `695c8d6b` ported `setup_legacy_random_bounds` and `setup_dm_integerization` from `.opal_adapter()` to `.opal_engine_inputs()`, but `.opal_truncate_warning()` only runs inside `prep_lf_data()`/`prep_wf_data()` and `.opal_adapter()`:
     ```r
     cfg_tr <- weights(setup_legacy_config("opakapaka"), "length_composition",
                       min_size = 30, max_size = 60, tails = "truncate")
     opal_setup(cfg_tr, engine = "0.2.0")$messages$id
     # [1] "setup_truncate_tails" "setup_legacy_recomputed"
     opal_setup(cfg_tr, engine = "event_walk")$messages$id
     # character(0)
     ```
- **Suggested fix:** Emit `opal_composition_no_catch` for `engine = "event_walk"` when used `composition_records` (`lambda != 0`) reference a `catch_weighted` accumulator with `is.na(open)` (only reachable under `preset = "legacy"`), and emit `opal_setup_truncate_tails` inside `.opal_engine_composition_records()` when `legacy && r$tails == "truncate"` has fitted native-grid samples with positive counts outside `first:last` (muffling it in `.opal_engine_inputs_beside()` when `!is.null(inputs)`, just like `setup_dm_integerization`).

---

## Should-fix

### 3. `.opal_gate_text()` advises `opal_setup(cfg, engine = "0.2.0")` in three cases where `"0.2.0"` cannot build the model
- **Location:** [R/opal-gate.R:77-102](R/opal-gate.R) (and [R/opal-legacy.R:1094-1107](R/opal-legacy.R))
- **Status:** Verified (R 4.6.2)
- **Failing input & what happens:**
  1. **v7 object inside a list (`plot_cpue`, `plot_biomass_spawning`, `plot_recruitment`, `opal_compare(list(...))`, `opal_grid_mcmc`, `opal_grid_draws`):** `.opal_gate()` passes `objects[[which(new)[1L]]]` — the *list* itself — as `object` to `.opal_gate_text()`. `.opal_is_v7(object)` is `FALSE` on the list, so `only_new` is always `FALSE`:
     ```r
     x_ng <- opal_obj(opal_setup(s301_no_grid(s301_config()), engine = "event_walk"))
     plot_cpue(list(x_ng))
     # "... To use plot_cpue(), set the model up with opal_setup(cfg, engine = \"0.2.0\")."
     # (opal_obj(opal_setup(cfg, "0.2.0")) then fails with opal_setup_inputs_unavailable)
     ```
     The same happens for `opal_grid_mcmc(grid)` / `opal_grid_draws(grid, 5)` when `grid$models = list(a = x_ng)`.
  2. **Multiple arguments where a later v7 argument is new-engine-only:** `opal_compare(x_ok, x_ng)` inspects only `objects[[which(new)[1L]]]` (`x_ok`) and advises `engine = "0.2.0"`, which fails on `x_ng`. (`test-opal-gate.R:116` only tested `opal_compare(old, x_ng)`, where the first argument was v6.)
  3. **Configurations that `event_walk` builds but `.opal_adapter()` rejects outside `.opal_adapter_limits()`:**
     - `preset = "legacy"` with weight compositions and no `weight_bin_*` settings (explicitly enabled for `event_walk` in `dev/CONFIG-SPEC.md:515-517`, while `.opal_adapter_limits()` checks `!identical(.opal_setting(cfg, "preset"), "legacy")`): `cfg <- setup_legacy_config("opal_baseline"); cfg$settings <- cfg$settings[!grepl("^weight_bin_", cfg$settings$setting), ]`. `opal_obj(opal_setup(cfg, "event_walk"))` builds cleanly; `opal_fit(x)` advises `opal_setup(cfg, engine = "0.2.0")`, which errors with `opal_setup_bins`.
     - Mixed prior families across elements of one parameter (e.g. `"normal"` and `"student"` on two `recruitment_deviation` rows): builds on `event_walk`; `opal_fit(x)` advises `engine = "0.2.0"`, which errors with `opal_setup_prior`.
     - Non-zero `index_creep` with split catchability versions (`vary(s301_config(), "catchability", "cpue", by_blocks(2003))` + `index_creep = 0.01`): builds on `event_walk`; `opal_fit(x)` advises `engine = "0.2.0"`, which errors with `opal_stage_versions`.
- **Suggested fix:** Collect all v7 `opal_obj` entries from `objects` (unwrapping list elements), and treat `only_new` as `TRUE` if *any* of their `config`s either triggers `.opal_adapter_limits(cfg)` or fails `tryCatch({ suppressMessages(suppressWarnings(.opal_adapter(cfg))); FALSE }, error = function(e) TRUE)` (which only runs when `.opal_gate()` is already stopping).

---

### 4. `read_opal_fit()` lacks a gate of its own (blames `validate_opal_fit()`), and `"never"` gate advice tells `opal_set_prior_lambda()` / `opal_as_tmbfit()` callers to use `opal_read()` and `opal_save()`
- **Location:** [R/opal-fit.R:1445-1454](R/opal-fit.R) and [R/opal-gate.R:68-71, 89-93](R/opal-gate.R)
- **Status:** Verified (R 4.6.2)
- **Failing input & what happens:**
  1. `read_opal_fit` is listed in `s301_old_class` ([tests/testthat/test-spec-301-gate.R:26-28](tests/testthat/test-spec-301-gate.R)) alongside the seven other `*_opal_fit` functions, but is omitted from `.opal_engine_functions`. Calling `read_opal_fit(file)` on a file written by `opal_save(x, file)` passes the unclassed envelope `list(format = "opal_obj", ..., object = x)` into `validate_opal_fit(x)`, which raises `opal_engine_unsupported` with **`err$fn == "validate_opal_fit"`** and message `"validate_opal_fit() is only for models set up with engine = \"0.2.0\"..."` instead of naming `read_opal_fit()`. ([tests/testthat/test-opal-gate.R:120-121](tests/testthat/test-opal-gate.R) only checked `expect_match(..., "opal_read()")`.)
  2. `.opal_gate_text()` appends `"Read and save it with opal_read() and opal_save()."` to *every* `"never"` function, including `opal_set_prior_lambda` and `opal_as_tmbfit`:
     ```r
     opal_set_prior_lambda(x, "log_B0", 1)
     # Error: opal_set_prior_lambda() is only for models set up with engine = "0.2.0";
     # this one was set up with engine = "event_walk". Read and save it with opal_read() and opal_save().
     ```
- **Suggested fix:** Add `read_opal_fit = "never"` to `.opal_engine_functions` and call `.opal_gate("read_opal_fit", list(x))` immediately after `x <- readRDS(file)` in `read_opal_fit()` (teaching `test-opal-gate.R` to pass a saved file for `fn == "read_opal_fit"` and assert `error$fn == "read_opal_fit"`). In `.opal_gate_text()`, give `opal_set_prior_lambda` advice pointing to `priors(..., prior_lambda = )` / `weights(cfg, "prior", ...)` + `opal_setup()`, and omit the `opal_read()`/`opal_save()` sentence for `opal_as_tmbfit`.

---

### 5. `.opal_obj_from_setup_v7()` does not sanitize `spec_tbl_df` attributes on `cfg` tables, failing portability where `engine = "0.2.0"` succeeds
- **Location:** [R/opal-object-v7.R:21-25](R/opal-object-v7.R)
- **Status:** Verified (R 4.6.2)
- **Failing input & what happens:**
  Power users and converters may replace or edit configuration tables directly using `readr::read_csv()` (`spec_tbl_df`, which carries an `externalptr` in `attr(tbl, "problems")`). `opal_obj()` on `"0.2.0"` calls `.opal_sanitize_tables(data)` ([R/opal-object.R:467](R/opal-object.R)) and succeeds; `.opal_obj_from_setup_v7()` only strips `cfg$legacy`:
  ```r
  cfg <- setup_legacy_config("opakapaka")
  attr(cfg$parameters, "problems") <- new.env()
  class(cfg$parameters) <- c("spec_tbl_df", "tbl_df", "tbl", "data.frame")
  opal_obj(opal_setup(cfg, engine = "0.2.0"))       # succeeds
  opal_obj(opal_setup(cfg, engine = "event_walk"))  # Error: `opal_obj` contains non-portable state.
  ```
- **Suggested fix:** Call `.opal_sanitize_tables()` on `cfg` in `opal_setup()` alongside `.opal_mark_utf8(cfg)` (so `setup$config` and `x$config` remain `identical()`) or in `.opal_obj_from_setup_v7()`.

---

### 6. Non-finite start diagnosis (`.opal_start_findings()`) omits which objective terms failed on v7 objects
- **Location:** [R/opal-object.R:795-808](R/opal-object.R)
- **Status:** Verified (R 4.6.2)
- **Failing input & what happens:**
  `.opal_start_findings()` searches `report` for `^lp_` names (`0.2.0`'s report layout), whereas `.opal_engine_objective()` ([R/engine-objective.R:206-207](R/engine-objective.R)) reports `objective_terms` (a named list of the 7 weighted terms). When a non-`B0` parameter causes an initial overflow on `"event_walk"`, the `"Not finite at the start: ..."` line is silently dropped and only `"B0 starts at ..."` is printed:
  ```r
  obj <- s301_object(s301_config(estimate = c("B0", "catchability")), engine = "event_walk")
  obj$parameters$log_cpue_q <- 1e200
  obj$bounds$upper[] <- 1e201
  opal_build(opal:::.opal_obj_seal(obj))
  # 0.2.0 prints:
  #   Initial objective or gradient is not finite.
  #   Not finite at the start: lp_cpue (5 of 5 values).
  #   B0 starts at 660 ...
  # event_walk prints only:
  #   Initial objective or gradient is not finite.
  #   B0 starts at 660 ...
  ```
- **Suggested fix:** When `.opal_is_v7(x)` and `is.list(report$objective_terms)`, check `report$objective_terms` for non-finite entries and format them into `"Not finite at the start: ..."`.

---

### 7. Canonicalisation gap in `configuration$outputs_id` (row names and encoding) and un-normalised fields in `.opal_identity_target_v7()`
- **Location:** [R/opal-object-v7.R:38](R/opal-object-v7.R) and [R/opal-object-v7.R:73-78](R/opal-object-v7.R)
- **Status:** Verified (R 4.6.2)
- **Failing input & what happens:**
  1. `outputs_id = .opal_obj_hash(cfg$outputs)` skips both `.opal_drop_row_names()` and `.opal_one_form()`, unlike `.opal_identity_config()`. Subsetting or `rbind`-ing `cfg$outputs` leaves non-default row names that change `outputs_id` for identical tables:
     ```r
     cfg <- s301_config()
     cfg2 <- cfg
     cfg2$outputs <- rbind(cfg$outputs, cfg$outputs)[
       nrow(cfg$outputs) + seq_len(nrow(cfg$outputs)), ]
     identical(s301_object(cfg)$identity$target, s301_object(cfg2)$identity$target)
     # [1] TRUE
     identical(s301_object(cfg)$configuration$outputs_id,
               s301_object(cfg2)$configuration$outputs_id)
     # [1] FALSE
     ```
  2. In `.opal_identity_target_v7(x)`, `config` and `engine_inputs` pass through `.opal_one_form()`, whereas `x[c("parameters", "map", "random", "makeadfun_args", "bounds")]` goes straight to `.opal_obj_hash()`. Strings that `identical()` treats as equal across UTF-8 and Latin-1 produce two different `identity$target` hashes:
     ```r
     s <- s301_setup(s301_config(), "event_walk")
     m_u8 <- opal_obj(s, makeadfun_args = list(tag = enc2utf8("caf\u00e9")))
     m_l1 <- opal_obj(s, makeadfun_args = list(tag = iconv("caf\u00e9", "UTF-8", "latin1")))
     identical(m_u8$makeadfun_args, m_l1$makeadfun_args)          # TRUE
     identical(m_u8$identity$target, m_l1$identity$target)        # FALSE
     ```
- **Suggested fix:** Compute `outputs_id = .opal_obj_hash(.opal_one_form(.opal_drop_row_names(cfg$outputs)))`, and wrap `x[c("parameters", "map", "random", "makeadfun_args", "bounds")]` in `.opal_one_form()` inside `.opal_identity_target_v7()`.

---

### 8. `.opal_read_check_args()` prints broken `opal_obj(y$data, ...)` recovery code when a stored v7 object has unsupported or duplicate `makeadfun_args`
- **Location:** [R/opal-io.R:223-236](R/opal-io.R) (called from [R/opal-io.R:268](R/opal-io.R))
- **Status:** Verified (R 4.6.2)
- **Failing input & what happens:**
  `opal_read()` runs `.opal_read_check_args(x, "readRDS(file)$object")` on stored v7 objects as well as v6 objects. If a saved v7 object has an unsupported entry (`intern = TRUE`) or duplicate abbreviations (`list(r = TRUE, ri = TRUE)`, warning `makeadfun_args_duplicate`), the recovery snippet tells the user to run `x <- opal_obj(y$data, y$parameters, y$map, ...)`, where `y$data` is `NULL`.
- **Suggested fix:** Branch on `.opal_is_v7(x)` inside `.opal_read_check_args()`'s `remedy` closure to suggest `x <- opal_obj(opal_setup(y$config, engine = "event_walk"), control = y$control, makeadfun_args = args, metadata = y$provenance$metadata)` (plus `opal_update(x, phases = y$phases)` when `!is.null(y$phases)`).

---

### 9. `test-spec-301-settings.R` emits 4 `waldo` warnings (`scale = 1`) and never calls `s301_settings()` to verify R8
- **Location:** [tests/testthat/test-spec-301-settings.R:4-34](tests/testthat/test-spec-301-settings.R)
- **Status:** Verified (R 4.6.2)
- **Failing input & what happens:**
  1. `devtools::test(filter = "spec-301-settings")` produces 4 warnings: `Unused arguments (scale = 1)` from `waldo:::old_opts()` on lines 31–32 (`scale` is a `testthat` edition-2 argument; `waldo::compare` ignores it and uses relative tolerance whenever `value != 0`).
  2. `s301_settings()` is defined on lines 4–6 for *"Topic 7: global settings are left as they were (ENGINE-SPEC R8)"*, and the test description says *"and cannot be switched off"*, but `s301_settings()` is never called — if `opal_build()` mutated `RTMB::TapeConfig()` or `TMB::config(DLL = "RTMB")` globally, the test would still pass.
- **Suggested fix:** Remove `scale = 1` (use `expect_lt(max(abs(actual - expected)), tol)` where absolute scale is wanted), and assert `expect_identical(s301_settings(), before)` around the build (or `skip()` the R8 restoration assertion with a clear note if compression toggling lands in `#301 B2`).

---

## Nit

### 10. `.opal_code_names()` accumulates `own` across nested closures and `formals()`, which can mask a package symbol of the same name
- **Location:** [R/opal-object-v7.R:217-238](R/opal-object-v7.R)
- **Status:** Verified on synthetic input; latent on current codebase
- **Failing input & what happens:**
  `own` is a single vector across `f` and all nested `function(...)` expressions inside `f`. If an engine function references a package table or passes a package function by value (`used`, not `called`) and a nested anonymous function (or a default argument `function(x = x)`) binds a formal parameter or local variable of the same name, `setdiff(used, own)` omits that package symbol:
  ```r
  f <- function(x) {
    a <- .opal_parameter_spec
    lapply(x, function(.opal_parameter_spec) .opal_parameter_spec)
  }
  opal:::.opal_code_names(f)       # omits ".opal_parameter_spec"
  codetools::findGlobals(f)        # includes ".opal_parameter_spec"
  ```
  `test-object-v7.R:288-304` confirms no current function in `.opal_reached_code()` hits this.
- **Suggested fix:** Scope `own` per `function` call inside `visit()` (visiting formal default expressions before adding formal names to that scope's `own`).

---

### 11. `.opal_setup_message_random_bounds()` assumes every `inputs$random` entry is in `.opal_parameter_spec$engine`
- **Location:** [R/opal-setup.R:192-201](R/opal-setup.R)
- **Status:** Plausible (forward-compatibility with user-registered forms, `#384`)
- **Failing input & what happens:**
  `.opal_engine_parameter_rows()` ([R/engine-inputs.R:325-328](R/engine-inputs.R)) allows parameters declared only by `.opal_forms` (where `.opal_parameter_spec$engine` has no match, keeping `pt$parameter` as `name`), whereas `.opal_setup_message_random_bounds()` calls `.opal_legacy_spec(name)`, which stops with `"No parameter for 0.2.0 field '<name>'."` if a form-only parameter has `random = TRUE`. (Also note in `.opal_engine_inputs_beside()` at [R/opal-setup.R:215-216](R/opal-setup.R), `opal_setup_legacy_random_bounds` and `opal_setup_dm_integerization` muffle unconditionally rather than via `new_engine`, unlike lines 210–212 when `inputs` is `NULL`.)
- **Suggested fix:** Fall back to `.opal_parameter_spec_row(name)` when `name` is not in `.opal_parameter_spec$engine`.

---

## Design Questions (Non-blocking)

1. **Table row order in `identity$target` vs Invariant 8 ([R/opal-object-v7.R:83-88](R/opal-object-v7.R), `dev/ENGINE-SPEC.md` R5 & R19):**
   `ENGINE-SPEC` R19 / Invariant 8 states that row order in configuration tables does not change the model, and `.opal_engine_inputs()` sorts every derived table in the C locale. `.opal_identity_config()`, however, hashes `cfg`'s tables in their stored row order (stripping row names, `outputs`, `phases`, `legacy`, and `parameters[c("phase", "origin")]`), so two `opal_config`s with permuted rows produce identical `engine_inputs`, `parameters`, `map`, `bounds`, and objectives, but different `identity$target` hashes. Is `identity$target` meant to represent exact stored table order, or model equivalence up to row permutation?
2. **Triple checksum warning on `opal_read(file, rebuild = TRUE)` ([R/opal-io.R:271](R/opal-io.R), [R/opal-object.R:566, 1306](R/opal-object.R)):**
   Reading a built or fitted object with a changed signature via `opal_read(file, rebuild = TRUE)` calls `.opal_obj_compatible()` three times (`opal_read` → `opal_rtmb` → `.opal_obj_make_runtime`), emitting `"The model implementation checksum differs from the saved object."` three times. This matches v6 behavior today (`test-object-v7.R:414` works around it with `unique(said)`), so no regression — worth deciding whether to deduplicate per top-level call by `#309`.
3. **Bypassing `opal_setup()` checks in `.opal_check_engine_inputs()` ([R/opal-object-v7.R:266-268](R/opal-object-v7.R)):**
   When signatures differ, `.opal_check_engine_inputs()` calls `.opal_engine_inputs(x[["config"]])` directly without running `opal_setup()`'s validation phases (such as `config_format` or newly added table checks). If a newer opal version tightens a setup check (or an older opal reads a newer `config_format` whose extra columns `.opal_engine_inputs()` ignores) without changing the resulting input arrays for that model, the object builds with only the checksum warning rather than `opal_engine_inputs_changed`. Confirming that skipping `opal_setup()` validation here is intended.

---

## Checked and Found Clean

- **Default engine (`"0.2.0"`) backwards compatibility (Intended #1):** `opal_setup(cfg)` defaults to `"0.2.0"`, populates `inputs` with no `engine_inputs`, preserves `opal_model_contract_v6` and `model$name == "opal_model"`, holds back `setup_dirichlet_zero` (where 0.2.0 has no empty bins) and `setup_share_conflict` via restarts, muffles new-engine-only messages when `0.2.0` builds the model, reads and rebuilds bundled v6 fits (`opaka_quickstart_fit.rds`), and keeps `opal_update()` working on `"0.2.0"` objects created from `opal_setup()`.
- **Direct `.opal_engine()` / `.opal_engine_object()` parity:** Verified exact agreement (`fn`, `gr`, `report`, and seeded `simulate`) between `opal_rtmb(opal_build(opal_obj(opal_setup(cfg, engine = "event_walk"))))` and a direct `.opal_engine_object(.opal_engine_inputs(cfg), .opal_engine_objective)` call across `opakapaka` (`legacy` and `default` presets), `opal_baseline` (`legacy`, multi-fleet length and weight compositions, initial F, priors), `io_yft` (`legacy`, 28 fleets, shared selectivity parameters, multiple indices, effort creep), 0-fixed-parameter models (`estimate = character()` and pure random-effects models), and models with random effects + mapped-off elements + lognormal priors + `prior_mapped_only = TRUE` (`ENGINE-SPEC` R9).
- **Optimiser bounds ordering (`.opal_optimiser_bounds()`):** Excludes `random` blocks, deduplicates shared `map` levels using the first element of each level, orders active parameters by `as.integer(map)` to match `RTMB::MakeADFun()` even when `map` levels appear out of order or `inputs$bounds` rows are reversed, and rejects misordered or mis-sized manual bounds at `opal_build()` (`opal_bounds_layout`).
- **`opal_update()` refusal & direct-edit detection (Intended #2, `ENGINE-SPEC` R6):** Refuses `data`, `parameters`, `map`, `random`, `bounds`, `priors`, and `lambdas` (including `NULL` values and mixed calls alongside valid arguments) with `opal_update_configured`, sets `condition$argument`, and names the appropriate configuration verb/column; allows `control`, `phases`, and `metadata` without invalidating `build` or `identity`, and clears `build`/fit state when `makeadfun_args` changes. Direct edits to `config`, `engine_inputs`, `parameters`, `map`, `random`, or `bounds` fail `validate_opal_obj()` with v7-appropriate `opal_setup()` advice.
- **Signature stability & cross-version input comparison (Intended #3 & #4, `ENGINE-SPEC` §11):** `.opal_engine_signature_now()` uses LF line endings, `scipen = 0L`, and radix sort; covers `.opal_engine_inputs`, `.opal_model_from_inputs`, `.opal_engine_objective`, `.opal_forms` engine functions, `.opal_composition_likelihoods` densities, and reached package tables; agrees with `codetools::findGlobals()` on the current namespace; and is invariant to `digits`, `width`, `scipen`, and `OutDec`. `.opal_same_values()` compares elementwise against `1e-12 * max(0, abs(a)[finite], abs(b)[finite])` while preserving exact `NA`/`NaN`/`±Inf` positions, attributes, types, and factor levels. `opal_read(file)` without `rebuild = TRUE` succeeds when inputs or contracts differ; failed Laplace inner optimisations on `opal_read(file, rebuild = TRUE)` raise `opal_read_inner_failed` while keeping `opal_inner_failed` v7-only.
- **Contract-based engine detection, runtime marking, and `$data` isolation (Intended #5):** `.opal_is_v7()` reads `x$model$scientific_version` (`v7` and higher, including multi-digit `v10+`) alone; `.opal_mark_new_runtime()` marks `runtime$env$opal_engine <- "event_walk"` in the shared RTMB tape environment so attribute-stripping list copies keep the mark; AST checks in `test-opal-gate.R` confirm all exported functions and all `$data` / `$engine` readers are accounted for.
- **Test suite:** `devtools::test(filter = "object-v7|opal-gate|spec-301|opal-object|opal-setup|opal-compare|make-tape")` passed 2,751 expectations with 0 failures (4 warnings, reported in Finding #9).
