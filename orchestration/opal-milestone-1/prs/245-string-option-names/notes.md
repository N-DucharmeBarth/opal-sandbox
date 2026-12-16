# #245 string option names: worker notes

Branch `245-string-option-names` (fork), base upstream/dev d121983. Worker session: https://claude.ai/code/session_01DnfY2GSWVX3YeuADmFnfxE

## Audit result (sent as the early design message; orchestrator accepted)
Already done by #240-#244/#243: tables hold names, `setup_integer_code`, the adapter resolves names to engine codes once. Left: the exported functions below. Rulings: prep functions accept names (yes); `get_cpue_like(cpue_switch)` unchanged (an on/off flag, documented "boolean flag", no names exist); docs and vignettes use names where an exported function is called, engine data-list assignments stay (moving to `opal_config()` is #248); keep the `sel_type_f` argument name.

## What changed
* `R/opal-forms.R`: `.opal_option_codes` (code to name lookup; the adapter's `.opal_legacy_sel_forms` / `.opal_legacy_distributions` are derived from it), `.opal_option_names()` (resolve names; integer codes map and warn `opal_fn_integer_code_deprecated`; `warn = FALSE` for the engine's own data list), `.opal_composition_switch()`.
* `sel_length`, `convert_ss3_selex_to_rtmb`, `convert_rtmb_selex_to_ss3` (`type` column now the form name), `get_bias_adj_vector` (logical), `prep_lf_data`/`prep_wf_data` (default `"multinomial"`; `data$lf_switch`/`wf_switch` stay integer; other integers such as 0 pass through unchanged).
* `get_selectivity()` resolves `data$sel_type_f` once and silently, so the objective never reaches the warning path.
* **Found by the suite:** `opal_globals()` (MCMC workers) must list every internal function the model calls; added `.opal_option_names`, `.opal_option_codes`, `.opal_enumerate`, `.opal_warn`, `.opal_condition`.
* Docs/man regenerated; examples (`R/example-opaka.R`), vignettes (`vignettes/io-yft-ss3-comparison.qmd`, `dev/vignettes/*`), `data-raw/io-yft-setup.R` and the tests call the exported functions with names.

## Tests (`tests/testthat/test-string-options.R`)
One test per deprecated entry point (sel_length, both converters, get_bias_adj_vector, prep_lf_data, prep_wf_data): name works, integer warns with class and the string to use, results identical, unknown value errors. A test that `get_selectivity()`, an objective evaluation and the legacy setup of a bundled model emit no warning. A registry test: every non-1a form in `.opal_forms` and every reserved likelihood component reaches its stage message through `opal_setup()`; found no gap.

## Sandbox calls that will warn (no sandbox edits in this PR)
Integer `sel_type` / `sel_type_f`:
* `case-studies/swpo-alb/scripts/06-diagnose-selectivity.r:85` `sel_length(mid, ps[f, ], d2$sel_type_f[f])`
* `case-studies/swpo-alb/scripts/swpo-alb-fit-helpers.r:31` `sel_length(len_mid, full(x), type)`
* `case-studies/npo-swo/scripts/02-convert-fit-npo-swo-opal.r:282` `convert_ss3_selex_to_rtmb(..., 1L, d$len_mid)`
* `shared/ss3-to-opal/ss3-opal-obj.R:581` `opal::convert_ss3_selex_to_rtmb(matrix(p, 1L), 2L, len_mid)`

Integer `lf_switch` in `prep_lf_data()` (each warns once per call):
* epo-bet `02-convert-fit-epo-bet-opal.r:76`; npo-bsh `03-convert-fit-npo-bsh-opal.r:55`; npo-swo `02-convert-fit-npo-swo-opal.r:134`
* io-yft scripts `00` (l.100), `01` (l.121), `03` (l.72), `04` (l.79), `05` (l.219)
* swpo-alb `04` (l.83, 98), `05` (l.58, 129), `07` (l.59), `08` (l.47), `09` (l.65, 82), `swpo-alb-opal-setup.r:62`
* tests `tests/testthat/test-ss3-to-opal-{io-yft,npo-bsh,epo-bet,npo-swo}.r` (the `lf_switch = 1L` argument)

Not affected: reads and writes of the engine data list (`d$lf_switch <- 0L`, `d$sel_type_f`), `opal-export/` and `opal-patches/` snapshots. No script calls `get_bias_adj_vector()` or `prep_wf_data()` with a code. The warnings do not stop any script; the fix is `lf_switch = "multinomial"` (or `"dirichlet_multinomial"` for swpo-alb 07/08 `if (dm) 3L else 1L`) and form names for the four selectivity calls.

## Verification
* Full suite (NOT_CRAN=true, OPAL_SOURCE_ROOT=/home/user/opal, R 4.6.2): 1006 tests, 0 failures, 5 skips, after the `opal_globals()` fix (the first run had 1 failure, `opal_globals covers every package function the model calls`). The #243 fuzz test ran and its known-failure list is empty.
* R CMD check (built without vignettes; tests run inside it): Status OK apart from 2 NOTEs, both unrelated: hidden file `.renvignore`, and `head`/`tail` without `importFrom(utils, ...)` in composition code from earlier PRs.
* Legacy identity: `test-opal-legacy.R` and the four bundled-model identity tests in `test-opal-setup.R` pass; data list and adapter output untouched.
* Mutation checks: with `R/` reverted to d121983 the five deprecation tests (sel_length, converters, bias ramp, prep functions, and the lookup test) fail; with `get_selectivity()` passing the integer to `sel_length()` the engine no-warning test fails. The registry test passes on d121983 too (it guards the existing registry; no gap found).
