# Code Review: `316-setup-hardening` (`ca85ff29...4dac4085`)

**Environment:** Windows, R 4.6.2 (`2026-10-29 ucrt`), `devtools::test(filter = "opal-setup|opal-config|structure|names|composition")` → `PASS 2500 | FAIL 0 | WARN 0 | SKIP 1`. Repository left untouched at detached `4dac4085`.

---

## Blocking

### 1. `timing$process` only checks for `NA`, silently accepting unknown strings or misreporting them
- **Location:** [opal-structure.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-structure.R#L574-L577) (`R/opal-structure.R:574-577`), [opal-setup.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-setup.R#L335-L345) (`R/opal-setup.R:335-345`)
- **Status:** Verified (R 4.6.2)
- **Failing input & outcome:**
  ```r
  cfg <- opal_from_legacy(opaka_quickstart_inputs()$data, list(first_year = 1949, dt = 1),
                          opaka_quickstart_inputs()$parameters, opaka_quickstart_inputs()$map)
  # Case A: extra row with a mistyped process
  cfg_a <- cfg
  cfg_a$timing <- rbind(cfg_a$timing, transform(cfg_a$timing[1, ], process = "bogus", fraction = 0.5))
  opal_setup(cfg_a)
  # -> PASSES opal_setup() and opal_obj() silently; the row is ignored.

  # Case B: spawning row process mistyped
  cfg_b <- cfg
  cfg_b$timing$process[match("spawning", cfg_b$timing$process)] <- "spawn"
  opal_setup(cfg_b)
  # -> Fails with setup_timing_missing ("No timing for spawning of 'stock' in 1949, ...")
  #    instead of setup_option on timing$process.
  ```
  `.opal_check_structure()` checks `if (anyNA(cfg$timing$process))` rather than `check_options("timing", "process", ...)`, violating [CONFIG-SPEC.md](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/dev/CONFIG-SPEC.md#L48-L50) §1 and §9.4 (`setup_option` on unknown option strings). Integer codes in `timing$process` (e.g. `"1"`) are also absent from `.opal_setup_check_integer_codes()`.
- **Suggested fix:** Replace lines 574–577 of `R/opal-structure.R` with `processes <- c("catch", "index", "composition", "spawning", "movement"); check_options("timing", "process", cfg$timing$process, processes)`, fold `all(cfg$timing$process %in% processes)` into `timing_sound`, and add `timing = list(process = processes)` to `.opal_setup_check_integer_codes()`.

---

### 2. Accented / non-ASCII names crash with plain R errors in `"C"` locales and on invalid bytes outside `partitions`
- **Location:** [opal-structure.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-structure.R#L769-L791) (`R/opal-structure.R:769-791`), [opal-setup.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-setup.R#L80) (`R/opal-setup.R:80`), [conditions.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/conditions.R#L10) (`R/conditions.R:10`)
- **Status:** Verified (R 4.6.2 under UTF-8, `French_France.1252`, and `C` locales)
- **Failing inputs & outcomes:**
  1. **Non-UTF-8 `"C"` locale (`LC_CTYPE = "C"`):**
     ```r
     Sys.setlocale("LC_CTYPE", "C")
     name <- rawToChar(as.raw(c(0x67, 0xc3, 0xa9))) # "gé" as read.csv() returns it (Encoding "unknown")
     cfg$partitions$partition <- name
     cfg$partition_groups$partition <- name
     opal_setup(cfg)
     # -> Unclassed simpleError in order(..., method = "radix"):
     #    "Character encoding must be UTF-8, Latin-1 or bytes"
     ```
     In `"C"` locale, `enc2utf8(x)` leaves `Encoding(marked) == "unknown"`, so `.opal_mark_utf8()` does nothing; on Windows UCRT R 4.6.2, `is.na(iconv(x, "", "UTF-8"))` is `FALSE`, so `.opal_check_partitions()` also passes and `order(..., method = "radix")` (`R/engine-inputs.R:79`) crashes. (Both new tests in `test-opal-setup.R:1650, 1664` skip when `!l10n_info()$\`UTF-8\``.)
  2. **CP1252 / invalid UTF-8 bytes in `fleets`, `indices`, `spawning$pool`, or `versions$version` in a UTF-8 session:**
     ```r
     bad <- rawToChar(as.raw(c(0x67, 0xe9))) # CP1252 "gé" read by read.csv() in a UTF-8 session
     d <- opal_data(catch = data.frame(fleet = c(bad, "b"), year = c(2001, 2001),
                                       value = c(10, 20), units = "t"))
     cfg <- opal_config(d, dt = 1, catch_method = "harvest_rate", preset = "legacy",
                        biology = bio, length_bins = c(start = 10, width = 10, count = 5))
     opal_setup(cfg)
     # -> Unclassed simpleError in sort(..., method = "radix") (R/engine-inputs.R:467):
     #    "Character encoding must be UTF-8, Latin-1 or bytes"
     ```
     `.opal_check_partitions()` only checks `partitions` and `partition_groups`, while `engine-inputs.R` and `engine-records.R` also radix-sort `fleets$fleet`, `spawning$pool`, `versions$version`, `indices$index`, and `parameters$target`. When a message formats such a string before crashing, `grepl("\n$", text)` in `R/conditions.R:10` (without `useBytes = TRUE`) also emits unclassed R warnings (`input string 1 is invalid`) recorded with `id = NA`.
  3. **Spurious `setup_legacy_recomputed`:** `rlang::hash()` distinguishes `Encoding == "unknown"` from `"UTF-8"`. If `opal_from_legacy()` imports a map level with unmarked UTF-8 (`levels(map$par_sel)[1] <- rawToChar(as.raw(c(0x67, 0xc3, 0xa9)))`), `.opal_mark_utf8(cfg)` in `opal_setup()` changes `Encoding(cfg$parameters$share)` to `"UTF-8"`, invalidating `cfg$legacy$values$hash` and issuing `setup_legacy_recomputed` with no edit.
- **Suggested fix:**
  - In `.opal_mark_utf8()`, when `Encoding(x) == "unknown"` and `Encoding(marked) == "unknown"`, mark non-ASCII elements satisfying `validUTF8(x)` with `Encoding(x) <- "UTF-8"`; also apply `.opal_mark_utf8()` before computing hashes in `opal_from_legacy()`.
  - Check all radix-sorted name columns (`fleets$fleet`, `indices$index`, `partitions$partition`, `partition_groups$group`, `partition_groups$partition`, `spawning$pool`, `versions$version`) for strings that remain `Encoding(x) == "unknown"` with non-ASCII bytes (`grepl("[^\x01-\x7f]", x, useBytes = TRUE)`) when `!validEnc(x)` or `!(l10n_info()[["UTF-8"]] || l10n_info()[["Latin-1"]])`.
  - Use `grepl("\n$", text, useBytes = TRUE)` in `R/conditions.R:10`.

---

### 3. `NA` `target` on per-target parameters and non-`NA` `version` on unversioned quantities bypass reference checks
- **Location:** [opal-setup.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-setup.R#L433-L452) (`R/opal-setup.R:433-452`), [opal-setup.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-setup.R#L785) (`R/opal-setup.R:785`)
- **Status:** Verified (R 4.6.2)
- **Failing inputs & outcomes:**
  1. **`target = NA` on `length_comp_theta` (single `na_cell` edit):**
     ```r
     cfg <- fuzz_verbs_config() # default preset, fleets "a" and "b" with Dirichlet-multinomial
     cfg$parameters$target[cfg$parameters$parameter == "length_comp_theta"][1] <- NA_character_
     s <- opal_setup(cfg)
     # -> PASSES opal_setup() silently!
     # s$inputs$map$log_lf_tau is c(NA, "1"): adapter silently replaces fleet "a"'s theta with a
     # fixed 1, while .opal_engine_inputs(cfg) keeps the target = NA row estimated!
     ```
     `.opal_setup_check_parameter_references()` guards target validation with `if (!is.na(target))` (line 444), so `target = NA` on a fleet/index/area parameter is never flagged in `references`.
  2. **Non-`NA` `version` on unversioned quantities (`CONFIG-SPEC` §5.9 keying rule):**
     ```r
     cfg <- opaka()
     extra <- cfg$parameters[cfg$parameters$parameter == "initial_deviation", ]
     extra$version <- "v2"
     cfg$parameters <- rbind(cfg$parameters, extra)
     s <- opal_setup(cfg)
     # -> PASSES opal_setup(); .opal_engine_inputs(cfg)$parameters$init_rdev_a has 88 elements (n_age = 44)!
     ```
     Line 435 checks `if (versioned)` with no `else if (!is.na(pt$version[i]))` branch. Setting `version = "index_1"` on `index_extra_sd` likewise passes `references` and `.opal_setup_check_index_terms()` (line 785 checks `pt$target[pt$parameter == p]` without checking `is.na(pt$version)` or `pt$group == "all"`) and fails only in the 0.2.0 adapter (`phase = "inputs"`), or passes on new-engine-only models.
- **Suggested fix:** In `.opal_setup_check_parameter_references()`, reject `!versioned && !is.na(pt$version[i])` with `setup_reference`, and reject `is.na(target)` when `.opal_setup_target_kind(pt$parameter[i], q)` is `"fleet"`, `"index"`, or `"area"`. In `.opal_setup_check_index_terms()`, compute `have` from rows with `is.na(pt$version) & pt$group == .opal_default_group`.

---

### 4. Non-positive `length_weight_a` or `length_weight_b` causes a plain R error in `rebin_matrix()` or a non-finite `opal_obj()` start
- **Location:** [opal-structure.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-structure.R#L339-L420) (`R/opal-structure.R:339, 408-420`), [opal-setup.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-setup.R#L1121-L1180) (`R/opal-setup.R:1121-1180`)
- **Status:** Verified (R 4.6.2)
- **Failing inputs & outcomes:**
  ```r
  # Case A: model with weight compositions starting at 0 (or opal_baseline with a = 50, b = 0 or -0.1)
  wdata <- opal_data(
    fleets = data.frame(fleet = "a", type = "fishery", units = "t"),
    catch = data.frame(fleet = "a", year = 2001:2002, value = 100, units = "t"),
    compositions = data.frame(fleet = "a", type = "weight", year = 2001,
                              bin_lower = c(0, 10), bin_upper = c(10, 20), count = c(5, 5)))
  wcfg <- opal_config(wdata, dt = 1, catch_method = "harvest_rate", biology = bio,
                      length_bins = c(start = 10, width = 10, count = 5))
  wcfg$parameters$init[wcfg$parameters$parameter == "length_weight_b"] <- 0
  opal_setup(wcfg)
  # -> Unclassed simpleError in rebin_matrix(model, obs):
  #    "src_edges must be monotonically increasing"

  # Case B: model without weight compositions
  cfg <- opaka()
  cfg$parameters$init[cfg$parameters$parameter == "length_weight_a"] <- 0 # or -1e-5
  opal_rtmb(opal_obj(opal_setup(cfg)))
  # -> Passes opal_setup(), then fails with opal_start_not_finite.
  ```
  `length_weight_a` and `length_weight_b` have `transform = "none"` in `.opal_parameter_spec` and no positivity check in `phase("values")`. When `weight_edges = a * edges^b` is constant or decreasing and spans an observed edge, the endpoint check `obs[length(obs)] <= model[1] || obs[1] >= model[n_model + 1L]` does not catch it and `rebin_matrix()` stops with a plain R error.
- **Suggested fix:** Check `length_weight_a > 0` and `length_weight_b > 0` in `phase("values")` (`setup_parameter_value`).

---

## Should-Fix

### 5. Four new `test_that` blocks in `test-opal-setup.R` pass with the entire branch reverted (`ca85ff29`)
- **Location:** [test-opal-setup.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/tests/testthat/test-opal-setup.R#L1615-L1796) (`tests/testthat/test-opal-setup.R:1615-1641, 1673-1681, 1692-1715, 1785-1796`)
- **Status:** Verified (ran `test-opal-setup.R` against a detached `ca85ff29` checkout in R 4.6.2)
- **What happens:**
  1. `"duplicated keys are counted whatever the rows and the key hold"` (`1615-1641`, 6/6 pass on `ca85ff29`): every sub-case duplicates only one key, which `ca85ff29`'s `sum(id %in% id[duplicated(id)])` already counted; two distinct duplicated keys (e.g. `""` and `"NaN"` in the same table) are needed to distinguish per-key `tabulate()` counting from `ca85ff29`.
  2. `"a model for the 0.2.0 engine needs the term rows of an unused index too (#316)"` (`1673-1681`, 3/3 pass on `ca85ff29`): drops *all* rows of `index_extra_sd` (`ca85ff29` already checked `!any(pt$parameter == p)`), rather than dropping a single index's row (or `index_creep` of one index).
  3. `"versions are not looked up over rows that are not sound"` (`1692-1715`, 4/4 pass on `ca85ff29`): `ca85ff29` stopped at the first error in `.opal_check_structure()`, so single-mistake inputs already gave 1 problem; each case needs a second independent error later in `.opal_check_structure()` (e.g. `cfg$outputs$adreport[1] <- NA`) to prove collection continued while skipping lookup.
  4. `"the theta of weight compositions that are not used is held"` (`1785-1796`, 4/4 pass on `ca85ff29`): `.opal_setup_unused_dispersion()` already handled `weight_comp_theta` before #316.
- **Suggested fix:** Strengthen tests 1–3 as above so each fails on `ca85ff29`, and merge or note test 4 as a regression check alongside the `.opal_likelihood_components` test (`1798-1804`).

---

### 6. Bad `version_map$step` and invalid `partitions$sex`/`area`/`morph`/`natal_origin` hide independent `setup_no_version` / `setup_version_overlap` errors
- **Location:** [opal-structure.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-structure.R#L641-L645) (`R/opal-structure.R:641-645`), [opal-structure.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-structure.R#L719-L742) (`R/opal-structure.R:719-742`), [opal-structure.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-structure.R#L907-L912) (`R/opal-structure.R:907-912`)
- **Status:** Verified (R 4.6.2)
- **Failing inputs & outcomes:**
  ```r
  # Case A: out-of-range step on selectivity_length + missing catchability version_map row
  cfg <- opaka()
  cfg$version_map$step[1] <- 9999L
  cfg$version_map <- cfg$version_map[!(cfg$version_map$quantity == "catchability" &
                                       cfg$version_map$target == "index_1"), ]
  opal_setup(cfg)
  # -> Reports ONLY step '9999' on selectivity_length; missing catchability row is hidden.

  # Case B: invalid partitions$sex + missing catchability version_map row
  cfg <- opaka()
  cfg$partitions$sex[1] <- "both"
  cfg$version_map <- cfg$version_map[!(cfg$version_map$quantity == "catchability" &
                                       cfg$version_map$target == "index_1"), ]
  opal_setup(cfg)
  # -> Reports ONLY partitions$sex = 'both'; missing catchability row is hidden.
  ```
  In Case A, `vm$quantity[bad]` is not added to `broken`, and `.opal_version_lookup()` (`line 907`) checks `cfg$version_map` globally rather than `vm$quantity == quantity`, so lookups for *every* other quantity immediately re-abort on row 1's step error. In Case B, `.opal_check_partitions()` sets `sound <<- FALSE` on `sex`/`area`/`morph`/`natal_origin` option errors even though `.opal_version_lookup()` only uses partition names and group memberships.
- **Suggested fix:** Add `broken <- c(broken, vm$quantity[bad])` at line 644 and scope line 907 of `.opal_version_lookup()` to `vm$quantity == quantity`; in `.opal_check_partitions()`, keep `sound` `TRUE` when only `sex`/`area`/`morph`/`natal_origin` options fail.

---

### 7. When `cfg$phases` has rows, a broken key or `index = NA` in `cfg$parameters` causes follow-on or misdirected `setup_phases` errors
- **Location:** [opal-setup.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-setup.R#L401-L458) (`R/opal-setup.R:401-458, 534-553, 585-591`)
- **Status:** Verified (R 4.6.2)
- **Failing inputs & outcomes:**
  ```r
  cfg <- fuzz_verbs_config() # has cfg$phases rows for B0 and recruitment_deviation
  # Case A: single-cell index = NA (targeted edit `no_element`)
  cfg_a <- cfg
  cfg_a$parameters$index[cfg_a$parameters$parameter == "recruitment_deviation"][1] <- NA_integer_
  opal_setup(cfg_a)
  # -> Stops in phase "references" with setup_phases:
  #    "Phase 2: the row for 'recruitment_deviation' (element 1) names no row of `parameters`."
  #    instead of setup_parameter_value ("has no index (NA)").

  # Case B: single-cell version typo on B0
  cfg_b <- cfg
  cfg_b$parameters$version[cfg_b$parameters$parameter == "B0"] <- "wrong_ver"
  opal_setup(cfg_b)
  # -> Reports TWO problems for one mistake: setup_reference on parameters AND follow-on
  #    setup_phases ("Phase 1: the row for 'B0' (version 'stock', element 1) names no row...").
  ```
- **Suggested fix:** Check `is.na(pt$index)` in `phase("references")` (before `.opal_setup_check_phase_references()`), and in `.opal_setup_check_phase_references()` skip `phases` rows whose `(quantity, parameter)` had a broken reference or `NA` `index` in `parameters`.

---

### 8. Format-phase collection edge cases: safety-net crash on factor `settings$setting`, classed `Date` vectors passing `type_ok`, and early exit on invalid `cfg$data`
- **Location:** [opal-setup.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-setup.R#L317-L328) (`R/opal-setup.R:317-328`), [opal-config.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-config.R#L745-L784) (`R/opal-config.R:745-784`)
- **Status:** Verified (R 4.6.2)
- **Failing inputs & outcomes:**
  1. **Factor `settings$setting` triggers the `setup_errors` safety net:**
     ```r
     cfg <- opaka()
     cfg$settings$setting <- factor(cfg$settings$setting,
                                    levels = c(as.character(cfg$settings$setting), paste0("x", 1:30)))
     cfg$settings$setting[1] <- "x30"
     cfg$settings$target[1] <- "fleet_1"
     opal_setup(cfg)
     # -> Problem 2: setup_errors "A later check of this phase could not run (subscript out of bounds)"
     ```
     `.opal_setup_table_ok()` checks column presence, not types, so `.opal_setup_check_setting_targets()` indexes `.opal_settings_spec[[s$setting[i]]]` by integer factor code. Similarly, if `cfg$settings$target` is a `list` column with `target[[i]] <- "fleet_1"` on `"f_cap"`, it emits a follow-on `setup_setting` alongside `config_structure`.
  2. **Classed doubles (`Date` / `POSIXct`) and matrices pass `.opal_config_check_table()`:** `is.double(as.Date("2020-01-01"))` is `TRUE` in R. Setting `cfg$timing$fraction <- as.Date(cfg$timing$fraction, origin = "1970-01-01")` passes `format` and crashes with unclassed `simpleError: can only subtract from "Date" objects`; setting `cfg$settings$value[[i]] <- as.Date("2020-01-01")` on `f_cap` passes `opal_setup()` completely.
  3. **Invalid `cfg$data` aborts `.opal_config_check()` early (`R/opal-config.R:745`):** `identical(opal_data(cfg$data), cfg$data)` calls `opal_data()` without `tryCatch`; if `cfg$data$catch$value[1] <- -1`, `.opal_abort("data_catch_negative", ...)` exits `.opal_config_check()` before checking table schemas or settings (`dt = 0.7`, dropped columns) in the same `format` phase.
- **Suggested fix:** Require `!is.object(v) && is.null(dim(v))` in `.opal_config_check_table()` (and `!is.object(v)` in `.opal_check_settings()`); guard `.opal_setup_check_setting_targets()` with `is.character(s$setting) && is.character(s$target)` (or run it only when `ok[["settings"]]` is `TRUE`); wrap `opal_data(cfg$data)` in `tryCatch()` reporting through `problem()` when collecting.

---

### 9. Duplicated keys in `cfg$timing` are checked only for `"spawning"`, not `"index"`, `"composition"`, `"catch"`, or `"movement"`
- **Location:** [opal-structure.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-structure.R#L578-L579) (`R/opal-structure.R:578-579`)
- **Status:** Verified (R 4.6.2)
- **Failing input & outcome:**
  ```r
  cfg <- opaka()
  i <- which(cfg$timing$process == "index")[1]
  cfg$timing <- rbind(cfg$timing, cfg$timing[i, ])
  opal_setup(cfg)
  # -> PASSES silently without setup_duplicate; match() silently uses the first row.
  ```
- **Suggested fix:** Check `.opal_check_keys()` on `cfg$timing` for observation rows (`c("process", "target", "year", "month", "season")`), `movement` (`c("process", "target", "step")`), and `catch` (`c("process", "target", "step", "year", "month", "season", "fraction")`) per [CONFIG-SPEC.md](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/dev/CONFIG-SPEC.md#L469-L483) §5.4.

---

### 10. Fuzz test coverage gaps (`test-opal-setup-fuzz.R`)
- **Location:** [test-opal-setup-fuzz.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/tests/testthat/test-opal-setup-fuzz.R#L36-L49) (`tests/testthat/test-opal-setup-fuzz.R:36-49, 118-123, 439-456, 705-712`)
- **Status:** Verified (by inspection and reproduction of Findings 1–4, 7–9)
- **What the fuzz test cannot reach:**
  1. `fuzz_tables` omits `settings`, `partition_groups`, and `calendar` from random edits, and `fuzz_targeted` has no edits on `partition_groups`.
  2. Neither targeted base model (`"opakapaka"`, `"verbs"`) has weight compositions (`type == "weight"`), new-engine-only features (`.opal_adapter_limits(cfg)`), multiple partitions/pools, active `selectivity_age`, or random effects; and `fuzz_big_builds <- 0L` skips `opal_obj()` builds on `opal_baseline` (the only model with weight compositions).
  3. `fuzz_draw_edit()`'s `unknown_key` only mutates identifier columns (`chr`), never option columns (`form`, `deviation`, `tails`, `distribution`, `sex`, etc.), and never tests schema/class mutations (`factor`, `list`, `Date`, `matrix`) or character encodings.
  4. Single-edit targeted assertions (`lines 705-712`) check `x$problems <= max` without checking problem `id` or `phase` (allowing `verbs: no_element` in Finding 7 to pass while failing in the wrong phase with `setup_phases`), and paired edits (`fuzz_n_pairs = 60` of 2,080 pairs) do not check that two independent mistakes in the same phase both surface.
- **Suggested fix:** Add expected `id` (or `phase`) to `fuzz_targeted` single-edit assertions, include `settings` and `partition_groups` in `fuzz_tables`, add option-column `unknown_option` draws, and add weight compositions (or a small weight-comp model) to `fuzz_verbs_config()`.

---

## Nits

### 11. `.opal_setup_check_integer_codes()` formats empty `()` when `versions$quantity` is unknown or `NA`
- **Location:** [opal-setup.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-setup.R#L355-L363) (`R/opal-setup.R:355-363`)
- **Status:** Verified (R 4.6.2)
- **Failing input & outcome:**
  ```r
  cfg <- opaka()
  cfg$versions$quantity[1] <- "unknown_q"
  cfg$versions$form[1] <- "2"
  opal_setup(cfg)
  # -> "`versions`$form takes a name (), not the integer code 2."
  ```
- **Suggested fix:** Skip `column == "form"` rows whose `quantity` is not in `.opal_form_quantities()` (leaving the unknown `quantity` to `structure`).

### 12. `cfg$calendar` as a `tibble` or `data.table` fails with `setup_calendar`
- **Location:** [opal-config.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-config.R#L760-L765) (`R/opal-config.R:760-765`)
- **Status:** Verified (R 4.6.2 with `tibble` and `data.table` attached)
- **Failing input & outcome:** `cfg <- opaka(); cfg$calendar <- tibble::as_tibble(cfg$calendar); opal_setup(cfg)` fails with `setup_calendar` (*"The calendar does not match first_year, last_year, dt and year_start_month..."*), whereas every other configuration table works as a `tibble` or `data.table`. (Also, `.opal_mark_utf8()` at `R/opal-structure.R:785-787` copies `data.table`'s `.internal.selfref` attribute onto a plain list.)
- **Suggested fix:** Compare `identical(calendar, as.data.frame(cfg$calendar))` (or coerce `tibble`/`data.table` configuration tables to plain `data.frame`s).

### 13. Minor spec and roxygen wording discrepancies
- **Location:** [CONFIG-SPEC.md](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/dev/CONFIG-SPEC.md#L802) (`dev/CONFIG-SPEC.md:802, 969`), [opal-setup.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-setup.R#L40-L41) (`R/opal-setup.R:40-41`, `man/opal_setup.Rd:56-58`)
- **Status:** Verified
- **Details:**
  1. `R/opal-names.R:64` (`!all(fecundity$origin %in% "default")`) and `test-opal-setup.R:1645` explicitly support `parameters$origin = NA_character_` (and `likelihood$origin = NA_character_` also passes), whereas `dev/CONFIG-SPEC.md` §5.9 (`line 802`) and §5.10 (`line 969`) still list `NA: no` for `origin`.
  2. `R/opal-setup.R:40-41` and `man/opal_setup.Rd:56-58` say failed composition bins are *"reported once for each fleet and kind of fault"*, whereas `.opal_composition_mapping()` (`R/opal-structure.R:353`) and `CONFIG-SPEC.md:2750` group by **fleet, `type`, and kind of fault**.
- **Suggested fix:** Update `CONFIG-SPEC.md` (`origin` `NA` rule on `parameters`/`likelihood`) and insert *"type"* in the roxygen/Rd sentence.

---

## Design Questions (Non-Blocking)

1. **Index observation parameters when an index has `use = FALSE` ([config-likelihood.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/config-likelihood.R#L13), [CONFIG-SPEC.md](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/dev/CONFIG-SPEC.md#L2515-L2520)):**
   `.opal_likelihood_components` now owns `parameters` per data component (`length_comp_theta`, `weight_comp_theta`), preserving the exact pre-branch set of auto-held parameters. `CONFIG-SPEC.md` §9 (`line 2518`) notes *"the same rule is meant for later data-specific parameters (e.g. an index's extra SD when the index is switched off)"*. Is adding `parameters = c("index_creep", "index_extra_sd", "index_hyperstability")` to `.opal_likelihood_components$index` (and generalizing `setup_dispersion_unused`'s wording) planned for stage 1b alongside uncentred/analytic catchability, or intentionally separate?
2. **Uniformity of `origin` validation across tables ([opal-structure.R](file:///D:/PICSR72/HOME/Code/opal-sandbox/opal-review-316/R/opal-structure.R#L685-L688)):**
   Structure tables and `timing` reject `origin = NA` with `setup_option`, whereas `parameters` and `likelihood` do not check `origin` at all (and #316 hardened `.opal_spawning_is_biomass()` so `parameters$origin = NA` works). Since power users and converters build rows directly (DESIGN.md §2 principle 1, §6 invariant 10), should `origin` either be optional/`NA`-allowed everywhere (except where `timing` catch rows inspect `"default"`/`"preset"`/`"data"`, where `%in%` handles `NA` safely) or validated uniformly across all tables?

---

## Checked and Found Clean

- **Test suite on R 4.6.2:** `devtools::test(filter = "opal-setup|opal-config|structure|names|composition")` passed all 2,500 assertions (`0 FAIL`, `0 WARN`).
- **Intended #1 (one mistake → one problem):** Verified on global (`dt`) and non-global (`f_cap`) setting targets, misspelled settings (`dtt` does not also report `dt` missing), negative `length_bin_width` (skips `length_edge_tol`), `NA` in `likelihood` (`tails`, `distribution`, `add_to_comp` excluded from cross-fleet inequality check), `NA` in `parameters$index` when `phases` is empty, unnamed/renamed `spawning$pool` and `versions$version`, duplicated `spawning`/`recruitment` rows skipping share-sum checks, and out-of-range `timing$fraction` skipping `fraction_end` checks.
- **Intended #2 & #3 (single-problem class/text & `opal_config()` stop-at-first):** Verified `.opal_config_check()` defaults to `problem = .opal_abort` (`collect = FALSE`), `opal_config(cfg)` stops at the first problem with unchanged class and text, `.opal_composition_mapping()` omits the `"more samples"` suffix when `f$n == 1L`, and `.opal_check_keys()` emits identical single-key text.
- **Intended #4 & #5 (compatibility, index terms, and #309):** Verified no valid runnable configuration is newly refused; new-engine-only configurations require index term rows for used indices, allow omitting them on `use = FALSE` indices, and still allow omitting all `index_creep` rows when no index uses creep; cross-quantity `share` labels wait for #309.
- **Unused-data parameter switching (`.opal_setup_unused_dispersion()`):** Verified identical parameter sets before and after (`length_comp_theta` for `length_composition`, `weight_comp_theta` for `weight_composition`, none for other components; shared `share` labels kept active while any member row's data are used).
- **Table & key edge cases:** Verified zero-row tables across all 12 configuration tables (all produce classed errors or valid setups, no plain R errors), duplicated keys containing `""`, `"NaN"`, and `NA` via `tabulate(match(id, id))`, valid accented names from `read.csv()` in UTF-8 and Windows `French_France.1252` locales, and `tibble` / `data.table` inputs across all non-`calendar` tables with both packages attached.
