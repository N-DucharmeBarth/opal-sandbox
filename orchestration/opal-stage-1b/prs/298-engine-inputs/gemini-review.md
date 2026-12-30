# Code Review: `fork/298-engine-inputs` (`59bd47ab...fb360819`)

Reviewed commit `fb360819b88a7b7be59f6f621f089ee978cff61c` against base `59bd47ab411f2d3c34c9ad1f87f77e7698bb1bbe` (16 files changed, `+1675 / -207` lines). Neither checkout was modified.

---

## Findings

### Blocking

#### 1. Corrupt 0-row `data.frame` in `initial_removals` whenever a model has no `initial_f` rows (**verified**)
- **Location**: [engine-inputs.R:136-158](R/engine-inputs.R), [engine-inputs.R:354-360](R/engine-inputs.R)
- **Failing input & behaviour**:
  ```r
  cfg <- opal_from_legacy(opal_baseline_data, list(first_year = 1952, dt = 0.25),
                          opal_baseline_parameters, opal_baseline_map)
  e <- opal:::.opal_engine_inputs(cfg)
  lengths(e$initial_removals)
  #       fleet   initial_f selectivity
  #           0           0           1
  format(e$initial_removals)
  # Warning in format.data.frame(e$initial_removals) :
  #   corrupt data frame: columns will be truncated or padded with NAs
  ```
  When `rows` has 0 `initial_f` rows (true of `opal_baseline`, `wcpo_bet`, `engine_config()`, `engine_swordfish()`, and `s298_config()`), `.opal_engine_initial_removals()` passes `target = character(0)` and `step = integer(0)` to `.opal_engine_selectivity_at()`, which calls `.opal_engine_version_at(..., partition = 1L)`. There, `n <- max(length(target), length(step), length(partition))` evaluates to `max(0L, 0L, 1L) = 1L`, returning `NA_integer_` of length 1 instead of `integer(0)`. `.opal_data_frame()` skips length validation and constructs a corrupt 0-row `data.frame` whose `selectivity` column has length 1. (In addition, if `n` were `0L`, `ifelse(logical(0), integer(0), integer(0))` in `.opal_engine_selectivity_at()` would return `logical(0)` rather than `integer(0)`.)
- **Suggested fix**: In `.opal_engine_version_at()`, early-return `integer()` when `!length(target) || !length(step) || !length(partition)`. In `.opal_engine_selectivity_at()`, avoid `ifelse()` on potentially empty vectors (e.g. `out <- at_length; out[none] <- at_age[none]; out`).

---

#### 2. `options$first_age` omits `.opal_whole_steps()`, breaking the `ENGINE-SPEC` K-multiplier age formula (**verified**)
- **Location**: [engine-inputs.R:69](R/engine-inputs.R), [ENGINE-SPEC.md:221](dev/ENGINE-SPEC.md)
- **Failing input & behaviour**:
  ```r
  dt <- 1 / 12
  bio <- biology(natural_mortality = 0.2,
                 growth = c(L1 = 40, L2 = 50, k = 0.3, A1 = 1 / 12, A2 = 10 / 12),
                 growth_cv = c(0.1, 0.12), maturity = 1, fecundity = 1,
                 length_weight = c(a = 1e-5, b = 3), steepness = 0.8, n_age = 12)
  # Monthly configuration with min_age = 5/12 years and K multipliers at index = 1:2
  e <- opal:::.opal_engine_inputs(cfg)
  e$options$first_age - 5
  # [1] 8.881784e-16
  k_ages <- c(1L, 2L) + e$options$first_age - 1
  get_growth(12, 1, 10, 40, 50, log(0.3 * dt), log_k_mult = log(c(0.9, 1.1)), k_mult_ages = k_ages)
  # Error: `k_mult_ages` must contain integer ages within the modeled age range.
  ```
  Commit `fb360819` wrapped `min_age` in `.opal_whole_steps()` in [opal-legacy.R:1190](R/opal-legacy.R), but `.opal_engine_options()` still writes `first_age = setting("min_age") / setting("dt")` unrounded. For `dt = months / 12` (`months` in `1, 2, 4`) and `first` in `c(5, 10, 14, 17, 20, 23)`, `(first * months / 12) / dt` lands `1–2` ULPs **above** `first` (`+8.88e-16` to `+3.55e-15`). [ENGINE-SPEC.md:221](dev/ENGINE-SPEC.md) specifies that a K multiplier's age in steps is `index + first_age - 1` (`options`). Evaluating that formula directly fails `get_growth()` validation, and in `.growth_vb()` (`k_mult_ages <= ages[i]`) skips the age-5 multiplier (`5 + 8.88e-16 <= 5` is `FALSE`), changing predicted mean length at age 6 by `0.111 cm` in the example above. `expect_equal_adapter()` missed this because `close()`/`expect_equal()` used `tolerance = 1e-12` and `.opal_engine_growth_at_start()` re-applied `.opal_k_multiplier_ages()`.
- **Suggested fix**: In `.opal_engine_options()` ([engine-inputs.R:69](R/engine-inputs.R)), set `first_age = .opal_whole_steps(setting("min_age") / setting("dt"))`, and assert `expect_identical(e$options$first_age, as.numeric(first))` in [test-engine-inputs.R:577](tests/testthat/test-engine-inputs.R).

---

#### 3. Unclassed `internal:` stop in `.opal_engine_biology()` on valid multi-partition configurations below setup (**verified**)
- **Location**: [engine-inputs.R:171-193](R/engine-inputs.R)
- **Failing input & behaviour**:
  ```r
  cfg <- partition(engine_config(), areas = c("a", "b", "c"))
  cfg <- vary(cfg, "natural_mortality", by = by_partitions("a"))
  opal:::.opal_engine_inputs(cfg)
  # Error: internal: partitions 2 3 share a biology but are no partition group.
  ```
  Also fails when two biology quantities vary along crossed partition axes:
  ```r
  cfg <- partition(engine_config(), sex = c("female", "male"), areas = c("north", "south"))
  cfg <- vary(cfg, "growth", by = by_partitions(c("female", "male")))
  cfg <- vary(cfg, "natural_mortality", by = by_partitions(c("north", "south")))
  opal:::.opal_engine_inputs(cfg)
  # Error: internal: partitions 1 share a biology but are no partition group.
  ```
  Both configurations are built cleanly by `partition()` and `vary()` and pass `.opal_config_check()` and `.opal_check_structure()`, yet `.opal_engine_biology()` assumes the equivalence class of partitions sharing a biology combination at a step must match an existing named group in `cfg$partition_groups`.
- **Suggested fix**: Either append any newly induced partition equivalence classes to `partition_sets` (or give `biology` its own partition-membership list / `biology_index` by `(step, partition)`), rather than requiring every intersection or complement of `version_map` groups to have been pre-declared in `cfg$partition_groups`.

---

### Should-Fix

#### 4. Biology vectors with `basis = NA` bypass missing-grid/row-count checks without length bins, and change terminal-mortality behaviour vs `59bd47ab` with length bins (**verified**)
- **Location**: [opal-setup.R:542-553](R/opal-setup.R), [opal-setup.R:927-932](R/opal-setup.R), [opal-setup.R:1276-1295](R/opal-setup.R)
- **Failing inputs & behaviour**:
   `.opal_check_structure()` allows `versions$basis` to be `NA` on `form = "vector"` rows (`na_ok = TRUE`), creating two bugs:
  1. **Without length bins (`n_len` is `NULL`)**: In an age-only model (`n_age = 6`, no length grid), setting `maturity` `basis = NA` and giving `maturity` **20 rows** (`index = 1:20`) passes `opal_setup(cfg)` with **no error**: `.opal_vectors_at_length()` only checks `v$basis %in% "length"`, and `.opal_setup_check_row_counts()` ([opal-setup.R:548](R/opal-setup.R)) guards `if (!is.null(n_age) && !is.null(n_len) ...)`, skipping the count check completely when `n_len` is `NULL`.
  2. **With length bins (`n_len = 9, n_age = 6`) — changed behaviour vs `59bd47ab`**: Setting `natural_mortality` `basis = NA` with 9 rows `c(0.2, 0.2, 0.2, 0.2, 0.2, 0, 0.2, 0.2, 0.2)` passed `opal_setup()` and built a finite RTMB object on `59bd47ab` (where `.opal_setup_check_terminal_mortality()` matched 0.2.0's `resolve_bio_vector()` by checking `length(m) == n_len` and averaging `m` over `pla`). On `fb360819`, `.opal_setup_check_terminal_mortality()` checks `identical(engine$versions$basis[version], "length")` (`FALSE` for `NA`) and reads `m[n_age]` (`m[6] == 0`), aborting with `Natural mortality at the terminal age is 0`.
- **Suggested fix**: Require `basis` (`"age"` or `"length"`) on every `form = "vector"` biology version (or, if scalar 1-row vectors remain `basis = NA`, require `basis` whenever `nrow > 1` and treat `is.null(n_len)` in [opal-setup.R:548](R/opal-setup.R) as allowing only `1L` or `n_age` rows). See also Design Question 1.

---

#### 5. `.opal_setup_check_length_grid()` inspects raw `cfg$data$compositions` and all `cfg$versions`, rejecting valid age-only models (**verified**)
- **Location**: [opal-setup.R:956-983](R/opal-setup.R), [opal-setup.R:555-597](R/opal-setup.R)
- **Failing inputs & behaviour**:
  1. **Out-of-calendar compositions**:
     ```r
     d <- opal_data(
       fleets = data.frame(fleet = "f1", type = "fishery", units = "t"),
       catch = data.frame(fleet = "f1", year = 2001:2003, value = 100, units = "t"),
       compositions = data.frame(fleet = "f1", type = "length", year = 1999,
                                 bin_lower = c(10, 20), bin_upper = c(20, 30), count = c(10, 20)))
     cfg <- opal_config(d, first_year = 2001, last_year = 2003, dt = 1, catch_method = "harvest_rate")
     # opal_config() writes NO length grid (1999 is outside 2001-2003).
     # Give weight at age and selectivity_age = "logistic":
     opal_setup(cfg_at_age)
     # Error (opal_setup_length_grid_missing): The model has no length bins,
     #   but the length compositions of 'f1' need them.
     ```
     `opal_config()` filters compositions to the model calendar before deriving a default length grid (so it writes no grid here), whereas `.opal_setup_check_length_grid()` reads raw `cfg$data$compositions` rather than `.opal_setup_composition_steps(cfg)`.
  2. **Unused `selectivity_length` versions and `form = "fixed"`**:
     - Line 959 checks `any(v$quantity == "selectivity_length" & v$form %in% slotted)` across all `cfg$versions` rather than versions used by `cfg$version_map`. Adding an unused `selectivity_length` `"logistic"` version to an age-only model without length bins causes `opal_setup()` to fail with `setup_selectivity_no_grid` / bounds errors on the unused version (whereas unused biology vectors at length are ignored, [test-engine-inputs.R:505](tests/testthat/test-engine-inputs.R)).
     - Non-slotted `selectivity_length` (`form = "fixed"`, i.e. `selectivity_at_length`) is neither in `slotted` nor listed in `items` of `.opal_setup_check_length_grid()`, and `.opal_setup_check_row_counts()` skips `check(rows, n_len, "length bins")` when `n_len` is `NULL` (currently masked only because `stage_selectivity_form` rejects `"fixed"` in the later `"engine"` phase until #308).
- **Suggested fix**: Use `.opal_setup_composition_steps(cfg)` in `.opal_setup_check_length_grid()`, scope `selectivity_length` checks to versions in use in `cfg$version_map`, and include active `selectivity_length` `form = "fixed"` versions in `items` when `length_bin_count` is `NULL`.

---

#### 6. Row order of `partitions` and partition-grouped `parameters`/`phases` changes builder outputs, violating Decision 2 (**verified**)
- **Location**: [engine-inputs.R:41-49](R/engine-inputs.R), [engine-inputs.R:95](R/engine-inputs.R), [engine-inputs.R:212](R/engine-inputs.R), [engine-inputs.R:276](R/engine-inputs.R)
- **Failing input & behaviour**:
  ```r
  cfg1 <- engine_config()
  cfg1$partitions <- rbind(cfg1$partitions, cfg1$partitions)
  cfg1$partitions$partition <- c("female", "male")
  cfg1$partitions$sex <- c("female", "male")
  cfg1$partition_groups <- data.frame(group = c("all", "all"),
                                      partition = c("female", "male"), origin = "user")
  cfg2 <- cfg1
  cfg2$partitions <- cfg2$partitions[2:1, ]
  identical(opal:::.opal_engine_inputs(cfg1)$partitions,
            opal:::.opal_engine_inputs(cfg2)$partitions)
  # [1] FALSE
  ```
  1. `.opal_engine_partitions()` and `.opal_engine_version_names()` keep `cfg$partitions` in input row order instead of sorting by `partition` name (`method = "radix"`). (`shuffle()` in [test-engine-inputs.R:365-374](tests/testthat/test-engine-inputs.R) shuffled 10 tables but omitted `"partitions"` and `"partition_groups"`.)
  2. `.opal_engine_parameter_rows()` ([engine-inputs.R:212](R/engine-inputs.R)) orders by `(spec, parameter, version_row, target, index)` without `group`, and `.opal_engine_phases()` ([engine-inputs.R:276](R/engine-inputs.R)) builds keys without `x$group` (unlike `.opal_setup_check_phase_references()` at [opal-setup.R:487](R/opal-setup.R) and `.opal_setup_free_phases()` at [opal-setup.R:1742](R/opal-setup.R)), causing group collisions and row-order sensitivity below setup.
- **Suggested fix**: Sort `cfg$partitions` by `partition` (`method = "radix"`) in `.opal_engine_partitions()` and use sorted partition names in `.opal_engine_version_names()`; include `pt$group` in `order(...)` in `.opal_engine_parameter_rows()` and `x$group` in `key()` in `.opal_engine_phases()`; add `"partitions"` and `"partition_groups"` to `shuffle()` in `test-engine-inputs.R`.

---

#### 7. Cessation growth with equal reference ages (`growth_ref_age_1 == growth_ref_age_2`) passes `opal_setup()` and fails with `NaN` at build (**verified**)
- **Location**: [opal-setup.R:1203-1212](R/opal-setup.R)
- **Failing input & behaviour**:
  ```r
  cfg <- engine_config(engine_biology(growth_form = "cessation"))
  cfg$parameters$init[cfg$parameters$parameter %in% c("growth_ref_age_1", "growth_ref_age_2")] <- 3
  s <- opal_setup(cfg)          # passes without error!
  opal_build(opal_obj(s))       # Error (opal_start_not_finite): lp_cpue, lp_lf, harvest rates NaN
  ```
  `.opal_setup_check_growth_values()` checks `a1 == a2` only for growth forms in `with_k` (those requiring `"growth_k"`, i.e. `"von_bertalanffy"` and `"richards"`), skipping `"cessation"`. Although `.growth_cessation()` itself does not divide by `A2 - A1`, `get_sd_at_age()` interpolates `CV` or `SD` between `(L1, L2)` / `(A1, A2)` (`1 / (L2 - L1)` or `1 / (A2 - A1)`), producing `NaN` SDs across ages (`biology()` already rejects `A1 == A2` for cessation, and [CONFIG-SPEC.md:2631](dev/CONFIG-SPEC.md) lists *"equal growth reference ages"* under `setup_parameter_value` unconditionally).
- **Suggested fix**: Check `a1 == a2` across all growth forms that take `growth_ref_age_1` and `growth_ref_age_2` (`"von_bertalanffy"`, `"richards"`, and `"cessation"`).

---

#### 8. `.opal_engine_phases()` returns a non-`NULL` list of `NA`s instead of `NULL` when `phase > 1` is on fixed or mapped-off rows (**verified**)
- **Location**: [engine-inputs.R:288-292](R/engine-inputs.R)
- **Failing input & behaviour**:
  ```r
  cfg <- engine_config()
  cfg$parameters$phase[cfg$parameters$parameter == "length_comp_theta"] <- 2L
  cfg <- weights(cfg, "length_composition", use = FALSE)
  opal:::.opal_engine_inputs(cfg)$phases
  # $log_lf_tau
  # [1] NA NA
  ```
  (Same result if `estimate = FALSE` and `phase = 2L` on any parameter while `cfg$phases` is empty.) Line 288 computes `late <- unique(rows$name[rows$phase %in% setdiff(rows$phase, c(NA, 1L))])` without checking `rows$estimate`, violating the function's contract (`# NULL without phases`) and differing from `.opal_setup_free_phases()` ([opal-setup.R:1747](R/opal-setup.R)), which filters by `est`.
- **Suggested fix**: Change line 288 to `late <- unique(rows$name[rows$estimate & rows$phase %in% setdiff(rows$phase, c(NA, 1L))])`.

---

#### 9. `setup_bias_adjustment` message is silently skipped when `inputs` is `NULL` (**verified**)
- **Location**: [opal-setup.R:140](R/opal-setup.R), [bias-adjustment.R:704-719](R/bias-adjustment.R)
- **Failing input & behaviour**:
  ```r
  s_grid    <- opal_setup(engine_config())         # emits "setup_bias_adjustment"
  s_no_grid <- opal_setup(engine_config_at_age())  # omits "setup_bias_adjustment"
  ```
  Also omitted when `n_len == n_age` with a biology vector at length (`inputs` is `NULL`). `.opal_setup_check_terminal_mortality()` and `.opal_setup_message_grid_short()` were moved onto `engine_inputs`, whereas `.opal_setup_message_bias_adjustment(cfg, inputs)` still reads `inputs` and returns early when `is.null(inputs)`. Decision 11 exempts missing catch timing and `tails = "truncate"` when `inputs` is `NULL`, not `setup_bias_adjustment`.
- **Suggested fix**: Compute `.opal_setup_message_bias_adjustment()` from `engine_inputs` (and `cfg$parameters` for `recruitment_bias_adjustment` until part 2 adds `settlement` / `deviation_map`) so models with `inputs = NULL` receive the same setup diagnostic.

---

#### 10. Test coverage gaps and shared-helper circularity in `test-engine-inputs.R` and `test-spec-298-state.R` (**verified**)
- **Location**: [test-engine-inputs.R:95-225](tests/testthat/test-engine-inputs.R), [test-spec-298-state.R:106-301](tests/testthat/test-spec-298-state.R)
- **Verified mutations that pass 100% of both test files**:
  1. Mutating `.opal_engine_steps()` so `year <- 9999L`, `t_start <- -1`, `dt <- 99` produces **0 failures** in both `test-spec-298-state.R` and `test-engine-inputs.R` (`expect_equal_adapter()` only checks `nrow(e$steps)`, and `test-spec-298-state.R` never inspects `steps`).
  2. Mutating `.opal_parameter_random()` to always return `FALSE` (so `e$random` is always `character(0)`) produces **0 failures** in both files — no test in either file sets `random = TRUE`.
  3. Empty `initial_removals` was corrupt (`lengths = c(0, 0, 1)`, Finding 1) on almost every test model without a single assertion catching it.
- **Tables/fields compared only against code sharing the same helper (and absent from `test-spec-298-state.R`)**:
  - `map`: `.opal_engine_parameters()` and `.opal_adapter_parameters()` both call `.opal_parameter_map()`, and `test-spec-298-state.R` has no test for `map` (`estimate = FALSE`, `share` within/across versions, `by_mirror()`).
  - `random`: both call `.opal_parameter_random()`; untested when non-empty in both files.
  - `options$lambda_*`: both call `.opal_scalar_lambda()`; `test-spec-298-state.R` only checks the default `1` (never `use = FALSE` -> `0` or custom `lambda`).
  - `k_mult_ages` / `.opal_engine_growth_at_start()`: both call `.opal_k_multiplier_ages()` (which hid Finding 2), and `.opal_engine_growth_at_start()$sd` is never directly asserted in either file.
  - `selectivity` & `priors` conversions: `.opal_engine_values()` and `.opal_engine_priors()` share `.opal_sel_rows_to_engine()`, `.opal_sel_priors_to_engine()`, and `.opal_prior_to_engine()` with the adapter (`test-spec-298-state.R` hand-checks `logistic`/`double_normal` values and `lognormal` priors on `B0`/`growth_k`, which is good, but does not hand-check `selectivity` priors, `initial_removals`, `initial_ages`, `length_bins`, or `phases`).
- **Suggested fix**: Add independent hand-worked assertions in `test-spec-298-state.R` covering `steps` columns, `length_bins`, `map` (fixed, shared, mirrored), non-empty `random` (and `bounds` retaining random-effect elements), `phases` (both forms), `initial_removals` (empty and non-empty, checking `inherits(..., "data.frame")` and column lengths), `initial_ages`, `options$lambda_*` with `use = FALSE`, and `.opal_engine_growth_at_start()$sd`.

---

### Nits

#### 11. `initial_ages$bias_adjustment` has type `logical` (`logical(0)`) instead of `double` when empty (**verified**)
- **Location**: [engine-inputs.R:370](R/engine-inputs.R)
- **Failing input & behaviour**: On any model without `initial_deviation` rows (e.g. `s298_config()`, `opal_baseline`), `typeof(opal:::.opal_engine_inputs(cfg)$initial_ages$bias_adjustment)` is `"logical"` because `ifelse(is.na(numeric(0)), 0, numeric(0))` returns `logical(0)`.
- **Suggested fix**: Replace `ifelse(is.na(b), 0, b)` with `replace(as.numeric(b), is.na(b), 0)`.

---

#### 12. `.opal_setup_check_growth_ages()` prints `"1, 2, ..., 2 years"` (`n_age = 2`) or `"1, NA, ..., 1 years"` (`n_age = 1`) (**verified**)
- **Location**: [opal-setup.R:1232-1233](R/opal-setup.R)
- **Failing input & behaviour**: `biology(..., n_age = 2)` is valid (`n_age >= 2`); with `growth_ref_age_1 = 1.5` and K multipliers, setup reports `not the age of an age class (1, 2, ..., 2 years)`. If `n_age` is edited to `1L` in `cfg$settings`, `classes[2L]` is `NA` and setup reports `(1, NA, ..., 1 years)`.
- **Suggested fix**: Format `ages` by `length(classes)`: `1` -> `"1 years"`, `2` -> `"1 and 2 years"`, `3` -> `"1, 2 and 3 years"`, `>= 4` -> `"1, 2, ..., n years"`.

---

#### 13. `.opal_setup_check_terminal_mortality()` checks only `biology[1L, ]` and reads only `engine$constants$M` (**verified**)
- **Location**: [opal-setup.R:1277-1279](R/opal-setup.R)
- **Failing input & behaviour**: Below setup (or once per-step / per-partition `natural_mortality` versions are enabled), a second biology row whose `natural_mortality` version has `M[n_age] == 0` produces no diagnostic because line 1277 hardcodes `engine$biology$natural_mortality[1]`. Also, if `natural_mortality` is estimated in a later stage (moving `M` from `engine$constants` to `engine$parameters`), `engine$constants$M` will be `NULL`.
- **Suggested fix**: Loop over `unique(engine$biology$natural_mortality)` and look up `M` in `c(engine$parameters, engine$constants)`, mirroring `.opal_engine_growth_at_start()`.

---

#### 14. Readability for a fisheries scientist and temporary/unused surface in `R/engine-inputs.R` (**code inspection**)
- **Location**: [engine-inputs.R:84-116](R/engine-inputs.R), [engine-inputs.R:180-186](R/engine-inputs.R), [engine-inputs.R:390-436](R/engine-inputs.R)
- **Assessment**:
  - Overall, `R/engine-inputs.R` is compact (436 lines), follows one-function-per-table structure, and cites `ENGINE-SPEC` / `CONFIG-SPEC` rules clearly.
  - **Readability friction**: `paste(..., sep = "\r")` composite-key matching appears in 8 places (plus space-pasted partition indices in `.opal_engine_biology()`), and `.opal_engine_version_names()` interleaves a vectorised fast path (`each()`) with a manual run-length-encoding loop (`new <- c(TRUE, ...)`). Extracting a two-line `.opal_key(...)` helper would make the table joins much easier for a stock-assessment scientist to scan.
  - **Items the runtime engine will not need**:
    1. `.opal_engine_growth_at_start()` ([engine-inputs.R:390-436](R/engine-inputs.R)) is used only by setup diagnostics (`.opal_setup_check_terminal_mortality()`, `.opal_setup_message_grid_short()`) and duplicates growth evaluation that #299's engine curves will compute; add a `# Replaced by #299` comment as in [config-biology.R:576](R/config-biology.R).
    2. `version_index` is needed in setup (and part 2's event/record builders) to resolve versions per `(quantity, target, partition, step)`, whereas the event walk itself (`ENGINE-SPEC` 4.2) reads integer `biology` and `selectivity` row numbers directly off the event/record tables — worth clarifying whether `version_index` stays in `engine_inputs` for post-fit output helpers or is build-time only.
    3. Leftover unused optional parameter rows on a version in `cfg$parameters` (e.g. `growth_L1`, `growth_L2`, `growth_k` on a `cessation` growth version created via `biology()`, or a leftover `growth_richards_b` which `.opal_setup_check_row_counts()` allows) are carried into `parameters`/`constants` and `version_values` even when the version's active `form` does not declare them.

---

## Design Questions

1. **Should `versions$basis` be mandatory (`"age"` or `"length"`, never `NA`) on all `"vector"` versions in `opal_setup()`?**
   `ENGINE-SPEC` sections 1 and 3.3 state that a biological vector's `basis` decides whether it is at age or at length and its length is never used to guess, yet `.opal_check_structure()` still permits `basis = NA`, leading to Finding 4.
2. **How should `biology` represent partition membership when biology versions vary across multiple or partial partition groups?**
   `ENGINE-SPEC` section 3.3 notes that all partitions share one group in stage 1b and defers sex-specific biology indexing to stage 11a, whereas `.opal_engine_biology()` already computes `partition_set` and aborts if an induced partition subset is not in `cfg$partition_groups` (Finding 3). Should `.opal_engine_biology()` synthesize missing partition sets into `partition_sets`, or index biology per `(step, partition)`?
3. **Should `.opal_setup_check_length_grid()` consider only compositions inside the calendar (and/or with `use = TRUE`)?**
   `opal_config()` already ignores out-of-calendar compositions when deciding whether to build a default length grid, whereas `.opal_setup_check_length_grid()` requires length bins for them anyway (Finding 5).

---

## What Was Checked and Found Clean

- **PR test suite (`NOT_CRAN=true`)**: Ran `testthat::test_local(filter = '^(engine-inputs|spec-298-state|length-grid|opal-setup|opal-setup-catalogue|opal-config|opal-legacy)$')` -> `FAIL 0 | WARN 0 | SKIP 2 | PASS 5258` (the 2 skips are `OPAL_EXTENDED_TESTS`).
- **A/B differential verification against `59bd47ab` (separate worktree `../opal-before-298`, separate R 4.6.2 processes)**:
  - **Bundled models** (`opal_baseline`, `opakapaka`, `wcpo_bet`, `io_yft`), both raw imports and verb-edited (`parameter_values()` forcing table recomputation): `setup$inputs`, `setup$messages`, RTMB objective `fn(par)`, and gradient `gr(par)` matched `59bd47ab` **bit-for-bit** (`fn_diff = 0`, `max_gr_diff = 0`).
  - **Helper speedups (`.opal_catch_steps()` and unit conversions)**: Tested split catch rows across model years (`year_start_month = 10` on `dt = 0.25` and `year_start_month = 7` on `dt = 1/12`), catch partly outside the calendar, zero-catch rows, non-split catch wholly outside the calendar, multiple pulses per fleet/step with step-specific overrides, missing catch timing errors, and mixed observation units (`t`, `kg`, `lb`, `n`, `1000s`, `weight`, `mm`, `in`) — `setup$inputs`, `setup$messages`, `fn(par)`, `gr(par)`, and error classes/texts matched `59bd47ab` identically (`fn_diff = 0`).
  - **Decision 12 (`min_age / dt` rounding)**:
    - Verified across 36 non-K-multiplier configurations with `dt` in `{1/12, 2/12, 4/12}` and `min_age = first * months / 12` (`first` in `{1, 3, 5, 7, 10, 11}`, with both `selectivity_length` and `selectivity_age` `"logistic"`/`"double_normal"`): `fn_diff = 0` and `gr_diff = 0` vs `59bd47ab` (well within `2e-13`).
    - Verified across K-multiplier configurations with `dt` in `{1/12, 2/12, 3/12, 4/12, 6/12, 1}`: unaffected models had `fn_diff = 0`, while every previously broken `1`-, `2`-, and `4`-month model (`first = 5`, where `59bd47ab` duplicated the first multiplier as `0.85, 0.85, 1.15`, and `first = 7`, where `59bd47ab` aborted looking for element `0`/`1`) now places the exact multipliers `0.85, 1.15, 1.25` at `first + index - 1` (including imported 0.2.0 models edited with a verb).
- **Spec & catalogue text conformance (`dev/CONFIG-SPEC.md` 9.4 & 9.5)**: Verified exact condition classes, phases, and message strings for `setup_setting` (`growth_plus_group = "ss3_approximation"`), `setup_length_grid_missing` (singular `"needs"` vs plural `"need"`), `setup_new_engine_only`, `setup_inputs_unavailable`, `setup_parameter_value` (growth reference ages and K-multiplier ages), `setup_reference` (fleet without selectivity in both `opal_setup()` and `init_from()`), and removal of `stage_vector_basis`.
- **State tables vs adapter**: Checked mirrors (`by_mirror()` held once in `versions` and `par_sel`), `share` labels within and across versions (`io_yft` and custom configs), catchability split by step (`by_blocks()`), recycled legacy per-index `log_cpue_q`, `prior_mapped_only = TRUE/FALSE` + `.opal_engine_map_constants()` recomputation, random effects (`e$random` and `e$bounds` keeping all elements while `inputs$bounds` drops random blocks), and `cessation` growth with minimal required rows.

## What Was Not Run

- Test files outside the requested filter (`^(engine-inputs|spec-298-state|length-grid|opal-setup|opal-setup-catalogue|opal-config|opal-legacy)$`), such as `test-opal-setup-fuzz.R`, plotting tests, and MCMC/projection tests.
- The 2 extended tests gated behind `OPAL_EXTENDED_TESTS=true`.
- Full `R CMD check` and `covr` package coverage builds.

## System and R Version

- **R version**: `R version 4.6.2 (2026-10-29 ucrt)` (`x86_64-w64-mingw32`), `Rscript` at `%USERPROFILE%\AppData\Local\Programs\R\R-4.6.2\bin\Rscript.exe` (with locked project library restored via `.github/scripts/setup-r-env.R`: `renv 1.3.1`, `RTMB 2.0`, `TMB 1.9.25`).
- **System**: Windows 10/11 x64 (`Windows 10 x64 build 26100`), PowerShell (`pwsh`).
