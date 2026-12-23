Gemini review of #379 at ece867d6, pasted by the user 2026-12-23 (local paths removed).

# Code Review: `tmp-379-review-fixes` (`ece867d6` vs `b2fa93c0`, issue #379)

---

## Blocking

### B1. `init_from()` with a fitted `opal_obj` silently fails to copy `b` onto fixed deviations unless `cfg`'s `b` was `0` and `fit`'s `b` is non-zero (and leaves non-zero `b` on fixed deviations set to `0`)
- **Location:** `R/opal-silent-changes.R:454`, `R/opal-silent-changes.R:464` (also reflected in `R/opal-legacy.R:1956-1959`, `man/init_from.Rd:52-55`, and `dev/CONFIG-SPEC.md:1950-1953`)
- **Status:** Verified
- **Concrete input and what happens:**
  `.opal_init_deviation_bias()` factors `pt$init[b] %in% 0` (the guard needed for bare parameter lists so user ramps are not overwritten with `1`) onto the fitted-object path as well (`take <- !is.na(b) & fixed & !(pt$init[rows] %in% 0) & pt$init[b] %in% 0`), and additionally requires `!(value %in% 0)` on line 464. Consequently, Intended Decision 5 (*"With a value other than 0 that `init_from()` puts into a fixed deviation, `b` comes from the fitted object"*) is not implemented whenever `cfg` already has non-zero `b` or `fit` has `b = 0`:
  1. **Two `init_from()` calls in a row (e.g. refitting or `opal_bias_adjust()`):**
     ```r
     cfg0 <- parameter_values(spec379_config(), "recruitment_deviation", estimate = FALSE) # b = 0
     fit1 <- opal_fit(opal_obj(opal_setup(spec379_config())), check = FALSE, control = list(iter.max = 5, eval.max = 8))
     cfg1 <- init_from(cfg0, fit1)  # sets b = c(1, 1, 1, 1, 1, 0)
     cfg_ramp <- parameter_values(spec379_config(), "recruitment_bias_adjustment",
                                  init = c(0.2, 0.5, 0.7, 0.7, 0.4, 0.1))
     fit2 <- opal_fit(opal_obj(opal_setup(cfg_ramp)), check = FALSE, control = list(iter.max = 5, eval.max = 8))
     cfg2 <- init_from(cfg1, fit2)
     ```
     `cfg2` receives `fit2`'s non-zero deviations while **silently keeping `fit1`'s `b = c(1, 1, 1, 1, 1, 0)`** instead of `fit2`'s `c(0.2, 0.5, 0.7, 0.7, 0.4, 0)`. Zero messages are emitted, and the rebuilt objective is `92.92826` vs `fit2`'s `92.89186` (`diff = +0.0364`, recruitment biased by $\exp(-(1 - b_y)\sigma_R^2/2)$).
  2. **`cfg` initialized with non-zero fixed deviations (`b = 1`) and `fit` with `b = 0` (the engine default for initial ages, or a deviation at a bound in `opal_bias_adjust()`):**
     ```r
     cfg_init1 <- initial_state(spec379_config(), deviations = rep(0.1, 24)) # fixed, b = 1
     cfg_fit0  <- parameter_values(cfg_init1, "initial_deviation", estimate = TRUE)
     cfg_fit0  <- parameter_values(cfg_fit0, "initial_bias_adjustment", init = 0)
     fit_init0 <- opal_fit(opal_obj(opal_setup(cfg_fit0)), check = FALSE, control = list(iter.max = 5, eval.max = 8))
     cfg_rebuilt <- init_from(cfg_init1, fit_init0)
     ```
     `cfg_rebuilt` keeps `b = 1` instead of `fit_init0`'s `b = 0` with zero messages; initial numbers at age are multiplied by $\exp(-0.6^2/2) = 0.8353$ (`16.5%` too low) and the objective differs by `-0.6010`.
  3. **`fit` writes `0` into a fixed deviation whose `b` in `cfg` was `1`:**
     ```r
     cfg_nz   <- parameter_values(spec379_config(), "recruitment_deviation", init = 0.1, estimate = FALSE) # b = 1
     cfg_zero <- parameter_values(spec379_config(), "recruitment_deviation", estimate = FALSE)             # b = 0
     fit_zero <- opal_fit(opal_obj(opal_setup(cfg_zero)), check = FALSE, control = list(iter.max = 3, eval.max = 5))
     cfg_out  <- init_from(cfg_nz, fit_zero)
     ```
     `init_from()` writes `init = 0` into the fixed deviations and silently leaves `b = 1` (`diff = -0.4599`).
- **Suggested fix:** Split the bare-list rule from the fitted-object rule in `.opal_init_deviation_bias()`:
  - For a **bare list** (`is.null(fit_data)`): keep `take_one <- !is.na(b) & fixed & old$init[rows] %in% 0 & !(pt$init[rows] %in% 0) & pt$init[b] %in% 0` (`b <- 1`), and set `b <- 0` where `!is.na(b) & fixed & !(old$init[rows] %in% 0) & pt$init[rows] %in% 0 & !(pt$init[b] %in% 0)`.
  - For a **fitted `opal_obj`** (`!is.null(fit_data)`): set `target_b <- ifelse(pt$init[rows] %in% 0, 0, value)` and update `pt$init[b[take]] <- target_b[take]` wherever `take <- !is.na(b) & fixed & abs(pt$init[b] - target_b) > 1e-12` (emitting `verb_bias_adjustment`). Update the matching wording in `R/opal-legacy.R:1956-1959`, `man/init_from.Rd`, and `dev/CONFIG-SPEC.md:1950-1953`.

---

### B2. Fleet, index, version, or group names containing double quotes or backslashes produce unparseable R calls in `verb_prior_moved` and `init_from_no_rows`
- **Location:** `R/opal-silent-changes.R:232`, `R/opal-silent-changes.R:353`, `R/opal-silent-changes.R:420`
- **Status:** Verified
- **Concrete input and what happens:**
  `opal_data()` and `opal_config()` accept arbitrary non-empty strings for fleet and index names (including spaces, apostrophes, double quotes, backslashes, and non-ASCII UTF-8), but `R/opal-silent-changes.R` interpolates them with `sprintf("\"%s\"", ...)` without escaping `"` or `\`:
  ```r
  fleets  <- data.frame(fleet = c("long line", "d'orbigny", "10\" gillnet", "côtière"),
                        type = c("fishery", "fishery", "fishery", "survey"), units = c("t", "t", "t", NA))
  catch   <- rbind(
    data.frame(fleet = "long line",    year = 2001:2004, value = c(100,110,120,105), units = "t"),
    data.frame(fleet = "d'orbigny",    year = 2001:2004, value = c(50,60,55,45),     units = "t"),
    data.frame(fleet = "10\" gillnet", year = 2001:2004, value = c(30,35,32,28),     units = "t"))
  indices <- data.frame(index = "idx \"1\" été", fleet = "côtière", year = 2001:2004,
                        value = c(1.1, 1.0, 0.9, 0.95), sd_log = 0.2)
  comps   <- data.frame(fleet = rep(c("long line", "10\" gillnet", "côtière"), each = 5),
                        type = "length", year = 2002,
                        bin_lower = rep(seq(20, 60, 10), 3), bin_upper = rep(seq(30, 70, 10), 3),
                        count = rep(c(2, 8, 15, 7, 3), 3))
  dat <- opal_data(fleets = fleets, catch = catch, indices = indices, compositions = comps)
  bio <- biology(natural_mortality = 0.2, growth = c(Linf = 80, k = 0.2, t0 = 0),
                 growth_cv = 0.1, maturity = c(length_50 = 40, length_95 = 55),
                 length_weight = c(a = 1e-5, b = 3), steepness = 0.8)
  cfg <- opal_config(dat, dt = 1, catch_method = "harvest_rate", biology = bio)
  parameter_values(cfg, "catchability", init = 2)
  ```
  - `verb_prior_moved` prints:
    `cfg <- priors(cfg, "catchability", version = "idx "1" été", prior = "lognormal", ...)` -> `parse()` fails with `unexpected numeric constant`.
  - `init_from()` on `weights(cfg, "length_composition", distribution = "multinomial")` prints:
    `cfg <- initial_state(cfg, method = "equilibrium", initial_f = c("long line" = 0.1, "d'orbigny" = 0.1, "10" gillnet" = 0.1)); cfg <- weights(cfg, "length_composition", target = c("long line", "10" gillnet", "côtière"), distribution = "dirichlet_multinomial")` -> `parse()` fails with `unexpected symbol`.
- **Suggested fix:** Escape strings in printed R calls with `.opal_quote <- function(x) encodeString(as.character(x), quote = "\"")` (which escapes `"` and `\` while preserving UTF-8 characters) at lines 232, 353, and 420 (and for `parameter` / `quantity` / `slot` / `method` for defence in depth).

---

## Should-fix

### S1. `init_from()` falsely reports `log_lf_tau` / `log_wf_tau` as lost for fleets unused in the fit (`use = FALSE`), and its printed `weights()` call can introduce `setup_dispersion_unused` or fail `opal_setup()` with mixed distributions
- **Location:** `R/opal-silent-changes.R:261-265`, `R/opal-silent-changes.R:397-423`
- **Status:** Verified
- **Concrete input and what happens:**
  1. **False positive on `fit`'s own configuration when one fleet's compositions have `use = FALSE`:**
     ```r
     cfg_fit <- weights(spec379_config(), "length_composition", distribution = "multinomial")
     cfg_fit <- weights(cfg_fit, "length_composition", target = "survey", use = FALSE)
     cfg_fit <- weights(cfg_fit, "length_composition", target = c("ll", "ps"),
                        distribution = "dirichlet_multinomial")
     fit_a <- opal_fit(opal_obj(opal_setup(cfg_fit)), check = FALSE,
                       control = list(iter.max = 5, eval.max = 8))
     init_from(cfg_fit, fit_a)
     ```
     `opal_setup(cfg_fit)` has no dispersion warnings because `'survey'` is unused (`fit_a$data$removal_switch_f[3] == 1`) and has no `length_comp_theta` row. Yet calling `init_from(cfg_fit, fit_a)` on **`fit_a`'s own configuration** emits `init_from_no_rows` claiming `length composition dispersion (log_lf_tau) of 'survey'` was not carried over, and prints `cfg <- weights(cfg, "length_composition", target = c("survey"), distribution = "dirichlet_multinomial")`. Running that printed call adds an unused `length_comp_theta` row that causes `opal_setup()` to emit `setup_dispersion_unused`. The same false positive occurs when `fit` had no compositions for fleet `f` (`!(f %in% fit$data$lf_fishery)`) and `cfg` has compositions for `f` (or compositions outside the model years).
  2. **Printed `weights()` call creates an invalid mixed-distribution configuration (`opal_setup_likelihood` error):**
     ```r
     cfg_dir   <- weights(spec379_config(), "length_composition", distribution = "dirichlet")
     fit_dir   <- opal_fit(opal_obj(opal_setup(cfg_dir)), check = FALSE,
                           control = list(iter.max = 3, eval.max = 5))
     cfg_mixed <- weights(spec379_config(), "length_composition", target = "survey",
                          distribution = "multinomial")
     init_from(cfg_mixed, fit_dir)
     ```
     Because `'ll'` and `'ps'` already have `length_comp_theta` rows (under `"dirichlet_multinomial"`), `init_from()` prints `cfg <- weights(cfg, "length_composition", target = c("survey"), distribution = "dirichlet")`. Running that call sets `'survey'` to `"dirichlet"` while leaving `'ll'` and `'ps'` on `"dirichlet_multinomial"`, causing `opal_setup()` to error with `opal_setup_likelihood` (*"one distribution per composition component on this engine"*).
- **Suggested fix:**
  - In `.opal_init_lost()` (`dispersed()`), check that the fleet's compositions were actually active in `fit_data` when `!is.null(fit_data)`: for `prefix <- substr(type, 1L, 1L)`, require `seq_along(missing) %in% fit_data[[paste0(prefix, "_fishery")]]` and `(is.null(fit_data$removal_switch_f) | fit_data$removal_switch_f == 0)` (and on the `cfg` side, skip fleets whose composition likelihood rows are all `use = FALSE` or outside the calendar).
  - In `.opal_init_calls()`, before emitting `weights(..., target = ..., distribution = d)`, check whether `cfg$likelihood` has other `use = TRUE` rows of `component` with a distribution other than `d`; if so, leave `done[k] <- FALSE` so `.opal_init_rows_text()` names the `'length_comp_theta'` / `'weight_comp_theta'` rows to add without creating an invalid mixed-distribution `likelihood` table (per Intended Decision 8).

---

### S2. `.opal_verb_move_priors()` omits `group = "all"` from the printed `priors()` call even when another partition group has rows, overwriting priors on other groups
- **Location:** `R/opal-silent-changes.R:196-202`, `R/opal-silent-changes.R:229-236`
- **Status:** Verified
- **Concrete input and what happens:**
  ```r
  cfg <- partition(spec379_config(), sex = c("female", "male"))
  cfg <- weights(cfg, "length_composition", target = "ll", group = "female",
                 distribution = "dirichlet_multinomial")
  cfg <- parameter_values(cfg, "length_comp_theta", target = "ll", init = c(2, 5))
  ```
  `verb_prior_moved` states:
  `To centre the first of them elsewhere: cfg <- priors(cfg, "length_comp_theta", target = "ll", prior = "lognormal", par1 = 1, par2 = 2).`
  Because `keys(k)` omits `group` whenever `r$group == "all"`, running the printed call passes `group = NULL` to `priors()`, which matches **both** `(target = "ll", group = "all")` and `(target = "ll", group = "female")` and overwrites the `"female"` row's `prior_par1` from `5` to `1` as well (violating Intended Decision 8).
- **Suggested fix:** Add the same disambiguation check for `group` that line 230 already uses for `quantity`:
  ```r
  other_group <- any(p$parameter == p$parameter[k] & p$group != p$group[k])
  ```
  and emit `group = "all"` in `args` whenever `p$group[k] != .opal_default_group || other_group`.

---

### S3. `obj_bundled_map_unused` reports `0` estimated selectivity values when `"par_sel"` is in `random`, and its printed `opal_obj()` call drops `random`, `phases`, `control`, `makeadfun_args`, and `metadata`
- **Location:** `R/opal-object.R:1060-1065`, `R/opal-silent-changes.R:505-514`
- **Status:** Verified
- **Concrete input and what happens:**
  1. **Selectivity count with `random = "par_sel"`:**
     ```r
     d <- opal_baseline_data; d$k_mult_ages <- 5L
     p <- opal_baseline_parameters; p$log_k_mult <- 0
     m <- get_map(p); f <- rep(NA_integer_, length(p$par_sel)); f[1:2] <- 1:2; m$par_sel <- factor(f)
     opal_build(opal_obj(d, p, map = m, random = "par_sel", model = "baseline"))
     ```
     `R/opal-object.R:1063` passes `sum(names(object$par) == "par_sel")`. Because RTMB omits `random` parameters from `object$par` (keeping them in `object$env$par[object$env$random]`), `opal_build()` prints:
     `"...so the bounds come from get_bounds() and 0 selectivity values are estimated (bundled: 21)."` when 2 selectivity values are estimated.
  2. **Dropped arguments in printed `opal_obj()` call:**
     ```r
     opal_build(opal_obj(d, p, phases = list(log_B0 = 1L, rdev_y = rep(2L, length(p$rdev_y))),
                         control = list(iter.max = 50L), model = "baseline"))
     ```
     prints `To keep the bundled map: opal_obj(data, parameters = parameters, map = utils::modifyList(get_map(parameters), opal_baseline_map), model = "baseline").`, silently dropping `phases`, `control`, `random`, `makeadfun_args`, and `metadata` (and printing `opal_obj(data, ...)` even when triggered via `opal_update(x, data = d, parameters = p)`).
- **Suggested fix:**
  1. Count estimated selectivity parameters from `object$env$par` (`sum(names(object$env$par) == "par_sel")`, or `if ("par_sel" %in% names(x$parameters)) (if (is.null(x$map$par_sel)) length(x$parameters$par_sel) else nlevels(x$map$par_sel)) else 0L`).
  2. Pass `x` (or its non-default argument names) to `.opal_message_bundled_unused()` so that when `length(x$random)`, `!is.null(x$phases)`, `!is.null(x$control)`, `length(x$makeadfun_args)`, or `length(x$provenance$metadata)` is non-empty, they are either included in the call or named in the parenthetical reminder alongside `bounds` on line 513.

---

### S4. Test suite gaps and test-time budget (~177s added by uncached full `opal_baseline` builds)
- **Location:**
  - `tests/testthat/test-spec-379-findings.R:19-35`
  - `tests/testthat/test-silent-changes-review.R:157-168`
  - `tests/testthat/test-silent-changes-baseline-silent.R:22-26`, `tests/testthat/test-silent-changes-baseline.R:22-38`, `tests/testthat/test-spec-379-baseline-growth.R:9-25`, `tests/testthat/test-spec-379-baseline-supplied.R:15-28`, `tests/testthat/test-spec-379-findings-map-defaults.R:4-23`, `tests/testthat/test-spec-379-findings-map.R:4-24`
- **Status:** Verified
- **Concrete input and what happens:**
  1. **No-op assertion (`test-spec-379-findings.R:19-35`):** `"the printed initial_state() call keeps the bounds and phase of a row"` sets custom bounds/phase on `'ll'`'s `initial_f` and leaves only `'ps'`'s `initial_f` missing. Because `plain` is `FALSE`, `.opal_init_calls()` prints **zero calls** (`spec379_calls(out$text)` is `character(0)`), so `cfg2 <- spec379_run(character(0), out$value)` is a no-op and `expect_equal(row(cfg2), row(out$value))` compares `out$value` to itself without running any printed `initial_state()` call.
  2. **Passes when the entire PR is reverted (`test-silent-changes-review.R:157-168`):** Running `testthat::test_file("tests/testthat/test-silent-changes-review.R")` against `b2fa93c0` passes `"a fitted object without bias_adj_y gives recruitment b = 1"`, because on `b2fa93c0` `parameter_values(..., estimate = FALSE)` left `b` at `rep(1, 6)` and `init_from()` never touched `b`.
  3. **Test-time budget (`.github/CONTRIBUTING.md`):** Six new test files construct 9 uncached full WCPO bigeye (`opal_baseline`) RTMB tapes, accounting for ~177s of the 267s filter run on R 4.6.2 (with no `skip_on_cran()`, and no updated rows in `tests/testthat/_test-times.csv`). In particular, `test-silent-changes-baseline-silent.R` (~40s) rebuilds `opal_obj(opal_baseline_data, model = "baseline")` from scratch instead of using `helper-opal-baseline.R` or testing `.opal_message_bundled_unused()` directly.
- **Suggested fix:**
  1. In `test-spec-379-findings.R:19-35`, assert `expect_length(spec379_calls(out$text), 0L)` for the `log_init_F_f`-only case, and add non-zero `fit$init_rdev_a <- rep(0.1, 24)` to verify that the printed `initial_state(cfg, method = "equilibrium", deviations = TRUE)` call actually runs and preserves `'ll'`'s bounds and phase.
  2. In `test-silent-changes-review.R:157-168`, add `expect_identical(spec379_b(cfg), rep(0, 6))` before `init_from(cfg, fitted)`.
  3. Test `.opal_message_bundled_unused()` directly for most layout/supplied-argument combinations, keep at most one or two end-to-end `opal_baseline` builds (with `skip_on_cran()`), and refresh `_test-times.csv` from the CI artifact per `CONTRIBUTING.md`.

---

## Nit

### N1. Near-equal prior centres (`~1e-15`) trigger `verb_prior_moved` while `digits = 15L` prints the *new* value in `par1 = ...`
- **Location:** `R/opal-silent-changes.R:178-179`, `R/opal-silent-changes.R:189`, `R/opal-silent-changes.R:235-236`
- **Status:** Verified
- **Concrete input and what happens:**
  ```r
  cfg1 <- parameter_values(spec379_config(), "length_comp_theta", target = "ll", init = 1 + 1e-15)
  cfg2 <- parameter_values(cfg1, "length_comp_theta", target = "ll", init = 1)
  ```
  `d$prior_par1 != p$prior_par1[i]` is `TRUE`, so `verb_prior_moved` fires, while `format(old[1L], digits = 15L)` rounds `1 + 1e-15` to `"1"`, printing `par1 = 1` (identical to the new centre). Conversely, after running a printed `priors()` call on a selectivity location slot (where `par2 = 2 * s` is irrational and rounded to 15 digits) and resetting `init` to `par1`, `.opal_has_default_prior()`'s exact `d$prior_par2 == p$prior_par2[i]` evaluates to `FALSE`.
- **Suggested fix:** Use `digits = 17L` in `format()` (or suppress the `verb_prior_moved` message when `abs(d$prior_par1 - p$prior_par1[i]) <= 1e-12 * pmax(1, abs(p$prior_par1[i]))` while still updating `p$prior_par1` to stay bit-equal to `init`), and allow a `1e-12` relative tolerance on `prior_par1`/`prior_par2` in `.opal_has_default_prior()`.

---

### N2. `.opal_setup_message_bias_fixed()` selects the worst percentage bias via `which.max(abs(b_all))` rather than `which.max(abs(change))`
- **Location:** `R/opal-silent-changes.R:126-131`
- **Status:** Verified
- **Concrete input and what happens:**
  ```r
  cfg <- spec379_config(sigma_r = 1.0)
  cfg$parameters$estimate[cfg$parameters$parameter == "recruitment_deviation"] <- FALSE
  cfg$parameters$init[cfg$parameters$parameter == "recruitment_bias_adjustment"] <- c(-0.9, 1.0, 0, 0, 0, 0)
  opal_setup(cfg)
  ```
  `opal_setup()` accepts negative `b` and prints `"up to 39% lower at sigma_R = 1"`, picking `b = 1.0` (`-39.3%`) even though `b = -0.9` multiplies recruitment by $\exp(+0.45) = 1.568$ (`57% higher`), because $e^x - 1 > 1 - e^{-x}$ for $x > 0$.
- **Suggested fix:** Compute `changes <- 100 * (1 - exp(-b_all * max(sigma)^2 / 2))` and pick `change <- changes[which.max(abs(changes))]`.

---

### N3. Unnecessary `skip_if()` on deterministic fixture in `test-silent-changes.R` and minor template omissions in `dev/CONFIG-SPEC.md`
- **Location:** `tests/testthat/test-silent-changes.R:168`, `dev/CONFIG-SPEC.md:2430`, `dev/CONFIG-SPEC.md:2576`, `dev/CONFIG-SPEC.md:2711`
- **Status:** Verified
- **Concrete input and what happens:**
  - `test-silent-changes.R:168` guards a deterministic fixture (`small_cfg()`, which always defines `length_bins` and gives `l50` a `"normal"` prior) with `skip_if(!nrow(old) || old$prior == "none", ...)`; if default prior creation broke, the test would silently skip instead of failing.
  - `dev/CONFIG-SPEC.md:2430` (`obj_bundled_map_unused`) omits the `opal_baseline_map[intersect(...)]` form used when bundled blocks are absent (`R/opal-silent-changes.R:507-509`), the `(add your bounds, which must match this map)` suffix when `bounds` is supplied (`line 513`), and the condition that no call is printed when a common block changed size; `line 2576` writes `lower` where the code prints `lower` or `higher`; `line 2711` (`init_from_no_rows`) omits the full-table bias-adjustment row text (`lines 337-340`) and the bare-list dispersion note (`line 435`).
- **Suggested fix:** Replace `skip_if(...)` in `test-silent-changes.R:168` with `expect_identical(old$prior, "normal")`, and sync the three `CONFIG-SPEC.md` catalogue entries with the implemented templates.

---

## Design Questions (Non-blocking)

1. **Unmatched fixed-at-0 deviations when `.opal_add_bias_rows()` creates missing `recruitment_bias_adjustment` rows** (`R/opal-silent-changes.R:44-52`, `R/opal-silent-changes.R:64-70`):
   Suppose an imported legacy model had `rdev_y[1:10]` fixed at `0` at import (`b = 1` implicitly because `data$bias_adj_y` was `NULL`, so `cfg` has no `recruitment_bias_adjustment` rows) and `rdev_y[11:50]` estimated. Calling `parameter_values(cfg, "recruitment_deviation", estimate = FALSE, index = 50)` (matching *only* index 50) adds `recruitment_bias_adjustment` rows and sets `b = 0` on **indices `1:10` as well as `50`** (reporting all 11 in `verb_bias_adjustment`). If the identical 0.2.0 model was imported with explicit `data$bias_adj_y = rep(1, 50)`, `cfg` already has `recruitment_bias_adjustment` rows and the exact same `parameter_values(..., index = 50)` call changes **only index `50`** (`1:10` stay at `1`). This matches `CONFIG-SPEC.md:1995`, but makes implicit `bias_adj_y = NULL` and explicit `bias_adj_y = rep(1, n)` behave differently on unmatched rows (`dev/DESIGN.md` section 2, principle 1). Is sweeping all previously fixed-at-0 deviations on first row creation preferred over initializing new rows at `1` (the engine default) and zeroing only the matched `rows`?
2. **Asymmetry when freeing or giving a non-zero value to `initial_deviation` without `initial_bias_adjustment` rows** (`R/opal-silent-changes.R:72-80`, Intended Decision 3):
   Intended Decision 3 notes that when fixing `initial_deviation` at 0 without `initial_bias_adjustment` rows, absent already means `0` in the engine so nothing need be added. However, in an imported configuration that has `initial_deviation` fixed at `0` and no `initial_bias_adjustment` rows (`b = 0` implicitly), calling `parameter_values(cfg, "initial_deviation", init = 0.3)` (fixing at a non-zero value) leaves `b` implicitly `0` with no message (because `has` is `FALSE`), whereas on a configuration created via `initial_state(cfg, deviations = TRUE)` (which writes explicit `initial_bias_adjustment = 0` rows), the same `parameter_values()` call sets `b = 1` with `verb_bias_adjustment` (and neither `bias_adjust_below_one` nor `init_bias_adj_default` fires when `estimate = FALSE`).
3. **Selectivity unused-slot check in `.opal_init_lost()` vs form registry** (`R/opal-silent-changes.R:273-280`, `dev/DESIGN.md:382-389`):
   `.opal_init_lost()` checks `lay$index <= sum(.opal_selectivity_slots[[form]]$kind != "unused")`, which assumes `"unused"` slots only appear contiguously at the end of `1:6`. Indexing `.opal_selectivity_slots[[form]]$kind` directly by slot (`kind != "unused"`) avoids assuming tail-only unused slots if a later selectivity form leaves an intermediate slot unused (`DESIGN.md` section 5.8 / section 7).
4. **Prior provenance once unbounded MCMC (#365) lands** (`R/opal-silent-changes.R:171-180`, Intended Decision 7, `dev/DESIGN.md:274-286`):
   Recognizing default priors by value equality works cleanly for maximum-likelihood / MAP workflows today because `verb_prior_moved` always announces the move and prints the restoring `priors()` call. Once #365 requires informative/proper priors for unbounded MCMC, a user who deliberately specifies a prior via `priors()` whose values happen to match the default rule and then perturbs `init` to test starting-value sensitivity will move their prior unless they re-run `priors()`. Worth keeping in mind when #365 is designed.

---

## Checked and Found Clean

- **PR test suite (`^(silent-changes|spec-379|opal-verbs|opal-setup-catalogue)`):** Ran with `NOT_CRAN=true` on R 4.6.2 — `515 passed, 0 failed, 0 warnings, 0 skipped` (267 s).
- **Broader regression suite (`^(golden-opaka|opal-legacy|opal-setup$|bias-adjustment|io-yft-matches|io-yft-new-interface|opal-object)`):** Ran with `NOT_CRAN=true` on R 4.6.2 — `2352 passed, 0 failed` (9 expected skips: 8 `OPAL_EXTENDED_TESTS`, 1 `R CMD check` installed-package check).
- **A/B numerical comparison against `b2fa93c0` and hand verification:**
  - Untouched default and legacy configurations, legacy `parameter_values("B0", init = 20000)`, default configuration with user-set `priors()` followed by `parameter_values(init = ...)`, non-zero fixed `recruitment_deviation`, non-zero `initial_state(deviations = ...)`, imported `opakapaka` and `io_yft` (`opal_from_legacy()`), fix-at-0-then-free, and fix-at-0-then-set-non-zero all gave **exact `0.0` objective and `0.0` max-gradient differences** against `b2fa93c0`.
  - Hand-checked `parameter_values(cfg, "B0", init = 20000)` under the default preset: observed $\Delta\text{NLL} = -1.52309799$ vs analytical $-\ln\phi(\ln 20000; \ln 20000, 1) + \ln\phi(\ln 20000; \ln B_{0,\text{old}}, 1) = -1.52309799$ (`diff = 2.58e-14`); observed $\Delta\nabla_{\ln B_0} = -1.745335$ vs analytical $-(\ln 20000 - \ln B_{0,\text{old}})/1^2 = -1.745335$ (`diff = 0`).
  - Hand-checked `initial_state(cfg, deviations = TRUE)`: initial numbers ratio `base / head = 0.835270211411` vs analytical $\exp(-0.6^2/2) = 0.835270211411$, and $\text{NLL}(\text{deviations = TRUE}) - \text{NLL}(\text{no deviations}) = 9.794710 = 24 \times (\tfrac{1}{2}\ln(2\pi) + \ln 0.6)$.
- **`init_from()` round-trips (where unaffected by B1/S1):** Verified exact objective recovery (`|d_obj| <= 6.3e-13`) for penalised deviations (`b = 1` and same-`cfg` ramps), Laplace random-effect deviations (`random = TRUE` on `recruitment_deviation`), `by_mirror()` and `share`-labelled parameters, Dirichlet, Dirichlet-multinomial, and multinomial fits, plus the documented difference when `fit` has a ramp on *estimated* deviations and `cfg` has `b = 1` (`?init_from` explains this directly).
- **Default priors across all 16 rules and selectivity forms:** Verified `B0`, `catchability`, `selectivity` (`logistic`, `double_normal`, `double_richards`, on both `selectivity_length` and `selectivity_age`, including simultaneous multi-quantity calls and silent unused logistic slots 3–6), `growth_L1`, `growth_L2`, `growth_k`, `growth_richards_b`, `growth_L0`, `growth_rmax`, `growth_k_cessation`, `growth_t50` (including `dt = 0.25` age-scaled SD `0.5 = 2 * dt`), `growth_cv_1/2`, `growth_sd_1/2`, `length_comp_theta`, and `weight_comp_theta`, plus `by_blocks()`, `by_seasons()`, `by_partitions()`, and two consecutive `parameter_values(init = ...)` calls.
- **Entry paths and silence on normal workflows:** Verified `opal_from_legacy()` + `opal_setup()` on `opakapaka`, `io_yft`, and `opal_baseline` (silent and bit-identical), `opal_read()` + `opal_check()`, `opal_jitter()`, `opal_multistart()`, `opal_bias_adjust()`, `R/lambdas.R:153`'s updated `init_bias_adj_default` snippet, and a multi-verb `opal_config()` workflow (no spurious #379 messages).
- **Roxygen / help files and vignette:** `man/init_from.Rd`, `man/initial_state.Rd`, `man/opal_obj.Rd`, `man/parameter_values.Rd`, `man/recruitment.Rd`, and `vignettes/io-yft-new-interface.qmd` match their roxygen sources and build behaviour (subject to B1's `init_from` rule).

---

## Not Run

- Full `R CMD check` / `devtools::check()` and Quarto rendering of vignettes (`vignettes/*.qmd`, `dev/vignettes/*.qmd`).
- Heavy extended refits behind `OPAL_EXTENDED_TESTS=true` (full multi-minute WCPO bigeye and IO yellowfin refits), simulation self-tests (`OPAL_SELFTEST=true`), and the performance/memory benchmark suite (`OPAL_BENCHMARK=true`).
- Exhaustive test files outside the two `test_local()` filters above (782 + 2352 = 3134 expectations were executed).

---

## System and R Version

- **OS:** Windows 10 x64 (build 26100), `x86_64-w64-mingw32`
- **R:** `R version 4.6.2 (2026-10-29 ucrt)` (`%USERPROFILE%\AppData\Local\Programs\R\R-4.6.2\bin\Rscript.exe`)
- **Key packages (`renv.lock` restored):** `RTMB 2.0`, `TMB 1.9.25`, `Matrix 1.7-6`, `renv 1.3.1`
- **Reviewed commit:** `ece867d631a85b6b5d5286a6bcda76a49df01e99` against `b2fa93c0` (clean working tree)
