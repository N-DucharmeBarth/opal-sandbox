# #245 string option names: pre-PR review

Branch `245-string-option-names` (fork) at b13e8d2 (2 commits), base
upstream `dev` d121983. Reviewer session: pre-PR reviewer, 2026-12-16.
Inputs read: the plan's "Contract sweep and fuzz tests" section, the brief, the
issue draft, the worker's `notes.md` and `pr-draft.md`, CONFIG-SPEC §7.1 and
the message table, DESIGN.md §2, 6, 7 and 8.

**Counts:** 1 blocking, 3 should-fix, 8 nits, 3 design questions. Of the 4
blocking and should-fix findings, all 4 came from the contract sweep.

Environment: R 4.6.2 (`shared/setup/install-r-opal.sh`), branch installed
from `/home/user/opal` at b13e8d2.

## Contract sweep

These are the assumptions the changed functions and their callers make. Each
one was probed in R at b13e8d2. **OK** means the result was correct or a
clear error.

| Assumption / input | Result |
| --- | --- |
| `sel_length()` name, integer `1L`, numeric `2.0` | OK: names are silent; codes warn `opal_fn_integer_code_deprecated` with the right name |
| `sel_length()` `2.5`, `NA`, `NA_character_`, `""`, `"Logistic"`, `TRUE`, `0L`, `4L`, `character(0)`, length 2 | OK: error ("Unknown sel_type: ..."), not classed (nit N2) |
| `sel_length()` factor (`factor("logistic")`, `factor(2)`) | Error saying "got logistic": confusing, and 0.2.0 accepted `factor(2)` (nit N1) |
| Converters, mixed vector `c("logistic", 2)` | OK: error naming `'2'` |
| Converters, `length(sel_type_f)` != rows of `ss3_pars` / `par_sel` | **Unclassed base errors**: "subscript out of bounds", "missing value where TRUE/FALSE needed", "arguments imply differing number of rows" (S3) |
| Converters, `character(0)` vs `integer(0)` | `character(0)` gives a 0-row result, `integer(0)` an error (nit N3) |
| `get_bias_adj_vector()` `TRUE`/`FALSE`/`NULL`/`1`/`0`/`1L` | OK |
| `get_bias_adj_vector()` `2`, `NA`, `c(TRUE, TRUE)`, `"1"`, `logical(0)` | Error. `2` turned the ramp on in 0.2.0 (nit N4) |
| Prep functions, names, `1L`-`3`, `0`/`0L` | OK. 0 passes through unchanged and silently |
| Prep functions, `4L`, `-1L`, `99` | **Pass through silently**. With `lf_switch = 4` the objective is finite (9.85) and has no length likelihood (S1) |
| Prep functions, `c(1L, 1L)`, `c(1L, 0L)`, `c(0L, 0L)` | **Accepted** (the first one warns). The objective then fails with "'length = 2' in coercion to 'logical(1)'". Character vectors are rejected (S1) |
| Prep functions, `1.5`, `NA`, `TRUE`, factor, `""`, `"Multinomial"`, `character(0)` | OK: error |
| Prep functions, `NULL` | Error. In 0.2.0 the field was left absent, which meant "off" (nit N4) |
| No warning inside the objective | OK: `get_selectivity()` resolves the names silently. Mutation check: with `sel_length(..., data$sel_type_f[f])` the engine test fails |
| No warning from `opal_setup()` | **Fails** whenever compositions are prepared again (B1) |
| Warnings in loops | Once per call. 2000 `sel_length(..., 1L)` calls give 2000 warnings and run 4x slower (0.20 s against 0.045 s). The sandbox's swpo-alb `seed_curve()` calls it inside `optim()` (nit N7) |
| `opal_globals()` (MCMC workers) | OK: the codetools walk from `opal_model` passes. Every new internal reachable from the objective is listed: `.opal_option_names`, `.opal_option_codes` (data), `.opal_enumerate`, `.opal_warn`, `.opal_condition`. `dQuote` is base R |
| Readers of `convert_rtmb_selex_to_ss3()$type` | None outside its own tests: not the package, vignettes, `dev/`, `data-raw/`, the sandbox's `shared/ss3-to-opal` or the case studies (no sandbox code calls the function) |
| Legacy identity | OK: `test-opal-legacy.R` and the golden Opakapaka test pass, and the adapter output is unchanged |

## Blocking

### B1. `opal_setup()` emits the deprecation warning itself whenever it prepares compositions (verified; from the sweep)

`R/opal-legacy.R:1558` computes
`switch_value <- match(dist[1], .opal_legacy_distributions)`, an integer.
Line 1589 passes it as `lf_switch` / `wf_switch` to `do.call(prep_lf_data, args)`
and `do.call(prep_wf_data, args)` (l. 1601-1603). With this PR an integer 1-3
there raises `opal_fn_integer_code_deprecated`. The warning reaches the user
as an R warning and is also recorded among the setup messages
(`id = fn_integer_code_deprecated`, phase `inputs`). This happens whenever the
compositions are prepared again, that is, for any configuration without a
matching legacy record: a table-built configuration, edited composition or
likelihood rows, or a dropped `cfg$legacy`.

* Reproduced: run `opal_setup()` on `setup_legacy_config("opakapaka")` and on
  `"io_yft"` with `cfg$legacy <- NULL`. Each gives one R warning with the text
  `prep_lf_data(): integer lf_switch codes are deprecated; use "multinomial".`,
  plus the same recorded message. The user is told to change a call they
  never wrote.
* The suite shows it as well: 10 existing tests now emit the warning through
  `opal_setup()`, for example `test-opal-legacy.R:139` ("edited tables are
  recomputed"), `:385`, `:501`, `:594`, `:725`, `:768`,
  `test-opal-setup.R:238`, `:353` and `test-config-biology.R:670`. The worker's
  run reported 0 failures, but the suite has `WARN 42`, and 10 of those
  warnings are this one.
* The new test "the engine never reaches the deprecation path" misses it
  because it uses the legacy configuration with its record intact, and in
  that case `prep_*` does not run (`R/opal-legacy.R:842`).

Fix: pass the name, e.g. `switch_value <- if (length(dist)) dist[1] else 0L`,
keeping `active[[type]] <- length(dist) > 0L`, or resolve with
`warn = FALSE`. Add a test with `cfg$legacy <- NULL` that expects no
`opal_fn_integer_code_deprecated`, both as an R warning and in the setup
messages.

## Should-fix

### S1. The prep functions pass through any whole number, and numeric vectors (verified; from the sweep)

`R/opal-forms.R:205-225` (`passthrough = TRUE`) and `.opal_composition_switch()`
(l. 234-241). The agreed exception is 0 ("off"). Any other whole number
outside 1-3 also goes into `data$lf_switch` / `data$wf_switch` with no warning
and no error.

* With `prep_lf_data(d, lf, lf_switch = 4L)` the objective evaluates (9.85).
  The `lf_switch > 0` branch runs, but none of the `== 1/2/3` cases matches,
  so the fit silently has no composition likelihood.
* The length check applies only to character input. `lf_switch = c(1L, 1L)`
  is accepted (it warns `use c("multinomial", "multinomial")`), stored with
  length 2, and the objective then fails with the base error
  "'length = 2' in coercion to 'logical(1)'". `c(1L, 0L)` and `c(0L, 0L)`
  pass silently.

0.2.0 passed these values through too (pre-existing), but the new resolver
now writes that rule into the code, and its comment claims 0.2.0 "handled"
them.

Fix: in `.opal_composition_switch()`, require length 1 for any type; let only
`0` through (`identical(as.numeric(x), 0)`); anything else is the existing
"must be ..." error.

### S2. Callers that still pass integer codes (verified; from the sweep)

The acceptance criterion says no integer code may remain in any documented
example. These do, and each will warn:

* `inst/scripts/run_model.R:53`: `prep_wf_data(..., wf_switch = 1L)`. This is
  a script shipped with the package, and l. 26 refers to `lf_switch = 1`.
* `vignettes/io-yft-ss3-comparison.qmd:378` and `data-raw/io-yft-setup.R:114`
  have `lf_switch = d_age$lf_switch`. The data list's integer is passed back
  (`io_yft_data$lf_switch` is `int 1`), so both warn. The vignette hides the
  warning with `warning: false`, but readers who copy the chunk get it.
* `tests/testthat/test-composition-schemes-prep.R:224` has `lf_switch = 3L`.
  It warns in the suite and is not an intentional deprecation test.

Fix: use names (`"multinomial"`; for the round trip,
`.opal_option_codes$distribution[d_age$lf_switch]` in `data-raw/`, or the
literal name in the vignette). See also D3.

### S3. Converters do not check the length of `sel_type_f` (verified; pre-existing; from the sweep)

`R/selectivity.R:437-441` and `506-510`. `convert_ss3_selex_to_rtmb()` takes
`n_fishery` from `length(sel_type_f)`, and `convert_rtmb_selex_to_ss3()`
takes it from `nrow(par_sel)`. Neither checks that the other matches:

* `convert_ss3_selex_to_rtmb(ss3_2rows, c("logistic", "double_normal", "logistic"), len)`
  gives "subscript out of bounds".
* `convert_rtmb_selex_to_ss3(par_2rows, "double_normal", len)` gives
  "missing value where TRUE/FALSE needed".
* With 3 forms for 2 rows: "arguments imply differing number of rows".

0.2.0 behaved the same with integers. The new resolver call sits on exactly
these lines, and `get_selectivity()` gained the same check in this PR
(l. 341-343), so it is cheap to add here.

Fix: after resolving, stop with `` `sel_type_f` must have one form per row of
`ss3_pars` `` (or `par_sel`).

## Nits

* **N1. Factors** (`R/opal-forms.R:199-228`). A factor is neither character
  nor numeric, so `factor("logistic")` errors with "got logistic", which reads
  as a valid value. In 0.2.0, `factor(2)` worked through `as.character()`
  and `==`. Convert factors with `as.character()` first, or name the type in
  the error.
* **N2. Error style.** Unknown names raise unclassed `stop()`. That matches
  the sibling exported functions, and CONFIG-SPEC has no id for it, so this
  is not wrong. `sel_length()`'s message doubles its prefix:
  `Unknown sel_type: sel_length(): ...` (kept, presumably, for old `expect_error`
  regexes).
* **N3. Empty input.** `character(0)` returns a 0-row matrix, while
  `integer(0)` now errors with "got ." (it returned 0 rows in 0.2.0).
* **N4. Changes NEWS does not list.** `get_bias_adj_vector(do_rec_bias_ramp = 2)`
  now errors (it meant "on"). `prep_lf_data(lf_switch = NULL)` now errors
  (0.2.0 left the field absent, which meant "off"). `get_selectivity()` now
  errors when `length(sel_type_f) != n_fishery`. The `type` column of
  `convert_rtmb_selex_to_ss3()` changing from integer to character is a
  breaking change, not a deprecation. Put these under a "Breaking changes"
  heading.
* **N5. `R/example-opaka.R`.** The file was converted from CRLF to LF, so the
  diff is 194 lines for a three-line change, and it still has no final
  newline. The exported example builder calls the internal resolver with
  `fn = "opal_example"`, which is not a function. Since the codes come from
  bundled data, the literal names (or `.opal_option_codes$sel_type_f[...]`)
  would be simpler. Keeping CRLF would make the change easy to review.
* **N6. Docs.** The vector `c("logistic", "double_normal", "double_richards")[x]`
  is copied into five docs (`vignettes/io-yft-ss3-comparison.qmd:265`,
  `data-raw/io-yft-setup.R:83` and three `dev/vignettes`) and into
  `helper-synthetic.R`'s `sel_form_names()`. That is a second copy of the
  lookup. The helper could use `.opal_option_codes$sel_type_f[code]`. The
  `@return` sections of `prep_lf_data()` / `prep_wf_data()` (`R/prep-lf.R:143-148`,
  `R/prep-wf.R:84-89`) still say "`lf_switch = 1`". Name them
  `data$lf_switch` to avoid confusion with the argument, which now takes
  names.
* **N7. Warning frequency.** The deprecation warns on every call. User code
  that calls `sel_length()` in a loop or objective (sandbox
  `case-studies/swpo-alb/scripts/swpo-alb-fit-helpers.r:31`, inside `optim()`)
  gets one warning per evaluation. `rlang` is already imported, and
  `rlang::warn(class = ..., .frequency = "regularly", .frequency_id = ...)`
  would keep the class and warn once every 8 hours. Tests would then need
  `rlang_warn_verbosity = "verbose"`. Optional for a one-release deprecation.
* **N8. PR text and spec.** The registry test passes on d121983 too (it
  guards the existing registry, not this change), so say so in the PR body.
  "Performance rationale: none needed (no change to the objective)" is not
  accurate: `get_selectivity()` and `sel_length()` now do string checks,
  although only at tape time. Something like "string checks at tape time
  only" would be accurate. CONFIG-SPEC §7.1 (l. 1422-1425) lists the three
  selectivity functions; add `prep_lf_data(lf_switch)` and
  `prep_wf_data(wf_switch)`.

## Design questions (not blocking)

* **D1 (§7, room for new named forms; brief: "added in one place").**
  `.opal_option_names()` validates names against `.opal_option_codes`, the
  0.2.0 code list. A new form such as `cubic_spline` (registered in
  `.opal_forms`, no integer code) would be rejected by `sel_length()` and the
  converters until it is also added to the code list, and it would then get
  an integer code, which invariant 9 forbids ("new code adds none"). The
  comment at `R/opal-forms.R:186` asks for two edits. An alternative is to
  validate names against the engine-implemented forms of `.opal_forms` and
  keep `.opal_option_codes` only for code-to-name.
* **D2 (§6 invariant 9, "resolved once in setup").** `get_selectivity()`
  resolves the names each time the objective is built (at tape time), and
  `sel_length()` checks them again on each call. This is acceptable while the
  engine data list keeps codes (agreed). It should go once the engine takes
  names.
* **D3.** The data list keeps integer codes by contract, so the round trip
  `prep_lf_data(d, ..., lf_switch = d$lf_switch)` (S2) warns. This is a
  natural pattern (re-preparing compositions with the same settings).
  Document the name form in `?prep_lf_data`, or accept the data list's own
  code silently (e.g. with a classed `opal_code` attribute). Either way the
  design should say which.

## Checked and clean

* **Full suite** (`NOT_CRAN=true`, `OPAL_SOURCE_ROOT=/home/user/opal`,
  R 4.6.2): `[ FAIL 0 | WARN 42 | SKIP 4 | PASS 11788 ]`. Of the warnings,
  10 are B1 plus the one at S2's test line. The rest are earlier ones ("narrower",
  cross-R fit reads, `wf_keep_fisheries`).
* **R CMD check** (built without vignettes, `--ignore-vignettes`, tests run
  inside it): Status 2 NOTEs, both from earlier work: the hidden file
  `.renvignore`, and `head`/`tail` without `importFrom(utils, ...)` in the
  composition code. Examples OK, tests OK.
* **Mutation checks.** With `R/` and `NAMESPACE` reverted to d121983, the
  first five tests of `test-string-options.R` fail (lookup, `sel_length`,
  converters, bias ramp, prep functions). With `get_selectivity()` passing
  `data$sel_type_f[f]` to `sel_length()`, "the engine never reaches the
  deprecation path" fails. The registry test passes on the base (N8).
* **No leaks** in the new tests: no `options()`, environment variables, RNG,
  files or `setwd()`. No `skip_*()` was added apart from one `skip_on_cran()`
  on the engine test, and no assertion was loosened. Changes to existing
  tests only switch codes to names.
* **Lookups.** `.opal_legacy_sel_forms` and `.opal_legacy_distributions` are
  derived from the lookup, and the adapter output is unchanged. `get_cpue_like()`
  is unchanged.
* **Downstream.** Package callers: the adapter (B1), `example-opaka.R`
  (names), `inst/scripts` (S2), vignettes, `dev/`, `data-raw/`. Sandbox
  callers: the worker's list in `notes.md` is complete and accurate. All of
  them warn, none error. The sandbox CI pins opal 02a0ad2, so nothing breaks
  until it is bumped.
* **pkgdown.** No new exported topic, so the reference index needs no change.
