<!-- Gemini review of opal PR 354, run by the user 2026-12-22; local paths shortened -->

# Code Review: `N-DucharmeBarth-NOAA/opal#354` (`347-setup-start-messages`)

- **Head / Base:** `c32965f4` on `fork/347-setup-start-messages` vs `b69f483b` on `origin/dev` (22 files changed, `+673 / -99`).
- **Environment:** R 4.6.2 on Windows (`--vanilla`). Targeted test suite (`devtools::test(filter = "setup-start-messages|opal-setup|selectivity-units|random-effect-validation|runtime-cache")`) passed cleanly: `[ FAIL 0 | WARN 0 | SKIP 2 | PASS 1333 ]`.

---

## Blocking

### B1. `opal_diagnose()` on non-finite starts breaks its return contract under the default Dirichlet-multinomial preset and swallows invalid tolerance arguments
- **Location:** [opal-validation.R](R/opal-validation.R#L70-L91) (and `@return` at [opal-validation.R](R/opal-validation.R#L19-L22), [opal_diagnose.Rd](man/opal_diagnose.Rd#L19-L25))
- **Status:** `verified` (R 4.6.2)
- **Failing inputs and what happens:**
  1. **Default preset (`"dirichlet_multinomial"`) drops `checks`, `metrics`, `warnings`, and `invalid_catch`:** `.opal_start_findings()` builds a multinomial fallback runtime when `runtime$report()` fails under Dirichlet-multinomial, *but* `.opal_diagnose_start()` discards that fallback and calls `runtime$report(p)` on the original Dirichlet-multinomial `runtime` ([opal-validation.R](R/opal-validation.R#L75)). Whenever predictions go non-positive/NaN at the start (the standard small-`B0` failure under the default preset), `runtime$report(p)` errors with `"alpha must be positive"` and hits the `tryCatch` fallback ([opal-validation.R](R/opal-validation.R#L77-L79)):
     ```r
     cfg <- setup_legacy_config("opakapaka")
     cfg_dm <- weights(cfg, "length_composition", distribution = "dirichlet_multinomial")
     x_mn <- opal_obj(opal_setup(parameter_values(cfg, "B0", init = 1)))
     x_dm <- opal_obj(opal_setup(parameter_values(cfg_dm, "B0", init = 1)))
     x_mn$data$catch_obs_ysf[1, 1, 1] <- -5; x_mn <- opal_update(x_mn, data = x_mn$data)
     x_dm$data$catch_obs_ysf[1, 1, 1] <- -5; x_dm <- opal_update(x_dm, data = x_dm$data)

     d_mn <- opal_diagnose(x_mn)
     # length(d_mn$checks) == 16; class(d_mn$warnings) == "character" (len 1);
     # class(d_mn$invalid_catch) == "data.frame" (nrow 1); length(d_mn$metrics) == 4

     d_dm <- opal_diagnose(x_dm)
     # length(d_dm$checks) == 1; d_dm$warnings is NULL;
     # d_dm$invalid_catch is NULL; length(d_dm$metrics) == 0
     ```
     Under the default preset, `warnings` and `invalid_catch` violate `@return` (`character` and `data.frame`), observed-catch diagnostics (`invalid_catch` / `catch_observations_valid`, which depend only on `x$data`) are lost, and `opal_diagnose()` no longer returns "its usual list" as stated in `@details` and the PR description.
  2. **Invalid tolerance arguments are silently swallowed:** Because `.opal_diagnose_report()` validates `penalty_tolerance` and `catch_tolerance` *inside* the `tryCatch(..., error = ...)` block ([opal-validation.R](R/opal-validation.R#L73-L79)), calling `opal_diagnose(x_mn, penalty_tolerance = -1)` (or `NA`, `Inf`, `c(1, 2)`) catches `"Biological tolerances must be non-negative finite scalars."` and returns `list(passes = FALSE, checks = c(start_finite = FALSE), ...)` instead of stopping.
- **Suggested fix:** Validate `penalty_tolerance` and `catch_tolerance` at the top of `opal_diagnose()` before `tryCatch()`. In `.opal_diagnose_start()`, evaluate `.opal_diagnose_report()` using the same multinomial-fallback report (none of `.opal_diagnose_report()`'s 15 biological/catch checks read `lp_lf` or `lp_wf`, only penalties, states, biology, catch, and depletion); if even the fallback cannot produce a report, still populate `warnings = character()` and `invalid_catch` from `.opal_diagnose_catch(x$data$catch_obs_ysf)` rather than `NULL`. Also document `start` in `@return`.

---

## Should-fix

### S1. `.opal_start_findings()` multinomial fallback forces `lf_switch = 1L` and `wf_switch = 1L` even when a component is disabled (`0L`)
- **Location:** [opal-object.R](R/opal-object.R#L641-L648)
- **Status:** `verified` (R 4.6.2)
- **Failing inputs and what happens:**
  1. **Activates a disabled (`use = FALSE`) composition component and blames it in the error message:**
     ```r
     cfg <- setup_legacy_config("opal_baseline")
     cfg <- weights(cfg, "length_composition", distribution = "dirichlet_multinomial")
     cfg <- weights(cfg, "weight_composition", use = FALSE)   # wf_switch == 0L
     x <- opal_obj(opal_setup(parameter_values(cfg, "B0", init = 1)))
     opal_rtmb(x, fresh = TRUE)
     ```
     Actual output:
     `Not finite at the start: lp_cpue (268 of 268 values), lp_lf (485 of 568 values), lp_wf (869 of 1194 values) (the composition likelihoods evaluated as multinomial).`
     `weight_composition` has `use = FALSE` (`wf_switch == 0L`, `lp_wf == 0` in the actual model), yet setting `alt$data$wf_switch <- 1L` turns `get_weight_like()` ON and reports `lp_wf` as non-finite.
  2. **Kills the fallback report when a disabled component lacks arrays/parameters:** On an `opal_obj` with `lf_switch = 3L`, `wf_switch = 0L`, and `n_wf = 5L` (without WF arrays), setting `alt$data$wf_switch <- 1L` causes `.opal_obj_make_runtime(alt)` to error, losing *both* the non-finite terms line and the harvest-rate step line (`Initial objective or gradient is not finite.\nB0 starts at 1.`). Conversely, if neither switch was `> 1L`, rebuilding `MakeADFun(alt)` wastes compilation/tape work for the same failure.
- **Suggested fix:** Only downgrade switches `> 1L` (`2L` Dirichlet, `3L` Dirichlet-multinomial) to `1L`, and only rebuild `alt` when at least one switch changed:
  ```r
  lf_sw <- alt$data$lf_switch; wf_sw <- alt$data$wf_switch
  if (isTRUE(lf_sw > 1L)) alt$data$lf_switch <- 1L
  if (isTRUE(wf_sw > 1L)) alt$data$wf_switch <- 1L
  if (!identical(alt$data$lf_switch, lf_sw) || !identical(alt$data$wf_switch, wf_sw)) { ... }
  ```

### S2. `.opal_start_findings()` checks unweighted `report$lp_*` instead of weighted `report$lp_*_w`, blaming zero-lambda terms
- **Location:** [opal-object.R](R/opal-object.R#L651-L661)
- **Status:** `verified` (R 4.6.2)
- **Failing input and what happens:** Line 651 comments `# The unweighted terms (the _w ones repeat them times their lambdas).` That does not hold when a weight is `0`: `.opal_weight_likelihood()` ([lambdas.R](R/lambdas.R#L106-L110)) explicitly sets `out[weights == 0] <- 0` so `0 * NaN` and `0 * Inf` become `0` and do *not* make the objective non-finite.
  ```r
  cfg <- setup_legacy_config("opakapaka")
  x <- opal_obj(opal_setup(parameter_values(cfg, "B0", init = 1)))
  lmb <- x$lambdas; lmb$cpue <- rep(0, x$data$n_index)
  x <- opal_update(x, lambdas = lmb)
  opal_rtmb(x, fresh = TRUE)
  ```
  Actual output reports `Not finite at the start: lp_cpue (82 of 82 values), lp_lf (81 of 82 values).` even though `report$lp_cpue_w` is `0` for all 82 values (`lambda = 0`, contributing `0` to `nll`). The same happens for `weights(cfg, "index", "index_2", lambda = 0)` when only `index_2` falls in steps after the crash, or `lambdas$penalty = 0` on `lp_penalty` / `lp_init_penalty`.
- **Suggested fix:** Test finiteness against `report[[paste0(n, "_w")]]` when that weighted vector exists in `report` (and for `lp_init_penalty`, only flag it when `report$lp_penalty_w` is also non-finite or `x$lambdas$penalty != 0`), while still formatting the user-facing name as `n` (`lp_cpue`, `lp_lf`, etc.) with counts from the `_w` vector.

### S3. `setup_composition_n` computes median sample size across out-of-calendar rows, causing both false negatives and false positives
- **Location:** [opal-setup.R](R/opal-setup.R#L1492-L1505)
- **Status:** `verified` (R 4.6.2)
- **Failing input and what happens:** `opal_config()` supports `opal_data` tables spanning years outside `first_year:last_year` (`"20 rows of compositions fall outside model years 2001-2005 and are not used"`), and both `.opal_setup_check_composition_samples()` ([opal-setup.R](R/opal-setup.R#L713-L717)) and `.opal_adapter_compositions()` ([opal-legacy.R](R/opal-legacy.R#L1790-L1792)) filter compositions to steps inside `cfg$calendar`. `.opal_setup_message_composition_n()` does not:
  ```r
  catch_df <- data.frame(fleet = "f1", year = 2001:2005, value = 100, units = "t")
  comp_out <- data.frame(fleet = "f1", type = "length", year = rep(1981:1990, each = 2),
                         bin_lower = rep(c(10, 20), 10), bin_upper = rep(c(20, 30), 10), count = 10)
  comp_in  <- data.frame(fleet = "f1", type = "length", year = rep(2001:2005, each = 2),
                         bin_lower = rep(c(10, 20), 5), bin_upper = rep(c(20, 30), 5), count = 2500)
  bio <- biology(natural_mortality = 0.2, growth = c(L1 = 12, L2 = 28, k = 0.3, A1 = 1, A2 = 5),
                 growth_cv = 0.1, maturity = c(length_50 = 18, length_95 = 22),
                 length_weight = c(a = 1e-5, b = 3), steepness = 0.8)
  cfg <- opal_config(opal_data(catch = catch_df, compositions = rbind(comp_out, comp_in)),
                     first_year = 2001, last_year = 2005, dt = 1, catch_method = "harvest_rate",
                     length_bins = c(start = 10, width = 10, count = 2), biology = bio)
  cfg <- weights(cfg, "length_composition", distribution = "multinomial", n_cap = NA, var_adjust = 1)
  opal_setup(cfg)
  ```
  - **False negative (above):** Every in-model sample has `lf_n = 5000`, but the 10 unused 1981–1990 samples (`n = 20`) pull `median(n)` down to `20`, suppressing `setup_composition_n`.
  - **False positive (swap `count = 2500` and `count = 10`):** Every in-model sample has `lf_n = 20`, yet `opal_setup()` emits `Compositions fitted with the multinomial have large input sample sizes: 'f1' length (median 5000)`.
- **Suggested fix:** Filter `comps` in `.opal_setup_message_composition_n()` to observations whose `.opal_row_timing()` step falls in `1..nrow(cfg$calendar)` (matching `.opal_setup_check_composition_samples()`).

### S4. `setup_dm_integerization` fires for `use = FALSE` fleets, and its sole test is skipped on CRAN
- **Location:** [opal-legacy.R](R/opal-legacy.R#L1838-L1872), [composition-schemes.R](R/composition-schemes.R#L322-L331), [test-setup-start-messages.R](tests/testthat/test-setup-start-messages.R#L198-L209), [test-opal-setup-catalogue.R](tests/testthat/test-opal-setup-catalogue.R#L38)
- **Status:** `verified` (R 4.6.2)
- **Failing input and what happens:**
  1. **Fires on disabled (`use = FALSE`) fleets:** When fleet `f1` is fitted (`use = TRUE`, integer `count = 50`, `var_adjust = 1`) and fleet `f2` is left out (`use = FALSE`, `var_adjust = 1e12`, e.g. MFCL/SS3 down-weighted unused fleet), `removal_switch_f` is `c(0L, 1L)` so `f2` never enters `get_length_like()`. Yet `.opal_adapter_compositions()` passes `f2` into `prep_lf_data()` unless `f2` is `use = TRUE` in the *other* composition component ([opal-legacy.R](R/opal-legacy.R#L1825)), and `.opal_prepare_compositions()` counts `zero <- n_int == 0L` over all passed rows:
     ```r
     catch_2f <- data.frame(fleet = rep(c("f1", "f2"), each = 3), year = rep(2001:2003, 2), value = 100, units = "t")
     comp_2f  <- data.frame(fleet = rep(c("f1", "f2"), each = 6), type = "length",
                            year = rep(rep(2001:2003, each = 2), 2),
                            bin_lower = rep(c(10, 20), 6), bin_upper = rep(c(20, 30), 6), count = 50)
     cfg_2f <- opal_config(opal_data(catch = catch_2f, compositions = comp_2f), dt = 1,
                           catch_method = "harvest_rate", length_bins = c(start = 10, width = 10, count = 2),
                           biology = bio)
     cfg_2f <- weights(cfg_2f, "length_composition", "f2", use = FALSE, var_adjust = 1e12)
     opal_setup(cfg_2f)
     # Emits: LF Dirichlet-multinomial integerization skipped 3 observations with total effective sample size 3e-10.
     ```
  2. **CRAN test skip:** [test-setup-start-messages.R](tests/testthat/test-setup-start-messages.R#L199) calls `skip_on_cran()` even though that test only calls `opal_setup()` (~0.2 s, no RTMB build or fit). Because [test-opal-setup-catalogue.R](tests/testthat/test-opal-setup-catalogue.R#L38) delegates `setup_dm_integerization` to `test-setup-start-messages.R` via static source grep, `setup_dm_integerization` is never executed at runtime on CRAN.
- **Suggested fix:** Exclude fleets that will have `removal_switch_f == 1L` (or pass `active_fisheries` / check `used[fishery]`) before emitting `setup_dm_integerization`, and drop `skip_on_cran()` from `"the integerisation message is the Dirichlet-multinomial's"`.

### S5. Non-finite `B0` itself (`exp(log_B0) == Inf`) suppresses the `B0` diagnostic line; finite `fn` + non-finite `gr` gives no cause line
- **Location:** [opal-object.R](R/opal-object.R#L651-L662) and [opal-object.R](R/opal-object.R#L697-L716)
- **Status:** `verified` (R 4.6.2)
- **Failing inputs and what happens:**
  1. **`B0 = Inf` (`log_B0 = 1000`, e.g. passing natural-scale `B0` into `parameters$log_B0`):**
     ```r
     x <- opal_obj(opal_setup(setup_legacy_config("opakapaka")))
     p <- x$parameters; p$log_B0 <- 1000
     opal_rtmb(opal_update(x, parameters = p), fresh = TRUE)
     ```
     Actual output:
     ```
     Initial objective or gradient is not finite.
     Not finite at the start: lp_penalty, lp_init_penalty, lp_cpue (82 of 82 values), lp_lf (82 of 82 values).
     The harvest rates are not finite in step 1 (model year 1949).
     ```
     Because line 700 guards `if (is.finite(b0))`, the `"B0 starts at ..."` line disappears in the exact case where `B0 = Inf` (or `NaN`) is the root cause of every `NaN`.
  2. **Finite objective + non-finite gradient:** `.opal_runtime_start_check()` fails when `!is.finite(f) || any(!is.finite(g))` ([opal-object.R](R/opal-object.R#L612-L614)), but `.opal_start_findings()` inspects neither `f` nor `g`. When `fn(par)` and every `report$lp_*` are finite while `gr(par)` has `NaN`/`Inf` entries, the error prints only `"Initial objective or gradient is not finite.\nB0 starts at 8103.08..."` without naming the parameters whose initial gradient is non-finite.
- **Suggested fix:** Print the `B0` line whenever `length(b0) == 1L && (!is.na(b0) || is.nan(b0))` (clearing `origin` when `!is.finite(b0)` so `"B0 starts at Inf."` / `"B0 starts at NaN."` is shown). Pass `f` and `g` (already computed in `.opal_runtime_start_check()`) into `.opal_start_findings()`, and when `is.finite(f) && any(!is.finite(g))`, add a line naming the non-finite gradient elements (`names(object$par)[!is.finite(g)]`).

### S6. `#352` floor documentation missed user-facing `?weights.opal_config`, `?opal_config_likelihood`, and `?prep_lf_data`
- **Location:** [opal-verbs.R](R/opal-verbs.R#L785) ([weights.opal_config.Rd](man/weights.opal_config.Rd#L60)), [config-likelihood.R](R/config-likelihood.R#L97-L98) ([opal_config_likelihood.Rd](man/opal_config_likelihood.Rd#L22-L23)), and [prep-lf.R](R/prep-lf.R#L77-L79)
- **Status:** `verified`
- **What happens:** The PR updates engine-level roxygen in [likelihoods.R](R/likelihoods.R#L129-L134) and [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1076-L1081) for `#352` (`add_to_comp` is added to predicted catch in `count_units`, not to proportions), but the user-facing configuration docs where 0.3.0 users actually set `add_to_comp` — and where `count_units = "1000s"` amplifies `#352` by 1000× — still state unqualifiedly:
  - [opal-verbs.R](R/opal-verbs.R#L785): `@param add_to_comp Compositions: constant added to proportions, >= 0.`
  - [config-likelihood.R](R/config-likelihood.R#L97-L98): `` `add_to_comp` (a small constant added to proportions) ``
  - [prep-lf.R](R/prep-lf.R#L77-L79): says `lf_addtocomp` is added to *observed* proportions (only true for Dirichlet `lf_obs_prop`, not multinomial or Dirichlet-multinomial).
- **Suggested fix:** Add the same one-sentence stage-1a note (`added in count_units on the predicted side on this engine; #352, stage 1b`) to `weights.opal_config` and `opal_config_likelihood`, and clarify `prep_lf_data` / `prep_wf_data`.

### S7. `setup_composition_samples` pools multiple sexes in its example count/list when ≥2 sexes have duplicates, and advises combining into "one row"
- **Location:** [opal-setup.R](R/opal-setup.R#L718-L732)
- **Status:** `verified` (R 4.6.2)
- **Failing input and what happens:** `key` groups by `(fleet, type, sex, step)` (per Design Decision #2), whereas `group` groups by `(fleet, type)`. When `fleet_1` has 2 `female` samples and 2 `male` samples in the same step (step 42, year 1990), `first <- r[r$step == steps[1], ]` pulls all 4 rows across both sexes:
  `Fleet 'fleet_1' has several length composition samples in one step: steps 42. For example step 42 (model year 1990) has 4: year 1990, month 2 (female); year 1990, month 8 (female); year 1990, month 3 (male); year 1990, month 9 (male). The model takes one sample per fleet and step: combine them into one row (for example, sum the counts by bin and set its sample size; this changes the weighting), or keep one.`
  - This reports 4 colliding samples instead of 2 per sex and advises combining female and male samples together (contradicting Design Decision #2).
  - Also in the same `sprintf`: when `length(steps) == 1L`, `"in one step: steps 42"` uses plural `steps` (and diverges from the template in [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2497)), and `"combine them into one row (... and set its sample size)"` describes a 0.2.0 wide matrix row whereas `cfg$data$compositions` is long-form (one row per bin, where `sum(count)` is the sample size).
- **Suggested fix:** Filter `first` to the first offending sex in `steps[1]` (`first <- first[first$sex %in% first$sex[1], , drop = FALSE]`), use `step %s` vs `steps %s` (updating `CONFIG-SPEC.md` 9.4 to match), and say `"combine them into one sample (for example, sum the counts by bin; this changes the weighting)"`.

---

## Nit

### N1. 0.2.0 multi-season data-list step naming and rounded-sum formatting in `.opal_start_findings()`
- **Location:** [opal-object.R](R/opal-object.R#L684-L693), [opal-calendar.R](R/opal-calendar.R#L159-L168)
- **Status:** `verified` (R 4.6.2)
- **Failing input and what happens:** On a 0.2.0 data-list `opal_obj(data = d4, parameters = p4)` (`calendar = NULL`) with `n_year = 4, n_season = 4, first_yr = 1990` and excessive catch in `catch_obs_ysf[2, 3, 1]`, `opal_build()` stops with:
  `The catches first exceed the vulnerable biomass in step 7: the fleets' harvest rates sum to 148000 (fleet 1 150000).`
  1. In a 0.2.0 `n_season > 1` data list, arrays are indexed `[year, season, fishery]` (`[2, 3, 1]`), so `"step 7"` is an unlabelled flattened index when `dim(hrate)[2] > 1L` and `calendar` is `NULL`.
  2. Rounding `total` to `signif(..., 3)` (`148000`) and individual fleet rates to `signif(..., 2)` (`150000`) makes a single fleet's printed rate exceed the printed sum.
- **Suggested fix:** When `is.null(calendar) && dim(hrate)[2] > 1L`, include `(year %d, season %d of %d)` from `over[1]` and `over[2]`; use `signif(..., 3)` (or omit the parenthetical when only one fleet has `rates > 0` and its rate equals `total`).

### N2. Degenerate `"2001-2001"` and `"1-1"` ranges in `years` / `step_in_year` error messages
- **Location:** [opal-verbs.R](R/opal-verbs.R#L201-L204) and [opal-verbs.R](R/opal-verbs.R#L212-L215)
- **Status:** `verified` (R 4.6.2)
- **Failing input and what happens:** On a 1-year annual model (`year = 2001L, dt = 1`):
  - `parameter_values(cfg, "recruitment_deviation", years = 2005, init = 0)` -> ``parameter_values(): `years` 2005 outside the model years 2001-2001.``
  - `parameter_values(cfg, "recruitment_deviation", step_in_year = 2, init = 0)` -> ``parameter_values(): `step_in_year` 2 outside the steps of a year, 1-1.``
- **Suggested fix:** Format single-element bounds as `"model year %d"` when `year_range[1] == year_range[2]` and `"1 (dt = 1 has one step per year)"` when `per_year == 1L`.

### N3. `B0` `origin == "user"` wording omits `init_from()` and `biology()`
- **Location:** [opal-object.R](R/opal-object.R#L713)
- **Status:** `verified`
- **What happens:** `user = row("set with parameter_values() or priors()")`, whereas `init_from()` ([opal-legacy.R](R/opal-legacy.R#L2005)) and `biology()` also write `origin = "user"` on `B0`.
- **Suggested fix:** Mention `init_from()` (e.g. `"set with parameter_values(), priors() or init_from()"`).

### N4. Missing `@examples` for `years =` / `step_in_year =` and cross-reference in `?opal_config_parameters`
- **Location:** [opal-verbs.R](R/opal-verbs.R#L52-L67), [opal-verbs.R](R/opal-verbs.R#L379-L396), [config-parameters.R](R/config-parameters.R)
- **Status:** `verified`
- **What happens:** Per [DESIGN.md](dev/DESIGN.md) §2 Principle 3 (*"Every function has runnable examples covering its main options"*), neither `parameter_values()` nor `priors()` has an example demonstrating `years =` / `step_in_year =`, and `?opal_config_parameters` cross-references `slot =` for selectivity indexing without mentioning `years =` / `step_in_year =` for step-indexed parameters.
- **Suggested fix:** Add a one-line `years =` example to `parameter_values()` / `priors()` and a pointer in `opal_config_parameters`.

---

## Design Questions (Non-blocking)

1. **Forward compatibility of `.opal_parameter_step_indexed("survival_deviation")` ([opal-verbs.R](R/opal-verbs.R#L165-L168) vs [DESIGN.md](dev/DESIGN.md) §5.6 & [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1129)):**
   `process_error(cfg, "survival")` ([opal-verbs.R](R/opal-verbs.R#L1787)) currently writes one `survival_deviation` row per step (`index = steps`), and `.opal_parameter_step_indexed()` matches `grepl("_deviation$", parameter) & parameter != "initial_deviation"`. However, `DESIGN.md` §5.6 and `CONFIG-SPEC.md` §5.9 define survival process error as deviations on **numbers at age** (`age x step`). When survival deviations are implemented in a later stage, will `years =` / `step_in_year =` select all ages at those steps (alongside a future `ages =` selector), or how will `(age, step)` map onto `parameters$index`?
2. **`years =` (without `step_in_year =`) under `recruitment(deviations = "per_year")` ([opal-verbs.R](R/opal-verbs.R#L186-L193)):**
   Today `years =` requires `deviations = "per_step"` and directs `"per_year"` users to `Use index` (matching Design Decision #3). Because `index` under `"per_year"` is `1..n_model_years` (e.g. `1..3`) rather than calendar year (`2001..2003`), when stage 2 activates `"per_year"` on sub-annual models, should `years = 2002` (with `step_in_year = NULL`) resolve to `match(years, unique(cal$year))` while only `step_in_year` stays restricted to `"per_step"`?

---

## Checked and Found Clean

- **Engine & objective invariance (Design Decision #1):** Verified across [model.R](R/model.R), [dynamics.R](R/dynamics.R), [likelihoods.R](R/likelihoods.R), [priors.R](R/priors.R), and [composition-schemes.R](R/composition-schemes.R) that no numerical calculation, AD tape operation, or parameter map changed; `.opal_start_findings()` runs strictly on the failure path after `.opal_runtime_start_check()` has already detected a non-finite start.
- **Random-effects start failures:** Verified on both `opal_fit()` and `opal_diagnose()` (`opal_update(x, random = "rdev_y")`) that Laplace/inner-Newton start failures continue to stop with the dedicated random-effects explanation (`simpleError`, untouched by `opal_start_not_finite`).
- **Non-harvest-rate start failures:** Verified zero-CPUE (`cpue_data[1, "value"] = 0` with adequate `B0`) reports `Not finite at the start: lp_cpue (1 of 82 values).\nB0 starts at 8103.08.` without fabricating a harvest-rate excess line.
- **`B0` origin suppression after post-setup edits:** Verified `opal_save()` / `opal_read()` round-trips preserve `b0_origin`, `b0_init`, `fleets`, and calendar metadata, while `opal_update(x, parameters = ...)` suppresses stale `b0_origin` (`abs(b0 - init) <= 1e-6 * abs(init)`).
- **Step naming across calendars:** Verified `.opal_step_label()` on annual (`dt = 1`), quarterly (`dt = 0.25`), custom `year_start_month`, and unconfigured 0.2.0 single-season objects (`calendar = NULL`), plus single-fleet and multi-fleet (>4 fleets truncated cleanly via `.opal_enumerate(..., max = 4L)`) `hrate_ysfa` slices without dimension-drop bugs.
- **Selectivity width message de-duplication:** Verified `.opal_estimates_table()` no longer emits `setup_selectivity_implausible_width` in `opal_estimates()` or downstream plot callers (for both length- and age-based selectivity), and verified that [test-selectivity-units.R](tests/testthat/test-selectivity-units.R#L405-L421) genuinely fails (`1` message emitted on `par_sel[2]`) if the [opal-estimates.R](R/opal-estimates.R#L114-L116) change is reverted.
- **`years` / `step_in_year` validation:** Verified `NA`, fractional (`1950.5`), empty (`integer(0)`), combined `years` + `index`, `slot` + `years`/`step_in_year`, `initial_deviation` (age-indexed, rightly rejected), and non-`per_step` recruitment maps all stop with `opal_verb_value`.
- **Seasons within a step (Design Decision #4):** Verified `opal_from_legacy()` with `n_season > 1` stops cleanly naming stage 1a scope.
