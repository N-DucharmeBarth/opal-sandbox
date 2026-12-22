<!-- Gemini review of opal PR 353, run by the user 2026-12-22; local paths shortened -->

# Code Review: `N-DucharmeBarth-NOAA/opal#353` (`337-followup`, `76106542` vs `b69f483b`)

Reviewed against [dev/DESIGN.md](dev/DESIGN.md) (§2, §5–7) and [dev/CONFIG-SPEC.md](dev/CONFIG-SPEC.md) (§5.12a, §6–9), with tests, article renders, and reproductions executed under R 4.6.2 and Quarto on Windows.

---

## Blocking

### B1. `opal_estimates(fit, cfg)` does not check `dt` or `length_units` against the fit's own record, silently returning mis-scaled ages or wrong length units instead of `opal_estimates_config`
* **Location:** [R/opal-estimates.R:226-237](R/opal-estimates.R#L226-L237) and [R/opal-estimates.R:165-183](R/opal-estimates.R#L165-L183)
* **Failing inputs and what happens:**
  [R/opal-estimates.R:28-34](R/opal-estimates.R#L28-L34) documents that an `opal_obj` made from `opal_obj(opal_setup(cfg))` records each fleet's selectivity version, `length_units`, and `dt`, and that *"A `cfg` that is not the fit's is an error (`opal_estimates_config`)."* However, `.opal_estimates_context()` only compares `fit$configuration$setup$sel_versions` against `ctx$sel_version`; it never checks `fit$configuration$setup$dt`, `fit$configuration$setup$length_units`, or `fit$configuration$setup$fleets`.
  1. **Wrong `dt` on an age-selectivity fit (estimates off by `1 / dt`):**
     ```r
     old <- opal_read(system.file("extdata", "io_yft_age_sf_fit.rds", package = "opal"))
     cfg_025 <- opal_from_legacy(old$data, list(first_year = 1, dt = 0.25), old$parameters, old$map)
     obj_025 <- opal_obj(opal_setup(cfg_025))
     opt <- old$fit$opt
     opt$objective <- as.numeric(opal:::.opal_refit_runtime(obj_025)$fn(opt$par))
     fit_025 <- opal_attach_fit(obj_025, opt, check = FALSE) # records dt = 0.25

     cfg_100 <- opal_from_legacy(old$data, list(first_year = 1, dt = 1), old$parameters, old$map)
     opal_estimates(fit_025, cfg_100, sdreport = FALSE)
     ```
     Because `.opal_estimates_check()` compares only engine age-step indices (`1:28` in both `cfg_025` and `cfg_100`), the call **succeeds without error** and multiplies every age-selectivity location/width estimate and SE by 4 (e.g. `fleet_01:peak` is reported as `9.0107 yr` instead of `2.2527 yr`, even though `fit_025$configuration$setup$dt` is `0.25`). In addition, [R/opal-estimates.R:180](R/opal-estimates.R#L180) still emits the stale parenthetical `"(the fit does not record dt, so check it yourself)"`.
  2. **Changed `length_units` on a length-selectivity fit (wrong physical unit label):**
     ```r
     quick <- opaka_quickstart_inputs()
     cfg_cm <- opal_from_legacy(quick$data, list(first_year = 1949, dt = 1),
                                quick$parameters, quick$map)
     fit_cm <- opal_fit(opal_obj(opal_setup(cfg_cm)), newton_steps = 0L) # records length_units = "cm"
     cfg_mm <- setting(cfg_cm, "length_units", "mm")
     opal_estimates(fit_cm, cfg_mm, sdreport = FALSE)
     ```
     `setting(cfg_cm, "length_units", "mm")` leaves `length_bin_start`/`width`/`count` numerically equal to `fit_cm$data$len_mid`, so `.opal_estimates_check()` passes and `opal_estimates()` **succeeds without error**, reporting `fleet_1:l50 = 37.29 cm` as `37.29 mm` (`unit = "mm"`).
* **Status:** Verified (reproduced under R 4.6.2).
* **Suggested fix:** When `s <- fit$configuration$setup` is non-`NULL` in `.opal_estimates_context()` / `.opal_estimates_check()`, compare `s$dt` against `ctx$dt` (at least when `any(ctx$sel_quantity == "selectivity_age")`, or unconditionally), `s$length_units` against `.opal_setting(cfg, "length_units")` (when `any(ctx$sel_quantity == "selectivity_length")`), and `as.character(s$fleets)` against `as.character(ctx$fleets)`, aborting with `"estimates_config"` on mismatch. Update [R/opal-estimates.R:180](R/opal-estimates.R#L180) so the `"does not record dt"` note appears only when `is.null(fit$configuration$setup$dt)`.

---

## Should-fix

### S1. `opal_update(x, map = ...)` (and `parameters = ...`) leaves stale `sel_versions` on the object when a selectivity mirror is broken
* **Location:** [R/opal-lifecycle.R:46-49](R/opal-lifecycle.R#L46-L49) and [R/opal-estimates.R:243-265](R/opal-estimates.R#L243-L265)
* **Failing input and what happens:**
  In `#342`, `x$configuration$setup` held only `data`-derived plot metadata, so `opal_update()` cleared `x$configuration$setup` only when `data` changed. With `sel_versions` added to `x$configuration$setup`, `by_mirror()` is encoded in `x$map$par_sel` and `x$parameters$par_sel` rather than `x$data`. Updating `map` (e.g. in an `opal_grid()` sensitivity scenario or manual `opal_update()`) to un-mirror two fleets keeps `sel_versions` claiming both fleets share one version:
  ```r
  quick <- opaka_quickstart_inputs()
  cfg <- opal_from_legacy(quick$data, list(first_year = 1949, dt = 1), quick$parameters, quick$map)
  cfg_mir <- vary(cfg, "selectivity_length", "fleet_2", by = by_mirror("fleet_1"))
  obj_mir <- opal_build(opal_obj(opal_setup(cfg_mir))) # sel_versions: c("fleet_1", "fleet_1", "fleet_3")

  m_mat <- matrix(NA_integer_, 3, 6)
  m_mat[1, 1:2] <- 1:2; m_mat[2, 1:2] <- 3:4; m_mat[3, c(1, 4, 6)] <- 5:7
  new_map <- obj_mir$map; new_map$par_sel <- factor(as.vector(m_mat))
  obj_unmir <- opal_build(opal_update(obj_mir, map = new_map, bounds = NULL))
  # Fit or attach distinct estimates for fleet_1 (par_sel[1] = -0.5) and fleet_2 (par_sel[3] = 0.8)
  ```
  1. `opal_estimates(fit_unmir, sdreport = FALSE)` returns **duplicate `label`s** — two distinct rows both named `"fleet_1:l50"` (`34.88 cm` for `par_sel[1]` and `67.70 cm` for `par_sel[3]`) and two rows named `"fleet_1:l95_minus_l50"`.
  2. `.opal_sel_labels(fit_unmir)` and `opal_compare(..., parameters = TRUE)` mislabel `par_sel[3]` (fleet 2's parameter) as `"fleet_1:l50"`, and `summary()` mislabels fleet 2 at bounds as `"fleet_1:l50 ..."`.
  3. `.opal_estimates_width_guard()` ([R/opal-estimates.R:210](R/opal-estimates.R#L210), `u <- e[!duplicated(e$slot), ]`) silently drops fleet 2's `"l50"` estimate, missing implausible-width messages on fleet 2.
* **Status:** Verified (reproduced under R 4.6.2).
* **Suggested fix:** Check in `.opal_sel_fit_context(fit)` (or when `map`/`parameters` are updated in `opal_update()`) that any fleets sharing a `sel_versions` name still share identical rows in `matrix(fit$map$par_sel, n, 6)` (when `map$par_sel` is present; if `is.null(fit$map$par_sel)`, no two fleets can share a version) and identical fixed values in `fit$parameters$par_sel`. If not, treat `sel_versions` as `NULL` (preserving the plot fields of `x$configuration$setup` while also preserving `sel_versions` during `opal_profile()`, which fixes shared map elements together).

### S2. Missing-grid / unknown-form fallback violates `@return` (`version` is not `NA`) and produces malformed `at_bounds_labelled` strings in `summary()`
* **Location:** [R/opal-estimates.R:107-113](R/opal-estimates.R#L107-L113) and [R/opal-estimates.R:303-316](R/opal-estimates.R#L303-L316)
* **Failing input and what happens:**
  [R/opal-estimates.R:39-42](R/opal-estimates.R#L39-L42) (and [man/opal_estimates.Rd:28-31](man/opal_estimates.Rd#L28-L31)) specifies: *"Where the version, form or grid is not known (a fit without the record and no `cfg`, or an element whose grid is missing) the row is the engine's: `label` and `engine_name` are `par_sel[k]`, `version`, `slot` and `unit` are `NA` and `estimate` is the engine value."*
  However, [R/opal-estimates.R:110](R/opal-estimates.R#L110) sets `version = version[k]` instead of `NA_character_`. Then `.opal_sel_label_bounds()` ([R/opal-estimates.R:309-315](R/opal-estimates.R#L309-L315)) checks only `all(is.na(e$version))` table-wide and never checks `is.na(e$slot[i])` per row, so it formats an unlabelled fallback row `e$label[i] == "par_sel[1]"` with its raw engine value and repeats `(par_sel[1])`:
  ```r
  # Age-selectivity fit with sel_versions recorded and missing age grid (dt = NULL),
  # or a mixed length/age model where one component's grid/slot table is missing:
  fit_nogrid <- unclass(fit_025)
  fit_nogrid$configuration$setup["dt"] <- list(NULL)
  class(fit_nogrid) <- class(fit_025)

  opal_estimates(fit_nogrid, sdreport = FALSE)[1, ]
  # -> label = "par_sel[1]", version = "fleet_01", slot = NA, unit = NA, estimate = -0.6673079
  opal:::.opal_sel_label_bounds(fit_nogrid, c("par_sel[1]", "log_B0"))
  # -> "par_sel[1] -0.6673 (par_sel[1])"  "log_B0"
  ```
* **Status:** Verified (reproduced under R 4.6.2).
* **Suggested fix:** Set `version = NA_character_` in [R/opal-estimates.R:110](R/opal-estimates.R#L110) (and loop over `unique(estimates$version[!is.na(estimates$version)])` in `.opal_estimates_width_guard()`), and in `.opal_sel_label_bounds()` ([R/opal-estimates.R:312](R/opal-estimates.R#L312)) guard per row with `if (is.na(i) || is.na(e$slot[i])) return(name)`.

### S3. `.opal_sel_active_versions(cfg)` returns `NULL` (dropping labels for *all* fleets) on valid `opal_setup()` configurations from `vary(..., by_partitions())` or when an inactive length component has overridden `"none"` rows
* **Location:** [R/plot-meta.R:51-73](R/plot-meta.R#L51-L73)
* **Failing inputs and what happens:**
  The comment at [R/plot-meta.R:55-57](R/plot-meta.R#L55-L57) assumes verbs always leave one unique version per `(quantity, target)` in `version_map`, and [tests/testthat/test-selectivity-units.R:596](tests/testthat/test-selectivity-units.R#L596) claims *"the recorded selectivity versions equal the adapter's, age fleets included"*. Two valid cases break this without violating any stage-1a setup rule:
  1. **Verb-generated `by_partitions()` on a 1-partition alias group:** `vary(..., by_partitions())` deliberately retains the `group = "all"` default row alongside the group row ([R/opal-verbs-vary.R:128](R/opal-verbs-vary.R#L128), [308](R/opal-verbs-vary.R#L308)):
     ```r
     cfg_p <- cfg_cm
     cfg_p$partition_groups <- rbind(
       cfg_p$partition_groups,
       data.frame(group = "g1", partition = "all", origin = "user", stringsAsFactors = FALSE)
     )
     cfg_p <- vary(cfg_p, "selectivity_length", "fleet_1", by = by_partitions("g1"))
     setup_p <- opal_setup(cfg_p) # succeeds
     opal:::.opal_adapter_context(cfg_p)$sel_version
     # -> c("fleet_1_g1", "fleet_2", "fleet_3")
     opal_obj(setup_p)$configuration$setup$sel_versions
     # -> NULL (all three fleets lose natural-unit selectivity labels)
     ```
  2. **Asymmetry when `selectivity_age` is active:** In [R/plot-meta.R:68-71](R/plot-meta.R#L68-L71):
     ```r
     fl <- v$form[v$quantity == "selectivity_length"][match(vl, v$version[v$quantity == "selectivity_length"])]
     out <- ifelse(!is.na(fl) & fl == "none", va, vl)
     ```
     If `selectivity_length` is active (`vl = "fleet_1"`) and the inactive `selectivity_age` map has an overridden `"none"` row (`va = NA`), `out` succeeds; if `selectivity_age` is active (`va = "fleet_1"`) and the inactive `selectivity_length` map has an overridden `"none"` row (`vl = NA`), `fl` is `NA`, `ifelse()` picks `vl` (`NA`), and `anyNA(out)` returns `NULL` for the whole model. (Direct table edits where step rows `1..n_step` override a `step = NA` fill row — valid under [dev/DESIGN.md](dev/DESIGN.md) §2 Principle 1 / §6 Invariant 10 — likewise wipe out `sel_versions` for every fleet.)
* **Status:** Verified (reproduced under R 4.6.2).
* **Suggested fix:** Without expanding steps (keeping the `0 MB` `opal_obj()` footprint), filter `vm` in `pick(q)` to `is.na(vm$month) & !(vm$step %in% 0L)`: for each fleet `f`, if `nrow(cfg$partitions) == 1L` and `any(r$group != "all")` restrict to `r$group != "all"`, and if `length(unique(r$step[!is.na(r$step)])) == nrow(cfg$calendar)` drop `is.na(r$step)` rows; then choose symmetrically using `fa` as well as `fl` (`ifelse(!is.na(fl) & fl != "none", vl, ifelse(!is.na(fa) & fa != "none", va, NA_character_))`). Alternatively, record `ctx$sel_version` directly on `opal_setup()`'s output since `.opal_adapter(cfg)` already computes `.opal_adapter_context(cfg)$sel_version` during `opal_setup()`.

### S4. `opal_estimates(fit, cfg)` raises `opal_stage_*` / `opal_setup_*` instead of `opal_estimates_config` when `cfg` fails `.opal_adapter_context()`
* **Location:** [R/opal-estimates.R:33-34](R/opal-estimates.R#L33-L34) and [R/opal-estimates.R:226-230](R/opal-estimates.R#L226-L230)
* **Failing input and what happens:**
  The `@param cfg` contract states *"A `cfg` that is not the fit's is an error (`opal_estimates_config`)."* Calling `opal_estimates()` with a configuration that has time-varying selectivity (or both length and age selectivity active, or both `"none"`):
  ```r
  cfg_blk <- vary(cfg_cm, "selectivity_length", "fleet_1", by = by_blocks(1980))
  opal_estimates(fit_cm, cfg_blk, sdreport = FALSE)
  ```
  calls `.opal_adapter_context(cfg)` unguarded before `.opal_estimates_check()`, throwing `opal_stage_versions` (`"Several selectivity_length versions for 'fleet_1' are not available on this engine until stage 5..."`) rather than `opal_estimates_config`, even though `cfg_blk` is manifestly not the stage-1a `fit_cm`'s configuration.
* **Status:** Verified (reproduced under R 4.6.2).
* **Suggested fix:** Wrap `.opal_adapter_context(cfg)` inside `.opal_estimates_context()` with `tryCatch(..., opal_condition = function(e) .opal_abort("estimates_config", sprintf("opal_estimates(): `cfg` is not the configuration of this fit (%s).", conditionMessage(e))))`.

---

## Nit

### N1. `dev/CONFIG-SPEC.md` inaccurately states that `print.opal_obj()` still prints engine names
* **Location:** [dev/CONFIG-SPEC.md:1692-1694](dev/CONFIG-SPEC.md#L1692-L1694) vs [R/opal-object.R:1073-1075](R/opal-object.R#L1073-L1075)
* **Failing input and what happens:**
  `CONFIG-SPEC.md` says: *"Only `summary()` and `opal_compare()` name the slots: the at-bounds warning and `print.opal_obj()` still print the engine names..."*. In fact, `print.opal_obj(x)` calls `print(summary(x), ...)`, so `print(fit)` prints `Fit check: passed (at bounds: fleet_3:peak 18 cm (par_sel[3]))` (natural-unit slot labels, not engine names; Invariant 12: factual documentation). What still prints engine names is `opal_fit(verbose = 1)`'s end-of-fit progress message (`.opal_optimise_report_end()` in [R/opal-lifecycle.R:461](R/opal-lifecycle.R#L461)) and the `opal_converged_at_bounds` / `opal_posterior_at_bounds` warnings.
* **Status:** Verified (reproduced under R 4.6.2).
* **Suggested fix:** Update [dev/CONFIG-SPEC.md:1692-1694](dev/CONFIG-SPEC.md#L1692-L1694) to say `summary()` (and `print.opal_obj()`, which prints it) and `opal_compare()` name the slots, while the at-bounds warnings and `opal_fit(verbose = 1)`'s progress line still print engine names.

### N2. Extended overlay test evaluates `plot_cpue()` twice and no longer executes the article's `r-plot` chunk
* **Location:** [tests/testthat/test-io-yft-new-interface-refined.R:48-55](tests/testthat/test-io-yft-new-interface-refined.R#L48-L55) and [vignettes/io-yft-new-interface.qmd:451-466](vignettes/io-yft-new-interface.qmd#L451-L466)
* **Failing input and what happens:**
  1. In a plain local `devtools::test()`, this test is skipped (`skip_unless_extended()`), so chunk-order regressions in `r-cpue` are caught only when `OPAL_EXTENDED_TESTS=true` or when rendering the vignette.
  2. When `OPAL_EXTENDED_TESTS=true`, line 48 (`suppressWarnings(suppressMessages(io_yft_eval_chunks("r-cpue", env)))`) evaluates `plot_cpue(models, labels = labels, colours = colours)` — building 3 RTMB reports and discarding the plot and message — and line 54 immediately calls `plot_cpue(env$models, ...)` a second time to assert `opal_plot_series_mapped`. Meanwhile chunk `r-plot` (`plot_biomass_spawning(models, ...)`) is no longer evaluated via `io_yft_eval_chunks()` because line 50 calls `plot_biomass_spawning()` directly; a typo introduced inside chunk `r-plot` or `r-recruitment` in [vignettes/io-yft-new-interface.qmd](vignettes/io-yft-new-interface.qmd) would still pass this test.
* **Status:** Verified (ran both plain `devtools::test()` — skipped — and `OPAL_EXTENDED_TESTS=true` — passed, evaluating `plot_cpue()` twice).
* **Suggested fix:** Capture the return value and `opal_plot_series_mapped` message directly from evaluating chunk `"r-cpue"` (`expect_message(p_cpue <- suppressWarnings(eval(parse(text = io_yft_chunk_code("r-cpue")), env)), class = "opal_plot_series_mapped")`) and evaluate chunk `"r-plot"` to obtain `p_bio`.

### N3. `opal_estimates(fit)` (`cfg = NULL`) has no test with `sdreport = NULL` (standard errors) or width-guard messages
* **Location:** [tests/testthat/test-selectivity-units.R:479-595](tests/testthat/test-selectivity-units.R#L479-L595)
* **Failing input and what happens:**
  Every new test of `opal_estimates(fit)` without `cfg` passes `sdreport = FALSE` and uses estimates inside the grid span. Neither the delta-method SE computation (`sdreport = NULL`) nor `.opal_estimates_width_guard(cfg = NULL, ...)` (`opal_setup_selectivity_implausible_width` read solely from `fit$fit$parameters$par_sel` without `cfg$parameters`) is asserted on the record path; breaking line 174 (`if (is.matrix(par_sel) ...)`) when `cfg = NULL` would pass every test in [tests/testthat/test-selectivity-units.R](tests/testthat/test-selectivity-units.R).
* **Status:** Verified (by inspection of [tests/testthat/test-selectivity-units.R:457-603](tests/testthat/test-selectivity-units.R#L457-L603)).
* **Suggested fix:** Add one check with `sdreport` enabled on `z$fit` (`expect_equal(opal_estimates(z$fit), opal_estimates(z$fit, z$cfg))`) and one check that `opal_estimates(fit, sdreport = FALSE)` with `cfg = NULL` signals `opal_setup_selectivity_implausible_width` when a fixed `l50` in `fit$fit$parameters$par_sel` plus an estimated `l95_minus_l50` exceeds `xmax`.

---

## Design Questions (Non-blocking)

1. **Forward compatibility of persisted `setup$sel_versions` across Stage 5 and Stage 11a ([dev/DESIGN.md](dev/DESIGN.md) §5.5 & §7; [dev/CONFIG-SPEC.md:1695](dev/CONFIG-SPEC.md#L1695)):**
   `x$configuration$setup$sel_versions` is stored as an unnamed character vector of length `n_fishery` (one active version per fleet) and persisted by `opal_save()`. Stage 5 introduces time-varying selectivity (`by_blocks()`, `by_seasons()`) and simultaneously active length *and* age components (`selectivity_length` × `selectivity_age`), and Stage 11a introduces partition-specific selectivity versions. When Stage 5 changes how `par_sel` and `sel_versions` are indexed, how should `opal_read()` + `opal_estimates()` distinguish a Stage-1a fit's `setup$sel_versions` vector from a Stage-5 fit's version table without breaking `opal_estimates()` on saved Stage-1a fits?
2. **Age-selectivity slot names across `summary(cfg)` vs fit outputs ([dev/DESIGN.md](dev/DESIGN.md) §2 Principle 3; [R/opal-forms.R:113-128](R/opal-forms.R#L113-L128); [R/opal-estimates.R:119-121](R/opal-estimates.R#L119-L121)):**
   For `selectivity_age`, `summary(cfg)` prints `.opal_selectivity_slots[[form]]$age` (`A50`, `A95_minus_A50`, `ascending_a50`, ...; [R/opal-selectivity-units.R:473](R/opal-selectivity-units.R#L473)), whereas `opal_estimates(fit)`, `summary(fit)$at_bounds_labelled`, and `opal_compare(parameters = TRUE)$largest_diff_label` use `.opal_selectivity_slots[[form]]$slot` (`l50`, `l95_minus_l50`, `ascending_l50`, ...) with `unit = "yr"`. Keeping `tab$slot` in `opal_estimates()` matches the `slot =` argument of `parameter_values()` and `priors()`, at the cost of `summary(cfg)` and `summary(fit)` naming the same age-logistic parameter `A50` vs `l50`. Confirming that this split is intentional.

---

## Checked and Found Clean

* **Design decisions 1–4 verified:**
  1. `x$configuration$setup` stores only `sel_versions` (character vector) and `length_units` (scalar string), with no data frames or grids duplicated and no change to `.opal_obj_identity()` (`validate_opal_obj()` and `opal_save()` / `opal_read()` round-trips verified in R 4.6.2).
  2. Fits without the record (`opaka_quickstart_fit.rds`, `io_yft_age_sf_fit.rds`, legacy `opal_from_fit()` conversions, and data-list fits) and `cfg = NULL` return engine names (`par_sel[k]` / `par_sel`), engine values, and `NA` `version`/`slot`/`unit` without error.
  3. `opal_compare(parameters = TRUE)` always includes `largest_diff_label` (`character`), `NA_character_` when no parameter differs, when the largest difference is non-selectivity (e.g. `log_B0`), when all fixed effects are profiled out (`0` active parameters), or when the reference fit lacks a record; `max_abs_par_diff` and `largest_diff` stay on the engine scale; tables remain `rbind()`-compatible.
  4. All three changed vignettes ([vignettes/io-yft-ss3-comparison.qmd](vignettes/io-yft-ss3-comparison.qmd), [vignettes/io-yft-new-interface.qmd](vignettes/io-yft-new-interface.qmd), and [vignettes/quickstart.qmd](vignettes/quickstart.qmd)) render cleanly with Quarto + R 4.6.2; comparing rendered `<main>` output of `origin/dev` vs `fork/337-followup` confirms an exact multiset match of every computed number in `io-yft-new-interface.html` (1,231/1,231 numeric tokens) and identical model/table numbers in `io-yft-ss3-comparison.html` (only section numbers and the prose mention of `B0` in the new lead sentence moved).
* **Shape, size, and sharing edge cases verified in R 4.6.2:**
  * 1 fleet, 1 step (`first_year == last_year`), 0 estimated `par_sel` elements (returns 0-row data frame with exact 7-column schema), and 1 estimated `par_sel` element (unindexed `"par_sel"` handled consistently across `opal_estimates()`, `.opal_sel_labels()`, `.opal_sel_label_bounds()`, and `opal_compare(parameters = TRUE)`).
  * Mirrored (`by_mirror()`) and `share`-tied selectivity parameters deduplicate to one row in `opal_estimates()` named after the first fleet/version in `opt$par` / array order, matching `.opal_sel_labels()` and `CONFIG-SPEC.md` §5.12a.
  * Age-based selectivity with `dt = 0.25` (`io_yft_age_sf_fit.rds` via `opal_from_legacy()`): `opal_estimates(fit)` matches `opal_estimates(fit, cfg)` identically, converting engine step indices `(min_age + 0:(n_age - 1)) * dt` to years (`grid$mu = 3.625 yr`).
* **Test suite & Roxygen sync:**
  * `devtools::test(filter = "selectivity-units|opal-compare|io-yft-new-interface")` passed (`PASS 266 | FAIL 0 | WARN 0 | SKIP 4`), and the extended overlay test in [tests/testthat/test-io-yft-new-interface-refined.R](tests/testthat/test-io-yft-new-interface-refined.R) passed (`PASS 11 | FAIL 0`) with `OPAL_EXTENDED_TESTS=true` and `NOT_CRAN=true`.
  * Regenerated `.Rd` files ([man/opal_compare.Rd](man/opal_compare.Rd), [man/opal_estimates.Rd](man/opal_estimates.Rd), [man/summary.opal_obj.Rd](man/summary.opal_obj.Rd)) match their roxygen blocks, and `print.summary.opal_obj()` preserves backward compatibility with older `summary.opal_obj` objects lacking `at_bounds_labelled` via `%||%`.
