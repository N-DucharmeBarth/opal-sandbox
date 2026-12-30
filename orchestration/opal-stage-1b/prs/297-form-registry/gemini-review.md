<!-- Gemini review of #297 (81f25afe), run by the user 2026-12-23; local paths shortened -->

# Independent Code Review: `opal` PR `297-form-registry` (`81f25afe`)

**Branch reviewed:** `fork/297-form-registry` at `81f25afe` (`81f25afe46568c324217f0cf8e6021dabf9d4251`), compared against `origin/dev` at `b2fa93c0` (`b2fa93c020d93e801244ba5dab0a399667ac8aa5`).  
**Verdict:** 2 blocking findings, 6 should-fix findings, 4 nits, and 3 design questions. Existing 0.2.0 / stage-1a configurations, imports, verb calls, engine inputs, objectives, gradients, and fit summaries match `b2fa93c0` bit-for-bit across all valid inputs tested (apart from intended Decision 1), and the statistical specification in `81f25afe` ([ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L854-L903)) is mathematically and numerically sound. The blocking and should-fix findings involve one wrong registry entry (`growth_k_multiplier`) that breaks switching growth forms on bundled `io_yft`, and edge cases where new forms fail before the adapter or bypass setup checks.

---

## Blocking Findings

### B1. `growth_k_multiplier` is registered on all three growth forms instead of `von_bertalanffy` only, breaking `form(cfg, "growth", form = "richards" | "cessation")` on models with $K$ multipliers
* **Location:** [opal-forms.R](R/opal-forms.R#L125-L150), [opal-verbs-form.R](R/opal-verbs-form.R#L418-L431), [opal-setup.R](R/opal-setup.R#L1742-L1746)
* **Status:** **Verified** (reproduced on bundled `io_yft`)
* **Failing input and what happens:**
  ```r
  data("io_yft_data", "io_yft_parameters", "io_yft_map", package = "opal")
  cfg <- opal_from_legacy(io_yft_data, list(first_year = 1, dt = 0.25),
                          io_yft_parameters, io_yft_map)
  cfg <- setting(cfg, "growth_plus_group", "none")
  cfg <- form(cfg, "growth", form = "richards")   # leaves growth_k_multiplier rows behind
  s   <- opal_setup(cfg)                          # succeeds with 0 setup errors!
  obj <- opal_obj(s)
  # Error: `log_k_mult` and `k_mult_ages` are supported only with `growth_model = "vonB"`.
  ```
  Both [get_growth.Rd](man/get_growth.Rd#L45-L50) (and lines 89–97) and `.validate_growth_options()` ([growth.R](R/growth.R#L312-L315)) restrict age-specific $K$ multipliers (`growth_k_multiplier` / `log_k_mult`) to `"vonB"`. Putting `"growth_k_multiplier"` in the shared `growth` vector ([opal-forms.R](R/opal-forms.R#L125-L126)) instead of `von_bertalanffy`'s `own` means `form()` does not drop `growth_k_multiplier` when changing to `"richards"` or `"cessation"`. Worse, `.opal_setup_message_grid_short()` ([opal-setup.R](R/opal-setup.R#L1742-L1746)) swallows the `get_growth()` error inside `tryCatch(..., error = function(e) NA_real_)`, so `opal_setup()` passes cleanly and `opal_obj()` crashes with an unclassed error. (Note: `b2fa93c0` had the same pre-existing list in `.opal_growth_parameters`, and the PR moved it verbatim into `.opal_forms`.)
* **Suggested fix:** Remove `"growth_k_multiplier"` from the shared `growth` vector in [opal-forms.R](R/opal-forms.R#L125-L150) and declare `own = "growth_k_multiplier", optional = c("growth_k_multiplier", "growth_age_offset")` on `von_bertalanffy` only (`optional = "growth_age_offset"` on `richards`, and without `"growth_k_multiplier"` on `cessation`). In `.opal_form_defaults()` ([opal-verbs-form.R](R/opal-verbs-form.R#L429)), guard `if (!(parameter %in% entry$optional)) missing <- c(missing, parameter)` so switching *to* `von_bertalanffy` does not report optional `growth_k_multiplier` as missing when it has no default start.

### B2. A slotted selectivity form without a `"loc"` slot crashes `opal_setup()` before the adapter with `subscript out of bounds`
* **Location:** [opal-selectivity-units.R](R/opal-selectivity-units.R#L290), [test-form-registry.R](tests/testthat/test-form-registry.R#L90)
* **Status:** **Verified**
* **Failing input and what happens:**
  ```r
  # Register a 1-slot form with kind = "width" (or "prob") and no "loc" slot:
  local_form("selectivity_length", "toy_decay", .opal_form_entry(
    "selectivity",
    engine = function(x, par) exp(-x / exp(par[1])),
    slots = .opal_form_slot_table(slot = "decay_width", kind = "width", estimate = TRUE)
  ))
  cfg <- form(setup_legacy_config("opakapaka"), "selectivity_length", "fleet_1", "toy_decay")
  opal_setup(cfg)
  # Error in named[[match("loc", .opal_form_slots(quantity, form)$kind)]]:
  #   subscript out of bounds
  ```
  `.opal_sel_width_findings()` ([opal-selectivity-units.R](R/opal-selectivity-units.R#L290)) unconditionally evaluates `location <- named[[match("loc", .opal_form_slots(quantity, form)$kind)]]` on entry—even when `entry$width_checks` is empty (`character()`) or uses only `"flat"` / `"rising"`. When no slot has `kind == "loc"`, `match()` returns `NA_integer_` and `named[[NA_integer_]]` throws an unclassed `subscriptOutOfBoundsError` during `opal_setup()`'s `"values"` phase (and in `opal_estimates()` via `.opal_estimates_width_guard()`), breaking the PR's guarantee that a slotted selectivity form needs only its entry and functions up to the adapter.
* **Suggested fix:** Move the `location` lookup inside `upper95()` (or compute it only when `"never95" %in% checks` and a `"loc"` slot exists), and add assertions in [test-form-registry.R](tests/testthat/test-form-registry.R#L90) that `all(entry$width_checks %in% c("never95", "flat", "rising"))` and `(!"never95" %in% entry$width_checks) || ("loc" %in% slots$kind)`. (Currently `width_checks = c(spread = "typo")` also passes the registry test and crashes `.opal_sel_width_message()` with `missing value where TRUE/FALSE needed` / empty `switch()`.)

---

## Should-Fix Findings

### S1. Option rows (`entry$options`) and registry-only scalar parameters bypass setup checks on `estimate`/`random`, `index`, and partition `group`
* **Location:** [opal-forms.R](R/opal-forms.R#L228-L230), [opal-forms.R](R/opal-forms.R#L253-L275), [opal-setup.R](R/opal-setup.R#L581-L584), [opal-setup.R](R/opal-setup.R#L632-L649), [opal-setup.R](R/opal-setup.R#L1009-L1013)
* **Status:** **Verified** (all three sub-cases reproduced)
* **Failing inputs and what happens:**
  1. **Estimated/random option rows pass setup:** [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L807-L814) (reservation R6) and [opal-forms.R](R/opal-forms.R#L23-L24) define `options` as fixed inputs (`estimate = FALSE`). However, `.opal_form_parameter()` ([opal-forms.R](R/opal-forms.R#L255)) sets `source = "parameter"` for every registry-only name, including `names(entry$options)`. Calling `parameter_values(cfg, "toy_knot", version = "ll", estimate = TRUE)` (or `random = TRUE`) on `toy_knots` passes `.opal_setup_check_parameter_values()` ([opal-setup.R](R/opal-setup.R#L1009)) without any `setup_parameter_value` error, reaching `phase == "inputs"`.
  2. **Non-counting option rows and `count = NA` registry-only parameters skip `index` / row-count checks:** `.opal_setup_check_row_counts()` ([opal-setup.R](R/opal-setup.R#L581-L632)) checks `single` only from `.opal_parameter_spec$parameter[.opal_parameter_spec$single]` and checks form counts only for `c(entry$parameters, intersect(names(entry$options), entry$count))` when `n > 0`. For a non-counting option (e.g., `options = list(toy_knot = c(30, 60, 90), toy_grad_low = 0)`) or a scalar `own` parameter on a `count = NA` form (e.g., `toy_offset` on growth), rows with `index = 99L`, `index = -5L`, or duplicate indices pass `"counts"` and `"values"` unchecked.
  3. **`.opal_form_count()` sums option rows across all `group`s while `.opal_setup_check_row_counts()` counts `group == "all"` only:** `.opal_form_count()` ([opal-forms.R](R/opal-forms.R#L229)) computes `sum(p$quantity == quantity & p$version %in% version & p$parameter == count)` without `& p$group == .opal_default_group`. Appending `group = "female"` copies of `toy_knot` (3 rows) makes `.opal_form_count()` return `6L`, so `"counts"` fails with `Parameter 'toy_value' ... has 3 rows but needs one per slot of form "toy_knots" (6)` instead of reaching `"engine"` (`stage_sex`).
* **Suggested fix:**
  1. In `.opal_form_parameter()`, set `source = if (only_in_options) "data" else "parameter"` (or mark `option = TRUE` and reject `estimate = TRUE` / `random = TRUE` in `.opal_setup_check_parameter_values()` with a message that option rows are fixed inputs of the form).
  2. Filter `& p$group == .opal_default_group` in `.opal_form_count()` ([opal-forms.R](R/opal-forms.R#L229)).
  3. Check `index` (`1..k` or `1L`) for non-counting option rows when present, and treat registry-only parameters of `count = NA` forms as single-element (`1L`) unless otherwise declared.

### S2. `.opal_form_parameter()` locks onto the first matching entry in `.opal_forms`, misclassifying parameters shared between a later-stage form and a `"1a"` form as `reserved = TRUE`
* **Location:** [opal-forms.R](R/opal-forms.R#L262-L275), [config-parameters.R](R/config-parameters.R#L113-L115), [opal-setup-stage.R](R/opal-setup-stage.R#L182-L187)
* **Status:** **Verified**
* **Failing input and what happens:**
  ```r
  # Register a "1a" form after cubic_spline (stage = "5") that reuses selectivity_spline_knot:
  local_form("selectivity_length", "linear_spline", .opal_form_entry(
    "selectivity_spline_value", count = "selectivity_spline_knot",
    options = list(selectivity_spline_knot = c(30, 60, 90)),
    estimate = "selectivity_spline_value", stage = "1a",
    engine = function(x, par, options) stats::approx(options$selectivity_spline_knot, par, x, rule = 2)$y
  ))
  form(small_config(), "selectivity_length", "ll", "linear_spline")
  # Error: Unknown parameter 'selectivity_spline_knot'.
  ```
  Because `cubic_spline` (`stage = "5"`) precedes `linear_spline` (`stage = "1a"`) in `.opal_forms`, `if (is.null(found)) found <- entry` ([opal-forms.R](R/opal-forms.R#L269)) keeps `cubic_spline` and returns `reserved = TRUE`. `.opal_parameter_spec_row()` ([config-parameters.R](R/config-parameters.R#L114)) then returns `NULL`, crashing `form()` with `Unknown parameter`, and `.opal_stage_check_forms()` ([opal-setup-stage.R](R/opal-setup-stage.R#L183-L186)) rejects the parameter as reserved even when used by an active `"1a"` form.
* **Suggested fix:** In `.opal_form_parameter()`, prefer an entry with `stage == "1a"` when any matching entry has `stage == "1a"` (e.g., `if (is.null(found) || (found$stage != "1a" && entry$stage == "1a")) found <- entry`), and assert in [test-form-registry.R](tests/testthat/test-form-registry.R#L67-L96) that entries sharing a registry-only parameter agree on `transform`.

### S3. `.opal_selectivity_start()` clamps data-derived starts to hardcoded `[-6.9, 6.9]` instead of `[slots$lower, slots$upper]`, producing out-of-bounds `init` values for forms with narrower bounds
* **Location:** [config-defaults.R](R/config-defaults.R#L357)
* **Status:** **Verified**
* **Failing input and what happens:**
  ```r
  local_form("selectivity_length", "toy_narrow", .opal_form_entry(
    "selectivity",
    engine = function(x, par) stats::plogis((x - par[1]) / exp(par[2])),
    slots = .opal_form_slot_table(
      slot = c("mid", "spread"), kind = c("loc", "width"),
      init = c(0, 0), estimate = c(TRUE, TRUE),
      lower = c(-2, -0.5), upper = c(2, 0.5)),
    start = function(g) c(-3, -1)
  ))
  cfg <- form(small_config(), "selectivity_length", "ll", "toy_narrow")
  opal_setup(cfg)
  # Error (opal_setup_parameter_value):
  # Parameter 'selectivity' (slot 'spread' of version 'll'): init 11.1475 is outside its bounds [18.3636, 49.9176].
  ```
  Line 357 clamps `init[slots$estimate]` to `[-6.9, 6.9]` (assuming `[-7, 7]` bounds) instead of using `slots$lower` and `slots$upper`. Forms with tighter bounds get data-derived starts outside `[lower, upper]` that immediately fail `opal_setup()`, while forms with wider bounds (e.g. `[-12, 12]`) have starts silently truncated at `6.9`.
* **Suggested fix:** Clamp estimated slots inside `[slots$lower + margin, slots$upper - margin]` with `margin <- pmin(0.1, (slots$upper - slots$lower) / 20)` (which evaluates to the exact same `[-6.9, 6.9]` for all `[-7, 7]` slots on 0.2.0 forms, while respecting narrower or wider bounds).

### S4. `.opal_setup_check_row_counts()` ignores `entry$optional` on forms with `count` (`n > 0`)
* **Location:** [opal-setup.R](R/opal-setup.R#L632-L649)
* **Status:** **Verified**
* **Failing input and what happens:**
  ```r
  local_form("selectivity_length", "toy_opt_par", .opal_form_entry(
    parameters = c("toy_value", "toy_weight"), optional = "toy_weight",
    count = "toy_knot", options = list(toy_knot = c(30, 60, 90)),
    estimate = "toy_value",
    engine = function(x, par, options) rep(0.5, length(x))
  ))
  cfg <- form(small_config(), "selectivity_length", "ll", "toy_opt_par")
  cfg$parameters <- cfg$parameters[cfg$parameters$parameter != "toy_weight", ]
  opal_setup(cfg)
  # Error (opal_setup_parameter_value):
  # Parameter 'toy_weight' (version 'll', form "toy_opt_par") has no rows; form "toy_opt_par" needs 3 (form() writes them).
  ```
  Unlike `.opal_form_required()` ([opal-forms.R](R/opal-forms.R#L233-L236)), `.opal_setup_check_row_counts()` loops over all `entry$parameters` and treats 0 rows as an error even when `parameter %in% entry$optional`.
* **Suggested fix:** At [opal-setup.R](R/opal-setup.R#L641), skip missing optional parameters (`if (!length(rows) && parameter %in% entry$optional) next`), while still checking `check(rows, n, ...)` when rows *are* supplied.

### S5. `.opal_adapter_data()` crashes with unclassed `subscript out of bounds` on a `"1a"` growth form without a 0.2.0 `code`
* **Location:** [opal-legacy.R](R/opal-legacy.R#L1531-L1536), [test-form-registry.R](tests/testthat/test-form-registry.R#L840-L870)
* **Status:** **Verified**
* **Failing input and what happens:**
  ```r
  # Using the toy_growth setup from test-form-registry.R:842-858 and calling opal_setup(cfg):
  local_form("growth", "toy_growth", .opal_form_entry(
    parameters = c("growth_L1", "growth_L2", "growth_k", "growth_ref_age_1", "growth_ref_age_2"),
    own = "toy_offset", transform = c(toy_offset = "none")
  ))
  cfg <- form(small_config(), "growth", form = "toy_growth")
  r <- .opal_parameter_rows("growth", "toy_offset", 0, 1, version = "base", estimate = FALSE, origin = "user")
  cfg$parameters <- rbind(cfg$parameters, r)
  opal_setup(cfg)
  # Error in .opal_legacy_growth_codes[[form]]: subscript out of bounds
  ```
  For selectivity ([opal-legacy.R](R/opal-legacy.R#L1123-L1126)), the adapter checks `if (!(sel_form[f] %in% .opal_legacy_sel_forms))` and stops with classed `opal_setup_option`. For growth ([opal-legacy.R](R/opal-legacy.R#L1534)), `.opal_legacy_growth_codes[[form]]` is indexed directly without checking whether `form` has a 0.2.0 code, throwing an unclassed `subscriptOutOfBoundsError`. The `toy_growth` test in [test-form-registry.R](tests/testthat/test-form-registry.R#L859-L867) only called `opal_setup()` on broken copies `m`, never `expect_reaches_adapter(cfg, "toy_growth")` on valid `cfg`.
* **Suggested fix:** Check `codes <- .opal_form_codes("growth"); if (!(form %in% names(codes))) .opal_abort("setup_option", sprintf("Growth form '%s' is not available on this engine.", form))` before indexing `codes[[form]]`, and add `expect_reaches_adapter(cfg, "toy_growth")` to [test-form-registry.R](tests/testthat/test-form-registry.R#L859).

### S6. Load-time objects `.opal_option_codes`, `.opal_legacy_sel_forms`, and `.opal_legacy_growth_codes` violate the call-time accessor contract and create an undeclared file-collation dependency
* **Location:** [opal-forms.R](R/opal-forms.R#L7-L8), [opal-forms.R](R/opal-forms.R#L324-L327), [opal-legacy.R](R/opal-legacy.R#L39-L42), [DESCRIPTION](DESCRIPTION)
* **Status:** **Verified**
* **Failing input and what happens:**
  ```r
  e <- new.env(parent = baseenv())
  sys.source("R/opal-legacy.R", envir = e)
  # Error in eval(ei, envir): object '.opal_option_codes' not found
  ```
  1. [DESCRIPTION](DESCRIPTION) has no `Collate:` field; `R/opal-legacy.R` loads only because `"opal-forms.R"` happens to sort before `"opal-legacy.R"` alphabetically. Any future file in `R/` sorting before `"opal-forms.R"` (e.g., `R/adapter-*.R`) that touches `.opal_option_codes` at top level will fail to install.
  2. [opal-forms.R](R/opal-forms.R#L7-L8) states that fit outputs and the adapter read `.opal_forms` *"through the accessors below, when they are called"*, yet `.opal_option_codes$sel_type_f`, `.opal_legacy_sel_forms`, and `.opal_legacy_growth_codes` snapshot `.opal_form_codes()` at load time (requiring [test-form-registry.R](tests/testthat/test-form-registry.R#L230-L231) to exempt all three in `allowed`), so `local_form(..., code = 4L)` is invisible to `.opal_option_names()` and the adapter.
* **Suggested fix:** Turn `.opal_option_codes` into a small helper `.opal_option_codes(option)` (calling `names(.opal_form_codes("selectivity_length"))` on demand for `"sel_type_f"`) and call `.opal_form_codes("growth")` / `names(.opal_form_codes("selectivity_length"))` inside the functions of `R/opal-legacy.R` instead of top-level assignments (removing all three from `allowed` in [test-form-registry.R](tests/testthat/test-form-registry.R#L230-L231)).

---

## Nits

### N1. Slotted selectivity forms implicitly require `parameters = "selectivity"`, undocumented in the header and unchecked by tests
* **Location:** [opal-forms.R](R/opal-forms.R#L16-L22), [config-defaults.R](R/config-defaults.R#L304), [test-form-registry.R](tests/testthat/test-form-registry.R#L76-L91)
* **Status:** **Verified**
* **Failing input and what happens:** Registering a slotted selectivity form with `parameters = "toy_sel_par"` causes `form()` (`.opal_selectivity_rows()`, [config-defaults.R](R/config-defaults.R#L304)) to write rows named `"selectivity"`, after which `opal_setup()` fails in `"counts"` with `Parameter 'toy_sel_par' (version 'll', form "toy_bad_par") has no rows; form "toy_bad_par" needs 2 (form() writes them)`.
* **Suggested fix:** Document in [opal-forms.R](R/opal-forms.R#L19) that slotted selectivity forms use `parameters = "selectivity"`, and assert `expect_identical(entry$parameters, "selectivity")` when `!is.null(entry$slots)` in [test-form-registry.R](tests/testthat/test-form-registry.R#L86).

### N2. `.opal_config_selectivity()` filters `v$form != "none"` instead of checking `!is.null(.opal_form_slots(...))`
* **Location:** [config-defaults.R](R/config-defaults.R#L243), [config-defaults.R](R/config-defaults.R#L296)
* **Status:** **Verified**
* **Failing input and what happens:** Calling `opal:::`.opal_config_selectivity`(cfg)` when a selectivity version has a non-slotted form (`"fixed"` or `"toy_knots"`) and no parameter rows passes `slots = NULL` into `.opal_selectivity_rows()` and crashes with `Error in exp(p): non-numeric argument to mathematical function`.
* **Suggested fix:** Filter `sel` in `.opal_config_selectivity()` with `!vapply(seq_len(nrow(v)), function(k) is.null(.opal_form_slots(v$quantity[k], v$form[k])), logical(1))`.

### N3. Same-form reset in `form()` on an option-counted selectivity form with no default knots emits contradictory messages and deletes existing rows
* **Location:** [opal-verbs-form.R](R/opal-verbs-form.R#L315-L330)
* **Status:** **Verified**
* **Failing input and what happens:** Register `toy_knots(knots = numeric())`, switch a fleet to `"toy_knots"`, populate user `toy_knot` and `toy_value` rows, then call `form(cfg, "selectivity_length", "ll", "toy_knots")` again. `form()` first announces `verb_form_reset` (*"its parameter rows are reset to the form's defaults"*), then announces `verb_form_values` (*"set 'toy_knot' in `cfg$parameters`"*), and deletes all existing rows (whereas growth at lines 421–448 keeps rows that have no default and reports them as kept).
* **Suggested fix:** Emit `verb_form_reset` for non-slotted selectivity forms only after checking whether `.opal_form_element_rows()` produced default rows (or keep user rows when `entry$options` has `numeric()` defaults, matching growth).

### N4. `opal_from_legacy()` with length-0 `growth_model` (`character(0)`, `numeric(0)`, `logical(0)`) formats an empty `got .` message
* **Location:** [opal-legacy.R](R/opal-legacy.R#L440-L445)
* **Status:** **Verified**
* **Failing input and what happens:**
  ```r
  inp <- opaka_quickstart_inputs()
  inp$data$growth_model <- character(0)
  opal_from_legacy(inp$data, list(first_year = 1949, dt = 1), inp$parameters, inp$map)
  # Error (opal_legacy_argument):
  # opal_from_legacy(): `growth_model` must be "vonB", "richards" or "cessation"; got .
  ```
* **Suggested fix:** Require `length(growth_model) > 0L` in `plain`: `plain <- length(growth_model) > 0L && (is.character(growth_model) || is.numeric(growth_model) || is.logical(growth_model))` (compare `.opal_option_names()` at [opal-forms.R](R/opal-forms.R#L347)).

---

## Readability & Header Documentation (Review Area 7)

[opal-forms.R](R/opal-forms.R#L1-L62) is concise and readable for a stock assessment scientist adding a selectivity form, and separating `logistic`, `double_normal`, and `double_richards` hooks into named functions makes `.opal_forms` easy to scan. However, the header comment leaves out four concrete contracts that currently require reading `R/config-defaults.R` and `R/opal-selectivity-units.R`:
1. **Allowed `kind` values in `.opal_form_slot_table()`:** list `"loc"`, `"width"`, `"dnwidth"`, `"shape"`, `"prob"`, `"unused"` and their engine-to-natural transformations (currently only cross-referenced to `.opal_sel_kinds` and `CONFIG-SPEC 5.12a`).
2. **Allowed `width_checks` values:** list `"never95"`, `"flat"`, `"rising"`, and note that `"never95"` adds the width to the form's `"loc"` slot.
3. **Callback signatures:** state the fields of `g` in `start(g)` (`list(x, mu, sd, step, left, peak, right, slots)`) and the signature of `issue(id, text)` in `check(version, value, grid, issue)`.
4. **Slotted parameter name:** note that slotted selectivity forms use `parameters = "selectivity"`.

---

## Design Questions

1. **Multiple `"loc"` slots and `"never95"` (`R/opal-selectivity-units.R:290`):** When a form has more than one `"loc"` slot (such as `toy_eight` in [test-form-registry.R](tests/testthat/test-form-registry.R#L700) with `"left"` and `"right"`) and declares `"never95"` in `width_checks`, `match("loc", ...)` silently anchors `upper95()` to the *first* `"loc"` slot. Should `"never95"` specify or pair with its reference location slot if multi-location forms use it in later stages?
2. **Reserved spline entries' `estimate` field (`R/opal-forms.R:72-78`):** `spline()` currently leaves `estimate = character()` (so `selectivity_spline_value` defaults to `estimate = FALSE`), whereas [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L807-L811) (section 5.9) specifies `selectivity_spline_value` as estimated (with one reference node fixed in #305). Should `estimate = "selectivity_spline_value"` be recorded on `spline()` now so `.opal_forms` already reflects section 5.9, or left to #305 alongside the reference-node rule?
3. **Unreachable catchability stage branch in `.opal_adapter_context()` (`R/opal-legacy.R:1137-1140`):** `.opal_adapter_context()` still hardcodes `if (form_of("catchability", v) != "estimated") .opal_abort("stage_catchability_form", ...)` even though `.opal_stage_check_forms()` now handles non-`"1a"` catchability forms before `"inputs"`. Should this branch mirror selectivity (`!(form %in% ...)` -> `setup_option`) so a future `"1a"` catchability form without a 0.2.0 representation gets `opal_setup_option` rather than a hardcoded stage-8 message?

---

## What Was Checked and Found Clean

* **Before-vs-after equivalence (`b2fa93c0` vs `81f25afe`):** Loaded each worktree in its own R 4.6.2 process via `pkgload::load_all()` and compared 33 scenarios with `all.equal(..., tolerance = 0)`:
  * Bundled `opakapaka` (`dt = 1`) and `io_yft` (`dt = 0.25`, quarterly, `double_normal` + `logistic`, $K$ multipliers): `opal_from_legacy()` tables, `summary()`, `opal_setup()` engine inputs/messages/`sel_versions`, RTMB `fn(par)` and `gr(par)`, `opal_fit()`, and `opal_estimates()` (both recorded-fit and `cfg =` paths) are **bit-for-bit identical**.
  * Unusual configurations: `dt = 0.25`, multiple fleets sharing selectivity via `by_mirror()`, time blocks (`by_blocks()`) + seasonal catchability (`by_seasons()`), `selectivity_age` (`logistic` and `double_normal`), `growth` switching (`richards` <-> `cessation`) and `growth_variability` (`cv` <-> `sd`), configurations with no length grid (`logistic`, `double_normal`, `fixed`), missing slot rows (`index == 3` dropped), extra slot rows (`index == 7`), missing `growth_richards_b`, unequal length grid with `double_normal` (`equal_grid = TRUE`), and all selectivity diagnostic messages (`never95`, `flat`, `rising`, outside-grid, plateau, edge singularity) — **all 29 non-`bad_gm` scenarios are identical**.
  * Invalid `growth_model` (`1`, `"unknown"`, `NA`, `factor("cessation")`): verified Decision 1 — all four now raise `opal_legacy_argument` cleanly instead of silently indexing by position or throwing `subscript out of bounds`.
* **Registry entries vs specifications and help pages (Review Area 4):** Cross-checked every quantity, target, form, parameter, `own`, `optional`, `estimate`, slot name, age label, `kind`, `init`, `lower`, `upper`, `equal_grid`, `reserved`, `stage`, and source citation in [opal-forms.R](R/opal-forms.R#L64-L187) against [CONFIG-SPEC.md](dev/CONFIG-SPEC.md) sections 5.9, 5.12, 5.12a, 7.2, 9.4, and 9.5, and against [get_growth.Rd](man/get_growth.Rd), [sel_double_normal.Rd](man/sel_double_normal.Rd), [sel_double_richards.Rd](man/sel_double_richards.Rd), and [form.Rd](man/form.Rd). Apart from `growth_k_multiplier` (B1), every entry, bound (including `double_normal` `start`/`end` fixed at `-9` with `lower = -10`), transform, stage, and citation (Methot & Wetzel 2013, Maunder 2025, Richards 1959, Schnute 1981, Maunder et al. 2018, SS3 pattern 27, MULTIFAN-CL fish flags 3/16/75) matches.
* **Statistics of `81f25afe` ([ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L854-L903), R35 & R36):** Verified both analytically and numerically in RTMB:
  * When a single random deviation $z$ is shared across $m$ steps under the legacy preset's step-wise penalty, the negative log-density is
    $$-m \log \phi(z; 0, \sigma_r) = -\log \phi\!\left(z;\, 0,\, \frac{\sigma_r}{\sqrt{m}}\right) + \frac{m - 1}{2}\log(2\pi) + (m - 1)\log \sigma_r + \frac{1}{2}\log m.$$
    The remainder depends on $(\sigma_r, m)$ alone (independent of $z$), preserving the exact 0.2.0 joint and Laplace-marginal objective and gradient with respect to $\log \sigma_r$ (verified in `RTMB::MakeADFun(..., random = "z")` for $m = 4$: $|\Delta \text{fn}| = 0$, $|\Delta \text{gr}| = 0$), while evaluating a single `dnorm(z, 0, sigma_r / sqrt(m), log = TRUE)` so `simulate()` draws $z \sim \mathcal{N}(0, \sigma_r^2 / m)$ without hitting RTMB's duplicate-density error or drawing with SD $\sigma_r$.
  * Because $\text{Var}(z) = \sigma_r^2 / m$, lognormal bias correction requires $b = 1/m$: $\mathbb{E}[\exp(z - \frac{1}{2} b \sigma_r^2)] = \exp(\frac{1}{2}\frac{\sigma_r^2}{m} - \frac{1}{2} b \sigma_r^2) = 1 \iff b = 1/m$ (whereas $b = 1$ under-predicts mean recruitment by $\exp(-\frac{m-1}{2m}\sigma_r^2)$, e.g. $0.8737$ for $m = 4, \sigma_r = 0.6$). Under R36's 0/1 indicator tying matrix $M$, $M^\top M = C = \text{diag}(m_1, \dots, m_K)$, so $\text{diag}(M C^{-1} M^\top)$ equals $1/m_{j(i)}$ on every tied/untied estimated row (and R35/R36 explicitly exempt fixed rows, which have zero rows in $M$).
* **Tests & Windows platform checks (Review Areas 5 & 6):**
  * Ran the 5-file PR test suite with `NOT_CRAN=true` under both the restored locked `renv` library (`[ FAIL 0 | WARN 0 | SKIP 1 | PASS 2158 ]` in 321.7 s) and the newer user library (`RTMB 3.0` / `TMB 1.9.27`, `[ FAIL 0 | WARN 0 | SKIP 1 | PASS 2158 ]` in 512.2 s).
  * Verified `identical(opal:::.opal_forms, before_forms)` is `TRUE` after running all 35 `test_that()` blocks in `test-form-registry.R` — no toy form leaks out of `local_form()`.
  * Verified Windows line endings (`git ls-files --eol` shows `w/lf` across `R/`, `tests/`, `dev/`, and `spec338_read()` uses `readLines()`, which is CRLF-safe on Windows) and Windows UTF-8 locale (`English_United States.utf8`).
  * Ran `rcmdcheck::rcmdcheck(..., args = c("--no-manual", "--no-build-vignettes", "--no-tests"))` (`_R_CHECK_FORCE_SUGGESTS_=false`): **0 errors**, and zero warnings or notes in any file modified by this PR.

---

## What Was Not Run

* The full repository-wide test suite outside the 5 PR test files (`form-registry`, `length-grid`, `string-options`, `selectivity-units`, `opal-legacy`).
* Extended heavy optimization tests gated behind `OPAL_EXTENDED_TESTS=true` (1 skipped test at `test-opal-legacy.R:985`).
* Quarto vignette rendering and PDF manual generation (`--no-build-vignettes`, `--no-manual` in `R CMD check`, as `quarto` and LaTeX were not required for this code check).

---

## System and R Environment

* **Operating system:** Windows 11 (`x86_64-w64-mingw32/x64`, PowerShell `pwsh`, locale `English_United States.utf8`) — **first run of this branch on Windows**.
* **R version:** `R version 4.6.2 (2026-10-29)` (`%LOCALAPPDATA%\Local\Programs\R\R-4.6.2\bin\Rscript.exe`).
* **Package libraries tested:**
  1. Restored `renv.lock` library via `.github/scripts/setup-r-env.R`: `renv 1.3.1`, `TMB 1.9.25`, `RTMB 2.0`, `Matrix 1.7.6`.
  2. Host user library (`--no-init-file`): `TMB 1.9.27`, `RTMB 3.0`, `testthat 3.3.2`.
