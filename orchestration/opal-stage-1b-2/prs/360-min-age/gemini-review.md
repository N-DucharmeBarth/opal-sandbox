# Code Review: `tmp-360-min-age` (`925b6f48...991d1649`)

- **Environment:** R 4.6.2 (`x86_64-w64-mingw32`), detached `HEAD` at `991d1649`
- **Targeted test suite (`min-age|default-fecundity|growth|setup-catalogue|opal-legacy`):** `[ FAIL 0 | WARN 0 | SKIP 1 | PASS 1736 ]`

---

## Blocking

### 1. `opal_from_legacy()` and K-multiplier age helpers count `k_mult_ages` from `min_age` instead of `growth_first_age`, breaking valid 0.2.0 imports when `data$min_age != 1` and mislabelling multiplier ages (`verified`)

- **Locations:**
  - `opal-legacy.R:516-518` (`out$index <- as.integer(ctx$k_mult_ages - ctx$min_age + 1L)`)
  - `opal-legacy.R:1224-1226`
  - `engine-curves.R:36-38` and `engine-curves.R:200-201`
  - `config-defaults.R:420-421`
  - `opal-setup.R:1615-1622`
  - `opal-names.R:223-229`
  - Masked in tests by `helper-min-age.R:51-53`
- **Failing input & what happens:**
  In opal 0.2.0 (`model.R:141-147`), `opal_model()` calls `get_growth()` with its default `min_age = 1L`, so growth ages are always `1:n_age` regardless of `data$min_age`, and `.validate_growth_options()` (`growth.R:332-337`) requires `1 <= k_mult_ages <= n_age`. Class `k` (`1 <= k <= n_age`) has growth age `k` and shown age `(data$min_age + k - 1) * dt`.
  ```r
  src <- setup_quiet(engine_multipliers(engine_config(), 2:4))$inputs
  src$data$growth_cv_hold <- NULL

  # 1. Valid 0.2.0 model with min_age = 0, n_age = 6, k_mult_ages = c(2L, 4L, 6L)
  d0 <- src$data; d0$min_age <- 0L; d0$age_a <- 0:5; d0$k_mult_ages <- c(2L, 4L, 6L)
  opal_rtmb(opal_obj(d0, src$parameters, map = src$map))$fn()  # 375.6691 (works in 0.2.0)
  imp0 <- opal_from_legacy(d0, list(first_year = 2001, dt = 1), src$parameters, src$map)
  # imp0$parameters writes index = c(3L, 5L, 7L); opal_setup(imp0) fails on both engines:
  # Error (opal_setup_parameter_value): Parameter 'growth_k_multiplier' (version 'base',
  #   element 7) is outside 1-6 (age classes)

  # 2. Valid 0.2.0 model with min_age = 3, n_age = 6, k_mult_ages = c(2L, 3L, 4L)
  d3 <- src$data; d3$min_age <- 3L; d3$age_a <- 3:8
  opal_rtmb(opal_obj(d3, src$parameters, map = src$map))$fn()  # 375.1899 (works in 0.2.0)
  imp3 <- opal_from_legacy(d3, list(first_year = 2001, dt = 1), src$parameters, src$map)
  # imp3$parameters writes index = c(0L, 1L, 2L); opal_setup(imp3) fails with element 0 outside 1-6.

  # 3. Even when index stays in 1:6 (min_age = 0, k_mult_ages = 2:4):
  # 0.2.0 applies multipliers to classes 2:4 (shown ages 1, 2, 3), but imp writes index = 3:5
  # and .opal_row_elements() / opal_estimates() labels them as ages 2, 3, 4.
  ```
  `test-min-age-imports.R:58` missed this because `engine_source()` in `helper-min-age.R:52` shifted `source$data$k_mult_ages` by `first - 1` (had `engine_multipliers(cfg, 1:3)` been used, `engine_source(..., 0)` would have produced `k_mult_ages = 0:2`, which `opal_obj()` itself rejects).
- **Suggested fix:**
  Keep `growth_k_multiplier$index` as the 1-based age class (`1..n_age`), and convert between `index` and `k_mult_ages` using `first_growth_age` (`1` in 0.2.0; equal to `first_age` in all non-imported `opal_config()` models):
  - In `opal-legacy.R:518` and `opal-names.R:227`, set `out$index <- as.integer(round(ctx$k_mult_ages))` (since 0.2.0 counts growth ages from `1`, class `k` has `k_mult_ages == k` and shown age `(ctx$min_age + out$index - 1L) * ctx$dt`).
  - Pass `first_growth_age` instead of `first_age` to `.opal_k_multiplier_ages()` in `opal-legacy.R:1226` (also filtering `km` to `km$version %in% ctx$base_version$growth`), `engine-curves.R:37` (via `options$first_growth_age`), `config-defaults.R:421`, and `opal-setup.R:1616`.
  - Update `CONFIG-SPEC.md:2487` and remove `k_mult_ages + shift` from `engine_source()` in `helper-min-age.R:51-53`.

---

### 2. Missing `.opal_whole_steps()` on `A1, A2` in `.opal_config_sd_at_age()` and `.opal_init_cv_rule()` corrupts default fecundity at age (by `-44.8%` in repro) and triggers false `init_from()` messages for sub-annual `dt` (`verified`)

- **Locations:**
  - `config-defaults.R:573-574` (`.opal_config_sd_at_age()`)
  - `init-from-names.R:113-116` (`.opal_init_cv_rule()`)
- **Failing input & what happens:**
  Both engines snap `age / dt` with `.opal_whole_steps()` (`engine-inputs.R:500`, `opal-legacy.R:1544`), but `.opal_config_sd_at_age()` and `.opal_init_cv_rule()` divide raw doubles by `dt`. For `dt = 1/12` (and similarly `1/6`, `1/3`), `(7/12) / (1/12)` is `7 + 8.88e-16 > 7` while `(7 * dt) / dt` is `7 - 8.88e-16 < 7`:
  ```r
  # 1. Default fecundity at age (n_len == n_age == 7, dt = 1/12, A2 = 7/12):
  dat <- opal_data(fleets = data.frame(fleet = "a", type = "fishery", units = "t"),
                   catch = data.frame(fleet = "a", year = 2001, month = 1L, value = 10, units = "t"))
  bio <- biology(natural_mortality = 0.2, growth = c(L1 = 30, L2 = 80, k = 0.3, A1 = 1/12, A2 = 7/12),
                 growth_cv = c(0.05, 0.30), maturity = c(age_50 = 3/12, age_95 = 5/12),
                 length_weight = c(a = 1e-5, b = 3), steepness = 0.8, n_age = 7)
  cfg <- setting(opal_config(dat, dt = 1/12, catch_method = "harvest_rate", biology = bio,
                             length_bins = c(start = 0, width = 20, count = 7)),
                 "growth_plus_group", "ss3_approximation")
  e <- opal_setup(cfg, engine = "event_walk")$engine_inputs
  b <- .opal_engine_curves(e$parameters, e)$biology[[1]]
  e$constants$fecundity[7]  # 8.001887 (idx >= 7 + 8.88e-16 is FALSE -> SD 161.55 on line!)
  c(b$weight)[7]            # 14.50020 (engine snaps A2 to 7 -> held CV 0.30 -> SD 57.01)

  # 2. False init_from_cv_rule message when A1 = 1*dt, A2 = 7*dt (no classes outside!):
  # (7 * dt) / dt == 6.9999999999999991 < 7, so .opal_init_cv_rule() returns "held" instead of NULL,
  # and init_from(cfg_default_7, fit_legacy_6) falsely warns that cfg has ages outside [A1, A2].
  ```
  In addition, `value()` inside `.opal_config_sd_at_age()` (`config-defaults.R:563-566`) reads `p[p$parameter == parameter, ]$init[1]` without filtering by `.opal_rows_in_use(cfg, parameter)`, which can read an unused version when called from `.opal_per_recruit(cfg)`.
- **Suggested fix:**
  Wrap `age / dt` in `.opal_whole_steps()` in both `.opal_config_sd_at_age()` and `.opal_init_cv_rule()`, and use `.opal_rows_in_use(cfg, parameter)` in `.opal_config_sd_at_age()`.

---

### 3. `init_from()` reference-age message (`init_from_reference_ages`) never ends on monthly models (`digits = 6`), fires falsely on cessation growth, and suggests `parameter_values()` calls that fail `opal_setup()` (`verified`)

- **Location:** `init-from-names.R:86-105`
- **Failing inputs & what happens:**
  1. **Copied call does not end the message on `dt = 1/12`:** Line 98 formats both the prose and the `init = %s` code call with `digits = 6` (unlike `setup_growth_ages` at `opal-setup.R:1714`, which uses `digits = 15`). With `dt = 1/12`, `fit` at `min_age = 0` (`A1 = 1/12, A2 = 13/12`), and `cfg` at `min_age = 1/12` (`A1 = 2/12, A2 = 14/12`), `init_from(cfg, fit)` prints:
     ```r
     cfg <- parameter_values(cfg, "growth_ref_age_1", init = 0.0833333)
     cfg <- parameter_values(cfg, "growth_ref_age_2", init = 1.08333)
     ```
     Evaluating those exact calls leaves `abs(1.08333 - 13/12) = 3.33e-6 > 1e-8` (and `1.08333 / dt = 12.99996`, outside `.opal_whole_steps()`'s `1e-8` tolerance). Calling `init_from(cfg, fit)` again emits:
     > `init_from(): the lengths growth_L1 and growth_L2 of the fit are at the ages 0.0833333 and 1.08333 years, those of cfg at 0.0833333 and 1.08333 years, so growth is another curve than in the fit.`
  2. **False message on cessation growth:** Line 87 checks `moves <- "growth_L1" %in% named$elements$parameter && "growth_L1" %in% to$parameter`. Because `biology()` (`config-biology.R:733`) always writes fixed `growth_L1`, `growth_L2`, `growth_k` rows and `"cessation"` lists them as `optional` (`opal-forms.R:205`), `moves` is `TRUE` even when both `fit` (`age0_config(0, form = "cessation")`) and `cfg` (`age0_config(1, form = "cessation")`) use `"cessation"` growth — which ignores `growth_L1` and `growth_L2`, and whose curve is governed by `min_age + growth_age_offset`, not `A1, A2`.
  3. **Copied call fails `opal_setup()` when target requires class-aligned `A1`/`A2`:** Fitting VB growth with `min_age = 0, A1 = 0, A2 = 4` and passing it to `cfg <- engine_multipliers(engine_config(engine_biology(growth = c(L1 = 40, L2 = 80, k = 0.3, A1 = 1, A2 = 5)), min_age = 1))` prints `cfg <- parameter_values(cfg, "growth_ref_age_1", init = 0)`. Running that copied call and calling `opal_setup(cfg)` fails with `opal_setup_parameter_value`: `growth_ref_age_1 = 0 years, which is not the age of an age class (1, 2, ..., 6 years)`.
- **Suggested fix:**
  - Format `init =` in the suggested calls with `format(x, digits = 15)` (matching `opal-setup.R:1714`), keeping `digits = 6` for prose.
  - Gate `moves` on the active `growth` form (`form %in% c("von_bertalanffy", "richards")`) in `fit` and `cfg` rather than the dormant `growth_L1` row.
  - When `cfg` has K multipliers (for `A1`) or cessation growth, check whether `theirs + shift` is a valid growth age of `cfg`; if not (e.g. `0` on a `min_age = dt` model), advise rebuilding with `opal_config(..., min_age = 0)` rather than emitting a `parameter_values()` call that `opal_setup()` will reject.

---

## Should-Fix

### 4. `A1 > A2` is not caught by `opal_setup()` or `get_sd_at_age()`, causing `.hold_outside()` to evaluate `-x + young + old` between `A2` and `A1` (`verified`)

- **Locations:**
  - `growth.R:506-512` (`.hold_outside()`)
  - `opal-setup.R:1558-1565` (`.opal_setup_check_growth_values()`)
- **Failing input & what happens:**
  `biology()` requires `A2 > A1`, but `.opal_setup_check_growth_values()` only checks `steps(a1) == steps(a2)`. Setting `A1 > A2` via `parameter_values()` or table edit (or calling `get_sd_at_age()` directly with `A1 > A2`) passes `opal_setup()` on both engines with no error or warning:
  ```r
  get_sd_at_age(seq(20, 90, length.out = 8), 40, 70, log(0.1), log(0.2), A1 = 6, A2 = 3)
  # [1]  2.0000  3.0000  8.0000  8.3333  8.0000 14.0000 16.0000 18.0000

  cfg <- parameter_values(parameter_values(cvo_config(A = c(3, 6)), "growth_ref_age_1", init = 8),
                          "growth_ref_age_2", init = 3)
  s <- opal_setup(cfg, engine = "event_walk") # succeeds silently!
  # Mean lengths shrink (106.88 -> 55.6), and for idx in 3:7 both lo = (idx < 8) and hi = (idx >= 3)
  # are 1, so .hold_outside() computes -x + CV1 + CV2, swapping CV1 and CV2 at A2 and A1!
  ```
- **Suggested fix:**
  - In `get_sd_at_age()` (`growth.R:479`), require that `A1` and `A2` are either both `NULL` or both finite scalars with `A1 < A2` (currently passing only `A1 = 3` with `A2 = NULL` also silently ignores `A1`).
  - In `.opal_setup_check_growth_values()` (`opal-setup.R:1561`), reject `steps(a1) >= steps(a2)`.

---

### 5. `get_sd_at_age()` returns `NaN` outside ``A1, A2)` when `L1 == L2` due to `0 * NaN` in `.hold_outside()` (`verified`)

- **Location:** [growth.R:489-512`
- **Failing input & what happens:**
  ```r
  get_sd_at_age(rep(50, 5), 50, 50, log(0.1), log(0.1), A1 = 2, A2 = 4)
  # [1] NaN NaN NaN NaN NaN
  ```
  When `L1 == L2` (either in direct calls to `get_sd_at_age()` or if an optimizer visits `L1 == L2` / flat cessation growth), `cv_a` is `0 / 0 = NaN`, and `(1 - lo - hi) * NaN` evaluates `0 * NaN = NaN` even at `idx < A1` and `idx >= A2`, where the held CV (`CV1` or `CV2`) does not depend on `cv_a`.
- **Suggested fix:**
  Avoid multiplying `x` by `0` outside `[A1, A2)`: since `idx`, `A1`, and `A2` are non-AD constants, initialize `out <- lo * young + hi * old`, set `"[<-" <- ADoverload("[<-")`, and assign `inside <- idx >= A1 & idx < A2; out[inside] <- x[inside]`.

---

### 6. `.opal_cv_rule_v7()` and `.opal_init_cv_rule()` do not pair `growth` with `growth_variability` per version (`verified`)

- **Locations:**
  - `opal-compare-engines.R:105-112`
  - `init-from-names.R:109-123`
- **Failing input & what happens:**
  Per `dev/DESIGN.md` §7, multi-version `engine_inputs` pairs `growth` and `growth_variability` per row in `inputs$biology`, but `.opal_cv_rule_v7()` checks `"cv" %in% inputs$versions$form` globally and passes `sum(inputs$version_values$parameter == "log_k_mult")` (total K multipliers across *all* versions) to every `A1, A2` pair; `.opal_init_cv_rule()` does the same on `cfg`.
  ```r
  # Version 'base': variability = "sd", A = c(1, 9), K multipliers at 2:4
  # Version 'late': variability = "cv", A = c(1, 9), NO K multipliers
  # Neither version uses the CV-outside rule, yet both functions return "held" instead of NULL:
  .opal_cv_rule_v7(e_mv2)    # "held"
  .opal_init_cv_rule(cfg_mv2) # "held"
  ```
- **Suggested fix:**
  Check `(growth, growth_variability)` pairs in `inputs$biology` (and via `version_map` / `.opal_engine_biology()` for `cfg`) restricted to rows whose `growth_variability` version has `form == "cv"`, counting `log_k_mult` / `growth_k_multiplier` rows only on that pair's `growth` version.

---

### 7. `.opal_setup_message_grid_start()` inspects only `engine$biology[1L, ]` instead of all biology rows (`verified`)

- **Location:** `opal-setup.R:2516-2534`
- **Failing input & what happens:**
  Unlike `.opal_setup_check_length_at_age()` (`opal-setup.R:1661`), `.opal_setup_message_grid_start()` hard-codes `engine$biology$weight[1L]` and `engine$biology[1L, ]` (`dev/DESIGN.md` §7). When row 1 of `engine$biology` has `L1 = 45` (`min_age = 0`, age-0 mean length `27.5 cm` above `start = 10 cm`) and row 2 (`"late"`) has `L1 = 30` (age-0 mean length `4.97 cm`, entirely below `10 cm`), `.opal_setup_message_grid_start(cfg, e)` returns `NULL` and misses the off-grid age-0 class.
- **Suggested fix:**
  Check `any(is.na(engine$biology$weight))` in the early-return guard and loop over `seq_len(nrow(engine$biology))` (or unique `(growth, growth_variability)` pairs), reporting any row with `share < 1e-9 & length < start`.

---

## Nit

### 8. `parameter_values(cfg, "fecundity", init = c(0, rep(NA, 5)))` rejects mixed finite and `NA` vectors (`verified`)

- **Location:** `opal-verbs.R:1354-1357` and `opal-verbs.R:1386-1387`
- **Failing input & what happens:**
  Partial-default fecundity works when written element by element (`parameter_values(cfg, "fecundity", index = 1L, init = 0)`), and `opal_setup()` has a dedicated `setup_fecundity_part_default` message for it, but passing the full vector in one call — `parameter_values(fec_config(), "fecundity", init = c(0, rep(NA, 5)))` — errors with `init must be a finite number` because `restore` requires `all(is.na(init))`.
- **Suggested fix:**
  When `identical(parameter, "fecundity") && is.null(cfg$legacy)`, accept vectors of length `1` or `n` whose elements are each either finite or `NA` (not `NaN`), setting `origin` to `.opal_default_origin(cfg)` where `is.na(init)` and `"user"` where finite.

---

### 9. `.opal_rows_in_use()` treats unused rows of a versioned quantity as "in use" when `version_map` has zero rows for that quantity (`verified`)

- **Location:** `opal-names.R:48-56`
- **Failing input & what happens:**
  Line 52 uses `!length(used)` as a stand-in for "unversioned quantity". If `cfg$parameters` holds unused rows of a versioned quantity such as `spawning_potential` while `cfg$version_map` has no `spawning_potential` rows, `used` is `character(0)`, so `.opal_rows_in_use(cfg, "spawning_potential")` returns those unused rows. Before `opal_setup()`, `.opal_fecundity_state(cfg)` then returns `"other"` and `.opal_spawning_is_biomass(cfg)` returns `FALSE` (dropping the `"t"` unit on `B0` and the `Fecundity:` line in `print(cfg)` / `summary(cfg)`).
- **Suggested fix:**
  Test `is.na(p$version[i])` instead of `!length(used)`:
  ```r
  keep <- is.na(p$version[rows]) | mapply(function(q, v) v %in% .opal_versions_in_use(cfg, q),
                                          p$quantity[rows], p$version[rows])
  ```

---

### 10. Minor simplifications and test-coverage gaps (`verified`)

- **Locations:**
  - `opal-selectivity-units.R:115`: `x <- (min_age / dt + seq_len(n_age) - 1) * dt` can use `(.opal_first_age(cfg) + seq_len(n_age) - 1L) * dt`, matching `config-defaults.R:349` and avoiding unrounded `min_age / dt`.
  - `config-biology.R:591`: `.opal_fecundity_state()` calls `all(.opal_is_default_fecundity(cfg)[rows])` over the whole table after lines 588–590 already verified `is.null(cfg$legacy)` and `origin %in% c("default", "preset")`; `all(is.na(p$init[rows]) & !is.nan(p$init[rows]))` is simpler and clearer.
  - `test-min-age-imports.R:58`, `test-default-fecundity.R:106`, `test-growth-cv-outside.R:211`: adding monthly (`dt = 1/12`) tests for default fecundity at age and `init_from()`, plus an unshifted 0.2.0 import with `k_mult_ages = n_age` and `min_age = 0` / `3` on both engines, will prevent regressions on Findings 1–3.

---

## Design Questions (Non-blocking)

1. **`sel_double_normal()` on `selectivity_age` is slightly non-shift-invariant (`0.99 * x[j2]`):**
   In `selectivity.R:219` (and `.opal_start_double_normal()` at `config-defaults.R:371`), SS3 pattern 24 defines
   $$\text{peak}_2 = \text{peak} + \Delta x + \frac{0.99\, x_{n} - \text{peak} - \Delta x}{1 + e^{-b}}.$$
   When all ages shift by $+\text{dt}$ (`min_age = 0` vs `min_age = dt`), $0.99\,x_n$ shifts by $+0.99\,\text{dt}$ rather than $+\text{dt}$, changing $\text{peak}_2$ by $-0.01\,\text{dt}/(1 + e^{-b})$ (`diff_fn = 8.81e-4` at `dt = 1`, `4.96e-5` at `dt = 0.5`, `4.33e-5` at `dt = 0.25` on `age0_config` with `selectivity_age` `"double_normal"`, whereas `"logistic"` and `"double_richards"` agree to `0` / `1e-14`). Should `ENGINE-SPEC.md` R43 note age-based `"double_normal"` selectivity alongside `growth_plus_group = "ss3_approximation"` as a second SS3 formula that reads the numerical coordinate of the oldest class?

2. **Persistence of `growth_first_age = dt` after following `setup_growth_ages` advice:**
   On an imported model with `min_age = 0` and `growth_first_age = 1`, running the two suggested `parameter_values()` calls (`opal-setup.R:1716-1722`) silences `setup_growth_ages` (via `origin == "user"`), while `growth_first_age = 1` stays in `cfg$settings` so `cfg$parameters` stores `A1 = 2, A2 = 6` for lengths that now sit at shown ages `1` and `5`. Keeping `growth_first_age = 1` lets the 0.2.0 engine continue to run the import in stage 1a; when the 0.2.0 adapter is retired in stage 1b, should `growth_first_age` be retired or cleared once both reference ages are given on the `min_age` scale?

---

## Checked and Found Clean

- **Existing imported models (`Intended #7`):** Verified in R 4.6.2 by archiving base `925b6f48` and comparing against `991d1649` across all four bundled models (`opal_baseline`, `opakapaka`, `wcpo_bet`, `io_yft`): `.opal_adapter(cfg)` (with and without `cfg$legacy`) is `identical()` bit-for-bit, and `.opal_engine_inputs(cfg)` is `identical()` bit-for-bit apart from the added `options$growth_cv_outside = "line"` entry.
- **`min_age = 0` vs `min_age = dt` equivalence (`Intended #1` & `#2`):** Verified across `dt = 1`, `0.5`, and `0.25` for VB, Richards, and cessation growth (`growth_t50` and `growth_age_offset = -dt`), `"cv"` and `"sd"` variability, K multipliers on non-imported configs, biology vectors/curves at age, initial-state deviations, logistic and double-Richards age selectivity, `n_age` rule-of-thumb from `M`, `print()`, `summary()`, and `opal_estimates()` labels/ages; verified `opal_setup(cfg, engine = "0.2.0")` emits `setup_new_engine_only` with `inputs = NULL` and working `engine = "event_walk"` guidance.
- **Default fecundity lifecycle (`Intended #4`):** Verified `init = NA_real_` propagation on both engines across verb edits and direct table edits to growth, `length_weight`, `weight` vectors (at age and at length), `length_grid_tails`, `growth_plus_group`, K multipliers, `form()` resets, version copies, `opal_save()`/`opal_read()`, `init_from()`, `B0` units (`"t"` only while spawning output is mature biomass), pre-#435 numeric default detection (`setup_fecundity_not_weight` and its two copyable resolutions), and immutability of user-given, table-edited, and imported fecundities.
- **CV rule & non-positive starting length/SD checks (`Intended #5` & `#6`):** Verified against Stock Synthesis 3.30 (`npo-bsh`) output, across VB/Richards/cessation and both engines (including AD gradients with estimated `log_CV1`, `log_CV2` and K multipliers at `A2 = n_age`), `opal_from_legacy()` rejection of `growth_cv_hold = TRUE`, `opal_compare()` rule reporting, and error-vs-warning behavior of `setup_growth_length` and `setup_growth_sd` under `"default"` vs `"legacy"` presets.
