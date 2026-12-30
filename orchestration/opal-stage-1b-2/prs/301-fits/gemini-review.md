# Code Review: `tmp-301-fits` (`103bd2cf...42470ee1`)

**Environment:** R 4.6.2 (`NOT_CRAN = "true"`). Requested test filter (`values-v7|object-v7|opal-gate|spec-301|opal-phases|lambdas|attach-random`): `[ FAIL 0 | WARN 0 | SKIP 3 | PASS 2127 ]`.

---

## Blocking

### 1. Copied `parameter_values()` advice on `lambda = 0` breaks `opal_setup()` when a parameter is shared with an unrecorded/disabled target or across the 5-call cutoff (`verified`)
- **Where:** [R/lambdas.R:285-296] (`.opal_fix_calls()`), interacting with [R/opal-setup.R:1517-1540] (`.opal_setup_check_shares()`).
- **Failing input and what happens:**
  1. Build a two-index `v7` configuration where index `"cpue"` has `use = TRUE, lambda = 0`, index `"another"` has `use = FALSE`, and both share `catchability` via `share = "q_shared"` with `estimate = TRUE`:
     ```r
     data <- s301_config()$data
     data$indices <- rbind(data$indices, transform(data$indices, index = "another"))
     cfg <- engine_config(data = opal_data(data))
     cfg <- weights(cfg, "index", "cpue", lambda = 0)
     cfg <- weights(cfg, "index", "another", use = FALSE)
     cfg$parameters$share[cfg$parameters$parameter == "catchability"] <- "q_shared"
     x <- opal_obj(opal_setup(cfg, engine = "event_walk"))
     .opal_warn_unidentified(x)
     ```
  2. `.opal_warn_unidentified(x)` warns:
     `cfg <- parameter_values(cfg, "catchability", version = "cpue", estimate = FALSE)`.
     Because `"another"` has `use = FALSE`, it has no rows in `inputs$index_records`, so `uses[free, ]` only contains `"cpue"`.
  3. Copying and running that advised call sets `estimate = FALSE` on `"cpue"` only, leaving `"another"` at `estimate = TRUE`. Running `opal_setup(cfg, engine = "event_walk")` then aborts with `opal_setup_share_conflict`:
     `Parameter 'catchability' elements sharing 'q_shared' differ in estimate.`
  4. The identical failure occurs when two fleets share `length_comp_theta` (`share = "th_shared"`) and one fleet has `use = FALSE` or zero observations in the calendar (because `.opal_setup_check_shares()` checks `cfg$parameters$estimate` before `.opal_setup_effective_estimate()`), or when >5 unidentified calls exist and `utils::head(calls, 5L)` splits a `share` group across the 5-call cutoff.
- **Suggested fix:** Expand `rows` in `.opal_fix_calls()` to include every estimated row in `.opal_engine_parameter_rows()` (or `cfg$parameters`) that shares a `(quantity, parameter, share)` key (or `x$map` level) with any matched row, and keep shared groups together when truncating to 5 items.

---

### 2. Regression on the `0.2.0` engine: `.opal_warn_lambda_identifiability()` silently drops warnings for unidentified shared parameters (`verified`)
- **Where:** [R/lambdas.R:220-241].
- **Failing input and what happens:**
  - **Case A (multinomial compositions, `lf_switch = 1` / `wf_switch = 1`):** Take a two-fleet `0.2.0` model with `lf_switch = 1L` (multinomial, which never reads `log_lf_tau`), length-composition samples in fleet 2, `lambdas$lf = c(0, 1)`, and shared `map$log_lf_tau = factor(c(1, 1))`:
    ```r
    base <- small_opal_object(FALSE)
    d <- base$data
    d$n_fleet <- 2L
    d$lf_switch <- 1L
    d$lf_data <- data.frame(year = 1L, fleet = 2L, b1 = 5, b2 = 5)
    d$lambdas <- list(cpue = 1, lf = c(0, 1), wf = c(1, 1), rec = 1, init_rec = 1, prior = 1)
    p <- base$parameters; p$log_lf_tau <- c(0, 0)
    m <- base$map; m$log_lf_tau <- factor(c(1, 1))
    .opal_warn_lambda_identifiability(d, p, m)
    ```
    On `103bd2cf`, this warned for `"LF fleet 1"`. On `42470ee1`, `fitted_fleet("lf")` calls `.opal_composition_samples(data, "lf")$fleet`, which returns fleet `2` whenever `lf_switch > 0`—ignoring that multinomial (`lf_switch == 1`) does not use `log_lf_tau` at all (contrast `event_walk`, where `composition_records$dispersion` is `NA` for multinomial). `.opal_warn_lambda_identifiability()` returns `character(0)` with no warning, even though `log_lf_tau` has identically zero gradient everywhere.
  - **Case B (0-row `cpue_data` without `"index"` column):** When `data$cpue_switch = 1L`, `data$cpue_data` is a 0-row `data.frame(year = integer(), obs = numeric(), sd = numeric())` without an `"index"` column, `lambdas$cpue = c(1, 0)`, and `parameters$log_cpue_q = 0` (shared scalar), line 222 evaluates `data$cpue_data[["index"]] %||% 1L` to `1L`, falsely treating index 1 as fitted and suppressing the warning for `"CPUE index 2"`.
- **Suggested fix:** In `.opal_warn_lambda_identifiability()`, treat `"lf"` / `"wf"` fleets as informing `log_lf_tau` / `log_wf_tau` only when `isTRUE(data[[paste0(p, "_switch")]] > 1L)` (`2` = Dirichlet, `3` = Dirichlet-multinomial), and guard `fitted_index` with `nrow(data$cpue_data) > 0L` before falling back to `%||% 1L`.

---

### 3. On `v7` with integrated `initial_deviation` and no `initial_bias_adjustment` rows, `opal_fit()` muffles the working recipe and gives `parameter_values()` advice that errors (`verified`)
- **Where:** [R/bias-adjustment.R:819-837] and [R/opal-lifecycle.R:332-336] (with [R/lambdas.R:138-174]).
- **Failing input and what happens:**
  ```r
  cfg <- initial_state(s301_config(estimate = c("B0", "catchability")), deviations = TRUE)
  cfg <- s301_lognormal(cfg, "B0", 800, 0.5)
  p <- cfg$parameters[cfg$parameters$parameter != "initial_bias_adjustment", ]
  p$estimate[p$parameter == "initial_deviation"] <- TRUE
  p$random[p$parameter == "initial_deviation"] <- TRUE
  cfg$parameters <- p
  x <- opal_obj(opal_setup(cfg, engine = "event_walk"))
  fit <- opal_fit(x)
  ```
  (This also happens on configurations imported from legacy `0.2.0` objects that had `init_rdev_a` without `init_bias_adj_a`.)
  1. At fit start, `.opal_warn_bias_below_one(x)` fires `opal_bias_adjust_value` with `warned[["initial"]] == TRUE`.
  2. `.opal_muffle_init_note()` then muffles `opal_init_bias_adj_default`—the note in [R/lambdas.R:162-171] that explains how to add the missing `initial_bias_adjustment` rows via `initial_state(cfg, deviations = TRUE)$parameters` + `rbind()`.
  3. Because `v7` is `TRUE`, `.opal_bias_below_one()` omits `opal_update(data = )` and instructs the user **only** to run `parameter_values(cfg, "initial_bias_adjustment", init = 1)`, which immediately fails with:
     `Error: parameter_values(): no parameter 'initial_bias_adjustment' in the parameters table.`
- **Suggested fix:** When `v7` is `TRUE`, `warned[["initial"]]` is `TRUE`, and `!any(x[["config"]]$parameters$parameter == "initial_bias_adjustment")` (or `initial_ages` had no configured rows), either include the row-addition instructions in `.opal_bias_below_one()` or do not muffle `opal_init_bias_adj_default`.

---

## Should-Fix

### 4. `get_bounds()`, `check_bounds()`, and `check_estimability()` (marked `"works"` in `.opal_engine_functions`) crash on `v7` runtimes with zero fixed effects (`verified`)
- **Where:** [R/opal-gate.R:47-48], [R/parameters.R:179-228], [R/functions.R:32-55].
- **Failing input and what happens:** `v7` newly permits objects whose parameters are all fixed or random effects (`ENGINE-SPEC` R53; [tests/testthat/test-values-v7.R:335-366]), and `.opal_engine_functions` marks `get_bounds` and `check_estimability` as `"works"`:
  ```r
  cfg <- s301_config(rec_lambda = 1)
  cfg$parameters$estimate <- cfg$parameters$parameter == "recruitment_deviation"
  x0 <- s301_object(s301_random(cfg))
  r0 <- opal_rtmb(x0)
  get_bounds(r0, x0$parameters)
  check_estimability(r0)
  ```
  - `get_bounds(r0, x0$parameters)` (and `check_bounds(r0, numeric(0), numeric(0))`) crashes in `mutate(index = 1:n())` because `1:0` has length 2 (`Error in mutate(): ! index must be size 0 or 1, not 2`), and if `names(opt$par)` is `NULL`, `data.frame(par = names(opt$par), ...)` also errors on mismatched row counts (`0, 1`).
  - `check_estimability(r0)` emits `Warning: no non-missing arguments to max; returning -Inf` and crashes with `Error in eigen(List[["Hess"]]) : 0 x 0 matrix`.
- **Suggested fix:** In `get_bounds()` / `check_bounds()`, coerce `as.character(names(opt$par))` and use `seq_len(n())` so a 0-row `data.frame` is returned cleanly. In `check_estimability()`, guard `if (!length(ParHat))` and stop with a clear message (such as `opal_fit_nothing_estimated` or `"No fixed effects to check estimability."`).

---

### 5. `.opal_warn_unidentified()` on `v7` misses estimated `catchability`, `index_extra_sd`, and `theta` when `lambda = 0` (`use = TRUE`) and all observations lie outside the calendar or round/truncate to zero (`verified`)
- **Where:** [R/lambdas.R:257-282] and [R/lambdas.R:300-314].
- **Failing input and what happens:**
  ```r
  cfg <- s301_lognormal(s301_config(estimate = c("B0", "catchability")), "B0", 800, 0.5)
  cfg$data$indices$year <- 1990:1994
  cfg$data <- opal_data(cfg$data)
  cfg <- weights(cfg, "index", lambda = 0)
  .opal_warn_unidentified(opal_obj(opal_setup(cfg, engine = "0.2.0")))      # "CPUE index 1"
  .opal_warn_unidentified(opal_obj(opal_setup(cfg, engine = "event_walk"))) # character(0)
  ```
  Because all rows of `"cpue"` fall outside the 2001–2005 calendar, `.opal_setup_effective_estimate()` only auto-fixes parameters when `!use`, while `cfg$likelihood` still has `use = TRUE, lambda = 0`. Consequently, `log_cpue_q` remains free on the tape (`names(opal_rtmb(x)$par)` is `c("log_B0", "log_cpue_q")` with zero gradient everywhere, causing `opal_fit()` to fail `hessian_pd` / `estimable`), yet `inputs$index_records` has 0 rows so `.opal_weighted_uses()` omits `log_cpue_q` and `.opal_warn_unidentified()` stays silent. The same happens for `length_comp_theta` / `weight_comp_theta` when a fleet's composition rows lie outside the calendar or its Dirichlet-multinomial `sample_size` rounds to 0 (`R28`).
- **Suggested fix:** Augment `.opal_weighted_uses()` (or inspect `x[["config"]]$likelihood` + `inputs$versions` / `x$parameters`) so `use = TRUE & lambda == 0` series/fleets with zero surviving records still register their `catchability`, `index_extra_sd`, and `dispersion` positions with `lambda = 0`.

---

### 6. `.opal_check_values_v7()` masks negative and `-Inf` harvest rates via `max(0, x)` (`verified`)
- **Where:** [R/opal-values-v7.R:75] and [R/opal-values-v7.R:88-90].
- **Failing input and what happens:** `largest <- function(x) max(0, x)` was written to supply `0` when there are no removals (`length(x) == 0L`). However, passing a non-empty vector through `max(0, x)` collapses the vector and clamps negative and `-Inf` elements to `0` before `.opal_diagnosis()` can call `.opal_valid_values(v$harvest_rate)` (`all(is.finite(z)) && all(z >= 0)`):
  ```r
  x <- s301_object(s301_config())
  p <- .opal_object_pass(x)
  p$largest_harvest_rate[1] <- -0.5   # or -Inf
  d <- .opal_diagnose_pass(p, x$parameters, x$engine_inputs)
  d$checks[["harvest"]]   # TRUE (should be FALSE)
  d$metrics$max_harvest   # 0.167 (should be NA_real_)
  ```
  Additionally, when `pass$catch_not_taken` contains `NA`/`NaN`, `d$metrics$max_relative_catch_error` is `NA_real_` on `v7` instead of `Inf` as on `0.2.0` ([R/opal-validation.R:244]).
- **Suggested fix:** Pass the uncollapsed vector when non-empty—`harvest_rate = if (length(pass$largest_harvest_rate)) pass$largest_harvest_rate else 0`—so `.opal_diagnosis()` checks finiteness and `[0, 1]` across all removal events; for `catch_error`, pass `if (length(pass$catch_not_taken)) abs(pass$catch_not_taken) / pmax(1, inputs$removals$catch) else 0` and let `.opal_diagnosis()` or `largest()` mirror `0.2.0`'s `Inf` fallback on invalid entries.

---

### 7. `.opal_check_values_v7()` leaves `pass$selectivity_at_length` unchecked under `length_within_age = "selected"` (R58) and recycles/silently passes `steepness` when multiple `stock_recruit` versions exist (`verified`)
- **Where:** [R/opal-values-v7.R:69-70] and [R/opal-values-v7.R:84-85].
- **Failing input and what happens:**
  1. **Length selectivity under R58:** Under the default preset (`length_within_age = "selected"`), composition predictions and selected catch weights use `pass$selectivity_at_length` (`s[l]`) directly, while `pass$selectivity` stores only the age-averaged `sel[a] = sum_l key[l, a] s[l]`. Setting `p$selectivity_at_length[[1]][[1]]$value[1:2] <- c(1.5, -0.2)` on a `v7` length-structured object (`engine_config()`) leaves `sel[a]` inside `[0, 1]`, so `.opal_diagnose_pass()` reports `checks[["selectivity"]] == TRUE`.
  2. **Multiple `stock_recruit` versions:** `stock_recruit <- which(inputs$versions$quantity == "stock_recruit")` passes a vector of length >1 to `.opal_engine_version_values(stock_recruit, parameters, inputs)`, which expects a scalar `version` (`rows$version == version` recycles across rows and `inputs$versions[version, ]` has >1 row, so `.opal_form()` fails to look up `form$options` and `par` can be empty/incomplete). With two Beverton-Holt `stock_recruit` versions both having invalid `log_h = log(1.5)`, `.opal_diagnose_pass()` evaluates `checks[["steepness"]]` to `TRUE`.
- **Suggested fix:** Include `unlist(lapply(unlist(pass$selectivity_at_length, recursive = FALSE), `[[`, "value"))` alongside `unlist(pass$selectivity)` in `selectivity`, and gather `log_h` per version via `unlist(lapply(stock_recruit, function(v) .opal_engine_version_values(v, parameters, inputs)$par$log_h))`.

---

### 8. `.opal_bias_engine_inputs()` indexes `settlement$deviation` directly instead of mapping `rdev_y` columns through `deviation_map$entries` (`verified`)
- **Where:** [R/bias-adjustment.R:731-733] and [tests/testthat/test-values-v7.R:368-374].
- **Failing input and what happens:** In [R/engine-records.R:730-743] and [R/engine-walk.R:140-150], `settlement$deviation` is the row index (`1..n_step`) into `rdev = r0 + M z`, whereas `parameters$rdev_y` (`z`) is indexed by `deviation_map$entries$column`. If step 1 has no `recruitment_deviation` entry:
  ```r
  inputs <- .opal_object_inputs(s301_object(s301_config()))
  inputs$parameters$rdev_y <- rep(0, 4)
  inputs$deviation_map$entries <- data.frame(row = 2:5, column = 1:4, weight = 1)
  inputs$settlement$bias_adjustment <- c(0.1, 0.2, 0.3, 0.4, 0.5)
  .opal_bias_engine_inputs(inputs)$data$bias_adj_y
  ```
  `rdev_y[1:4]` acts on steps `2:5` (bias adjustments `c(0.2, 0.3, 0.4, 0.5)`), but `match(seq_along(engine$parameters$rdev_y), engine$settlement$deviation)` matches `1:4` against `1:5` and returns `c(0.1, 0.2, 0.3, 0.4)` (steps `1:4`). The unit test at [tests/testthat/test-values-v7.R:368-374] mutates `settlement$deviation` rather than `deviation_map$entries`, testing the wrong invariant.
- **Suggested fix:** Map `rdev_y` element `j` (`column == j` in `engine$deviation_map$entries`) to its `row`(s), and from `row` to `engine$settlement$bias_adjustment[match(row, engine$settlement$deviation)]` (handling multi-settlement columns cleanly once `#361` lands). Update the unit test to exercise `deviation_map$entries`.

---

### 9. Two tests pass when the code they test is broken or reverted (`verified`)
- **Where:** [tests/testthat/test-values-v7.R:86-90] and [tests/testthat/test-spec-301-settings.R:16-36].
- **Failing input and what happens:**
  1. **Stored-fit verification in `opal_report()` ([tests/testthat/test-values-v7.R:86-90]):**
     ```r
     broken <- fit
     broken$fit$opt$objective <- broken$fit$opt$objective + 1
     expect_error(opal_report(broken))
     ```
     Because `broken` is not resealed with `.opal_obj_seal(broken)` and `expect_error()` asserts no pattern, `opal_report(broken)` fails immediately inside `validate_opal_obj()` (`"Model state was modified directly..."`) and never reaches `opal_rtmb(x)`'s objective verification. Mutating `.opal_report_v7()` to replace `opal_rtmb(x)` with `validate_opal_obj(x)` (removing both stored-fit verification and non-finite-start rejection) produces **0 test failures** across `test-values-v7.R`.
  2. **`RTMB::TapeConfig()` restoration ([tests/testthat/test-spec-301-settings.R:16-36]):** The test varies `tmbad.sparse_hessian_compress` over `0:1` (noting `# With both values: a program that always writes 0 at the end passes with the default only`), but never changes `RTMB::TapeConfig()` away from its default (`matmul = "plain"`). Mutating `.opal_engine_product()` ([R/engine-curves.R:60-65]) to restore hardcoded `"plain"` instead of `before` produces **0 test failures**.
- **Suggested fix:** Seal `broken <- .opal_obj_seal(broken)` and match `"differs from the saved fitted objective"`, plus add an unbuilt non-finite-start assertion `expect_error(opal_report(bad_start), class = "opal_start_not_finite")`. In `test-spec-301-settings.R`, also test with a non-default `RTMB::TapeConfig(matmul = "atomic")` (restored via `withr::defer()`).

---

## Nit

### 10. `.opal_phases_random_advice()` exceeds R's 1000-character `warning.length` truncation when a long random-effect vector has fixed (`NA`) elements (`verified`)
- **Where:** [R/opal-phases.R:92-95].
- **Failing input and what happens:** On a quarterly model (`io_yft` / `epo_bet`, ~256–300 steps) where `rdev_y` has even one mapped-off element (`map = list(rdev_y = factor(c(NA, 1:299)))`), `.opal_phase_sets(list(log_B0 = 2), list(log_B0 = 0, rdev_y = numeric(300)), map, "rdev_y")` falls back from `rep(...)` to `deparse(as.numeric(v))`, producing a >1,100-character message (`c(NA, 2, 2, 2, ...)`). Under R's default `options(warning.length = 1000)`, `stop()` truncates the message mid-vector without closing parentheses, so the advised call cannot be copied.
- **Suggested fix:** Compress runs of length >= 3 via `rle()` (emitting e.g. `c(NA, rep(2, 299))`).

---

### 11. `.opal_start_harvest_v7()` formats fleet rates as `('NA' NA)` when `largest_harvest_rate` is finite (`~3.6e305`) and `cap` underflows to `0` (`verified`)
- **Where:** [R/opal-values-v7.R:110-121].
- **Failing input and what happens:**
  ```r
  x <- s301_object(s301_config(catch = c(1e308, 0, 0, 0, 0), estimate = "B0"))
  opal_fit(x)
  ```
  `pass$largest_harvest_rate[1]` is finite (`3.57e+305`), while `(hmax / limit - 1) / eps` in `.opal_cap_harvest()` overflows to `Inf` so `pass$cap[1]` is `0`. Line 115 then computes `0 / 0 = NaN`, `shown[rate[shown] > 0]` becomes `NA_integer_`, and the error reads:
  `The catches first exceed the vulnerable biomass in step 1 (model year 2001): the largest harvest rate at age is 3.57e+305 ('NA' NA).`
- **Suggested fix:** Guard `if (!is.finite(largest) || !(pass$cap[first] > 0)) return(sprintf("The harvest rates are not finite in %s.", when))` (or filter `is.finite(rate[shown]) & rate[shown] > 0`).

---

### 12. `.opal_check_estimates_any()` runs before `validate_opal_obj()` in `opal_attach_fit()` and before `.opal_obj_same_contract()` (`verified`)
- **Where:** [R/opal-lifecycle.R:176-180] and [R/opal-lifecycle.R:286-293].
- **Failing input and what happens:** On an unsealed/tampered `v7` object with 0 fixed effects (`x$parameters$log_B0 <- 99` without sealing), `opal_attach_fit(x, list())` throws `opal_fit_nothing_estimated` instead of `"Model state was modified directly"`. Similarly, on a `v8`-contract object with 0 fixed effects, `opal_fit(x)` throws `opal_fit_nothing_estimated` (advising `opal_report(x)` and `opal_diagnose(x)`, both of which then fail on the contract mismatch).
- **Suggested fix:** Run `validate_opal_obj(x)` and `.opal_obj_same_contract(x)` before `.opal_check_estimates_any(x, ...)`.

---

### 13. `?opal_setup` roxygen text still says `"event_walk"` models cannot be fitted yet (`verified`)
- **Where:** [R/opal-setup.R:20-22] (and [man/opal_setup.Rd]).
- **Failing input and what happens:** `?opal_setup` states: `"a model set up for it can be built, updated, saved and read, but not fitted yet"`, which is now outdated (`DESIGN.md` invariant 12).
- **Suggested fix:** Update the sentence in `R/opal-setup.R` to list fitting, checking, diagnosis, and reporting, and regenerate `man/opal_setup.Rd`.

---

## Design Questions (Non-Blocking)

1. **Disambiguating multiple catch pulses per fleet and step (`#308`, R42):** In [R/opal-values-v7.R:43-59], [R/opal-values-v7.R:128-148], and [R/engine-removal.R:176-188], `removals`, `removal_events`, and `.opal_catch_not_taken()` record `(step, year, step_in_year, fleet)` without `fraction` (or `event`). Once `#308` adds multiple catch pulses per fleet and step (`DESIGN.md` section 7), two pulses of fleet `'a'` in step 1 will produce indistinguishable rows and duplicate warning labels (`"fleet 'a' in step 1 (model year 2001)"`). Should `fraction` (or `event`) be carried now?
2. **Relative threshold in `opal_fit_catch_not_taken` vs `pmax(1, catch)` in `catch_reconstruction`:** `.opal_catch_not_taken()` ([R/engine-removal.R:183]) triggers when `not_taken / catch > 1e-6`, whereas `catch_reconstruction` ([R/opal-values-v7.R:90]) divides by `pmax(1, catch)` as on `0.2.0`. For small catches (`catch < 1` in model units, e.g. `< 1` kt when `mass_units = "t", count_units = "1000s"`), a fit can leave e.g. 15% of a `5e-6` catch untaken, warn `opal_fit_catch_not_taken`, and fail `harvest_penalty` while still passing `catch_reconstruction` (as in [tests/testthat/test-spec-301-check.R:160]). Is keeping `pmax(1, catch)` in `catch_reconstruction` intentional for `0.2.0` parity, or should `v7` eventually align both to relative share?
3. **Two `.opal_numeric_pass()` evaluations at the end of `opal_fit(x, check = TRUE)`:** `.opal_attach_fit()` ([R/opal-lifecycle.R:245-246]) runs one numeric pass in `.opal_warn_catch_not_taken(x)` and a second identical pass inside `.opal_run_check()`. Runtime cost is ~1 ms, so purely minor, unless passing/reusing the pass is preferred.

---

## Checked and Found Clean

- **Default `0.2.0` engine numerical invariance:** Verified bit-for-bit `identical()` outputs between `103bd2cf` and `42470ee1` across `opaka_quickstart_inputs()` penalised fits (`opt`, `parameters`, `validation$fit`, `opal_diagnose()`, `opal_report()`), phased fits (`opt`, `opal_phase_records()`), `opal_attach_fit()`, and `small_opal_object(TRUE)` Laplace random-effects fits (`opt`, `last_par_best`, `validation$fit`, `opal_diagnose()`).
- **Cross-engine agreement under `preset = "legacy"`:** Verified agreement of objective, gradients, parameter estimates, standard errors, and biology checks between `"event_walk"` and `"0.2.0"` on Opakapaka (single-phase, 3-phase, and Laplace random recruitment) and against analytical closed-form solutions on `s301` configurations (priors, recruitment densities, fixed non-zero deviations, untaken catch).
- **Numeric pass vs tape consistency (`R/opal-values-v7.R`):** Verified `.opal_numeric_pass()` agrees to `< 1e-12` with `.opal_engine()`'s AD tape `fn()` and `report()` on fixed-effect fits, unfitted starts, and Laplace random-effect fits evaluated at conditional modes (`last_par_best`), with `[step, age, partition]` array transpositions (`aperm(numbers, c(3L, 1L, 2L))`), `partitions`, `removals`, and `removal_events` aligned to the right fleets, years, steps, and partitions (`R61`).
- **TMB / RTMB global state restoration (`R8`):** Verified `tmbad.sparse_hessian_compress = 1L` is active whenever `v7` tapes a Laplace Hessian, and both `TMB::config(DLL = "RTMB")` and `RTMB::TapeConfig()` are restored after `opal_build()`, `opal_fit()` (including `verbose = 2` inner tracing and `newton_steps > 0`), `opal_check()`, `opal_diagnose()`, `opal_report()`, errors, and user interrupts.
- **Phased estimation (`R9`, `R/opal-phases.R`):** Verified phase maps preserve shared map levels, fixed-element constants, priors (including `prior_mapped_only` semantics), deviation densities, and bias adjustments across phases; random effects are rejected in early phases with copyable `phases = list(...)` / `opal_phases()` advice and integrated out in the final phase.
- **Random-effect inner starts, attach retry, and rebuild (`R/opal-lifecycle.R`, `R/opal-object.R`):** Verified `.opal_refit_runtime()` resets inner starts to configured random effects on refit (`#261`), `.opal_attach_fit()` retries once from conditional modes (`random_start`) only on `opal_attach_eval_error` and records `diagnostics$optimisation$attach` (`#350`), and `opal_read(rebuild = TRUE)` / `opal_rtmb()` surface classed `opal_read_inner_failed` / `opal_inner_failed` errors naming offending non-zero `0/0` gradients.
- **Model seal, engine signature, and `.opal_gate()`:** Verified `.opal_check_engine_inputs()` runs on every `v7` build/fit/attach (`G2`), `.opal_engine_code_roots()` covers all reachable namespace globals and function tables, `opal_update()` refuses `data`/`parameters`/`map`/`random`/`bounds` on `v7` with `start =` advice (`R6`), and `.opal_gate()` stops all not-yet-migrated functions on both `v7` `opal_obj` and `v7` `MakeADFun` runtimes (`opal_engine_unsupported`).
