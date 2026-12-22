# #240 parameters and likelihood tables: worker notes

* Fork branch `240-parameters-likelihood`, head `8f95028`, base upstream `dev`
  `64f8e09` (three commits: `fcbedff`; review fixes `df63ea9`; user items `8f95028`).
* Brief: `brief.md`. The early design note (7 points) was accepted, with
  one change: `likelihood` gets a `group` key column now (default "all").
  `opal_config()` makes one call for the three tables, as #241 asked.

## Files

| File | Change |
| --- | --- |
| `R/config-parameters.R` (new) | `.opal_parameter_spec` (CONFIG-SPEC §5.12 registry: quantity, 0.2.0 name, parameter/data source, transform, dt scaling, 0.2.0 engine bounds), `.opal_versioned_quantities`, `.opal_parameter_spec_row()` (plus `<quantity>_deviation(_sd)`), `.opal_parameter_to_engine()`/`_from_engine()`, `.opal_prior_to_engine()`/`_from_engine()`, `.opal_parameter_rows()`, `.opal_config_parameters()`, `.opal_config_parameter_tables()` (the one call); help topic `opal_config_parameters` |
| `R/config-likelihood.R` (new) | `.opal_likelihood_components`, `.opal_likelihood_options`, `.opal_likelihood_rows()`, `.opal_config_likelihood()`; help topic `opal_config_likelihood` |
| `R/opal-config.R` | schema: `group` in `likelihood`; one line `tables[c("parameters", "likelihood", "phases")] <- .opal_config_parameter_tables(data, calendar)`; doc paragraph on the filled tables; header comment; @seealso |
| `tests/testthat/helper-config-parameters.R` (new) | test-only import of 0.2.0 lists to rows (`legacy_parameter_rows()`, `legacy_likelihood_rows()`, `legacy_engine_value()`); #242 can promote it |
| `tests/testthat/test-config-parameters.R` (new) | defaults; conversions; registry bounds against get_bounds(); time scales from the spec; priors by type and scale; bundled models' representability; io_yft quarterly q as 4 catchability versions; partition groups in parameters and likelihood; phases (both forms) |
| `tests/testthat/test-opal-config.R` | parameters, likelihood removed from the zero-row list |
| `dev/CONFIG-SPEC.md` | §5.9 default bounds and default rows; §5.10 `group` key column, NA grid-end sizes, default rows; §6.1 who writes the parameters defaults; §8.3 map-level order |
| `_pkgdown.yml`, `man/` | two topics in "Configuration"; roxygen output |

## Decisions and defaults

* opal_config() writes only the rows the data's structure determines:
  * per index series: catchability 1 (estimated, version = index);
    creep 0, extra SD 0 and hyperstability 1 (fixed, quantity
    index_observation, target = index; after review DQ1);
  * no dispersion rows (after review DQ2);
  * per step: recruitment deviation 0 (estimated) and bias adjustment 1.

  Biology, stock-recruit and selectivity are #246's (version names "stock",
  fleet, "base" per #241); initial_f and initial_deviation belong to
  initial_state() (#244).
* Unbounded log-transformed parameters have table bounds 0 and Inf.
* Likelihood `min_size`/`max_size` NA = grid ends (sizes in length_units
  when set).
* No setup validation and no new condition ids: #243 uses the registry.
* The map-level recompute rule: numeric order when all labels are whole
  numbers. First-appearance order reorders par_sel levels in opakapaka and
  io_yft, and with them obj$par.

## Verification (R 4.6.2, this container)

* All four bundled models: every parameter, fixed data field (M, maturity,
  fecundity, sex ratio, weight, spawning potential, lw, A1/A2, bias
  adjustments) and prior par1/par2 round-trips table <-> engine
  `identical()`. 0.2.0's get_bounds() values also round-trip exactly for
  dt 1, 1/2, 1/4, 1/3 and 1/12. Map shares and levels rebuild (with the
  rule above). The likelihood rows hold the lambdas, switches, var_adjust
  and removal switches.
* `R CMD check --no-manual --ignore-vignettes` (which runs the full test
  suite): Status 2 NOTEs (`.renvignore`; head/tail globals in composition
  code), the same as `dev`. Tests: FAIL 0, WARN 32, SKIP 16, PASS 8455.
  The warnings are in files this branch does not touch.
* `pkgdown::check_pkgdown()`: no problems. The `quarto` R package was
  installed with `install-from-mirrors.R`.

## Open questions

* The orchestrator's pending additions (an `origin` column on parameters
  and likelihood; `newton_steps` -> `catch_newton_steps`) are not in this
  branch.
* Version names in the default rows: catchability version = index name,
  matching #241.

## Review fixes (review.md on claude/opal-milestone-1-240-review, 4449946)

Commit `df63ea9`, applied as the orchestrator decided:

* S1: a test compares the registry's bounds with `get_bounds()` on an obj
  holding every engine parameter name. It also checks the absolute value of
  every time-scaled parameter, written from spec §5.12; the set of scaled
  rows must equal the spec's list. The reviewer's mutants (B0 upper,
  sigma_r lower, initial_f upper, the rmax, k_cessation and age_offset
  scales) all fail it.
* S2: every accepted prior type (normal, student, lognormal, beta) is
  tested table to engine with `identical()` on parameters with no scaling,
  an age scale and a rate scale, plus a log-transformed rate. The inverse is
  checked to 1e-15: exp(log(x)) can differ in the last bit, though the
  bundled priors round-trip exactly.
* N1: the likelihood check asserts `lf_addtocomp`, `lf_tails`, min/max
  bins (as the sizes of the bins' lower edges) and `wf_var_adjust` /
  `wf_switch`, and that the models set the fields read.
* N2: the prior converters take one type per call (`stopifnot`).
* N3: student and beta prior parameters are documented (Rd, spec §5.9).
* N4: spec §6.2 `weights()` takes `group`.
* N5: spec §5.9 notes that `index_extra_sd` starts at -Inf and that
  #243 rejects it.
* N6: bounds of the wrong length are an error in `.opal_parameter_rows()`.
* N7: map levels are asserted for every field.
* DQ1: `index_creep`, `index_extra_sd` and `index_hyperstability` are
  quantity `index_observation`, unversioned, target = index (spec §5.9,
  §5.12, §7.2, §8.3).
* DQ2: no default dispersion rows; `weights(distribution = )` adds or
  removes them (#244; spec §5.9, §6.2). The legacy helper still writes the
  0.2.0 models' `log_lf_tau`/`log_wf_tau`.
* DQ4: spec §10 question 5 on `index_creep`'s unit. DQ3 and DQ5: no change.

Verification of `df63ea9`: `R CMD check --no-manual --ignore-vignettes`
gives 2 NOTEs, as `dev`; tests FAIL 0, WARN 32, SKIP 16, PASS 8516.
`pkgdown::check_pkgdown()`: no problems.

## User items U4, U7, U8 (commit `8f95028`)

* U4: an `origin` column (chr, not NA) at the end of `parameters` and
  `likelihood`, with the same values as `timing`. opal_config() writes
  "default"; the legacy test helper writes "preset". Spec §5.9 and §5.10.
* U7: the setting `newton_steps` is now `catch_newton_steps` (settings
  spec, opal_config(), spec §5.2, a test). opal_fit(newton_steps = ) is a
  different, released argument and is unchanged.
* U8: spec §9's intro exempts the ids marked "from stage n"
  (config_catch_pulse_month and config_catch_spread from stage 6,
  setup_biology_interpolated now marked from stage 5).

Verification of `8f95028`: `R CMD check` 2 NOTEs, as `dev`; tests [ FAIL 0 | WARN 32 | SKIP 16 | PASS 8524 ].
`pkgdown::check_pkgdown()`: no problems.

## Copilot comment on #264 (commit `d828422`)

Docs and spec §5.10: `min_size`/`max_size` pool observed counts into the end
bins always; `tails` accumulates or drops the predicted mass beyond them
(checked in `R/composition-schemes.R`). Text only; CI covers it.
