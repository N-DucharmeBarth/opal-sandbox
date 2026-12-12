# #239 calendar and opal_config(): pre-PR review

Branch `239-calendar-config` (fork) at `b2c3aa5`, base upstream `dev`
`1295532`; diff `upstream/dev...b2c3aa5` (12 files, +1304/-72). Reviewed
against the brief's user decisions 1-3, `dev/CONFIG-SPEC.md` as changed on
the branch, and `opal-patches/ORCHESTRATION.md` §4a. R 4.6.2 in this
container; probes in a scratch script against `devtools::load_all()`.

**Counts: 0 blocking, 3 should-fix, 5 nits, 3 design questions.**

## Blocking

None.

## Should-fix

### S1. `data_time_overlap` text still says "in {year} ... once per ... and year" (verified)

`R/opal-data.R:484-487` (and spec §9.1, the `data_time_overlap` row). The
check now groups by key only and compares absolute calendar months, so the
clashing rows can carry different `year` values, but the message still
names one year and asks for "each month once per fleet and year".
Reproduced: catch of fleet `a`, an annual row of 2001 and a Dec-Feb row of
2002 (December 2001) gives
"`catch` rows 1 and 2 for fleet 'a' in 2001 cover the same months; give each
month once per fleet and year." Row 2 is year 2002, and the advice no
longer describes the rule. Suggested fix: name the clashing calendar month
(e.g. "both cover December 2001") and drop "and year"
("give each calendar month once per fleet"); update the §9.1 text.

### S2. Spec §5.4 column descriptions contradict the new catch rows (verified by reading; probe 6)

`dev/CONFIG-SPEC.md` §5.4 table:
* `year`, `month`, `season`: still "Observations only ...; NA for other
  processes", but split catch rows now carry the data row's
  `year`/`month`/`season` (the new paragraph below the table and §4.3 say
  so).
* `step`: "NA = every step not listed for this process and target". With a
  fleet that has a Dec-Feb row (split into Q4 2000 and Q1 2001) and a March
  2001 monthly row (inside Q1), `opal_config()` writes the fleet row
  (`step` NA) plus split rows for steps 4 and 5. Read literally, step 5 is
  now "listed" for fleet `a`, so the March catch has no applicable timing
  row; the new paragraph ("applies to every catch row inside one step")
  says otherwise. #241/#243 will implement from these columns.
Suggested fix: in the column texts, say that rows with `year` set (split
catch) apply to that data row only, and that the `step = NA` catch row
applies to every catch row inside one step, whatever split rows exist.

### S3. Global-only settings are accepted with a target, unchecked (verified)

`R/opal-config.R:510-552` (`.opal_check_settings()`). The cross-checks
(dt, year_start_month, years) read only the `target = NA` rows, and nothing
rejects a target on a global setting. Reproduced: adding a settings row
`dt`, target `"a"`, value 0.3 to a valid configuration passes
`opal_config(cfg)` silently. Spec §5.2 says the three unit settings are
global (target NA), and the calendar settings are global by nature; #243
reuses this checker. Suggested fix: a `global = TRUE` flag in
`.opal_settings_spec` for dt, year_start_month, first/last_year,
first_catch_step, catch_method and the three units, and a `setup_setting`
error ("is a global setting; target must be NA") plus a test.

## Nits

* N1. `config_years_extended` blames catch when an observation did it
  (verified). `.opal_config_years()` extends `first_year` from an index or
  composition midpoint too: an index-only dataset with season Sep-Jan of
  2002 (midpoint November 2001) gives "catch rows of 2002 cover months of
  model year 2001". Word it "rows of {year} ..." (code, spec §9.2), or test
  which table moved it.
* N2. `config_year_start` counts composition rows per bin (verified: one
  catch row and one 3-bin composition sample, "4 rows moved"). The notes
  flag it; count per observation time (as `timing` does) or say "data rows"
  in the text.
* N3. `R/plot-opal-data.R:168-175`: `.opal_season_period()` and
  `.opal_season_midpoint()` are no longer called by the package, only by
  `tests/testthat/test-plot-opal-data.R:58-64`, two of whose cases
  (`c(1, 7)`, `c(4, 10)`) test non-consecutive seasons that `opal_data()`
  now rejects. Remove both helpers and point those tests at
  `.opal_plot_period()` / `.opal_season_months()`.
* N4. `R/opal-config.R:586`: `if (... == 1L) "series" else "series"`
  (both branches identical).
* N5. Spec §9.1 intro: "and `data_seasons_noncontiguous` by #239 (named
  units; `data_units_missing` replaces ...)" now places #255's parenthesis
  after #239's id; move the #239 clause after the parenthesis.

## Design questions (never blocking)

* D1. Default calendar extension (probe 3): with `dt = 1` and Dec-Feb catch
  in 2001-2003, the model gains year 2000 whose only catch is December
  2000 (1/3 of one season), and every year's catch is split across two
  model years. This follows decision 3 and the accepted
  `config_years_extended` default, but adds a whole annual step (and its
  recruitment deviation, from #241 on) for one month of catch. Worth a
  sentence in the PR or §4.3 on how a user keeps first_year at the data's
  first year (give `first_year`; the December part is then dropped with
  `config_outside_calendar`, shares summing to 2/3).
* D2. `preset` is validated but not recorded anywhere in the object
  (verified: no `preset` setting). #242's legacy preset and the
  `config_legacy_method` rule will need it; a settings row or attribute
  now would keep the round trip stable (DESIGN §6 forward compatibility).
* D3. Split catch is keyed per data row and step (`share` per data row),
  generalising the brief's "shares editable per fleet and step". For long
  annual series with quarterly `dt` this is 4 rows per catch row in
  `timing` (fine), but an edit "per fleet and step" now needs one row per
  data row; the old per-fleet-and-step form (row without `year`) is still
  allowed by §5.4's `share` text. Confirm both forms are meant to coexist
  and which wins in #243.

## Checked and clean

* **Decision 1** (year-end seasons named by end year, unwrapped midpoint):
  `.opal_season_months()`, `.opal_row_months()`; Dec-Feb of 2001 is
  mid-January 2001 in config, overlap check and plots (one helper,
  `.opal_row_months()`, shared by all three). Plot availability and catch
  types render with a Dec-Feb season (probe 4).
* **Decision 2** (consecutive months, circular): `.opal_season_consecutive()`
  and `data_seasons_noncontiguous`, checked in `.opal_data_seasons()` before
  the overlap check; 12-month season accepted; default equal seasons pass.
* **Decision 3**: split by month share with fraction at the midpoint of the
  months inside each step (100 t Q4 2000 at 0.833, 200 t Q1 2001 at 1/3);
  observations at the midpoint's step at the exact fraction (Dec-Feb Q1 at
  1/6); catch-weighted pulse combination (`.opal_catch_pulses()`); boundary
  midpoint goes to the later step; negative steps and years floor correctly
  (R's `%/%` floors). `config_catch_split` raised. Stage 1a writes `f = 0`
  (§5.13), consistent with the spec as changed.
* Absolute-month arithmetic: `.opal_year_origin()` and data months share
  the scale `12 * year + month - 1`; October-September years check out
  (t_start 2019.75 for model year 2020).
* Overlap check: groups by key across years on absolute months; the new
  test "overlap checks use calendar months" **fails with the old overlap
  function restored** (2 failures) and passes on the branch; the changed
  `test-opal-data.R` case is valid under both rules. Season validation runs
  before the overlap check, so unknown seasons cannot reach
  `.opal_row_months()`.
* Round trip: `identical(opal_config(cfg), cfg)` on annual, half-yearly and
  quarterly bundled data, on empty data with given years, and with
  `nargs() > 1` rejected. Zero-row input to `.opal_row_timing()` returns an
  empty frame.
* Tests: `test-opal-config.R`, `test-opal-data.R`,
  `test-plot-opal-data.R` pass at `b2c3aa5` (0 failures, 0 skips). No
  leaks: no options, env vars, RNG, setwd or files written; no assertions
  loosened; no snapshot changes. Working tree restored after the revert
  check.
* Downstream: `opal_config()` has no callers yet; `.opal_na()` extension
  (lgl, list) is additive; `.opal_plot_period()` is the only plot caller of
  the new helper; no bundled data, vignette, `data-raw/` or sandbox case
  study calls `opal_data()` with seasons; model contract v6 and fits
  untouched; `_pkgdown.yml` has the new "Configuration" section with
  `opal_config`; no `opal_globals()` impact.
* Consistency: condition ids and kinds match §9.1/§9.2 tables; argument
  errors use `config_*` classes like `opal_data()`'s `data_*`; settings
  defaults match §5.2; `legacy` slot allowance matches spec §2 (section
  8.4 record).
* DESIGN.md §11 one-line pointer: as the brief asked.
