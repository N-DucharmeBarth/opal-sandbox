# Independent Code Review: `fork/298-engine-records` (`3069dc76` vs `fe93a767`)

## Blocking Findings

### B1. `.opal_engine_scheme()` evaluates `min_size`/`max_size` before snapping edges and never snaps native weight edges, diverging from 0.2.0 under the legacy preset
* **Location:** [engine-records.R](R/engine-records.R#L149-L173)
* **Status:** Verified
* **Failing inputs & what happens:**
  1. **Length edges and `min_size` both within `length_edge_tol` of a grid edge (`L150-L162`):** On a `10`–`50` cm grid (`width = 10`, `length_edge_tol = 0.5`, `preset = "legacy"`), a sample with `edges = c(10.3, 20.3, 30.3, 40.3, 50.3)` (`count = c(10, 20, 30, 40)`) is `native = TRUE`, and `min_size = 19.7, max_size = 30` passes `.opal_setup_check_likelihood_values()` (`|20 - 19.7| <= 0.5`). Because `first` is computed *before* snapping `edges` to `grid$source`, `edges[-1] <= min_size + tol` tests `20.3 <= 20.2` (`FALSE`), yielding `first = 1L` (`edges = c(10, 20, 30, 40)`, `comp_obs = c(10, 20, 70)`, 3 bins), whereas `opal_setup(cfg)$inputs$data` snaps `minbin` to bin 2 (`lf_obs_flat = c(30, 70)`, 2 bins).
  2. **Native weight edges within `weight_edge_tol` not snapped to `grid$grid` (`L158-L169`):** Snapping at `L158` runs only `if (type == "length")`. With `preset = "legacy"`, weight grid `0`–`10` kg by `2` (`weight_edge_tol = 0.05`), and sample edges `c(0, 2.04, 4.04, 6.04, 8.04, 10)` (`native = TRUE`), 0.2.0 builds `wf_rebin_s[[1]]` on `model_edges = c(0, 2, 4, 6, 8, 10)` while `.opal_engine_scheme()` uses unsnapped `kept`, producing `max(abs(wf_rebin_s[[1]] - schemes[[1]]$rebin)) = 0.043956`.
* **Suggested fix:** Snap `edges` to `grid$source` (for `"length"`) and to `grid$grid` (for `"weight"` when `legacy && native`), and snap `min_size`/`max_size` to `grid$grid` when within `tol`, *before* computing `first` and `last`.

---

### B2. `.opal_engine_bin_grid()` runs on unused or out-of-calendar weight compositions when `length_bins` is `NULL`, emitting a spurious base-R warning into `setup$messages` (regression vs `fe93a767`)
* **Location:** [engine-records.R](R/engine-records.R#L118-L135), [engine-records.R](R/engine-records.R#L217-L225)
* **Status:** Verified (compared against `fe93a767`)
* **Failing input & what happens:** An at-age model with no length grid (`inputs$length_bins` is `NULL`), `length_weight` present, and weight compositions that either have `use = FALSE` or fall outside `[first_year, last_year]` (`ENGINE-SPEC` 3.3 explicitly allows both without a length grid). On `fe93a767`, `opal_setup(cfg)` succeeded cleanly with no warnings. On `3069dc76`, `.opal_engine_composition_records()` builds `grids` for `unique(s$type)` across all rows of `cfg$data$compositions` *before* filtering to `used <- !is.na(s$step) & lik$use`: `edges` is `NULL`, `source` is `numeric(0)`, and `min(diff(source))` emits `Warning in min(diff(source)) : no non-missing arguments to min; returning Inf`, which `opal_setup()` records into `setup$messages` with `id = NA`.
  *(Related pre-existing gap in [opal-setup.R](R/opal-setup.R#L945-L949): when a `weight` at-age version replaces `length_weight` and `weight_bin_*` settings are present with `use = TRUE`, `.opal_setup_check_biology()` waives `length_weight`, causing both `.opal_adapter()` and `.opal_engine_bin_grid()`/`rebin_matrix()` to abort with unclassed `simpleError: invalid 'ncol' value (< 0)` because `ab` is `list(NULL, NULL)`.)*
* **Suggested fix:** In `.opal_engine_composition_records()`, compute `keep <- k[!is.na(s$step[k]) & lik$use[k]]` first and build `grids` only for `unique(s$type[keep])`. In `.opal_setup_check_biology()`, require `length_weight` whenever `.opal_setup_composition_fleets(cfg, "weight")` is non-empty, regardless of `weight_bin_width`.

---

### B3. `.opal_engine_scheme()` drops the bin at `max_size` (and can drop all samples) when `weight_bin_*` is absent and `weight_edge_tol = 0`
* **Location:** [engine-records.R](R/engine-records.R#L150-L155)
* **Status:** Verified
* **Failing input & what happens:** `.opal_check_settings()` ([opal-config.R](R/opal-config.R#L808)) permits `weight_edge_tol = 0` (`tol >= 0`). On a default-preset model with weight compositions in bins `0-2, 2-4, 4-6, 6-8` kg (`count = c(5, 10, 15, 20)`), no `weight_bin_*` settings (`grid$width` is `NULL`), `weight_edge_tol = 0`, and `weights(cfg, "weight_composition", min_size = 2, max_size = 4, tails = "truncate")`:
  `top <- max_size + (grid$width %||% (2 * tol))` evaluates to `4 + 0 = 4`, so `last <- sum(edges[-(n + 1L)] < top - tol)` tests strict `< 4` and drops bin `4-6` (`edges = c(2, 4)`, `n = 10` instead of `c(2, 4, 6)`, `n = 25`). When `min_size = 2, max_size = 2` (1-bin range), `first = 2 > last = 1`, silently dropping all samples (`nrow(composition_records) == 0`).
* **Suggested fix:** Replace the `2 * tol` trick with an explicit branch on `is.null(grid$width)`:
  ```r
  last <- if (is.null(grid$width)) {
    sum(edges[-(n + 1L)] <= max_size + tol)
  } else {
    sum(edges[-(n + 1L)] < max_size + grid$width - tol)
  }
  ```

---

### B4. Scheme cache key `signif(edges, 10)` collides distinct bin edges exceeding `*_edge_tol`, mis-rebinning samples and violating order invariance
* **Location:** [engine-records.R](R/engine-records.R#L231-L240)
* **Status:** Verified
* **Failing input & what happens:** With `length_bins = c(start = 100, width = 1, count = 20)` (`length_edge_tol = 1e-8`), Sample 1 (`year = 2001`, `edges = c(100, 101, 120)`) is aligned and Sample 2 (`year = 2002`, `edges = c(100, 101 + 4e-8, 120)`) is off-grid (`4e-8 > tol = 1e-8`; in `"mm"` at `1000`–`2000` mm, 10 significant digits truncates `4e-5` mm). `opal_setup(cfg)` emits `setup_bins_rebinned` and the 0.2.0 adapter creates 2 schemes (`lf_rebin_s[[2]][, 2] = c(4e-8, 1)`), whereas `signif(101 + 4e-8, 10)` formats as `"101"`, hitting Sample 1's `known[[key]]` cache entry and skipping `.opal_engine_scheme()`. Swapping the years (`2001` vs `2002`) flips the single cached scheme to the misaligned matrix `c(4e-8, 1)` for the aligned sample as well.
* **Suggested fix:** Format `edges` at full double precision in the lookup key (`sprintf("%.17g", edges)`); post-snapping scheme sharing is already handled by `vapply(schemes, identical, logical(1), x$scheme)` at `L236`.

---

## Should-Fix Findings

### S1. `composition_records` omits midpoint time `t` when sorting within a step, violating `ENGINE-SPEC` R17
* **Location:** [engine-records.R](R/engine-records.R#L224)
* **Status:** Verified
* **Failing inputs & what happens:** `ENGINE-SPEC` R17 specifies `composition_records` in order of *step, fleet, type and time* (and `schemes` numbered by first use). Line 224 orders by `order(s$step, s$fleet, s$type, s$fraction, s$month, s$season, s$sex, method = "radix")`:
  1. With `year_start_month = 10`, two samples in model year `2002` (`step = 2`, `fraction = 0`) dated Nov 2001 (`year = 2001, month = 11`) and Feb 2002 (`year = 2002, month = 2`) sort by `month` (`2 < 11`), placing Feb 2002 *before* Nov 2001.
  2. With `year_start_month = 1`, a Quarter 1 sample (`year = 2002, season = 1`, mid-Feb) and a November sample (`year = 2002, month = 11`) sort `month = 11` before `month = NA`, placing November *before* Quarter 1.
* **Suggested fix:** Compute `t <- .opal_row_timing(s[c("year", "month", "season")], cfg$data$seasons, .opal_setting(cfg, "first_year"), .opal_setting(cfg, "dt"), .opal_setting(cfg, "year_start_month"))$t` and sort by `order(s$step, s$fleet, s$type, s$fraction, t, s$month, s$season, s$sex, method = "radix")`, matching `.opal_engine_index_records()` (`L91-L94`).

---

### S2. `opal_setup()` leaves `min_size` and `max_size` unvalidated when `weight_bin_*` (or `length_bin_*`) is absent
* **Location:** [opal-setup.R](R/opal-setup.R#L1500-L1536), [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1023)
* **Status:** Verified
* **Failing input & what happens:** On a default-preset model with weight compositions (`0-2, 2-4, 4-6` kg) and no `weight_bin_*` settings:
  1. Direct edits setting `cfg$likelihood$min_size` or `max_size` to `-5`, `Inf`, `-Inf`, or `NaN` all pass `opal_setup(cfg)` without `setup_likelihood` (`max_size = -5` or `min_size = Inf` silently drops all samples under `tails = "truncate"` or pools everything into 1 bin under `"accumulate"`; `is.na(NaN)` treats `NaN` as `NA`).
  2. `weights(cfg, "weight_composition", min_size = 100, max_size = 200)` (or `min_size = 1, max_size = 5`) also passes `opal_setup(cfg)`, contradicting [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1023) (*"Lower edges of the first and last model bins kept (of the sample's bins for weight compositions of a model without `weight_bin_*` settings)"*).
* **Suggested fix:** In `.opal_setup_check_likelihood_values()`, reject `is.nan(x)` and `!is.na(x) && (!is.finite(x) || x < 0)` on `min_size` and `max_size` for every composition row, and either validate against the fleet's sample lower edges when `weight_bin_width` is `NULL` or align `CONFIG-SPEC.md` 5.10 if arbitrary finite `>= 0` bounds are intended for generalised weight bins.

---

### S3. Surviving mutations: 14 distinct untested behaviours across `engine-records.R`, `engine-inputs.R`, and `opal-config.R`
* **Status:** Verified — each mutation below was applied one at a time in an isolated copy of `3069dc76` and survived the full, unmodified `test-spec-298-records.R` and `test-engine-records.R` suites with `0` failures (`M29` and `M30` survived the full `test-opal-config.R` suite with `0` failures); every proposed hand-worked test below was verified to pass on `3069dc76` and fail under its mutation.

| ID | File & line | Mutation that passes all tests | What is missing |
|---|---|---|---|
| **M01** | [engine-records.R](R/engine-records.R#L31) | `<= 1e-9` → `< 1e-9` | Exact `1e-9` boundary (`c(0, 1e-9)` -> `c(0, 0)`) |
| **M02** | [engine-records.R](R/engine-records.R#L56) | `tm$origin == "data"` → `TRUE` | Split catch row (`!is.na(year)`) edited to `origin = "user"` with `fraction = 0, fraction_end = NA` under `"continuous"` |
| **M03–M05, M09–M10** | [engine-records.R](R/engine-records.R#L72-L74), [L123](R/engine-records.R#L123), [L135](R/engine-records.R#L135) | Replace `.opal_setting(cfg, "mass_units" / "count_units" / "length_units")` with `"kg"` / `"1000s"` / `"cm"` (5 separate survivors) | Non-default model unit settings (`length_units = "mm"`, `mass_units = "lb"`, `count_units = "n"`) |
| **M07** | [engine-records.R](R/engine-records.R#L94) | Drop `fraction` from `order(step, fraction, d$index, t, ...)` | In `test-engine-records.R:885`, `"b1"` was moved to `0.5` while `"a1"` stayed at `0` (already alphabetical); moving `"a1"` to `0.5` while `"b1"` stays at `0` miswires `index_records$event` (`engine-inputs.R:50`) |
| **M08** | [engine-records.R](R/engine-records.R#L106) | `.opal_engine_in_weight(d$units[k])` → `d$units[k] %in% c("weight", "t")` | Index series with `units = "kg"` or `"lb"` (`in_weight = TRUE`) and `"n"` or `"1000s"` (`FALSE`) |
| **M11** | [engine-records.R](R/engine-records.R#L134) | Ignore `.opal_setting(cfg, "weight_edge_tol", ...)` | Explicit `weight_edge_tol` setting (`length_edge_tol` is tested; `weight_edge_tol` is not) |
| **M13** | [engine-records.R](R/engine-records.R#L229) | Convert `bin_units` only when `s$type[i] == "weight"` | Length compositions with `bin_units` (`"cm"` on `"mm"` grid, `"mm"`, or `"in"`) |
| **M14** | [engine-records.R](R/engine-records.R#L300) | `group <- .opal_key(records$type, records$fleet)` → `records$fleet` | One fleet with *both* length and weight `"catch_weighted"` samples in a step without catch (must emit 2 `setup_composition_snapshot` messages) |
| **M17** | [engine-records.R](R/engine-records.R#L285) | Drop `time[k]` from `order(records$step[k], records$fleet[k], time[k])` | One fleet and step with `"length"` `"catch_weighted"` (`time = NA`) and `"weight"` `"snapshot"` (`time = 0.5`): `0.5` must sort before `NA` |
| **M20** | [engine-records.R](R/engine-records.R#L374-L377) | Drop `"catch"` from `process`/`target`/`step`/`fraction` in `.opal_engine_check_intervals()` | Another fleet's catch interval/pulse starting strictly inside `(a, b)` (e.g. `'b'` on `[0.5, 1]` inside `'a'`'s `[0, 1]`) |
| **M23** | [engine-records.R](R/engine-records.R#L153) | `if (!is.na(max_size))` → `if (!is.na(min_size) && !is.na(max_size))` | `max_size` set alone with `min_size = NA` (`min_size` alone is tested; `max_size` alone is not) |
| **M27** | [engine-inputs.R](R/engine-inputs.R#L40) | `if (abs(dt - 1/12) < 1e-9) stop()` | Monthly steps (`dt = 1/12`) in `.opal_engine_inputs()` |
| **M31** | [engine-records.R](R/engine-records.R#L107) | `if (length(k) == 1L) 1L else ...` on `creep_step` | Single-row `index_records` `creep_step == 0L` |
| **M29, M30** | [opal-config.R](R/opal-config.R#L477), [L502](R/opal-config.R#L502) | `keep[1] <= keep[2]` → `<`; `.opal_comp_sample(d)` → `d[c("fleet","year","month","season")]` | `config_years_incomplete` leaving 1 complete year (`keep[1] == keep[2]`); `config_year_start` with length + weight samples on the same moved date |

* **Suggested hand-worked tests (verified to pass on `3069dc76` and kill all 19 mutants):**
```r
test_that("mutations: boundaries, non-default model units, fraction order, and dt = 1/12", {
  # M01: exact 1e-9 boundary merges to 0.
  t1 <- engine_config()$timing
  k <- which(t1$process == "index")[1:2]
  t1$fraction[k] <- c(0, 1e-9)
  expect_identical(.opal_engine_times(t1)$fraction[k], c(0, 0))

  # M02: split catch row with origin = "user" and no fraction_end stops under continuous.
  cfg_split <- engine_config(year_start_month = 10L, first_year = 2001, last_year = 2004)
  cfg_split$timing$origin[which(cfg_split$timing$process == "catch" & !is.na(cfg_split$timing$year))[1]] <- "user"
  expect_error(.opal_engine_inputs(engine_set(cfg_split, "catch_method", "continuous")),
               class = "opal_setup_catch_interval")

  # M03-M05, M09-M10, M13: non-default model units (mm, lb, n) and length bin_units.
  dat_u <- engine_quiet(opal_data(
    fleets = data.frame(fleet = c("f_mass", "f_num"), type = "fishery", units = c("kg", "1000s")),
    catch = rbind(data.frame(fleet = "f_mass", year = 2001:2002, value = 10, units = "kg"),
                  data.frame(fleet = "f_num",  year = 2001:2002, value = 2,  units = "1000s")),
    compositions = rbind(
      data.frame(fleet = "f_mass", type = "length", year = 2001L,
                 bin_lower = c(10, 20), bin_upper = c(20, 30), count = c(3, 7), bin_units = "cm"),
      data.frame(fleet = "f_mass", type = "weight", year = 2001L,
                 bin_lower = c(0, 1), bin_upper = c(1, 2), count = c(4, 6), bin_units = "kg"))))
  cfg_u <- engine_config(data = dat_u, length_bins = c(start = 100, width = 100, count = 3))
  cfg_u <- engine_set(engine_set(engine_set(cfg_u, "length_units", "mm"), "mass_units", "lb"), "count_units", "n")
  eu <- .opal_engine_inputs(cfg_u)
  expect_equal(eu$removals$catch[eu$removals$fleet == "f_mass"], rep(10 / 0.45359237, 2))
  expect_equal(eu$removals$catch[eu$removals$fleet == "f_num"], c(2000, 2000))
  expect_equal(eu$schemes[[1]]$edges, c(100, 200, 300))
  expect_equal(eu$schemes[[2]]$edges, c(0, 1, 2) / 0.45359237)

  # M07, M08, M31: "a1" at fraction 0.5 after "b1" at 0; units "kg"/"n"; 1-row creep_step.
  dat_i <- engine_quiet(opal_data(
    fleets = data.frame(fleet = "f", type = "fishery", units = "t"),
    catch = data.frame(fleet = "f", year = 2001:2002, value = 10, units = "t"),
    indices = rbind(
      data.frame(index = "a1", fleet = "f", year = 2001L, value = 10, sd_log = 0.2, units = "kg"),
      data.frame(index = "b1", fleet = "f", year = 2001L, value = 20, sd_log = 0.2, units = "n"))))
  cfg_i <- engine_config(data = dat_i, length_bins = c(start = 10, width = 10, count = 4))
  cfg_i$timing$fraction[cfg_i$timing$process == "index" & cfg_i$timing$target == "a1"] <- 0.5
  ei <- .opal_engine_inputs(cfg_i)
  expect_identical(ei$index_records$index, c("b1", "a1"))
  expect_equal(ei$events$fraction[ei$index_records$event], c(0, 0.5))
  expect_equal(exp(ei$index_obs[ei$index_records$obs]), c(20, 10))
  expect_identical(ei$index_records$in_weight, c(FALSE, TRUE))
  cfg_i$likelihood$use[cfg_i$likelihood$target == "b1"] <- FALSE
  expect_identical(.opal_engine_inputs(cfg_i)$index_records$creep_step, 0L)

  # M11, M14, M17, M20, M23, M27: weight_edge_tol; per-type snapshot message & accumulator sort;
  # catch inside catch interval; max_size alone; dt = 1/12.
  cfg_wt <- engine_weight_grid(
    engine_config(data = engine_quiet(opal_data(
      fleets = data.frame(fleet = "f", type = "fishery", units = "t"),
      catch = data.frame(fleet = "f", year = 2001:2002, value = 10, units = "t"),
      compositions = data.frame(fleet = "f", type = "weight", year = 2001L,
                                bin_lower = c(0, 2.02, 4), bin_upper = c(2.02, 4, 6), count = 3:5))),
      preset = "legacy", length_bins = c(start = 10, width = 10, count = 5)),
    start = 0, width = 2, count = 3L)
  cfg_wt <- engine_set(cfg_wt, "weight_edge_tol", 0.05)
  cfg_wt$likelihood$min_size[cfg_wt$likelihood$component == "weight_composition"] <- 2
  expect_length(.opal_engine_inputs(cfg_wt)$comp_obs, 2L)

  cfg_m20 <- engine_set(engine_config(), "catch_method", "continuous")
  kb <- which(cfg_m20$timing$process == "catch" & cfg_m20$timing$target == "b")
  cfg_m20$timing$fraction[kb] <- 0.5
  cfg_m20$timing$fraction_end[kb] <- 1
  cfg_m20$timing$origin[kb] <- "user"
  expect_error(.opal_engine_inputs(cfg_m20), class = "opal_setup_catch_interval")

  cfg_max <- engine_tails("truncate", min_size = NA_real_, max_size = 30)
  e_max <- .opal_engine_inputs(cfg_max)
  expect_equal(list(e_max$schemes[[1]]$edges, e_max$composition_records$n[1], e_max$comp_obs[1:3]),
               list(c(10, 20, 30, 40), 14, c(1, 4, 9)))

  dat_m12 <- engine_quiet(opal_data(
    fleets = data.frame(fleet = "a", type = "fishery", units = "t"),
    catch = data.frame(fleet = "a", year = 2001L, value = 120, units = "t"),
    indices = data.frame(index = "srv", fleet = "a", year = 2001L, month = c(1L, 7L, 12L),
                         value = c(2, 4, 8), sd_log = 0.2, units = "t")))
  e_m12 <- .opal_engine_inputs(engine_config(
    engine_biology(growth = c(L1 = 10, L2 = 80, k = 0.3, A1 = 1 / 12, A2 = 2), n_age = 24),
    data = dat_m12, dt = 1 / 12, length_bins = c(start = 10, width = 10, count = 4)))
  expect_equal(e_m12$removals$catch, rep(10, 12))
  expect_identical(e_m12$events$step[e_m12$index_records$event], c(1L, 7L, 12L))
})
```
And for `M14`/`M17` (length + weight samples on one fleet) and `M29`/`M30` (`test-opal-config.R`):
```r
# M14 & M17 (test-engine-records.R):
dat_lw <- engine_quiet(opal_data(
  fleets = data.frame(fleet = c("a", "b"), type = "fishery", units = "t"),
  catch = rbind(data.frame(fleet = "a", year = 2001L, value = 10, units = "t"),
                data.frame(fleet = "b", year = 2001:2002, value = 10, units = "t")),
  compositions = rbind(
    data.frame(fleet = "a", type = "length", year = 2002L, bin_lower = c(10, 20), bin_upper = c(20, 30), count = c(3, 7)),
    data.frame(fleet = "a", type = "weight", year = 2002L, bin_lower = c(0, 1),   bin_upper = c(1, 2),   count = c(4, 6)))))
cfg_lw <- engine_config(data = dat_lw, length_bins = c(start = 10, width = 10, count = 4))
cfg_lw$likelihood$form[grepl("_composition$", cfg_lw$likelihood$component)] <- "catch_weighted"
msgs <- character()
withCallingHandlers(.opal_engine_inputs(cfg_lw), opal_setup_composition_snapshot = function(m) {
  msgs <<- c(msgs, conditionMessage(m)); invokeRestart("muffleMessage")
})
expect_length(msgs, 2L)
cfg_lw$timing$fraction[cfg_lw$timing$process == "composition"] <- 0.5
cfg_lw$data$catch <- rbind(cfg_lw$data$catch, data.frame(fleet = "a", year = 2002L, month = NA_integer_, season = NA_integer_, value = 10, units = "t"))
cfg_lw$likelihood$form[cfg_lw$likelihood$component == "weight_composition"] <- "snapshot"
expect_identical(.opal_engine_inputs(cfg_lw)$accumulators$form, c("snapshot", "catch_weighted"))

# M29 & M30 (test-opal-config.R):
expect_warning(
  suppressMessages(opal_config(opal_data(catch = data.frame(fleet = "a", year = 2001:2002, value = 10, units = "t")),
                               dt = 1, year_start_month = 10)),
  "Give first_year = 2002 and last_year = 2002 to leave them out",
  class = "opal_config_years_incomplete")
```

---

### S4. Test integrity: fractional/weight `rebin` weights are never checked by hand, and `test-spec-298-records.R` has two unlisted edits vs `0b5e99f3`
* **Locations:** [test-engine-records.R](tests/testthat/test-engine-records.R#L716), [test-spec-298-records.R](tests/testthat/test-spec-298-records.R#L147-L150), [test-spec-298-records.R](tests/testthat/test-spec-298-records.R#L738)
* **Status:** Verified
* **Details:**
  1. **Shared helpers in expected values:** All hand-worked `rebin` matrices in both test files are aligned (`0`/`1` entries only). For fractional/weight rebinning, [test-engine-records.R](tests/testthat/test-engine-records.R#L716) computes the expected matrix via `rebin_matrix(edges, seq(0, 10, by = 2))` — the same helper called by `.opal_engine_scheme()` (`L173`) and `.opal_composition_registry()`. Adding one hand-worked fractional column check (e.g., length bin `40`–`50` cm with `a = 1e-5, b = 3` spans `0.64`–`1.25` kg of width `0.61` kg, splitting into weight bins `0`–`1` and `1`–`2` kg with `accumulate` as `(1 - 0.64) / 0.61 = 36 / 61` and `25 / 61`) removes the circularity. *(Other shared helpers between `.opal_adapter()` and `.opal_engine_inputs()` — `.opal_catch_steps()`, `.opal_row_timing()`, `.opal_unit_to_biomass()`, `.opal_unit_convert()`, `.opal_pool_composition()`, `.opal_integerize_composition()` — already have independent hand-worked checks in `test-spec-298-records.R` and `test-engine-records.R:769-1010`.)*
  2. **Diff against `0b5e99f3` (`fork/tmp-298-spec-tests`):** Beyond removing the two `catch_method = "pope"` assertions (documented in commit `9d15bb99` and Design Decision 15), commit `9d15bb99` made two unlisted edits to the spec author's file:
     - Deleted `test_that("design section 2: the steps are the calendar", ...)` (`0b5e99f3` lines 149–157; covered in `test-spec-298-tables.R:122-129`).
     - Changed `"1 length composition samples of 'longline'"` (`fixed = TRUE`, `0b5e99f3` line 752) to regex `"1 length composition samples? of 'longline'"` (`L738`), masking the wording difference against `dev/CONFIG-SPEC.md` 9.4 (see N2).

---

## Nits

### N1. `"1 fishing months"` plural in `config_years_incomplete`
* **Location:** [opal-config.R](R/opal-config.R#L488-L490)
* **Status:** Verified
* **Failing input & what happens:** Catch in July (`month = 7`) only for `2001:2003` plus an index in `2001:2004` warns: `"The catch covers 0 of the 1 fishing months of model year 2004..."`.
* **Suggested fix:** `if (all(expected)) "months" else if (sum(expected) == 1L) "fishing month" else "fishing months"`.

### N2. `dev/CONFIG-SPEC.md` 9.4 `setup_composition_snapshot` template omits singular form
* **Location:** [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2691), [engine-records.R](R/engine-records.R#L301-L306)
* **Status:** Verified
* **Details:** Code emits `"1 length composition sample of 'longline' asks ...; it is ..."`, while `CONFIG-SPEC.md` 9.4 shows only the plural template without the parenthetical singular note used on `config_outside_calendar` and `config_fleet_no_data`.
* **Suggested fix:** Add `("1 {type} composition sample ... asks ... it is")` to the `setup_composition_snapshot` row in `dev/CONFIG-SPEC.md`.

### N3. Unreachable `d$month, d$season` tie-breaker in `.opal_engine_index_records()`
* **Location:** [engine-records.R](R/engine-records.R#L90-L94)
* **Status:** Verified
* **Details:** Because `opal_data()` rejects overlapping calendar months within an index series (`data_time_overlap`), any two rows of one `d$index` cover disjoint contiguous month runs and have strictly distinct midpoints `t`; the tie described in *"Month and season only order rows with the same midpoint"* cannot arise for valid `opal_data`.
* **Suggested fix:** Remove `d$month, d$season` and the comment sentence (or note it is defensive against unvalidated tables).

---

## Design Questions

1. **Readability of `R/engine-records.R` and fields not read by `engine()` (Review Area 9):**
   - `R/engine-records.R` (498 lines) is clear, compact, and readable for a quantitative fisheries scientist: unit conversions, effective sample size (`min(total, n_cap) / var_adjust`), tail pooling vs truncation, and survival interval construction map directly onto the `ENGINE-SPEC` rules cited in the comments.
   - Two spots can be made clearer:
     - [engine-inputs.R](R/engine-inputs.R#L49-L50) wires `index_records$event <- inputs$events$event[inputs$events$kind == "index"]` purely by position, assuming `events` and `index` sorted identically (as `M07` showed, any sort-key mismatch silently miswires `event` pointers). Matching `e$event[e$kind == "index"][match(index$obs, e$ref[e$kind == "index"])]` makes the invariant explicit.
     - Writing the `is.null(grid$width)` case explicitly in `.opal_engine_scheme()` (`L151-L153`, see B3) is much easier to follow than `top <- max_size + (grid$width %||% (2 * tol))`.
   - **Fields not read by `engine()` itself:**
     - `schemes[[k]]$type`, `schemes[[k]]$edges`, and `schemes[[k]]$tails`: the likelihood only multiplies by `rebin` (`ENGINE-SPEC` 6), which already folds in length-to-weight mapping and tails. `edges` will be needed by `opal_simulate()` (#363) and residual helpers (#312) when `tails = "truncate"` drops outer bins; `type` and `tails` are descriptive metadata (and `composition_records` carries both `type` and `component`).
     - `accumulators$open` and `accumulators$close`: under stage 1b's batched prediction (`ENGINE-SPEC` 6, R30), `snapshot` events write `A[acc]` and `removal` events add via `removals$accumulator`, so the walk itself does not read `open`/`close` until a state-space/per-event mode needs accumulator lifetimes.
2. **Hardcoded `inputs$biology$length_weight[1]` in `.opal_engine_bin_grid()` ([engine-records.R](R/engine-records.R#L127)):**
   - Every weight sample's bin grid uses row 1 of `inputs$biology`, whereas `composition_records$biology` resolves `.opal_engine_biology_at(inputs, s$step)` per step. Setup blocks multiple `length_weight` versions until stage 8 (`stage_versions`), so this holds today, but stage 8 will need `grids` and `schemes` keyed by the step's `length_weight` version.
3. **Two-step `config_years_incomplete` warning when applying a one-sided remedy ([opal-config.R](R/opal-config.R#L464-L482)):**
   - Because fishing months (`colMeans(caught[fished, ]) >= 0.5`) depend on the number of fished years in `years[1]:years[2]`, trimming one incomplete end (e.g., `2001:2005` -> `last_year = 2004`, dropping a 1-month 2005) shrinks the denominator from 5 to 4; a month fished in 2 of the remaining 4 years rises from `0.4` to `0.5` and can trigger a second `config_years_incomplete` warning on `2001` when the user runs the suggested `last_year = 2004`. Checking that `keep` is a fixed point of the test would avoid a second warning.

---

## Checked and Found Clean

* **Repository & branch integrity:** Verified `fork/298-engine-records` `HEAD` is `3069dc76a4c56e856a75cec401a83c3deeb88505` stacked on `fe93a76721bf846194d1c664b77c0261bbf9dccc`; neither checkout was modified.
* **Filtered test suite:** Ran `testthat::test_local(filter = '^(engine-inputs|engine-records|spec-298-state|spec-298-tables|spec-298-records|length-grid|opal-setup|opal-setup-catalogue|opal-config|opal-legacy|setup-start-messages|silent-changes)$')` with `NOT_CRAN=true`: **10,815 passed, 0 failed, 0 warnings, 2 skipped** (`OPAL_EXTENDED_TESTS`).
* **Adapter structure-check removal (`R/opal-legacy.R:915`):** Verified all callers of `.opal_adapter()` and `.opal_setup_inputs()` across `R/`. Only `opal_setup()` calls them, in `phase("inputs")`, strictly after `phase("format")` runs `.opal_setup_check_format()` -> `.opal_config_check(cfg)` (any format mismatch records `setup_config_format` and aborts at the end of `phase("format")`). No broken-structure configuration can reach `.opal_adapter()` through exported functions.
* **Bundled & synthetic 0.2.0 equivalence:** Verified `events`, `removals`, `accumulators`, `index_records`, `index_obs`, `composition_records`, `comp_obs`, `schemes`, `settlement`, and `deviation_map` against `opal_setup(cfg)$inputs$data` on `opal_baseline`, `opakapaka`, `wcpo_bet`, `io_yft`, swordfish-like, albacore-like, and October-start annual/monthly shifted models (matching `fn` and `gr`).
* **Design decisions 1–17:** Verified R10 `1e-9` global time merging (including interval ends and post-merge `.opal_check_event_times()`), R11 gapless/non-overlapping survival intervals and `fished = FALSE` on owned intervals, R12 default vs edited catch timing and interval checks, R14 October and July boundary model years, R18 snapshots vs legacy empty accumulators (`open = close = NA`) and muffled `setup_composition_snapshot` when `inputs` is non-`NULL`, R54/R56 `add_to_comp` and DM rounding across all 3 distributions x 2 presets, #380 tails (`accumulate`, `truncate`, `truncate_predicted`) with `n` before `n_cap`/`var_adjust`, `creep_step` midpoint ordering, empty zero-row table column types, and `bias_adj_y` read from `settlement$bias_adjustment`.

## Not Run

* Extended end-to-end refit tests gated behind `OPAL_EXTENDED_TESTS=true` (2 skipped tests in `test-opal-legacy.R:986` and `test-opal-setup.R:1202`), simulation self-tests (`OPAL_SELFTEST=true`), reference library child-process tests (`test-reference-*.R`), and `benchmark.yaml` A/B timing/memory suites.
* Test files outside the requested 12-file filter.

## Environment

* **OS:** Windows 11 x64 (build 26100), PowerShell (`pwsh`)
* **R version:** `R version 4.6.2 (2026-10-29 ucrt)`, platform `x86_64-w64-mingw32` (`%USERPROFILE%\AppData\Local\Programs\R\R-4.6.2\bin\Rscript.exe`)
