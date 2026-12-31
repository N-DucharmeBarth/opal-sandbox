# Independent Code Review: `tmp-301-names` (`c8b95748...07e09f3d`)

**Environment:** R 4.6.2 (`x86_64-w64-mingw32`), `RTMB` 3.0.  
**Test run (`NOT_CRAN = "true"`):** `1,429 PASS | 7 WARN | 0 FAIL | 0 SKIP` (304.3 s). Every finding marked **verified** below was reproduced in R 4.6.2 against `07e09f3d`.

---

## Blocking

### B1. `opal_compare()` gives a numeric `delta` with no note when composition bin edges or `tails` rules differ
- **Where:** objective-terms.R:111-120, objective-terms.R:199-203
- **Status:** Verified
- **Failing inputs & what happens:**
  1. **Shifted/rescaled bin edges with the same bin count:** Take `d1 <- engine_data()` (9 length bins `10–100` cm) and `d2` with `bin_lower` and `bin_upper` shifted by `+20` (`30–120` cm, same 9 counts per sample; selectivity priors set to `"none"`). `opal_compare(a = names_attach(cfg1), b = names_attach(cfg2))` returns a numeric `delta` with `comparable = TRUE`, `differs = NA`, and no message, despite CONFIG-SPEC.md:1878 and opal_compare.Rd:102 stating that `delta` is `NA` when **bins** differ.
  2. **`tails = "accumulate"` vs `tails = "truncate"`:** Set outer bins `10` and `90` of `engine_data()` to `0` observed fish (priors `"none"`), and compare `weights(..., min_size = 20, max_size = 80, tails = "accumulate")` against `tails = "truncate"`. Both keep 7 bins with identical observed proportions, while `"accumulate"` pools predicted fish outside `20–90` cm (marginal likelihood, objective `287.718`) and `"truncate"` drops them and renormalises (conditional likelihood, objective `281.111`). `opal_compare()` gives `delta = 6.60739`, `comparable = TRUE`, `differs = NA`, and 0 messages because `.opal_sample_data()` records only `bin = sequence(lengths(counts))` (`1..7`).
- **Suggested fix:** Include each bin's `bin_lower` and `bin_upper` (from `inputs$schemes[[r$scheme]]$edges` in v7 and `d[[paste0(type, "_scheme_edges")]]` or the grid edges `[minbin:maxbin]` in v6, in consistent units) and `tails` (`"accumulate"` vs `"truncate"` / `"truncate_predicted"`) in `.opal_sample_data()` and `.opal_sample_columns`.

---

### B2. `opal_compare()` gives `delta = NA` on identical data when unrounded and whole-fish Dirichlet-multinomial samples share the same `n`
- **Where:** objective-terms.R:240-245
- **Status:** Verified
- **Failing input & what happens:** In `d <- engine_data()`, set fleet `"a"`'s 2001 counts to `c(1, 15, 10, 10, 10, 10, 10, 5, 5)` (total `76` fish), and compare `preset = "default"` against `preset = "legacy"` (or `engine = "0.2.0"`) with `weights(..., "length_composition", add_to_comp = 0, var_adjust = 2)`. Both fits have `n = 38` (`a$n == b$n` is `TRUE`), while `default` keeps fractional counts (`a$rounding = 0`, `proportion[1] = 1/76`) and `legacy`/`0.2.0` integerizes to 38 whole fish (`b$rounding = 1/38`, `proportion[1] = 0`). Because line 242 uses `ifelse(a$n == b$n, 0, a$rounding + b$rounding)`, `rounding` becomes `0`, `|1/76 - 0| > 1e-6` fails, and `opal_compare()` returns `delta = NA`, `comparable = FALSE`, `differs = "length_composition"` on fits of the exact same data and weights. (The same happens whenever `data$compositions` has fractional/raised counts summing to an integer with `var_adjust = 1, add_to_comp = 0`.)
- **Suggested fix:** Replace `ifelse(a$n == b$n, 0, a$rounding + b$rounding)` with `ifelse(a$rounding == b$rounding, 0, a$rounding + b$rounding)`. Since `rounding` is `1 / n` when whole-fish rounded and `0` when unrounded, `a$rounding == b$rounding` is `TRUE` if and only if either neither fit rounded (`0 == 0`) or both rounded to the same integer `n` (`1/n == 1/n`).

---

### B3. Wrong scale and cross-quantity matching in `init_from()` and `opal_compare(parameters = TRUE)`
- **Where:** opal-compare-engines.R:167-196, init-from-names.R:14-23
- **Status:** Verified
- **Failing inputs & what happens:**
  1. **Length selectivity (`cm`) matched against age selectivity (`yr`) in `opal_compare(parameters = TRUE)`:** Unlike `logistic` (`l50` vs `a50`), `double_normal` (`peak`, `plateau_fraction`, `ascending_width`, `descending_width`, `start`, `end`) and `double_richards` (`ascending_shape`, `descending_offset`, `descending_shape`) share identical slot names across `selectivity_length` and `selectivity_age` (opal-forms.R:138-153). Comparing `form(engine_config(), "selectivity_length", "a", "double_normal")` against `selectivity_age` `"double_normal"` via `opal_compare(len = f_len, age = f_age, parameters = TRUE)` matches `"a:peak"` and `"a:ascending_width"` by `label` alone without checking `quantity` or `unit`, plugs `age`'s natural values in **years** into `len`'s **cm** grid (`mu_cm`, `s_cm`), emits no `opal_compare_estimates` message, and reports `n_compared = 15`, `largest_diff_label = "a:ascending_width"`, `max_abs_par_diff = 5.82804`.
  2. **Differing model units (`mm` vs `cm`, `mass_units`, `count_units`) in `init_from()` and `opal_compare(parameters = TRUE)`:** Build the identical model in `cm` (`cfg_cm`: `growth_L1 = 20` cm, `a:l50 = 33.5` cm) and in `mm` (`cfg_mm`: `growth_L1 = 200` mm, `a:l50 = 335` mm). `init_from(cfg_cm, names_attach(cfg_mm))` matches by `.opal_element_key()` (which ignores `unit`) and writes `200` and `335` directly into `cfg_cm` as **cm** (10x too large, no conversion or warning). `opal_compare(cm = f_cm, mm = f_mm, parameters = TRUE)` converts `mm`'s `a:l50` to `335` (mm), feeds `335` into `cm`'s grid `(335 - 55) / 28.7`, and reports `max_abs_par_diff = 11.0092` on identical engine slots. (The same occurs on `B0` when `mass_units` or `count_units` differ.)
- **Suggested fix:**
  - In `.opal_compare_estimates()`, match elements by `paste(e$quantity, e$label, sep = "\r")` (not `e$label` alone), and in `.opal_on_reference_scale()` convert `natural` from `estimates$unit` to `reference$unit` (via `.opal_unit_convert()` for lengths/rates and `.opal_unit_to_biomass()` for `B0`, treating `NA` vs non-`NA` `B0` units as uncomparable).
  - In `.opal_init_by_name()`, convert `from$natural` from `from$unit` to `to$unit` when both units are present and differ (and do not copy `B0` across incompatible `NA` vs biomass units without warning).

---

### B4. `.opal_row_labels()` omits version prefixes on form-specific parameters of multi-version quantities, and adds `(quantity)` when rows only differ by `group`
- **Where:** opal-names-v7.R:89-100, helper-names-v7.R:32-33
- **Status:** Verified
- **Failing inputs & what happens:**
  1. **Multi-version quantity with different forms:** CONFIG-SPEC.md:1866 specifies that a label carries `<version>:` *"for a quantity with versions by name (selectivity, catchability) and for every quantity with more than one version"*. In `names_parts()`, give `growth` version `base_male` form `"richards"` (`growth_richards_b` estimated) while `base_female` stays `"von_bertalanffy"`. `opal_estimates()` labels `base_female:growth_L1` and `base_male:growth_L1` with their version, but labels `base_male`'s shape `"growth_richards_b"` (without `"base_male:"`) because line 89 splits `e$version` by `e$parameter` instead of `e$quantity`. (The same happens for `growth_k_multiplier` on one of two `growth` versions, or `cv` vs `sd` on two `growth_variability` versions. `names_by_hand()` in `helper-names-v7.R:32` copied the same `parameter` grouping, so `test-names-v7.R` did not catch it. Line 90 also checks `!is.na(e$slot)` instead of `e$quantity %in% c("selectivity_length", "selectivity_age")`, which misses slotless stage-5 selectivity forms.)
  2. **Multiple non-`"all"` partition groups:** Calling `.opal_row_labels()` on two rows of `quantity = "recruitment_split"`, `parameter = "split"`, `version = "base"` with `group = c("female", "male")` returns `c("split (recruitment_split) (female)", "split (recruitment_split) (male)")` instead of `c("split (female)", "split (male)")`. Lines 96–97 check `label %in% label[duplicated(label)]` and append `(quantity)` **before** lines 98–99 append `(group)`. `test-names-v7.R:34-43` included only one `"female"` row with no `"male"` row, masking the bug.
- **Suggested fix:**
  - Group versions by `e$quantity`: `several <- vapply(split(e$version, e$quantity), function(v) length(unique(v)) > 1L, NA)` and `of_version <- e$quantity %in% c("selectivity_length", "selectivity_age", "catchability") | several[e$quantity]`. Fix `names_by_hand()` in `helper-names-v7.R:32` to group by `quantity` too.
  - Append `(group)` **before** checking `label %in% label[duplicated(label)]` for `(quantity)`.

---

### B5. `init_from()` crashes with an unclassed `vapply` error when `cfg` has selectivity rows and no grid
- **Where:** opal-names-v7.R:72-76
- **Status:** Verified
- **Failing input & what happens:** `init_from(s301_no_grid(engine_config()), names_attach(engine_config()))` crashes with `Error in vapply(seq_len(nrow(elements)), ...): values must be length 1, but FUN(X[[15]]) result is length 0`. When `cfg` has `selectivity_length` (or `selectivity_age`) rows and no corresponding grid yet, `.opal_sel_grids(cfg)$selectivity_length` is `NULL`, so `sel_unit[["selectivity_length"]]` returns `NULL` inside `vapply(..., "")`.
- **Suggested fix:** Use `.opal_sel_unit(cfg, elements$quantity[i])` (opal-selectivity-units.R:264) instead of `lapply(.opal_sel_grids(cfg), `[[`, "unit")` in `.opal_row_units()`.

---

### B6. `init_from()` on a `0.2.0` fit placed by name loses recycled per-index values and drops all selectivity values when `sel_versions` is untrusted
- **Where:** init-from-names.R:64-73, opal-legacy.R:2177-2183
- **Status:** Verified
- **Failing inputs & what happens:**
  1. **Recycled 0.2.0 per-index parameters (`log_cpue_q`, `cpue_creep`, `log_cpue_tau`, `log_cpue_omega`):** Take the 2-index `0.2.0` `fit` from `test-compare-v7.R:781-784` (`log_cpue_q = log(1.25)` of length 1 for `"cpue"` and `"survey"`), and pass it to `init_from(cfg_reord, fit)` where `cfg_reord` reverses the fleet order to `c("b", "a")` (or shifts years) so `init_from()` goes by name. Unlike `.opal_named_estimates()` (opal-compare-engines.R:157), `.opal_named_values()` ignores `e$also`: `"cpue"` gets `1.25`, while `"survey"` stays at `989.88` with the false message `the fit has no value for some parameters that cfg estimates... survey:catchability` (and for a fixed recycled `log_cpue_tau`, `survey:index_extra_sd` stays at `0` with **no message at all**).
  2. **`0.2.0` fit with untrusted `sel_versions` after `opal_update()`:** On `alb <- engine_albacore()` (fleets 1 and 2 mirror selectivity `"z"`, fleet 3 has `"a"`), attach a shifted `0.2.0` fit, alter `par_sel[2, 5]` (as `opal_update(parameters = )` or `opal_update(map = )` does) so `.opal_sel_recorded_versions(upd)` is `NULL` while `.opal_named_rows(upd)` is still non-`NULL` (via `B0`, `catchability`, `rdev_y`). Calling `init_from(alb_shifted_years, upd)` routes to `.opal_init_by_name()`, where `e[!is.na(e$parameter), ]` drops **all** `par_sel` elements before `.opal_init_inform_lost()`, losing even fleet 3's unshared `"a"` selectivity (and silently dropping fixed slots) while falsely reporting `the fit has no value for... a:l50, a:l95_minus_l50, z:l50 and z:l95_minus_l50`.
- **Suggested fix:**
  - Expand recycled per-index rows (`!is.na(e$also)`) across all indices (`ctx$index_names` and `record$index_versions`) in `.opal_named_values()`.
  - In `.opal_init_by_name()`, do not silently drop `is.na(e$parameter)` elements before reporting: emit `opal_init_from_no_rows` naming the unnamed engine block(s) (e.g. `selectivity (par_sel)`) when a `0.2.0` fit has unnamed blocks, and suppress the corresponding false `init_from_no_values` claim that the fit had no selectivity values.

---

## Should-Fix

### S1. `.opal_init_inform_bias()` is silent when `cfg` has no bias-adjustment rows, and its suggested `parameter_values()` call fails there
- **Where:** init-from-names.R:161-183
- **Status:** Verified
- **Failing input & what happens:** Set `recruitment_bias_adjustment = 0.5` in `half` (`s301_config(..., preset = "legacy")`), attach `fit_half <- names_attach(half, "event_walk")`, remove the `recruitment_bias_adjustment` rows from `cfg` (valid: setup defaults missing recruitment adjustment rows to `1`, as tested in `test-compare-v7.R:409`), and run `init_from(cfg, fit_half)`. `.opal_bias_by_time(cfg)` reads only explicit rows in `cfg$parameters`, returns an empty vector, and emits **0 messages** although all 5 steps differ (`1` in `cfg` vs `0.5` in `fit_half`, Intended #5 / `#373`). The same happens when `cfg` has `initial_deviation` rows without `initial_bias_adjustment` rows (`0` in `cfg` vs non-zero in `fit`). Furthermore, when `cfg` lacks those rows, running the message's suggested `parameter_values(cfg, "recruitment_bias_adjustment", init = ...)` errors with `opal_verb_unknown_parameter: parameter_values(): no parameter 'recruitment_bias_adjustment' in the parameters table`.
- **Suggested fix:** In `.opal_bias_by_time(cfg)`, default missing steps in `cfg$calendar$step` to `1` and missing `initial_deviation` `index` values to `0` (matching `.opal_engine_settlement()` and `.opal_engine_initial_ages()`). When `cfg$parameters` lacks the adjustment parameter's rows, advise adding rows first (as `.opal_init_rows_text()` in opal-silent-changes.R:349 does) rather than calling `parameter_values()` directly.

---

### S2. `.opal_init_inform_lost()` falsely flags no-op `initial_f = 1e-8` (and `growth_k_multiplier = 1`) and dispersions of fleets unused in `fit`
- **Where:** init-from-names.R:93-138
- **Status:** Verified
- **Failing inputs & what happens:**
  1. **`initial_f = 1e-8` and `growth_k_multiplier = 1`:** `opk <- walk_config("opakapaka")` has `initial_f = 1e-8` (`log_init_F_f = log(1e-8)`, the value legacy/`0.2.0` uses without a row; init_from.Rd:40 explicitly exempts `0` or `1e-8`). Removing `initial_f` rows and shifting `calendar$year` by `+1L` so `init_from(opk_no_initf, names_attach(opk, "0.2.0"))` (or `"event_walk"`) goes by name emits `opal_init_from_no_rows` advising `cfg <- initial_state(cfg, method = "equilibrium", initial_f = c("fleet_1" = 0.1, "fleet_2" = 0.1, "fleet_3" = 0.1))`. By-position `.opal_init_lost()` (opal-silent-changes.R:293-294) suppresses `exp(value) <= 1e-8 * (1 + 1e-6)` for `initial_f` and `abs(value) <= 1e-8` for deviations and `growth_k_multiplier`; `.opal_init_inform_lost()` only checks exact `lost$value == 0` on deviations.
  2. **Unused fleet dispersions in `fit`:** Fit `fit_v6_sub` has length compositions only for fleet `"a"` (or fleet `"b"` has `lambda = 0` on `"event_walk"`), while `fit$fit$parameters$log_lf_tau` still has 2 elements (`"b"` unused at `0`). Calling `init_from(cfg_new, fit_v6_sub)` on shifted-year multinomial `cfg_new` (where both `"a"` and `"b"` have compositions and no `length_comp_theta` rows) falsely names `'b'` (`length composition dispersion of 'a' and 'b'`, `target = c("a", "b")`), contradicting CONFIG-SPEC.md:2956 (*"only fleets whose compositions the configuration (and a fitted object) uses are named"*), because `.opal_fit_distribution()` inspects only `data$distribution[1L]` across all fleets. (Once per-fleet distributions are enabled in setup, `data$distribution[1L]` will also silently drop fleet `"b"`'s dispersion when fleet `"a"` is `"multinomial"` and `"b"` is `"dirichlet_multinomial"`.)
- **Suggested fix:** Match `.opal_init_lost()`'s tolerances (`abs(lost$value) <= 1e-8` on deviations and `growth_k_multiplier`, and `exp(lost$value) <= 1e-8 * (1 + 1e-6)` on `initial_f` when `cfg` is legacy or `lost$natural == 0`), and check `data <- .opal_counted(.opal_term_data(fit)[[paste0(type, "_composition")]])` **per fleet** (`target %in% data$of` when `!all(is.na(data$of))`, using that fleet's `distribution`).

---

### S3. `opal_compare()` gives `delta = NA` on identical data when comparing an `event_walk` fit against an unnamed `0.2.0` fit with `lambda = 0`
- **Where:** objective-terms.R:214-218
- **Status:** Verified
- **Failing input & what happens:** Compare `ev <- names_attach(s301_config(), "event_walk")` (`lambda = 1` on `"cpue"`) with `bare <- names_attach(weights(s301_config(), "index", lambda = 0), "0.2.0")` after `bare$configuration$setup <- NULL` (as in a fit built from `opal_obj(data, parameters, map)`). `opal_compare(ev = ev, bare = bare)` returns `delta = NA`, `comparable = FALSE`, `differs = "index"`. Because `bare` has `of = NA_character_` and `lambda = 0`, `y <- .opal_counted(b$index)` is empty, `of <- union("cpue", character(0))` is `"cpue"`, and `counted(b$index)` evaluates `NA %in% "cpue"` (`FALSE`), comparing 5 rows against 0 rows. (Likewise, if `ev` has `lambda = c(0, 1)` on 2 fleets and `bare` has `lambda = c(1, 1)`, `of = c("b", NA)` filters `ev` to 1 fleet and keeps both fleets of `bare`.)
- **Suggested fix:** Subset by `d$of %in% of` only when `!all(is.na(a[[name]]$of)) && !all(is.na(b[[name]]$of))`; when either fit has `all(is.na(of))`, compare the full unsubsetted tables `a[[name]]` and `b[[name]]`.

---

### S4. `opal_compare()` with `what = "diagnostics"` or `what = "objective"` messages about `delta` when `delta` is absent, and alters `what = "diagnostics"` columns
- **Where:** opal-compare.R:286-303, opal-compare-engines.R:41-61
- **Status:** Verified
- **Failing input & what happens:** With `f1 <- names_attach(s301_config())` and `f2 <- names_attach(weights(s301_config(), "index", lambda = 2))`:
  1. `opal_compare(a = f1, b = f2, what = "diagnostics")` runs `.opal_term_values()` on every fit, appends `comparable` and `differs` columns (absent on `0.2.0` `what = "diagnostics"` and documented in opal_compare.Rd:84 under `"objective"`), and emits ``opal_compare(): `delta` is not only a difference in fit for 'b' (index)...`` even though the returned table has no `objective` or `delta` column.
  2. `opal_compare(a = f1, b = f2, what = "objective")` (without `"fit"`) also has no `delta` column, yet emits `` `delta` is ... See opal_compare(..., what = "objective"). `` — recommending the exact call just made.
- **Suggested fix:** Compute `compared` only when `any(c("fit", "objective") %in% what)` (leaving `what = "diagnostics"` purely diagnostic without model evaluations or extra columns); emit `.opal_inform_objectives()` only when `"fit" %in% what` (or reword without `` `delta` `` and omit `See opal_compare(..., what = "objective")` when `"objective" %in% what`).

---

### S5. `print.opal_comparison()` prints `(none)` for unnamed `0.2.0` selectivity and replaces underscores inside quoted names
- **Where:** opal-compare-engines.R:87-91, opal-compare-engines.R:101-143
- **Status:** Verified
- **Failing inputs & what happens:**
  1. Comparing `ev` (`event_walk`, logistic age selectivity) with an unnamed `0.2.0` fit `bare` of the same logistic model prints `selectivity age of 'a': logistic (ev); (none) (bare)`. Because `"none"` is an actual selectivity form in `opal` (flat selectivity = 1), displaying `NA` (unknown version names on `bare`) as `(none)` falsely reports that `bare` has flat selectivity.
  2. Comparing two `event_walk` fits after `vary(engine_config(), "selectivity_length", "a", by = by_blocks(2004))` prints `selectivity length of 'a 2001': ...` instead of `'a_2001'` (and `'fishing ll 1'` instead of `'fishing_ll_1'`), because `gsub("_", " ", rules$rule[i])` replaces `_` inside the single-quoted identifier.
- **Suggested fix:** Replace `_` with spaces in the rule/quantity prefix inside `.opal_form_label()` (`gsub("_", " ", versions$quantity)`) rather than across the whole string in `.opal_print_rules()`, and print `(unknown)` (or omit curve-specific rows when a fit has `is.null(sel)`) when a `0.2.0` fit lacks version metadata, reserving `(none)` for curves absent from a named configuration.

---

### S6. Tests that pass when the code under test is reverted or broken
- **Where:** test-compare-v7.R:789-798, test-compare-v7.R:538-547, test-spec-301-order.R:115-120, test-names-v7.R:90-104
- **Status:** Verified
- **What happens:**
  1. test-compare-v7.R:789-798 (`"a selectivity value beyond its natural range..."`) calls `named <- .opal_named_values(fit); named$beyond[k] <- TRUE` and mocks `.opal_named_values = function(fit) named`. Deleting `.opal_sel_beyond()` and `.opal_sel_clamp()` (init-from-names.R:69-72) leaves this test green. Set an out-of-range engine value directly on `fit$fit$parameters$par_sel` (e.g. `-800` or `20` on a `prob` slot) without mocking, and assert both the message and the clamped natural `init`.
  2. test-compare-v7.R:538-547 mocks `.opal_named_rows` to inject `also` and only checks `.opal_named_estimates()`, never calling `opal_compare(parameters = TRUE)` on a real 2-index `0.2.0` fit with recycled `log_cpue_q` (as lines 781–784 build without mocking).
  3. test-spec-301-order.R:115-120 dropped the explicit checks on `fit$bounds$lower` (`0.5`, `0.1`) and `fit$bounds$upper` (`1.2`, `50`) and did not check `labels$at_bound`; swapping the lower bounds or `another`'s upper bound now passes.
  4. test-names-v7.R:90-104 has the comment `# Standard errors of the engine's scale, given: 0.1 for each`, but calls `names_estimates(x)` (`sdreport = FALSE`, so `e$se` is `NA`), calls internal `.opal_table_values()` instead of testing `opal_estimates()`'s `se`, and reads `x$engine_inputs$options$dt %||% 1` (no `dt` field exists in `options`, so it always falls back to `1`).

---

## Nit

### N1. Redundant passes and obscure idioms across the new files
- **Where:** init-from-names.R:11-31, init-from-names.R:28, init-from-names.R:98, opal-legacy.R:2177-2183, objective-terms.R:230-232, opal-names-v7.R:22-26
- **Status:** Verified (code inspection)
- **Details & suggested simplifications:**
  - **Repeated element/row builds in `init_from()`:** When a `0.2.0` fit goes by name, `init_from()` builds `.opal_sel_fit_context(fit)` + `.opal_names_context()` + `.opal_fit_elements()` three times (in `.opal_named_rows()`, `.opal_init_same_rows()`, and `.opal_named_values()`) and `.opal_init_rows(cfg)` up to three times (in `.opal_init_same_rows()`, `.opal_init_by_name()`, and again in `.opal_init_inform_fixed()`). Computing `to` and `elements` once and passing `to` to `.opal_init_inform_fixed()` removes the repetition.
  - **Full `.opal_term_data(fit)` built twice in `.opal_init_inform_lost()`:** Calling `lapply(theta, .opal_fit_distribution, fit = fit)` builds all seven objective data tables (priors, indices, expanded composition bin rows) twice whenever any parameter row is lost, just to check composition distributions. Reading `fit$engine_inputs$composition_records` (v7) or `.opal_samples_v6(d, type)` (v6) directly is shorter and faster.
  - **Negative-index idiom (init-from-names.R:28):** Replace `from[-stats::na.omit(c(at, nrow(from) + 1L)), , drop = FALSE]` with `from[setdiff(seq_len(nrow(from)), at), , drop = FALSE]`.
  - **Empty `said` in `.opal_same_data()` (objective-terms.R:230-232):** When `said` is `character(0)` (e.g. comparing fixed `sigma_r` against estimated `sigma_r`, where `value = NA_real_`), `.opal_in_order(a, character(0))` works only because `do.call(order, list(method = "radix"))` happens to return `NULL` in R (`a[NULL, ]` -> 0 rows -> `all(logical(0))` -> `TRUE`). Add `if (!length(said)) return(TRUE)` before `.opal_in_order()`.
  - **Misleading helper name (opal-names-v7.R:22):** `.opal_estimated_rows()` returns both estimated and fixed parameter-list rows (excluding only `source == "data"` constants); `.opal_parameter_list_rows()` would reflect what it returns.

### N2. Unused selectivity slot values (`unused_3`..`unused_6`) are dropped silently by `.opal_init_by_name()` when `prior_mapped_only = FALSE`
- **Where:** init-from-names.R:68
- **Status:** Verified
- **Failing input & what happens:** On `logistic` selectivity with `prior_mapped_only = FALSE` (the default), `unused_3`..`unused_6` enter `lp_prior` (CONFIG-SPEC.md:1363). If a fit has a non-zero fixed value on `unused_5` (e.g. `-8` from a sentinel/import), by-position `init_from()` copies `-8` and emits `opal_init_from_fixed`, preserving `lp_prior`, whereas `.opal_init_by_name()` filters out `!(e$kind %in% "unused")`, leaving `0` in `cfg` without a message so the starting `lp_prior` differs by a constant.
- **Suggested fix:** Keep `unused` slots in `.opal_named_values(fit)` (so matching `logistic -> logistic` rows carry their value and emit `init_from_fixed` if changed), and exclude `kind %in% "unused"` only inside `.opal_init_inform_lost()` (so switching `logistic -> double_normal` stays silent).

### N3. `cfg$parameters$estimate` vs effective estimation in `.opal_init_inform_kept()`
- **Where:** init-from-names.R:29
- **Status:** Plausible (by inspection of `.opal_init_rows()` vs `.opal_engine_parameter_rows()`)
- **Failing input & what happens:** `.opal_init_rows(cfg)` computes `rows$estimate <- .opal_setup_effective_estimate(cfg, pt)` (which sets `estimate = FALSE` on `length_comp_theta` / `weight_comp_theta` of fleets without used dispersed compositions), but discards `rows$estimate` and checks raw `cfg$parameters$estimate[to$row]` on line 29. If `cfg` disabled a fleet's compositions (`use = FALSE`) while leaving `estimate = TRUE` on its dispersion row, and `fit` comes from a model without that fleet, `init_from()` reports `init_from_no_values` for a parameter that setup holds fixed.
- **Suggested fix:** Keep `effective_estimate = rows$estimate` in `.opal_init_rows(cfg)` and check `to$effective_estimate` on line 29.

---

## Design Questions (Non-blocking, DESIGN.md Section 7)

1. **Intra-step `fraction` in `.opal_data_place()` (objective-terms.R:54-58, DESIGN section 7 "Time: Processes can occur at any fraction of a step"):**
   `.opal_data_place()` keys indices, compositions, and catches only by `(of, year, step_in_year)`, dropping `fraction` (and `fraction_end`). In models with multiple catch pulses or multiple index/snapshot composition observations of one series/fleet at different fractions of the same step (supported by the stage 1b engine: ENGINE-SPEC.md R17, R60), swapping observations or catches between two fractions in one step leaves `(of, year, step_in_year)` identical (`opal_compare()` reports no difference), and `.opal_in_order()` tie-breaks multiple samples in one step by `proportion`, which can flip sample order under whole-fish rounding. Should `fraction` (when known on `v7` fits) be included in `.opal_data_place()`?

2. **`label != engine_name` as the test for configuration-named parameters (opal-compare-engines.R:155, opal-names.R:349, opal-lifecycle.R:677, opal-estimates.R:509, DESIGN section 7 "user-registered forms"):**
   For any parameter without a `0.2.0` engine name (`engine = NA` in `.opal_parameter_spec` such as stage-9 `initial_depletion`, or a parameter declared only in the form registry, `#297`), `.opal_engine_parameter_rows()` sets the engine vector name to `pt$parameter` (engine-inputs.R:394). With one version and one element, `label` equals `engine_name` even though `!is.na(e$parameter)` (and the parameter may have `transform = "log"`), so `e$label != e$engine_name` excludes it from `opal_compare(parameters = TRUE)` and from table-unit bound formatting. Replacing `label != engine_name` with `!is.na(parameter)` avoids that collision.

3. **Multi-partition composition likelihoods and multi-pool `sigma_r` (opal-data-weights.R:133-144, objective-terms.R:169, DESIGN section 7 "Population structure"):**
   - `.opal_weights_table()` groups compositions by `(component, target)` and reads `s$distribution[1L]` / `s$theta[1L]`; once stage 11a enables per-group `likelihood` and dispersion rows (`ENGINE-SPEC` 13.2), sex-specific samples of one fleet with distinct dispersions or distributions would silently take the first row's `theta` and `distribution`.
   - `.opal_other_data()` reads `exp(value[1L])` and `!anyNA(fit$map[[sigma_r]])` for `sigma_r`, assuming a single spawning pool rather than one `sigma_r` per pool (`DESIGN.md` section 7: "Spawning pools can be more than one").

---

## Checked and Found Clean

- **Default `"0.2.0"` engine and stored v6 fits (Intended #1):** `opal_setup()` still defaults to `engine = "0.2.0"`. Verified on bundled `opaka_quickstart_fit.rds` and across all 6 `test-spec-379-*.R` suites that `opal_estimates()`, `opal_data_weights()`, `opal_compare()` (when all fits are `"0.2.0"`), and same-layout/bare-list `init_from()` preserve `0.2.0` outputs, column schemas, and messages (adding only `opal_init_from_fixed` and `label` in bound diagnostics).
- **`opal_estimates()` on `"event_walk"`:** Verified back-transforms and delta-method SE slopes across log parameters, per-step rates (`1 / dt`), ages (`dt`), reference-age `growth_k_multiplier` / `initial_deviation` indexing, shared parameters (`share` labels collapsing to the first row with remaining labels in `shared`), random-effect modes and `sdreport` prediction SEs, bound messages (`opal_estimates_at_bound` omitting `opal_update()` advice on v7 per R6), and `.opal_check_fit_config()` (`opal_config_mismatch` ignoring `phases`, `outputs`, `legacy`, `origin`, and tibble attributes while catching value, row-order, and column-type differences).
- **`opal_data_weights()` on `"event_walk"`:** Verified invariant-6 objective sum guard, per-series and split-catchability (`<index> (<version>)`) `nll` and `sd_log` medians, `input_n` and `effective_n` across `multinomial`, `dirichlet`, and `dirichlet_multinomial`, `theta_at_bound` per fleet, random-effect rejection (`opal_weights_fit`), and agreement with `"0.2.0"` across all 4 bundled models (`opakapaka`, `io_yft`, `opal_baseline`, `wcpo_bet`) under the legacy preset (Intended #4).
- **`opal_compare()` objective classification & penalty tolerance (Intended #2):** Verified that non-comparable fits (`comparable = FALSE`) are excluded from `min(objective[comparable])` when computing `delta`, missing/zero-weight terms are `NA` (not `0`) in `what = "objective"`, penalty rule differences are ignored when both fits' penalties are at most `penalty_tolerance` (`1e-10`) and noted above it, stored fits failing `.opal_check_engine_inputs()` stop with `opal_engine_inputs_changed`, and estimates present in only one fit are named in `opal_compare_estimates` rather than treated as `0`.
- **Parameter list mark and `.opal_former_names` (Intended #5, #6):** Verified `attr(parameters, "engine") = "event_walk"` is attached in `.opal_model_from_inputs()`, preserved by `opal_attach_fit()`, stripped in `.opal_identity_target_v7()` and `.opal_check_engine_inputs()` (so pre-mark stored v7 objects validate and rebuild), and refused by `init_from()` with `opal_legacy_argument`; `.opal_former_names` is empty now and handles `rdev_y -> rdev_est` in `opal_estimates(sdreport = FALSE)`, `.opal_term_data_v7()`, `.opal_random_parameters()`, and `init_from()`.
- **Engine readability (`ENGINE-SPEC` R51):** Core engine walk, curve, and likelihood files are untouched by this branch.
