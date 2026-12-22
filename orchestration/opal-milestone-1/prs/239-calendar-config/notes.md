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

## Review fixes (review.md, sandbox branch claude/opal-milestone-1-239-review 6a9f030)

* S1: `data_time_overlap` now names the first clashing calendar month and
  says "give each calendar month once per {key}" (the text no longer
  mentions the year). Tests and spec §9.1 updated; there is a new test
  across years (annual 2001 against Dec-Feb 2002 gives December 2001).
* S2: spec §5.4 column texts for `step` and `year`/`month`/`season` now
  cover split catch rows and the `step = NA` catch row.
* S3: the settings spec has a `global` flag (preset, dt, year_start_month,
  first/last_year, first_catch_step, catch_method, the three units). A
  target on one of them is `setup_setting` ("is a global setting; its
  target must be NA"), with a test.
* N1: `config_years_extended` now says "rows of {year}"; there is an
  index-only test.
* N2: `config_year_start` counts composition samples once, with a test.
* N3: `.opal_season_period()` and `.opal_season_midpoint()` are removed;
  the plot test uses `.opal_plot_period()`.
* N4: the duplicate ifelse in `print()` is gone.
* N5: the §9.1 intro clause order is fixed.
* D1: a sentence in spec §4.3 and the PR draft: give `first_year` to keep
  the data's first year.
* D2: `preset` is now a global settings row (written by `opal_config()`).
* D3: both catch-row forms coexist. Spec §5.4 gives the resolution order.
  `.opal_catch_steps(cfg)` (internal, for #243) implements it, and a test
  covers it: split rows win for their data row, fleet-and-step rows apply
  to the other rows, step NA is the fallback, and a spanning row without
  split rows is `setup_timing_missing`.

Review fixes are commit `a172abd` on `239-calendar-config` (on top of
`b2c3aa5`).

Verification:
* `test-opal-config.R`, `test-opal-data.R` and `test-plot-opal-data.R` pass
  (181, 227 and 219 expectations).
* `R CMD check --no-manual --ignore-vignettes` (which runs the full test
  suite): OK, with the same 2 NOTEs that `dev` has.

## Outside review fixes (the user's review of a172abd, as the orchestrator summarised it)

Each problem was reproduced before the fix (B1, B2 three ways, B3, S4;
S2 by reading the code).

* B1: `data_time_overlap` picks the first clashing calendar month and lists
  only the rows that cover it.
* B2: a given first/last year is checked before the defaults are derived.
  Default years from the data outside 1-9999 (a year-1 Dec-Feb row; year
  9999 with year_start_month > 1) raise `config_calendar` ("the data reach
  model year 0/10000"), and `config_years_extended` is not raised before the
  error.
* B3: seasons above `.Machine$integer.max` are `data_season_range`, so a
  season is always integer. #238's test that expected `seasons_uneven` for
  3e9 now expects `season_range`.
* S1: the names must be exactly the tables, optionally followed by
  `legacy`.
* S2: split rows outside 1..n_step are dropped in `.opal_catch_steps()`;
  a split row with step NA is `setup_timing_missing`.
* S3: `config_year_start` counts rows whose model year differs from the one
  they have with January years.
* S4: `.opal_row_timing()` and `.opal_catch_pulses()` return typed 0-row
  frames for 0-row input.
* S5: the `?opal_data` Time and seasons paragraphs now cover consecutive
  months, year-end naming and calendar-month overlap.
* N1: singular and plural forms in `print()`. N2: timing rows are in time
  order within a step. N4: the settings type messages are reworded.
* N3: new tests for the single-step `setup_timing_missing` branch and for
  `opal_config()` end to end with dt 1/6 and 1/12. The `total == 0` pulse
  fallback is removed instead of tested: under DQ2 a pulse always has
  positive catch.
* DQ2: catch rows with value 0 set no year, split, timing row or pulse
  (`.opal_config_years()`, `.opal_config_timing()`, `.opal_catch_steps()`,
  `.opal_catch_pulses()`), with a test.
* DQ1 and DQ3: added as open questions 3 and 4 in spec §10.
* Spec: §5.4 (resolution errors, zero catch, ordering), §9.1
  `data_season_range`, §9.2 `config_calendar` and `config_year_start`.

The outside review fixes are commit `f13f81d` on `239-calendar-config` (on top
of `a172abd`). Verification: `test-opal-config.R` (225 expectations),
`test-opal-data.R` (227) and `test-plot-opal-data.R` (219) pass, and
`R CMD check` (which runs the full suite) gives 2 NOTEs, the same as `dev`.
