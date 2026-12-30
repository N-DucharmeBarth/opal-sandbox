# Code Review: `tmp-304-length-grid-tails` (`c8b95748...fda19068`, issue #304)

Reviewed commit `fda19068` against `c8b95748` in R 4.6.2 (`devtools::test(filter = "length-grid-tails|length-within-age|engine-curves|setup-catalogue|config-summary")`: 873/873 passing).

---

## Blocking

### 1. `opal_from_legacy()` fecundity at age is mistaken for `opal_config()`'s default fecundity — emitting a false setup message whose copied command overwrites user data, and overwriting imported fecundity in `setting()`

- **Location:** `R/opal-names.R:100-118`, `R/opal-setup.R:2206-2211`, `R/opal-verbs.R:1480-1483` (with `R/opal-legacy.R:600-604`)
- **Status:** Verified (R 4.6.2)
- **Concrete failing input & what happens:**
  `opal_from_legacy()` stamps every imported row — including user-supplied `data$fecundity` at age — with `origin = "preset"`. `.opal_fecundity_of_other_tails(cfg)` accepts `p$origin[rows] %in% c("default", "preset")` and checks neither `is.null(cfg$legacy)` nor `length(mids) == n_age`:
  ```r
  inp <- opaka_quickstart_inputs()
  d <- inp$data; p <- inp$parameters
  d$growth_plus_group_adjust <- FALSE
  mu <- get_growth(d$n_age, d$A1, d$A2, exp(p$log_L1), exp(p$log_L2), p$log_k)
  sd_a <- get_sd_at_age(mu, exp(p$log_L1), exp(p$log_L2), p$log_CV1, p$log_CV2)
  len_lower <- d$len_bin_start + (seq_len(d$n_len) - 1) * d$len_bin_width
  wt_l <- d$lw_a * (len_lower + d$len_bin_width / 2)^d$lw_b

  # Case A: 0.2.0 data$fecundity came from an SS3 accumulated ALK (n_len = 17, n_age = 44)
  d$fecundity <- as.numeric(t(opal:::.opal_accumulated_key(len_lower, mu, sd_a)) %*% wt_l)
  cfg <- opal_from_legacy(d, list(first_year = 1949, dt = 1), p, inp$map)
  opal_setup(cfg)
  ```
  1. **Case A (untouched legacy import):** Even though `length_grid_tails` was never changed and `n_len` (17) != `n_age` (44), `opal_setup(cfg)` emits `setup_fecundity_length_grid_tails`:
     > `The default fecundity at age was calculated for another value of length_grid_tails, so spawning output is not mature biomass. Correct it with cfg <- setting(cfg, "length_grid_tails", "renormalise").`
     Running that copied call overwrites the imported `data$fecundity` in `cfg$parameters$init`, breaking the legacy import.
  2. **Case B (`setting()` overwrites imported fecundity):** With `d$fecundity <- as.numeric(t(get_pla(len_lower, len_lower + d$len_bin_width, mu, sd_a)) %*% wt_l)` (`n_len = 17`, `n_age = 44`), calling `setting(cfg, "length_grid_tails", "accumulate")` silently overwrites the user's imported `fecundity` rows even though `opal_config()` did not write them and `n_len != n_age`.
- **Suggested fix:** In `.opal_fecundity_of_other_tails(cfg)`, guard with `if (!is.null(cfg$legacy)) return(NULL)` and require `identical(length(mids), as.integer(.opal_setting(cfg, "n_age")))`, matching the exact condition in `R/config-biology.R:441` under which `opal_config()` writes a default fecundity at age.

---

## Should-Fix

### 2. `setting()` recalculates default fecundity to the wrong curve when `growth_plus_group = "ss3_approximation"` or `growth_k_multiplier` was set

- **Location:** `R/opal-names.R:86-94`, `R/opal-names.R:100-118` (via `R/config-defaults.R:409-424` and `R/config-biology.R:576-590`)
- **Status:** Verified (R 4.6.2)
- **Concrete failing input & what happens:**
  `.opal_mean_over_lengths()` delegates to `.opal_config_growth_curve()` -> `.opal_growth_curve()`, which calls `get_growth()` without `plus_group_adjust` or `log_k_mult` / `k_mult_ages`:
  ```r
  cfg <- engine_config(engine_biology(fecundity = NULL), engine_data(compositions = FALSE),
                       length_bins = c(start = 40, width = 5, count = 6))
  cfg <- setting(cfg, "growth_plus_group", "ss3_approximation")   # or engine_multipliers(cfg, 2:4)
  cfg <- setting(cfg, "length_grid_tails", "accumulate")
  ```
  1. Although growth was changed since `opal_config()` (violating the documented rule *"unless growth or the length-weight relationship was changed since"*), `.opal_fecundity_of_other_tails()` does not see the change (`same(other)` is `TRUE`) and recalculates `fecundity`.
  2. Worse, the recalculated `fecundity` uses the unadjusted growth curve (`fecundity[6] = 3.058686` vs engine `weight[6] = 3.069845` under `"ss3_approximation"`; `fecundity[2:6] = c(0.868, 2.069, 2.860, ...)` vs engine `weight[2:6] = c(0.818, 1.664, 2.622, ...)` with K multipliers `c(0.9, 1.1, 1.2)` at ages `2:4`), leaving `fecundity != weight` with no setup message.
- **Suggested fix:** Pass `plus_group_adjust = identical(.opal_setting(cfg, "growth_plus_group"), "ss3_approximation")` and any `growth_k_multiplier` rows (or evaluate growth via `.opal_growth_von_bertalanffy` / form registry) in `.opal_config_growth_curve()`. Then `other` reflects the current growth configuration (so `same(other)` is `FALSE` when growth changed since `opal_config()`, and `.opal_spawning_is_biomass()` and `.opal_per_recruit()` also see the actual growth curve).

### 3. `.opal_fecundity_of_other_tails()` ignores `spawning_potential` and `version_map`, causing both a false message and silent failure to update active default fecundity

- **Location:** `R/opal-names.R:100-118`, `R/opal-setup.R:2206-2211`
- **Status:** Verified (R 4.6.2)
- **Concrete failing input & what happens:**
  Unlike `.opal_spawning_is_biomass()` directly above it (`R/opal-names.R:48-67`), `.opal_fecundity_of_other_tails()` neither checks `spawning_potential` nor filters `cfg$parameters` / `cfg$versions` to versions in `cfg$version_map`:
  1. **False message when `spawning_potential` is active:**
     ```r
     cfg <- engine_config(engine_biology(fecundity = NULL), engine_data(compositions = FALSE),
                          length_bins = c(start = 40, width = 5, count = 6))
     cfg <- form(cfg, "spawning_potential", form = "vector", basis = "age")
     cfg$parameters <- rbind(cfg$parameters, opal:::.opal_parameter_rows(
       "spawning_potential", "spawning_potential", 1:6, 1, version = "base", index = 1:6, origin = "user"))
     cfg$settings$value[cfg$settings$setting == "length_grid_tails"] <- list("accumulate")
     opal_setup(cfg, engine = "event_walk")
     ```
     Setup emits `setup_fecundity_length_grid_tails` (*"...so spawning output is not mature biomass. Correct it with..."*), even though `.opal_engine_biology_at_age()` (`R/engine-curves.R:295`) ignores `fecundity` completely when `spawning_potential` is present.
  2. **Default fecundity left on the old rule without update or message when an unmapped version exists:** On the same `cfg`, adding an unmapped `"unused_fec"` version to `cfg$versions` and `cfg$parameters` causes `setting(cfg, "length_grid_tails", "accumulate")` to skip updating the active `"base"` fecundity, and `opal_setup(cfg, engine = "event_walk")` emits no `setup_fecundity_length_grid_tails` message.
- **Suggested fix:** Reuse the `used_versions()` / `rows()` filtering pattern of `.opal_spawning_is_biomass()` in `.opal_fecundity_of_other_tails()`, and return `NULL` when `nrow(rows("spawning_potential")) > 0L`.

### 4. `.opal_accumulated_key()` produces `NaN` values and `NaN` AD gradients when `sd[a] == 0` (reachable under linear-CV growth variability)

- **Location:** `R/engine-curves.R:212-224`
- **Status:** Verified (R 4.6.2)
- **Concrete failing input & what happens:**
  Under `growth_variability = "cv"`, `cv_a` is extrapolated linearly past `L2` without clamping (`R/growth.R:483`), so when `CV2 < CV1` an estimated curve can pass continuously from `sd[a] > 0` through `sd[a] == 0` to `sd[a] < 0` (the case `.opal_accumulated_key()` explicitly accommodates via `abs(sd[a])`):
  ```r
  opal:::.opal_accumulated_key(c(20, 40, 60), c(30, 40, 50), c(0, 0, 0))
  #      [,1] [,2] [,3]
  # [1,]    1  NaN    0
  # [2,]    0  NaN    1
  # [3,]    0    0    0

  tp <- RTMB::MakeTape(function(s) sum(opal:::.opal_accumulated_key(c(20, 40, 60), 30, s) * c(1, 2, 4)), 1)
  tp$jacobian(0)  # NaN (even when mean != lower[i])
  ```
  At `sd[a] == 0`, any age whose mean coincides with an interior bin edge gives `0 / 0 = NaN` in `key[, a]`, and even when `mean[a]` is strictly inside a bin (`mean = 30`), the RTMB tape Jacobian wrt `sd` is `NaN` (`dnorm(±Inf) * (±Inf)`).
- **Suggested fix:** Floor the denominator smoothly or via an AD-safe `max(|sd|, eps)` with `eps = 1e-30` (not `.Machine$double.xmin`, whose reciprocal overflows `double` to `Inf`):
  `denom <- 0.5 * (abs(sd[a]) + 1e-30 + abs(abs(sd[a]) - 1e-30))`
  Verified on `RTMB::MakeTape`: exact to the last bit for all `|sd[a]| >= 1e-30`, and finite with Jacobian `0` at `sd = 0` both inside bins (`m = 30`) and on bin edges (`m = 40`).

### 5. False `setup_mortality_length_bins` message under `"accumulate"` when `SD` is very large

- **Location:** `R/opal-setup.R:1516-1521`, `R/opal-setup.R:1531-1533`
- **Status:** Verified (R 4.6.2)
- **Concrete failing input & what happens:**
  ```r
  cfg <- engine_mortality_at_length(
    setting(engine_config(engine_biology(growth_cv = c(1e11, 1e11)),
                          engine_data(compositions = FALSE),
                          length_bins = c(start = 10, width = 10, count = 9)),
            "length_grid_tails", "accumulate"),
    seq(0.4, 0.2, length.out = 9))
  s <- opal_setup(cfg, engine = "event_walk")
  ```
  All 6 age classes have mean lengths (`20` to `86.7` cm) strictly inside the grid (`10` to `100` cm), but `on_bins$share < 1e-9` because half of each age's distribution lies below `10` cm (first bin, `M = 0.4`) and half lies above `100` cm (last bin, `M = 0.2`). Every age class actually gets `M = 0.3` (`0.5 * 0.4 + 0.5 * 0.2`). Because `.opal_setup_mortality_off_bins()` decides the end solely from `below <- on_bins$length[k] < mean(bins)`, it falsely reports:
  > `Natural mortality is given by length, and an age class with almost no fish within the length bins (10 to 100) gets that of the bin at the end: the first for age class 1 (mean length 20), the first for age class 2 (mean length 42.3), the last for age class 3 (mean length 58.7) ...`
  And if all ages have `mean < mean(bins)` (e.g. `L1 = 20, L2 = 45`), it advises only `"Start the length bins lower"`, which still leaves half the fish above `100` cm.
- **Suggested fix:** Classify each flagged age class using its actual lower-tail and upper-tail probabilities (`p_low = pnorm((bins[1] - mean) / abs(sd))`, `p_high = pnorm((bins[2] - mean) / abs(sd), lower.tail = FALSE)`): name `"the first"` when `p_high` is negligible, `"the last"` when `p_low` is negligible, and `"both end bins"` (advising widening both ends or checking `growth_cv` / `growth_sd`) when both tails hold fish.

### 6. False `setup_bins_grid_short` wording under `"accumulate"` when weight and/or selectivity are at age

- **Location:** `R/opal-setup.R:2171-2172` (and proposed catalogue text in `dev/CONFIG-SPEC.md:2783`)
- **Status:** Verified (R 4.6.2)
- **Concrete failing input & what happens:**
  ```r
  bio <- engine_biology(weight = data.frame(age = 1:6, value = 1:6),
                        maturity = data.frame(length = c(30, 50), value = c(0, 1)))
  cfg <- engine_config(bio, engine_data(compositions = FALSE),
                       length_bins = c(start = 10, width = 10, count = 5))
  cfg <- form(cfg, "selectivity_age", form = "logistic")
  cfg <- setting(cfg, "length_grid_tails", "accumulate")
  opal_setup(cfg, engine = "event_walk")
  ```
  Setup prints:
  > `The model length grid ends at 60 cm, below 107.9 cm (mean length + 2 SD of the oldest age); longer fish are counted in the last length bin, with the weight and selectivity of its middle. Extend the grid with opal_config(length_bins = ).`
  Neither weight nor selectivity comes from the last length bin's middle in this model — both are at age (`1:6` and `selectivity_age`), while `maturity` is what uses the length grid.
- **Suggested fix:** Either inspect `engine$biology` and `engine$selectivity` to name the quantities actually evaluated at length, or say *"longer fish are counted in the last length bin, with any quantities at length taken at its middle"* (and update the `*(proposed, #304)*` row of `dev/CONFIG-SPEC.md`).

### 7. Test gaps in `test-length-grid-tails.R`: `maturity` (`r$spawning`) is computed and never asserted, and the pre-#304 saved-object test leaves `length_grid_tails` in `x$config$settings`

- **Location:** `tests/testthat/test-length-grid-tails.R:167-202`, `tests/testthat/test-length-grid-tails.R:290-298`
- **Status:** Verified
- **Concrete failing input & what happens:**
  1. In `"weight, maturity, M and selectivity at length are those of the end bins' middle"` (`test-length-grid-tails.R:169-176`), `maturity = at_length(c(0.1, 0.5, 0.9))` is configured and `spawning = c(b$spawning)` is extracted (via partial matching to `b$spawning_potential`), but `r$spawning` appears in zero `expect_*()` calls on lines 189-202. If `maturity` / `spawning_potential` at length ignored `length_grid_tails` and called `get_pla()`, this test would still pass.
  2. In `"a saved model keeps the setting"` (`test-length-grid-tails.R:290-297`), the test simulates an object *"made before the setting existed"* by setting `x$engine_inputs$options$length_grid_tails <- NULL` on `tails_config(10, 9)`, which still has `length_grid_tails = "accumulate"` in `x$config$settings`. A real pre-#304 v7 object has no `length_grid_tails` row in `x$config$settings`. If `.opal_engine_options()` had called `.opal_setting(cfg, "length_grid_tails")` (`NULL`) instead of `.opal_length_grid_tails(cfg)` (`"renormalise"`), this test would still pass while a genuine pre-#304 object would pass `.opal_check_engine_inputs()` and fail inside `switch(NULL, ...)`.
- **Suggested fix:**
  1. Pass `with_maturity = TRUE` to `.opal_engine_curves(e$parameters, e, with_maturity = TRUE)`, store `maturity = c(b$maturity)` and `spawning = c(b$spawning_potential)`, and assert `expect_equal(r$maturity, by_age(r$key, c(0.1, 0.5, 0.9)), tolerance = 1e-12)`, `expect_equal(r$spawning, c(0, r$maturity[-1]), tolerance = 1e-12)`, and `expect_equal(results$accumulate$maturity[1], 0.1, tolerance = 1e-12)`.
  2. Also drop `length_grid_tails` from `x$config$settings` (`x$config$settings <- x$config$settings[x$config$settings$setting != "length_grid_tails", ]`) before sealing and testing `opal_build()`.

---

## Nit

### 8. `tolerance = 1e-8` on `same(now)` in `.opal_fecundity_of_other_tails()` prevents `setting()` from updating default fecundity when the two rules differ by `< ~1.5e-8`

- **Location:** `R/opal-names.R:116-117`
- **Status:** Verified (R 4.6.2)
- **Concrete failing input & what happens:**
  ```r
  bio <- biology(natural_mortality = 0.2, growth = c(L1 = 30, L2 = 70, k = 0.3, A1 = 1, A2 = 5),
                 growth_cv = 0.08, maturity = c(age_50 = 2, age_95 = 4),
                 length_weight = c(a = 1e-5, b = 3), steepness = 0.8, n_age = 6)
  cfg <- opal_config(engine_data(compositions = FALSE), dt = 1, catch_method = "harvest_rate",
                     biology = bio, length_bins = c(start = 10, width = 16.3, count = 6))
  cfg <- setting(cfg, "length_grid_tails", "accumulate")
  ```
  Because `all.equal(..., tolerance = 1e-8)` averages differences across all 6 ages, `same(now)` returns `TRUE` even though age 6 differs by `1.46e-8` relative (`> 1e-10` of ENGINE-SPEC R50), so `setting()` leaves `fecundity` un-updated.
- **Suggested fix:** Use a tighter tolerance (e.g. `1e-14`) for `same(now)` in `setting()` (or check `max(abs(now - p$init[rows])) > max(abs(other - p$init[rows]))` when `same(other)` holds), while keeping `1e-8` for `.opal_setup_message_old_fecundity()`.

### 9. `summary.opal_config()` will not list `length_grid_tails` on a pre-#304 saved configuration once the default preset switches to `"accumulate"`

- **Location:** `R/opal-config-summary.R:118-125`
- **Status:** Verified (R 4.6.2, with mocked `.opal_preset_length_grid_tails = c(default = "accumulate", legacy = "renormalise")`)
- **Concrete failing input & what happens:**
  On a `preset = "default"` configuration saved before `#304` (no `length_grid_tails` row in `cfg$settings`), `.opal_length_grid_tails(cfg)` evaluates to `"renormalise"`, which will differ from the preset's `"accumulate"` once the default engine switches. `opal_setup()` emits `setup_length_grid_tails`, but `summary(cfg)$settings` only scans existing rows of `cfg$settings` and omits `length_grid_tails`.
- **Suggested fix:** When `"length_grid_tails"` is absent from `s$setting` and `!is.null(of_preset)` and `.opal_length_grid_tails(cfg) != of_preset`, include `length_grid_tails = "renormalise"` in `summary(cfg)$settings`.

### 10. `.opal_length_key()` throws a raw `switch()` error on `NULL` / non-scalar `tails`, and `.opal_engine_check()` does not check `options$length_grid_tails`

- **Location:** `R/engine-curves.R:228-233`, `R/engine-checks.R:125-156`
- **Status:** Verified (R 4.6.2)
- **Concrete failing input & what happens:**
  `opal:::.opal_length_key(c(10, 20), c(20, 30), c(15, 25), c(2, 2), NULL)` throws R's `Error in switch(tails, ...) : EXPR must be a length 1 vector` instead of `.opal_length_key()`'s own internal error; and on an all-at-age `inputs` list (`length_bins = NULL`), `.opal_engine()` does not check `inputs$options$length_grid_tails` at all. (Also note `opal_check(x, scope = "mcmc")` calls `.opal_numeric_pass()` directly without `.opal_check_engine_inputs(x)`.)
- **Suggested fix:** Guard `if (!is.character(tails) || length(tails) != 1L || is.na(tails))` before `switch()` in `.opal_length_key()`, validate `options$length_grid_tails` in `.opal_engine_check()`, and call `.opal_check_engine_inputs(x)` for v7 objects in `opal_check()`.

---

## Design Questions (Non-Blocking)

1. **Retiring the `n_len == n_age` default-fecundity-at-age special case on the new engine:**
   `opal_config()` only writes default `fecundity` at `"age"` when `length(mids) == n_age` (`R/config-biology.R:441-450`) because 0.2.0's `resolve_bio_vector()` guesses basis from vector length. Unlike `fecundity` at `"length"` (used for every `n_len != n_age`), that fixed age vector drifts away from mature biomass whenever growth or `length_weight` is later edited or estimated. Once `#309` removes the 0.2.0 engine, keeping default `fecundity` at `basis = "length"` for all `n_len` would remove the need for `.opal_fecundity_of_other_tails()` and `setup_fecundity_length_grid_tails`.
2. **Silence when growth or `length_weight` changed before `setting(cfg, "length_grid_tails", ...)`:**
   As documented in commit `fda19068`, `setting()` leaves default `fecundity` at age untouched if growth or `length_weight` changed after `opal_config()`, and `opal_setup()` is also silent. Should `opal_setup()` emit an informational note whenever `fecundity` still has `origin = "default"` at `"age"` (with no `spawning_potential`) and no longer matches `weight` at age?
3. **Upper-tail precision beyond ~8.3 SD when `add_to_comp = 0`:**
   In `.opal_accumulated_key()`, `pnorm(z)` rounds to `1` in IEEE-754 double precision for `z > 8.29`, so upper-tail bin shares below `~5.5e-17` evaluate to `0` while symmetric lower-tail shares `pnorm(-z)` stay non-zero down to `z ~ 38.4`. This matches `get_pla()` and SS3's `cumd_norm` and is masked by default `add_to_comp = 1e-8`, only hitting the `1e-30` zero-prediction guard if `add_to_comp = 0` and observed fish lie > 8.3 SD above every age's mean.

---

## Checked and Found Clean

- **Bit-exact preservation under `"renormalise"` (Intended #1):** Both presets write `"renormalise"` via `.opal_preset_length_grid_tails`; configs missing `length_grid_tails` default to `"renormalise"` without emitting `setup_length_grid_tails`; `.opal_length_key(..., "renormalise")` delegates directly to `get_pla()` with identical results to the last bit across bundled models (`opaka`, `io_yft`, `opal_baseline`).
- **0.2.0 engine gate (Intended #2):** `opal_setup(cfg, engine = "0.2.0")` with `length_grid_tails = "accumulate"` sets `inputs = NULL`, emits `setup_new_engine_only` naming `opal_setup(cfg, engine = "event_walk")`, and `opal_obj(setup)` aborts with `setup_inputs_unavailable` naming the same call; `.opal_old_engine_runs()` in `R/opal-gate.R` also respects `.opal_adapter_limits()`.
- **Consistency across engine curves, compositions, partitions, and setup per-recruit defaults (Intended #3):** Verified that weight (from `length_weight` or vector at length, and `weight = "both"` alongside `length_weight` in `.opal_engine_selected_weight()`), maturity, fecundity, sex ratio, spawning potential, natural mortality, selectivity, selected weight (`length_within_age` both `"selected"` and `"average"`), length and weight compositions, multiple growth/variability versions, multiple partitions, 1-bin grids (`count = 1`), uneven bins, and `.opal_per_recruit()` (`B0` start) all use `.opal_length_key()` at bin midpoints and match independent loop calculations to `< 1e-12`.
- **Smoothness and AD gradients beyond grid ends:** Verified finite objectives, exact RTMB gradients against central finite differences, monotonicity, and zero-division-free column sums (`1` to `3e-16`) when ages lie far below or above the grid (`±1e6` cm) and when `growth_L1`, `growth_L2`, `growth_k`, `growth_cv_1`, `growth_cv_2` are estimated.
- **No message for a grid starting too high (Intended #4):** Confirmed no setup diagnostic fires solely for a high lower grid bound (except `setup_mortality_length_bins` as an informational message when `M` varies by length and an age has `< 1e-9` on the bins).
- **Pre-#304 saved `event_walk` (`v7`) objects (Intended #6):** Verified that `opal_read(file)` reads the stored object with checksum warning while `opal_read(file, rebuild = TRUE)`, `opal_build()`, `opal_rtmb()`, `opal_fit()`, `opal_report()`, and `opal_diagnose()` stop with `opal_engine_inputs_changed` and print a working recovery call (`x <- opal_obj(opal_setup(x$config, engine = "event_walk"))`).
- **Existing tests:** Confirmed no existing tests in `tests/testthat/` were loosened by the branch.
