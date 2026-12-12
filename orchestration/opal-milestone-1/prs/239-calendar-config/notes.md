# #239 calendar and opal_config(): worker notes

* Fork branch `239-calendar-config`, head `b2c3aa5`, base upstream `dev` `1295532`
  (one commit).
* Brief: `brief.md`; early design defaults were sent to the orchestrator and
  all 8 were accepted. The orchestrator added a request: say why the calendar
  starts before the earliest data `year` (now `config_years_extended`).

## Files

| File | Change |
| --- | --- |
| `R/opal-calendar.R` (new) | `.opal_season_months()`, `.opal_season_consecutive()`, `.opal_row_months()` (the one shared months helper), `.opal_year_origin()`, `.opal_calendar()`, `.opal_row_timing()` (data-driven step/fraction/share per row, split or midpoint), `.opal_catch_pulses()` (catch-weighted pulse, for stage 6) |
| `R/opal-config.R` (new) | `opal_config()`, `print.opal_config()`, table schema, settings spec, `.opal_setting()`, round-trip check `.opal_config_check()`, `.opal_check_settings()` (raises `setup_setting`; reusable by #243) |
| `R/opal-data.R` | `data_seasons_noncontiguous`; overlap check on absolute calendar months via `.opal_row_months()`; `.opal_na()` for lgl/list |
| `R/plot-opal-data.R` | `.opal_plot_period()` / `.opal_season_period()` use the shared helper; docs state the rule |
| `tests/testthat/test-opal-config.R` (new) | calendars (annual, 1/2, 1/4) on opakapaka and opal_baseline tables; round trip; DJF midpoint/year; split shares and fractions (100 t Q4 at 0.833, 200 t Q1 at 1/3); index at its midpoint step; pulse combination; spec worked examples; year_start_month; outside calendar; every new or used condition id |
| `tests/testthat/test-opal-data.R` | one overlap case changed: Dec-Feb of 2000 now covers December 1999, so the clash case uses January |
| `dev/CONFIG-SPEC.md` | §3.5, §4.1-4.3, §5.4, §9.1, §9.2, §11 |
| `dev/DESIGN.md` | §11: the year-end seasons question is replaced by a one-line pointer |
| `_pkgdown.yml`, `NAMESPACE`, `man/` | "Configuration" section; roxygen output |

## Decisions and defaults

* Timing fractions are 0 in stage 1a (§5.13). The data fractions come from
  `.opal_row_timing()`; stage 6 writes them as defaults.
* Split catch rows in `timing` carry the data row's year/month/season, and
  their shares sum to 1 per data row. Unsplit catch is one row per fleet
  (step NA, share 1). A catch row partly outside the calendar keeps only its
  inside parts.
* The other tables are typed and have zero rows. `preset = "legacy"` is
  validated only. `n_age` and the bin and edge settings are not written.
* `first_year`/`last_year` default to the model years of the months.

## Verification (R 4.6.2, this container)

* `devtools::test()`: no failures; 4 skips, all gated by environment
  variables (benchmark, self-tests, installed-package load). The warnings
  come from `test-prep-wf.R`, `test-likelihoods-schemes.R` and
  `test-opal-fit.R`, which this branch does not touch.
* `R CMD check --no-manual --ignore-vignettes`: 0 errors, 0 warnings,
  2 NOTEs. Both NOTEs (hidden `.renvignore`; `head`/`tail` globals in
  composition code) also appear on `upstream/dev` (see the #255 notes) and
  name no function from this branch.
* `pkgdown::check_pkgdown()`: no problems. It needs the `quarto` R package,
  installed with `install-from-mirrors.R <lock> quarto`, and the Quarto
  environment variables.

## Open questions

* Data bins and the model grid (length/weight bin settings) are still open
  for #241/#243.
* `config_catch_pulse_month` and `config_catch_spread` are documented as
  "from stage 6" and are not raised yet.
* `config_year_start` counts the data rows whose midpoint moves (composition
  rows are counted per bin row).
