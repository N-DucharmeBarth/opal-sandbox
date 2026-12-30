Gemini review of #348, pasted by the user 2026-12-23 (local paths removed).

# Independent Code Review: Issue #348 (`a2352e67` vs `b2fa93c0`)

Reviewed commit `a2352e6794f3ad0b90d54bb8f6888bd34e4d58b3` (`fork/tmp-348-review-fixes`) against `b2fa93c0` under R 4.6.2 on Windows 11 x64. No files, branches, remotes, or PRs were modified.

---

## Blocking

### B1. `growth_k_multiplier` (`log_k_mult`) can receive the wrong `index`, `age`, and `label`
* **Location:** `opal-names.R:231-237`, `opal-estimates.R:241-319`
* **Status:** Verified
* **Concrete input and what happens:**
  Build a quarterly configuration (`dt = 0.25`, `min_age = 1` step = `0.25` yr) with `growth_k_multiplier` estimated at `index = c(5L, 10L)` (`fit$data$k_mult_ages == c(5L, 10L)`, ages `1.25` and `2.5` yr; estimates `1.1564` and `0.8561`):
  ```r
  cfg <- spec348_config()
  cfg$parameters <- rbind(cfg$parameters, opal:::.opal_parameter_rows(
    "growth", "growth_k_multiplier", c(1.1, 0.9), 0.25,
    version = "base", index = c(5L, 10L), estimate = TRUE, origin = "user"))
  fit <- spec348_attach(spec348_obj(cfg), c("log_k_mult[1]" = 0.05, "log_k_mult[2]" = -0.05))
  ```
  1. **Configured fit saved before `#348` (`setup$k_mult_index` absent, as in `test-spec-348-legacy.R:49`):** `fit$data$k_mult_ages` is `c(5L, 10L)`, yet `.opal_element_names()` only checks `record$k_mult_index` and falls back to `seq_len(n)` (`1:2`), labelling the `1.25 yr` and `2.5 yr` estimates as `growth_k_multiplier[age 0.25]` (`index = 1`) and `growth_k_multiplier[age 0.5]` (`index = 2`).
  2. **Legacy fit (`bare <- fit; bare$configuration$setup <- NULL`, e.g. `io_yft` where `k_mult_ages = 2:10`) with a mismatched `cfg`:** `.opal_estimates_check()` never compares `data$k_mult_ages` with `ctx$k_mult_ages`. Passing a `cfg` whose `growth_k_multiplier` rows are at `index = c(3L, 8L)` does not raise `opal_estimates_config` and instead labels the `1.25 yr` and `2.5 yr` estimates as `growth_k_multiplier[age 0.75]` (`index = 3`) and `growth_k_multiplier[age 2]` (`index = 8`); passing `spec348_config()` (no `growth_k_multiplier` rows) silently labels them `age 0.25` and `age 0.5`. Even with the record present, `opal_estimates(fit, wrong_cfg_km)` does not error.
* **Suggested fix:** Derive `k_mult` indices from `x$data$k_mult_ages` in `.opal_names_context()` / `.opal_element_names()` (`as.integer(x$data$k_mult_ages - ctx$min_age + 1L)` when `length(x$data$k_mult_ages) == n`, else `.opal_engine_elements(n)`), which also avoids storing `k_mult_index` in `setup`. In `.opal_estimates_check()`, check `identical(as.integer(data$k_mult_ages %||% integer()), as.integer(ctx$k_mult_ages %||% integer()))` and abort with `estimates_config` when they differ.

### B2. `opal_estimates(fit, cfg)` accepts mismatched catchability splits, `min_age`, unrunnable `cfg` objects, and mismatched recorded settings — putting wrong version names on catchability estimates
* **Location:** `opal-estimates.R:241-345`
* **Status:** Verified
* **Concrete input and what happens:**
  1. **Different catchability split of the same index:**
     ```r
     cfg_b03 <- vary(spec348_config(), "catchability", "CPUE north", by_blocks(2003))
     fit_b03 <- spec348_attach(spec348_obj(cfg_b03)) # 8 obs in idx 1, 8 in idx 2
     cfg_b02 <- vary(spec348_config(), "catchability", "CPUE north", by_blocks(2002)) # 4 and 12
     ```
     Neither `opal_estimates(fit_b03, cfg_b02, sdreport = FALSE)` nor `opal_estimates(bare_b03, cfg_b02, sdreport = FALSE)` (`bare_b03$configuration$setup <- NULL`) errors, even though `fit_b03$configuration$setup$index_versions` (`"CPUE north_2003"` vs `"CPUE north_2002"`) and `fit_b03$data$cpue_data$index` (`c(8, 8, 16)` vs `c(4, 12, 16)` rows per engine index) both disagree. On `bare_b03` (and pre-`#348` recorded fits), the 2003–2004 catchability estimate is silently labelled `"CPUE north_2002:catchability"`.
  2. **`min_age` mismatch when all fleets use length selectivity:** With `initial_deviation` estimated (`min_age = 0.25 yr` = 1 step in `fit`, `min_age = 0.5 yr` = 2 steps in `cfg`), `opal_estimates(fit_init, cfg_min2, sdreport = FALSE)` succeeds without error because line 303 checks `fit_ages` vs `cfg_ages` only inside `if (any(ctx$sel_quantity == "selectivity_age"))`.
  3. **Unrunnable `cfg` without `biology` (`n_age = NULL`):** `no_bio <- opal_config(spec348_data(), dt = 0.25, catch_method = "harvest_rate")` fails `opal_setup(no_bio)` with 5 errors, yet `opal_estimates(fit, no_bio, sdreport = FALSE)` and `opal_estimates(bare_fit, no_bio, sdreport = FALSE)` both return a data frame (`ctx$n_age` is `NULL`, so `if (!is.null(data$n_age) && !is.null(ctx$n_age) ...)` is skipped), contradicting `?opal_estimates` (*"or one the engine cannot run"*).
  4. **Zero-index `fit` with `data$n_index = NULL`, or `data$n_index < max(cpue$index)`:** At lines 254–259, when `data$n_index` is `NULL` and `NROW(cpue) == 0`, `n_index` is `NULL` and the index-count check is skipped; when `data$n_index` is present but smaller than `max(cpue$index)` (a 0.2.0 case handled in `.opal_catchability_table()`), `data$n_index %||% ...` undercounts `n_index`.
  5. **Recorded calendar and unit settings not checked:** When `fit$configuration$setup` is present, `.opal_estimates_check()` does not check `s$first_year`, `s$year_start_month`, `s$mass_units`, `s$count_units`, or (when all fleets use `selectivity_age` while `growth_L1` is estimated) `s$length_units` against `cfg` (`opal_estimates(fit_2001_2004, cfg_1991_1994, sdreport = FALSE)` returns a data frame instead of raising `opal_estimates_config`).
* **Suggested fix:**
  * Require `!is.null(ctx$n_age) && !is.null(ctx$min_age)` and run the `seq(data$min_age %||% 1L, by = 1, length.out = data$n_age)` vs `seq(ctx$min_age, by = 1, length.out = ctx$n_age)` check unconditionally; also require required `stock_recruit` / biology versions to exist so unrunnable skeleton `opal_config()` objects fail with `estimates_config`.
  * Compute `n_index <- if (NROW(cpue)) max(c(data$n_index, cpue$index, length(fit$parameters$log_cpue_q), 1L)) else as.integer(data$n_index %||% 0L)` and, when `NROW(cpue) > 0`, check per-index observation counts (`tabulate(cpue$index %||% rep(1L, nrow(cpue)), nbins = n_index)`) against `.opal_adapter_cpue(cfg, ctx)$index`.
  * When `s` is present, check `s$index_versions` against `ctx$index_split$version`, `s$first_year` and `s$year_start_month` against `cfg`, and `s$length_units`, `s$mass_units`, and `s$count_units` unconditionally.

### B3. `plot_composition()` crashes when a configured legacy import has `double` `lf_year` / `wf_year`
* **Location:** `opal-posterior.R:129-130`, `opal-residuals.R:143`
* **Status:** Verified
* **Concrete input and what happens:**
  ```r
  q <- opaka_quickstart_inputs()
  q$data$lf_year <- as.numeric(q$data$lf_year)
  q$data$lf_year_fi <- lapply(q$data$lf_year_fi, as.numeric)
  cfg <- opal_from_legacy(q$data, list(first_year = 1949, dt = 1), q$parameters, q$map)
  fit <- spec348_attach(spec348_obj(cfg))
  plot_composition(fit, "lf")
  ```
  `cfg$legacy$layout$data` preserves `storage.mode = "double"` on `lf_year_fi`. `.opal_composition_rows()` sets `step = year_index` (`double`), and `plot_composition()` calls `vapply(rows, `[[`, 1L, "step")`, crashing with:
  `Error in vapply(rows, `[[`, 1L, "step") : values must be type 'integer', but FUN(X[[1]]) result is type 'double'`
  (`opal_osa(fit)` succeeds because `.opal_step_time()` coerces `step <- as.integer(step)`).
* **Suggested fix:** Coerce `step = as.integer(year_index)` in `.opal_composition_rows()` (`opal-residuals.R:143`).

---

## Should-Fix

### S1. Duplicate `fleets$label` on any two fleets wipes out all fleet labels and breaks `plot_composition(fishery = <label>)` for uniquely labelled fleets
* **Location:** `plot-meta.R:45-50`, `opal-posterior.R:240-257`
* **Status:** Verified
* **Concrete input and what happens:**
  ```r
  d <- spec348_data(fleets = c("ll_n", "ll_s", "ps"), indices = c("idx1", "idx2"))
  d$fleets$label <- c("Longline", "Longline", "Purse seine")
  d <- opal_data(fleets = d$fleets, catch = d$catch, indices = d$indices, compositions = d$compositions)
  fit <- spec348_attach(spec348_obj(spec348_config(d)))
  plot_composition(fit, fishery = "Purse seine")
  ```
  Because `.opal_plot_fleet_labels()` replaces the entire `label` vector with `ids` whenever `anyDuplicated(label)` is true, `setup$fleet_labels` becomes `c("ll_n", "ll_s", "ps")`. `plot_composition(fit, fishery = "Purse seine")` fails with `opal_composition_argument: plot_composition(): unknown fleet(s) 'Purse seine'; fleets: ll_n, ll_s, ps.` even though `"Purse seine"` is uniquely `ps`'s label, and `fishery = "Longline"` reports `"unknown fleet"` rather than an ambiguous label.
* **Suggested fix:** Keep raw `fleets$label` in `setup` (or disambiguate only the duplicated labels in `.opal_plot_fleet_labels()`, e.g. `sprintf("%s (%s)", label[dup], ids[dup])`) and in `.opal_composition_fishery()` check against raw `fleets$label`, aborting with `opal_composition_argument` naming the colliding fleets when a string matches more than one fleet's label.

### S2. `.opal_composition_fishery()` leaves `n_fishery` unused and does not validate numeric or empty `fishery` arguments
* **Location:** `opal-posterior.R:114`, `opal-posterior.R:229-257`
* **Status:** Verified
* **Concrete input and what happens:**
  `n_fishery` (`x$data$n_fishery`) is passed to `.opal_composition_fishery(fishery, named, n_fishery)` and never read; `if (is.numeric(fishery)) return(fishery)` returns immediately:
  * `plot_composition(fit, fishery = c(1, NA_real_))` and `plot_composition(fit, fishery = c(1, 99))` (on a 3-fleet model) **silently plot fleet 1**, whereas `c("1", NA_character_)` and `c("1", "nobody")` abort with `opal_composition_argument`.
  * `plot_composition(fit, fishery = NA_real_)`, `NaN`, `0`, `-1`, `1.5`, `99`, `numeric(0)`, and `character(0)` all throw an unclassed `Error: No included compositions match this selection.` instead of `opal_composition_argument` (`CONFIG-SPEC.md` §9: *"`fishery` is not a set of fleet numbers or names, names a fleet the model does not have..."*).
* **Suggested fix:** Require `length(fishery) > 0L`; when `is.numeric(fishery)`, check `!anyNA(fishery) && all(is.finite(fishery) & fishery == round(fishery) & fishery >= 1 & (is.null(n_fishery) | fishery <= n_fishery))` and raise `opal_composition_argument` when violated.

### S3. `.opal_sel_label_bounds()` indexes `e` with `match(name, expanded)` (`opt$par` position) on fallback
* **Location:** `opal-estimates.R:412-419`
* **Status:** Verified
* **Concrete input and what happens:**
  In `.opal_sel_label_bounds()`, `i <- match(name, e$engine_name); if (is.na(i)) i <- match(name, expanded)` uses an index into `opt$par` (`expanded`) to subscript `e` (`e$label[i]`, `e$estimate[i]`). When `name` is absent from `e$engine_name` and `nrow(e) < match(name, expanded)` (e.g. `weird <- fit; weird$fit$parameters <- weird$parameters <- list(log_B0 = 5); opal:::.opal_sel_label_bounds(weird, c("par_sel[1]", "log_B0"))`), `e$label[i] == e$engine_name[i]` is `NA` and throws `Error: missing value where TRUE/FALSE needed` outside `tryCatch`; if `nrow(e) >= i` under a reordered block list, `e[i, ]` reads another parameter's label and value.
* **Suggested fix:** Remove `expanded` and `if (is.na(i)) i <- match(name, expanded)`. `e` is already filtered to `e$effect == "fixed"` whose `engine_name` column holds expanded `opt$par` names; if `is.na(i)`, returning `name` is always right.

### S4. Stale roxygen / `man/*.Rd` documentation on `summary.opal_obj()`, `opal_compare()`, and `opal_check()`
* **Location:** `opal-object.R:1211-1215`, `opal-compare.R:176-181`, `opal-lifecycle.R:883-884` (and `man/summary.opal_obj.Rd`, `man/opal_compare.Rd`, `man/opal_check.Rd`)
* **Status:** Verified
* **Concrete input and what happens:**
  * `?opal_compare` still states that `largest_diff_label` *"names a selectivity element by its slot (`fishing_ll_1:peak`...), and it is `NA` otherwise"*, whereas on this branch a difference on `log_B0` returns `"B0"` (`test-selectivity-units.R:480`).
  * `?summary.opal_obj` still states that `at_bounds_labelled` *"names a selectivity parameter at its bound by version and slot with its value in natural units"*, whereas it now formats every configured parameter at its bound in table units (`B0 8444 t (log_B0)`).
  * `?opal_check` lists the columns of `metrics$at_bounds` as `parameter`, `value`, `bound`, `bound_value`, `gradient`, omitting the new `label` column.
* **Suggested fix:** Update those three roxygen descriptions and regenerate `man/` with `devtools::document()`.

### S5. `test-outputs-by-name.R` takes 642 s (>10× the 60 s new-file budget) and leaks a warning; `test-spec-348-arguments.R` would still pass if the `sdreport` check were reverted
* **Location:** `test-outputs-by-name.R:6-14`, `test-outputs-by-name.R:134`, `test-outputs-by-name.R:198-201`, `test-spec-348-arguments.R:11-12`, `_test-times.csv`
* **Status:** Verified
* **Concrete input and what happens:**
  1. In `test_local(filter = '^(outputs-by-name|spec-348|...)')`, **`test-outputs-by-name.R` took 641.6 s (10.7 min)** out of 971.9 s total — over 10× `.github/CONTRIBUTING.md`'s 60 s new-file threshold — because lines 11, 134, and 199 run three full 310-parameter `opal_fit(io_yft)` optimisations plus two `RTMB::sdreport(io_yft)` calls in the default tier. `inst/extdata/io_yft_new_interface_cache.rds` already holds `cache$part1$dirichlet_multinomial$opt` for `io_yft_part1_direct_config()` (attachable in seconds via `opal_attach_fit()`), and smaller models (`spec348_config()`, `opaka`) cover refits and `sdreport()`. None of the 9 new test files are recorded in `tests/testthat/_test-times.csv` yet.
  2. `test-outputs-by-name.R:198` (`expect_warning(x <- suppressMessages(opal_fit(...)), ..., class = "opal_converged_at_bounds")`) catches only `opal_converged_at_bounds` and leaks `Warning: The fit check failed; results are retained.` (`[ WARN 1 ]`).
  3. `test-spec-348-arguments.R` has one test whose assertion `expect_true(inherits(e, "opal_estimates_argument") || all(is.na(e$se)))` would still pass if commit `984a250c`'s `sdreport` point check were reverted (because `nrow(est) != length(par)` leaves `se` as `NA`).
* **Suggested fix:** Attach the cached `io_yft` optimum in `io_yft_named()` and move the refit tests to `spec348_config()` / Opakapaka (or gate full `io_yft` refits with `skip_unless_extended()`), muffle the secondary failed-check warning at `test-outputs-by-name.R:198`, replace `test-spec-348-arguments.R:12` with `expect_error(opal_estimates(fit, sdreport = wrong), class = "opal_estimates_argument")` plus coverage of the other `estimates_argument` branches, and update `_test-times.csv` from CI.

### S6. `opal_estimates()` skips `sdreport` checks when `length(par) == 0` or on `par.random`, and `.opal_estimates_sdreport()` leaves auxiliary `env$last.par*` state un-reset
* **Location:** `opal-estimates.R:137-166`
* **Status:** Plausible (verified by code trace alongside `R/opal-object.R:556-573`)
* **Concrete input and what happens:**
  1. Line 137 (`if (length(par) && !is.null(sdreport) && ...)`) does not check `length(sdreport$par.fixed) == 0L` when all fixed effects are mapped (`length(par) == 0L`, random-effects-only model), and when `length(fit$random) > 0` it checks neither `length(sdreport$par.random)` nor agreement of `sdreport$par.random` with the fit's random modes (silently returning `NA` random SEs on a size mismatch or attaching another model's `diag.cov.random` if `par.fixed` happens to match).
  2. In `.opal_estimates_sdreport(fit)`, if a caller previously ran evaluations on cached `obj <- opal_rtmb(fit)` for a random-effect model, `RTMB::sdreport(obj, par.fixed = fit$fit$opt$par)` starts its inner Laplace solve from the mutated `env$last.par.best[random]` rather than `fit$fit$last_par_best[random]`, and `on.exit` restores `last.par.best` and `value.best` without `last.par`, `last.par1`, `last.par2`, or `last.par.ok` (cf. `.opal_runtime_reset_random()`).
* **Suggested fix:** Check `!is.null(sdreport) && (length(sdreport$par.fixed) != length(par) || (length(par) && !isTRUE(all.equal(unname(sdreport$par.fixed), unname(par), tolerance = 1e-6))))`, check `sdreport$par.random` against `fit$fit$last_par_best[obj$env$random]` when random effects are present, and seed `env$last.par.best <- fit$fit$last_par_best` before `RTMB::sdreport()` while restoring all `last.par*` slots in `on.exit`.

---

## Nit

### N1. `plot_composition()` strips on configured models still include engine `row` (`1`, `2`, `3`)
* **Location:** `opal-posterior.R:161-162`
* **Status:** Verified (inspected visually in rendered PNG)
* **Concrete input and what happens:** Calling `plot_composition(fit)` on a configured model renders 3 strip rows per panel (`Longline North` / `2021 Oct-Mar` / `1`) because line 162 uses `ggplot2::facet_wrap(~fleet + when + row)`. `setup_composition_samples` guarantees at most one sample per `(fleet, step)` in stage 1a, and `?plot_composition` / `CONFIG-SPEC.md` §5.12a state that panels are named by fleet and calendar time.
* **Suggested fix:** Facet by `~fleet + when` when `(fleet, when)` is unique across `rows`, falling back to `~fleet + when + row` only if multiple samples share `(fleet, when)`.

### N2. Indefinite Hessians yield `NaN` alongside `NA_real_` in `opal_estimates()$se`
* **Location:** `opal-estimates.R:144-149`, `opal-estimates.R:193-199`
* **Status:** Verified
* **Concrete input and what happens:** Passing an `sdreport` with negative diagonal entries in `cov.fixed` (`diag(bad_sdr$cov.fixed)[1:2] <- c(-0.5, NA_real_)`) produces `se = c(NaN, NA, ...)` while `se_method = c(NA, NA, ...)`.
* **Suggested fix:** Normalise `row_se[!is.finite(row_se)] <- NA_real_` so missing standard errors are consistently `NA_real_` as documented.

### N3. `.opal_spawning_is_biomass(cfg)` inspects all versions in `cfg$parameters` rather than the active `version_map` versions
* **Location:** `opal-names.R:54-65`
* **Status:** Plausible
* **Concrete input and what happens:** Line 58 resolves the active `fecundity` version `used` from `cfg$version_map`, but line 56 checks `any(fecundity$origin != "default")` across all `fecundity` rows (including any unused version), and lines 62–65 read `rows("weight")` and `rows("length_weight_a")` without filtering to their active `version_map` version.
* **Suggested fix:** Filter `fecundity`, `weight`, and `length_weight_*` to the active `version_map` version before checking `origin` and `init`.

### N4. Catalogue test checks literal `.opal_abort` / `.opal_warn` / `.opal_inform` calls in one direction only
* **Location:** `test-opal-setup-catalogue.R:155-192`
* **Status:** Verified
* **Concrete input and what happens:** `raised_ids()` walks AST calls where `x[[1L]] %in% c(".opal_abort", ".opal_warn", ".opal_inform")` and `is.character(x[[2L]])`. All current ids match `dev/CONFIG-SPEC.md` §9, but a direct `warningCondition` / `errorCondition` with `class = "opal_..."` (such as `converged_at_bounds`, `posterior_at_bounds`, `attach_eval_error`) or a renamed row in §9.1–9.3 / §9.6–9.7 whose old id remains in the spec table would not be caught.
* **Suggested fix:** Also extract `opal_*` classes passed to `warningCondition` / `errorCondition` / `messageCondition`, and assert `setdiff(spec_rows, ...)` (excluding stage-deferred ids) is empty.

---

## Design Questions (Non-blocking)

1. **Engine-scale `bound_value` in `.opal_at_bounds_warning()` next to table-unit advice** (`opal-lifecycle.R:648-652`):
   When `llcpue:catchability` hits `upper = 30000` (or `l50` hits `506.6 cm`), `summary(fit)$at_bounds_labelled` shows `llcpue:catchability 30000 (log_cpue_q)`, whereas `opal_check()` and `opal_mcmc()` warn: `llcpue:catchability (log_cpue_q) at its upper bound (10.309)` followed by `widen the bounds (... or lower/upper in parameter_values())`. Because `parameter_values()` takes table units (`30000`), not `10.309`, should the warning text also show the table-unit bound when a label exists (while keeping `metrics$at_bounds$bound_value` on the engine scale)?
2. **Forward compatibility of `x$configuration$setup` with stages 1b, 5, 8, and 11a (`dev/DESIGN.md` §7)** (`opal-names.R:15-43`, `opal-names.R:162`):
   `.opal_element_names()` hard-codes `out$group <- "all"` and `base_version` as one version per biology quantity, and `sel_versions` holds one version per fleet. Once stage 1b (`#301`) stores the configuration tables on fitted objects, `.opal_names_record()` can be retired rather than extended for partition-group offsets (stage 11a) and time-varying selectivity/biology (stages 5/8).
3. **Vignette coverage of `opal_estimates()` (`#348` acceptance note)**:
   Issue `#348` notes *"The user articles that print these outputs are re-rendered."* Currently no vignette in `vignettes/` calls `opal_estimates()`, and `plot_composition()` / `opal_osa()` are called only on legacy 0.2.0 objects in `assessment-tools.qmd` and `opakapaka-fit-review.qmd`. Is adding an `opal_estimates()` / `plot_composition()` showcase in `vignettes/io-yft-new-interface.qmd` deferred to `#320`?

---

## Checked and Found Clean

* **Numerical and contract invariance (Intended Decision 1):** `.opal_model_scientific_version` remains `"opal_model_contract_v6"`; `x$configuration$setup` is excluded from `.opal_obj_identity()`; `test-golden-opaka.R` passed (104/104 expectations, 0 warnings). Legacy fits (`opaka_quickstart_fit.rds`, `io_yft_age_sf_fit.rds`, `assessment_example.rds`, `opal_from_fit()` of legacy `opal_fit`) keep engine names and values, and `plot_composition(legacy_fit, fishery = "1")` raises `opal_composition_argument`.
* **Independent recomputation of names, estimates, and delta-method SEs (Review Areas 1 & 2, Decisions 3–6, 10):** Verified by independent R code from `opt$par`, `map`, and `cov.fixed` / `diag.cov.random` across:
  * maps with `NA` fixed elements (omitted from output), shared `share` labels, and out-of-order non-numeric factor levels (`factor(c("third", "first", "second"), levels = c("first", "second", "third"))`);
  * mirrored selectivity (`by_mirror()`, `shared = NA`), split mirrors via `opal_update(map = )` (clean fallback to `par_sel[k]` with and without `cfg`), logistic / double-normal / double-Richards length and age selectivity (`a50`, `a95_minus_a50`, `ascending_a50`, `ascending_a95_minus_a50`, `descending_a05_minus_a50`, `dnwidth` slope `estimate / 2`, `prob` slope `v * (1 - v)`), Richards (`growth_richards_b`), cessation growth (`growth_L0` in `cm`, `growth_rmax` in `cm/yr`, `growth_k_cessation` in `1/yr`, `growth_t50` in `yr` with `"direct"` SE), `growth_sd_1`/`2`, `length_comp_theta`, `initial_f` (`exp(p) / dt`, `"1/yr"`), `index_creep` / `index_extra_sd` / `index_hyperstability`, recycled scalar `log_cpue_q` (`shared` populated with remaining indices), block and seasonal catchability splits (`by_blocks()`, `by_seasons()`), quarterly (`dt = 0.25`), half-yearly (`dt = 0.5`), and monthly (`dt = 1/12`) steps, `year_start_month` in July and October, and fleets/indices supplied in non-alphabetical / reversed table order;
  * random effects (`rdev_y`, out-of-order mapped random levels, multiple random blocks): predictions match `sdr$par.random`, SEs match `sqrt(sdr$diag.cov.random)` (including fixed-effect uncertainty), `at_bound` is `NA`, recruitment deviations stay on the log-deviation scale;
  * label uniqueness: collisions across quantities append `(<quantity>)`, same-quantity collisions append `(1)`, `(2)` in table order;
  * `year` in `opal_estimates()` is model year (round-trips into `parameter_values(years = , step_in_year = )`), while OSA tables, `plot_osa_residuals()`, and `plot_composition()` strips use calendar year ending the step (verified for Oct–Mar crossing year end: Nov 2020 observation in Oct 2020–Mar 2021 step gets `year = 2021`, `season = "Oct-Mar"`, `time = 2020.75`).
* **`B0` units (Decision 7):** `"t"` (or `.opal_biomass_unit_name()`) only when default `fecundity` (`origin == "default"`) still matches weight (including when `length(mids) == n_age` under both `"cv"` and `"sd"` growth variability) and no `spawning_potential` is present; `NA_character_` when fecundity is user-supplied, edited in the table, imported (`"preset"`), or replaced by `spawning_potential`.
* **`at_bound` rule (Decision 2):** Matches `metrics$at_bounds` from a current fit check or `sdreport$gradient.fixed`, and is `NA` on unchecked fits with `sdreport = FALSE`.
* **Entry paths, memory, time, plots, and Windows locale (Review Areas 3, 4, 6, 7):**
  * Verified `opal_config()`, `opal_from_legacy()`, `opal_update()`, `opal_save()`/`opal_read()`, `opal_from_fit()`, `init_from()` round-trip, phased estimation (`opal_phase_records()`, `opal_compare()`), `opal_multistart()`, and `opal_mcmc()` bound warnings.
  * Record size and non-evaluating fast paths: `setup$names` is 4,248 B (`opaka`) and 4,592 B (`io_yft`, total `configuration$setup` 7,312 B / 10,736 B); `opal_estimates(fit, sdreport = FALSE)` (0.079 s on 310-parameter `io_yft`) and `summary(fit)` (0.025 s) do not build or evaluate the RTMB tape.
  * Visually inspected rendered PNGs of `plot_composition()`, `plot_osa_residuals(type = "time")`, and `plot_osa_sdnr()` against raw observation counts, bin edges, split index versions, and panel ordering.
  * Non-ASCII UTF-8 and Latin-1 fleet/index names and labels (`"Flotte été"`, `"漁業 A"`, `"まぐろ延縄"`, `"Сивер"`, `"Індекс 1"`) and `\r` in fleet names work cleanly on Windows UCRT.
* **Test suites run:**
  * `test_local(filter = '^(outputs-by-name|spec-348|selectivity-units|opal-setup-catalogue|osa-residuals)')` with `NOT_CRAN=true`: **692 passed, 0 failed, 0 skipped, 1 warning** (see S5).
  * `test_local` on `golden-opaka`, `composition-schemes-reporting`, `converged-at-bounds`, `fit-verbose`, `opal-catchability`, `opal-compare`, `plots-configured`, `spec-338-docs`, `spec-338-errors`: **0 failures**.

## Not Run

* Full `R CMD check` and the full repository test suite outside the 19 test files above (including `OPAL_EXTENDED_TESTS=true` refits, `OPAL_SELFTEST=true` simulation self-tests, `test-reference-0.2.1.R` with the separate 0.2.1 library, Valgrind instruction benchmarks, and `quarto render` of vignettes).
* Full `SparseNUTS` MCMC sampling chains via `opal_mcmc()` (tested `opal_mcmc()`'s `.opal_fit_at_bounds()` / `opal_posterior_at_bounds` warning path and read bundled MCMC fixtures).

## System and R Version

* **OS:** Windows 11 x64 (build 26100), locale `English_United States.utf8`
* **R:** `R version 4.6.2 (2026-10-29 ucrt)`, platform `x86_64-w64-mingw32/x64`, LAPACK 3.12.1
* **Key packages (`renv.lock` restored):** `RTMB 2.0`, `TMB 1.9.25`, `Matrix 1.7-6`, `SparseNUTS 1.0.2`, `ggplot2 4.0.4`, `testthat 3.3.2`, `renv 1.3.1`
