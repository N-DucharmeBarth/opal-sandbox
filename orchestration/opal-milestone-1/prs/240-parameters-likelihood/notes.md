# #240 parameters and likelihood tables: worker notes

* Fork branch `240-parameters-likelihood`, head `fcbedff`, base upstream `dev`
  `64f8e09` (one commit).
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
| `tests/testthat/test-config-parameters.R` (new) | defaults; conversions; priors; bundled models' representability; io_yft quarterly q as 4 catchability versions; partition groups in parameters and likelihood; phases (both forms) |
| `tests/testthat/test-opal-config.R` | parameters, likelihood removed from the zero-row list |
| `dev/CONFIG-SPEC.md` | §5.9 default bounds and default rows; §5.10 `group` key column, NA grid-end sizes, default rows; §6.1 who writes the parameters defaults; §8.3 map-level order |
| `_pkgdown.yml`, `man/` | two topics in "Configuration"; roxygen output |

## Decisions and defaults

* opal_config() writes only the rows the data's structure determines:
  * per index series: catchability 1 (estimated); creep 0, extra SD 0 and
    hyperstability 1 (fixed);
  * per fleet with compositions: dispersion 1 (fixed);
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
