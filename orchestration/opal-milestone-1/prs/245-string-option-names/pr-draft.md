# #245 String option names (PR draft)

Branch: `245-string-option-names` (fork), base `upstream/dev` d121983.

## Title
Accept string option names in exported functions; deprecate the integer codes (#245)

## Body
Part of milestone "Configuration contract and stage 1a" (DESIGN.md §6 invariant 9; CONFIG-SPEC §7.1, message `fn_integer_code_deprecated`).

The configuration tables and the adapter already used names and resolved them once (#240-#244, #243). This PR does the exported functions.

* New lookup `.opal_option_codes` (`R/opal-forms.R`), the single code-to-name list. The adapter's `.opal_legacy_sel_forms` and `.opal_legacy_distributions` now come from it. A new form is added there and in `.opal_forms`.
* New resolver `.opal_option_names()`: names are validated, integer codes map to names and warn with class `opal_fn_integer_code_deprecated` (text "{fn}(): integer {arg} codes are deprecated; use ..."), and anything else is an error.
* `sel_length(sel_type)`, `convert_ss3_selex_to_rtmb(sel_type_f)`, `convert_rtmb_selex_to_ss3(sel_type_f)`: names (`"logistic"`, `"double_normal"`, `"double_richards"`). `convert_rtmb_selex_to_ss3()` now returns the form name in `type`.
* `get_bias_adj_vector(do_rec_bias_ramp)`: logical; 0/1 warn.
* `prep_lf_data(lf_switch)`, `prep_wf_data(wf_switch)`: `"multinomial"` (new default, was `1L`), `"dirichlet"`, `"dirichlet_multinomial"`. `data$lf_switch` / `data$wf_switch` keep the integer code. Integers 1-3 warn; other integers (0) pass through unchanged.
* `get_selectivity()` resolves `data$sel_type_f` once, silently, before the loop, so `sel_length()` inside the objective never reaches the warning path. The engine data list, the adapter output and the model contract are unchanged.
* The adapter passes distribution names to the prep functions, so `opal_setup()` never raises the deprecation warning itself (review B1).
* `get_cpue_like(cpue_switch)` is unchanged: it is an on/off flag (documented "boolean flag"), not a code with names.
* Docs, examples and vignettes call the exported functions with names. Engine data-list assignments (`data$lf_switch <- 1L`, `data$sel_type_f`) are left as they are; moving the vignettes onto `opal_config()` is #248.

Tests (`tests/testthat/test-string-options.R`): one per deprecated entry point (names work, integer warns with the class and the named string, result identical), unknown names error, no deprecation warning from `get_selectivity()`, an objective evaluation or the legacy setup of a bundled model, and a registry test that every reserved form and component reaches its stage message through `opal_setup()`.

Performance: no change to the engine or the objective; `get_selectivity()` and `sel_length()` now do string checks at tape time only. The registry test guards existing registry content and also passes on the base.

## NEWS entry (add under the development heading)

### Breaking changes

- `convert_rtmb_selex_to_ss3()` returns the form name (character) in its
  `type` column instead of the integer code.
- `get_bias_adj_vector(do_rec_bias_ramp = 2)` is now an error (it meant "on").
- `prep_lf_data(lf_switch = NULL)` is now an error; `lf_switch` and
  `wf_switch` must be one name, 1-3 (deprecated) or 0; other values were
  silently stored and gave a fit without a composition likelihood.
- `get_selectivity()` and the converters error when the number of selectivity
  forms does not match the number of fisheries (`opal_fn_option_length`).
- Invalid option values raise the classed error `opal_fn_option`.

### Deprecations

- `sel_length(sel_type)`, `convert_ss3_selex_to_rtmb(sel_type_f)` and
  `convert_rtmb_selex_to_ss3(sel_type_f)` take the selectivity form by name
  (`"logistic"`, `"double_normal"`, `"double_richards"`); the integer codes 1,
  2 and 3 are deprecated and warn (class `opal_fn_integer_code_deprecated`).
  `convert_rtmb_selex_to_ss3()` returns the form name in its `type` column.
- `get_bias_adj_vector(do_rec_bias_ramp)` takes `TRUE` or `FALSE`; 0 and 1 are
  deprecated.
- `prep_lf_data(lf_switch)` and `prep_wf_data(wf_switch)` take
  `"multinomial"` (the default), `"dirichlet"` or `"dirichlet_multinomial"`;
  the integer codes 1, 2 and 3 are deprecated. The data list still stores the
  integer code for the engine. The deprecated integers will be removed in a
  later release (#245).
