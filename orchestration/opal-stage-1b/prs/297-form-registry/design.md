# Design: one form registry (#297)

Base: `upstream/dev` 3c0a5322; line numbers are that commit's. No code is written yet. "Tried" marks what I ran in a temporary folder.

## 1. The registry

`.opal_forms` (`R/opal-forms.R`) stays plain data and becomes one list per quantity: `list(target = , forms = list(<form> = <entry>, ...))`. `target` is `"fleet"`, `"index"`, `"pool"` or `NA_character_`. An entry is made by `.opal_form_entry()`; every argument has a default.

| Field | Type (default) | Meaning |
|---|---|---|
| `parameters` | chr (`character()`) | every parameter that is not an option |
| `own` | chr (`character()`) | those only this form uses; `form()` removes them when the form changes. `.opal_form_entry()` appends them to `parameters` |
| `optional` | chr (`character()`) | those a version may leave out |
| `slots` | data frame (`NULL`) | named slots, one row each, from `.opal_form_slot_table(slot, kind, age = slot, init = 0, estimate = FALSE, lower = -7, upper = 7)`; `init`, `lower`, `upper` are on the engine scale |
| `count` | `NA`, whole number or chr (`NA`) | elements per version when there is no `slots`: a number; `"age"`; `"length"`; or the name of the option whose number of rows sets the count. `NA`: not set by the form |
| `options` | named list (`list()`) | option parameter -> its default rows, a numeric vector; `numeric()` = no default |
| `init` | number (`0`) | start of each element when there is no `slots` |
| `estimate` | chr (`character()`) | parameters estimated by default when there is no `slots` |
| `transform` | named chr (`character()`) | transform of a parameter or option that `.opal_parameter_spec` does not hold; `"none"` if not named |
| `start`, `check`, `derived`, `engine` | function, or the name of an opal function (`NULL`) | section 2 |
| `width_checks` | named chr (`character()`) | slot -> `"never95"`, `"flat"` or `"rising"`, in message order |
| `code` | integer or chr (`NULL`) | the 0.2.0 code; read by the adapter only, removed with it (#309) |
| `reserved` | logical (`FALSE`) | valid table content that `form()` does not offer |
| `stage`, `title`, `id` | chr (`"1a"`, `NA`, `"stage_versions"`) | as today |

Functions are stored by name, so reading the registry needs no RTMB (invariant 3).

| Kind of form | Example entry |
|---|---|
| named slots | `logistic`: `parameters = "selectivity"`, `slots` of 6 rows (`l50`, `l95_minus_l50`, `unused_3`..`unused_6`), `start = ".opal_start_logistic"`, `engine = "sel_logistic"`, `code = 1L`. Unused slots stay while the 0.2.0 prior counts them |
| one value per class | `fixed`: `parameters = "selectivity_at_age"`, `count = "age"`, `init = 1`, `stage = "5"` |
| count set by options | `cubic_spline`: `parameters = "selectivity_spline_value"`, `count = "selectivity_spline_knot"`, `options = list(selectivity_spline_knot = numeric(), ...)`, `reserved = TRUE`, `stage = "5"` |
| named parameters | `cessation`: `own = c("growth_L0", "growth_rmax", "growth_k_cessation", "growth_t50")`, `estimate` = the same four, `engine = ".growth_cessation"`, `code = "cessation"` |
| one number | `estimated`: `parameters = "catchability"`, `count = 1L`, `init = 1`, `estimate = "catchability"` |
| vector, or no rows | `vector`: `parameters = "maturity"`; `none`: all defaults |

Credit, in a comment on each entry: the form's source (Maunder 2025 for double Richards; Methot and Wetzel 2013, SS3 pattern 24, for double normal; Maunder et al. 2018 for cessation; Richards 1959, Schnute 1981 and SS3 for Richards); opal 0.2.0 for starts and bounds.

## 2. Accessors (internal, all in `R/opal-forms.R`)

They read `.opal_forms` when called. None has an error of its own: an unknown quantity or form gives `NULL`.

| Signature | Returns |
|---|---|
| `.opal_form(quantity, form)` | the entry, or `NULL` |
| `.opal_form_quantities(reserved = TRUE)` | chr, registry order; `FALSE` drops quantities whose forms are all reserved |
| `.opal_form_names(quantity, reserved = TRUE)` | chr, registry order, or `NULL`; `FALSE` gives what `form()` offers |
| `.opal_form_target(quantity)` | `"fleet"`, `"index"`, `"pool"` or `NA_character_`; `NULL` if unknown |
| `.opal_form_slots(quantity, form)` | the slot data frame (`slot`, `kind`, `age`, `init`, `estimate`, `lower`, `upper`), or `NULL` |
| `.opal_form_count(cfg, quantity, version)` | integer: rows of `slots`; the number; `n_age` or `length_bin_count`; or the version's rows of the counting option (`0L` if none). `NULL` when the form sets no count or the setting is missing |
| `.opal_form_required(quantity, form)` | `setdiff(parameters, optional)`, plus the counting option |
| `.opal_form_parameter(parameter)` | for a parameter or option found only in the form registry: `list(parameter, quantity, engine = NA, source = "parameter", transform, scale = "none", engine_lower = -Inf, engine_upper = Inf, reserved, id, stage, title)`, where `reserved` is `stage != "1a"`; else `NULL` |
| `.opal_form_codes(quantity)` | codes named by form, in code order |
| `.opal_form_function(quantity, form, field)` | the function, or `NULL` when the field is empty; `field` is `"start"`, `"check"`, `"derived"` or `"engine"` |

Functions a form may give:

* `start(g)`: engine slot values from `g = list(x, mu, sd, step, left, peak, right, slots)`. Without it, `slots$init`.
* `check(version, value, grid, quantity, issue)`: setup's checks of that form; `FALSE` skips the width checks. Without it, none.
* `derived(value, grid, quantity)`: the string `summary()` shows (`"L95 82 cm"`). Without it, `""`.
* `engine`: for #298 and #299. Selectivity: `f(x, par)`, with `par` the version's engine values, of any length. Growth: today's `.growth_vb()`, `.growth_richards()`, `.growth_cessation()`. `NULL` elsewhere until #299 writes a function.

`form()` on a form whose options set the count writes the option rows (fixed, `index` 1..n), then n value rows at `init`. With no default options it writes nothing and sends today's `verb_form_values` message naming the option. Setup counts value rows and option rows against n with today's "slots of form" messages.

## 3. Duplicates found, and what replaces them

| Where | Replaced by |
|---|---|
| `opal-structure.R:24` `.opal_quantities`; `:47` `.opal_structure_quantities()` | `.opal_form_names()`, `.opal_form_target()` |
| `opal-forms.R:113` `.opal_selectivity_slots`; `:132` `.opal_form_targets` | `slots`; `target` |
| `opal-forms.R:142` `.opal_reserved_quantities`; `config-parameters.R:91` `.opal_versioned_quantities` | `.opal_form_quantities()` (tried: same names, same order) |
| `opal-forms.R:149` `.opal_reserved_parameters`: spline, `recruitment_share`, `ageing_error_*`, `retention*` and `discard_mortality` rows | `.opal_form_parameter()`; the four that belong to no form stay |
| `opal-forms.R:212` `sel_type_f`; `opal-legacy.R:37-38` form maps | built from `code` (same vectors) |
| `opal-verbs-form.R:22` `.opal_selectivity_forms`; `:32` `.opal_form_parameters`; `:441` estimated cessation names | `slots`; `own`; `estimate` |
| `opal-verbs-form.R:342-371` tests on `"none"`, `"fixed"`, `"analytic"` | no parameters; `count` |
| `opal-verbs-form.R:502`, `config-defaults.R:394-398` parameters a growth curve needs | `.opal_form_required()` |
| `config-defaults.R:304-308` (`6L`, `1:6`), `:367` switch, `:375` `5:6` | `slots`; `start`; slots `start` and `end` by name |
| `opal-selectivity-units.R:306`, `:408-432`, `:491` form branches; `:380`, `:470`, `:475` `6L` | `width_checks`; `check`; `derived`; `nrow(slots)` |
| `opal-estimates.R:219`, `:224`, `:226` `6L` | `nrow(slots)`, reading the first n columns of `par_sel` |
| `opal-setup.R:583` `scalar`; `:609` `vector_q` | a `single` column in `.opal_parameter_spec` (a fact of the parameter); quantities whose offered form is `"vector"` |
| `opal-setup.R:1062` two growth forms | forms that require `growth_k` |
| `opal-legacy.R:1227`, `:1264`, `:1316`, `:1388` `6L` | one constant in that file, `.opal_legacy_sel_slots <- 6L` |

Existing messages that change: **none**. Existing tests that read a removed list move to the accessors (`test-opal-setup.R:556`, `test-string-options.R`, `test-opal-structure.R:854`, `test-selectivity-units.R`, `test-opal-verbs.R:1114`).

## 4. Registering a toy form in a test

Tried on testthat 3.3.2: `local_mocked_bindings()` replaces the data object and restores it when the test ends. Nothing is exported.

```r
local_form <- function(quantity, form, entry, env = parent.frame()) {
  forms <- .opal_forms
  forms[[quantity]]$forms[[form]] <- entry
  testthat::local_mocked_bindings(.opal_forms = forms, .package = "opal", .env = env)
}
local_form("selectivity_length", "toy_two_slot", .opal_form_entry(
  parameters = "selectivity", engine = function(x, par) plogis((x - par[1]) / exp(par[2])),
  slots = .opal_form_slot_table(slot = c("mid", "spread"), kind = c("loc", "width"), estimate = TRUE)))
local_form("selectivity_length", "toy_knots", .opal_form_entry(
  parameters = "toy_value", count = "toy_knot", options = list(toy_knot = c(30, 60, 90)),
  estimate = "toy_value"))
```

Expected, with no other change:

* `form(cfg, "selectivity_length", fleet, "toy_two_slot")` writes 2 rows: grid mean and grid SD, estimated, with the default priors of their kinds under the default preset. `slot = "mid"` works in `parameter_values()` and `priors()`. `.opal_config_selectivity(cfg)$cfg` writes the same `init` and bounds for a version with no rows.
* `"toy_knots"` writes 3 `toy_knot` rows and 3 `toy_value` rows. With a fourth knot row added, setup reports `opal_setup_parameter_value`: "Parameter 'toy_value' (version 'v') has 3 rows but needs one per slot of form "toy_knots" (4); element 4 is missing."
* `opal_setup()` passes every check, then stops in phase `"inputs"` with one problem, class `opal_setup_option`: "Selectivity form 'toy_two_slot' of '<fleet>' is not available on this engine." This is today's adapter message (tried: a hand-made two-slot form gets exactly there on 3c0a5322). With `stage = "5"` setup stops earlier, with the stage message.

## 5. Tests

* **Lists outside the registry.** The test walks the functions and data of the opal namespace, so it also runs under `R CMD check`, where there are no source files. It fails on a `c()`, `list()`, `switch()` or data object holding two or more forms of one quantity (`"none"`, `"fixed"` and `"vector"` do not count: other columns use them), and on a constant 6, or a range ending in 6, used as a count. Tried: it finds the form lists of section 3.
  * Allowed, forms: `.opal_forms`; `.opal_option_codes` (built from it); the 0.2.0 engine's `sel_length`, `get_growth`, `.is_growth_model`, `.is_growth_sd_model`, `.validate_growth_options`, `.validate_growth_values`; and `.opal_growth_curve`, which calls `get_growth()`.
  * Allowed, 6: `.opal_legacy_sel_slots`; `sel_double_normal`, `sel_double_richards`, `double_richards_natural`; the two SS3 converters; the two example-input functions; `.opal_adapter_supported` (a stage number); digits and `max =` arguments.
* **Registry consistency.** Every parameter is known, every named function exists, `slots` columns are complete, and codes are 1, 2, 3 for selectivity.
* **Documentation, tested against the registry.** The help page of `form()` must name every offered form of a quantity with more than one, and every slot whose kind is not `"unused"` (a few words are added there). In a source checkout, the forms in CONFIG-SPEC 7.2 and the names in the 5.12a slot table must equal the registry's; skipped where `dev/` is absent.

## 6. Before and after

`compare/capture.R` (this folder) runs on two installed libraries, 3c0a5322 and the branch, and saves an `.rds` from each; `compare/compare.R` requires `identical()`, with no tolerance. Captured:

* the four bundled models, `io_yft_obs` through the new interface and the test configurations (both presets, `dt` 1 and 0.25, age selectivity): tables, `summary()`, setup messages in order, engine inputs, and the objective and gradient at the start and at a perturbed vector;
* `form()` for every quantity and offered form (set, then reset) and `biology()` for each growth form and variability: tables and messages;
* errors, class and text: unknown forms and slots, integer codes, reserved forms and parameters, missing and extra rows, implausible widths, unequal or missing grid;
* `opal_estimates()` on the stored fits.

The full test suite also runs. The PR text gives `git diff --shortstat` for `R/`; the target is fewer lines.

## 7. Open branches

Compared by hunk, as this branch has no commits yet; `git merge-tree` is run before each push. No overlap expected in `R/` with `359`, `356`, `307` or `296`. `357` edits `opal-legacy.R:1520`, ten lines from mine. `307` adds rows to `_test-times.csv`, as this PR may: a possible small conflict.

## 8. Open questions (default first)

1. **What "accepted by setup" means for a toy form.** All checks pass and only the 0.2.0 adapter refuses it (section 4); running it needs #298 and #299.
2. **`.opal_growth_curve()`'s three-way switch.** Kept as a listed exception until #299, because it calls the 0.2.0 `get_growth()`. Until then a new growth form needs a code change there; a new selectivity form does not.
3. **Documentation tested or generated.** Tested: a generated table adds code and still needs a test for a stale page.
4. **An option row marked `estimate = TRUE`.** Not checked here, as no form that runs has options; the spline issue adds the check and its message.
5. **`single` column in the parameter registry**, replacing `scalar`. Included, though it is a fact of parameters rather than forms.

## 9. Accepted, with these changes (orchestrator, 2026-12-22; this section overrides the ones above)

1. Questions 1 to 5: the defaults are accepted. For question 2, `.opal_growth_curve()` is noted in the code as an exception that #299 removes. For question 4, the check goes into the notes for #305.
2. **`engine` receives the options.** ENGINE-SPEC 3.3 keeps a version's options beside its values, and a spline cannot be evaluated without its knots. A form without `options` is called as `f(x, par)`; a form with `options` as `f(x, par, options)`, with `options` a named list of numeric vectors, one per option parameter, in `index` order. The toy form `toy_knots` gets such a function, and a test calls both toy functions through `.opal_form_function()`. Nothing in the package calls them yet.
3. **Fewer fields.** `check` returning `FALSE` to skip other checks is hard to follow. Drop `width_checks` if one function per form can make both kinds of findings, with shared helpers for the 95% and flat rules; keep it only if the width findings are needed elsewhere without the others, and then say so in a comment. Messages and their order stay. Tests of the specification reach these checks through `opal_setup()` messages only.
4. **The test for the number 6** covers only functions that handle selectivity (they name `selectivity`, `par_sel` or a slot table), so that an unrelated 6 does not fail it. Its failure message names the function and says what to use instead. The whole walk takes under 5 seconds and is skipped under covr if instrumentation disturbs it.
5. `code` stays the adapter's: a comment says that #309 removes it, and nothing outside `R/opal-legacy.R`, `R/opal-forms.R` and the deprecated integer-code arguments reads `.opal_form_codes()`.
6. The reference tests of #307 (PR 371) are run on this branch merged with it, before review.
