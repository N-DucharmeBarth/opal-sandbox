# #238 opal_data(): worker notes

* Fork branch: `238-opal-data` @ `bd49d07` (5269236 plus review-fix commit bd49d07)
* Base: `upstream/dev` @ `0016794`
* Worker: session_01DnfY2HtPGgLTWzS4eehUuv
* PR text and NEWS entry: `pr-draft.md`

## Files

| File | What |
|---|---|
| `R/conditions.R` | `.opal_condition()`, `.opal_abort()`, `.opal_warn()`, `.opal_inform()` (classed conditions `opal_<id>` + `opal_condition`, field `id`, `call = NULL`); `.opal_enumerate()` for value lists in messages. For reuse by #239+ |
| `R/opal-data.R` | `opal_data()`, `summary.opal_data()`, `print.opal_data()`, `print.summary.opal_data()`; schema (`.opal_data_schema`) |
| `tests/testthat/test-opal-data.R` | tables, defaults, print/summary, one test per 9.1 message and per addition, bundled models |
| `tests/testthat/helper-opal-data.R` | `legacy_observation_tables()`: a 0.2.0 data list's observations as opal_data tables (test only) |
| `man/opal_data.Rd`, `man/summary.opal_data.Rd`, `NAMESPACE` | roxygen output |
| `_pkgdown.yml` | new reference section "Observation data" (before "Model inputs and diagnostics") |

## Verification (once, before pushing)

* `devtools::test()`: full suite, 0 failures (skips and warnings only, all
  in existing tests, e.g. `test-prep-wf.R` scheme warnings).
* `R CMD check --no-manual --ignore-vignettes --no-tests` (tests run
  separately above): 2 NOTEs, the same check lines and statuses as the same
  check of `upstream/dev` 0016794 (hidden `.renvignore`; `head`/`tail`
  globals in existing composition code). A first run had a non-ASCII WARNING
  (a `§` in a message string), fixed with `§` before pushing.
* `pkgdown::check_pkgdown()`: no problems (needed the `quarto` R package,
  installed with `install-from-mirrors.R <lock> quarto`, and the Quarto
  environment variables from CLAUDE.md).
* Each 9.1 id matched to a `class = "opal_<id>"` test by script.
* Bundled data: `opal_baseline` (210 length, 112 weight samples), `wcpo_bet`
  (from `wcpo_bet_lf`/`wcpo_bet_wf`: 332,360 composition rows, ~2.3 s),
  `io_yft` (1114 length samples, 4 indices) and the Opakapaka quickstart
  inputs build valid objects; catch per fleet, index rows and sample counts
  match the data lists.

## Decisions (early message; accepted by the orchestrator, with one change)

1. Conditions classed `opal_<id>` + `opal_condition`; helpers in R/conditions.R.
2. Catch units default "weight" when neither `catch` nor `fleets` gives them,
   announced by `data_default_units` (orchestrator's change).
3. `fleets$units` may be NA for any fleet without catch rows (spec: surveys only).
4. `opal_data(...)`: planned tables raise `data_table_planned`
   (caal/conditional_age_length/age_length/ages, covariates, tags/
   tag_releases/tag_recaptures/releases/recaptures, genetics/
   genetic_samples/close_kin); other names an ordinary error.
5. Stored object: five tables, spec column order, input row order kept,
   zero-row tables with all columns, `cv` dropped after conversion, a derived
   default season table stored.
6. CONFIG-SPEC over DESIGN.md §5.7's wording (fleet, sd_log or cv).
7. Bundled-model test via a test helper, not exported.

## Spec additions and deviations (for a CONFIG-SPEC 9.1 update)

| Id | Kind | Text |
|---|---|---|
| `data_column_type` | E | "`{table}` must be a data frame (or data.table or tibble), not {class}." / "`{table}`${column} must be {text, whole numbers, numbers}, not {class}." (also seasons numbered below 1) |
| `data_missing_value` | E | "`{table}` rows {rows} have no {column}." (NA or "" in fleet, index, type, bin edges, season table) - not in my early message |
| `data_comp_sex` | E | "Composition sex '{sex}' is not allowed; use \"female\", \"male\", or NA for sexes combined." |
| `data_default_units` | M | "No catch units given for {fleets}: using \"weight\". Set `units` in `catch` or `fleets` to change this." |
| `data_index_mixed` | E | "Index '{index}' has rows in both weight and numbers; use one unit per series." / "Index '{index}' has rows from fleets {fleets}; use one fleet per series." (review S2, option a) |
| `data_unknown_argument` | E | "opal_data(): unknown argument(s) {names}; tables are ..." / "opal_data(): every table must be named (...)." (review nit 1) |

Other small points:

* `data_index_sd` when `indices` has neither column: "Indices need one of
  `cv` or `sd_log`, positive." (no index name to give).
* `data_year` also covers a missing year and a year outside 1-9999 ("`{table}`
  rows {rows} have years outside 1-9999."). A season in a data table that is
  not a whole number >= 1 is `data_column_type` ("`{table}`$season must be
  whole numbers from 1 (rows ...)").
* Catch and index values must be finite (`Inf` is `data_catch_negative` /
  `data_index_value`, spec texts unchanged).
* Factor columns: converted to text; in numeric columns, to numbers when
  every level is a number, else `data_column_type` naming "factor".
* A zero-row `indices` needs neither `sd_log` nor `cv`.
* Several bad fleets/indices for `data_catch_negative` and
  `data_index_value`: one line per fleet or index in one error.
* Bins: within a sample sorted by `bin_lower`; each must start where the
  previous one ends within `1e-8 * max(1, |edge|)`; `bin_upper <= bin_lower`
  is reported by the same `data_comp_bins`.
* Not checked (left to configuration): mixed annual and monthly rows of one
  fleet in one year (review DQ3).

## For #242 (spec section 8.2)

`wcpo_bet_data` and `opal_baseline_data` hold `catch_obs_ysf = -1` for
fleet 12 in step 265 (2018 Q1): MFCL's missing-catch code. The 0.2.0
engine removes catch only where `catch_obs_ysf > 0`, so it is no catch.
`opal_data()` rejects it (`data_catch_negative`), so the spec's "Catch rows:
non-zero entries of `catch_obs_ysf`" should read "positive entries", and the
identity path needs the -1 in the legacy record (it is engine-read but
equivalent to 0; `model.R` also sums catch per fleet, where the -1 makes no
difference for this fleet). The test helper takes positive entries.
No bundled model uses the generalised composition scheme (`lf_scheme`);
own-bin samples are tested with synthetic data.

## Pre-PR review (review.md on claude/opal-milestone-1-238-review, 2db6f4e)

0 blocking, 2 should-fix, 8 nits, 8 design questions; all should-fix and
nits fixed in the second commit:

* S1: non-finite catch and index values rejected; `Inf` case in each test.
* S2: option (a), new id `data_index_mixed` (units, fleets), tested.
* Nit 1: `data_unknown_argument` (classed). Nit 2: the empty-sample test
  drops a leading sample, so the row-name reset is tested. Nit 3: years
  outside 1-9999 are `data_year`. Nit 4: factors as above. Nit 5:
  `data_column_type` for bad seasons. Nit 6: zero-row indices. Nit 7:
  `print()` says "year 2002" for one year; `summary()` no longer stores an
  unused `seasons` flag. Nit 8: example has `units = "weight"` in
  `data.frame()`.

## Follow-ups for the spec and #239/#242/#243 (review design questions; no code change)

1. Add the six ids above (`data_column_type`, `data_missing_value`,
   `data_comp_sex`, `data_default_units`, `data_index_mixed`,
   `data_unknown_argument`) to CONFIG-SPEC 9.1; state the "weight" default
   in 3.1/3.2; record `data_index_sd`'s no-column text and `data_year`'s
   missing and out-of-range cases.
2. #242 keeps -1 in the legacy record; spec 8.2 "positive entries".
3. Annual and monthly rows of one fleet in one year (also indices,
   compositions): double count or breakdown? Decide (setup message or data
   warning) before #240 uses it.
4. Plus-group bins: `bin_upper = Inf` is rejected; decide whether an open
   last bin is data (`Inf`) or a likelihood setting (tails, 5.10).
5. `sex` stays a closed set ("female"/"male"/NA) independent of partition
   names; state it in 3.4.
6. `fleets$area` is free text; a fleet fishing several areas may later need
   `area` on catch/composition rows (3.1 or 11).
7. Fleets whose compositions are all dropped as empty stay in `fleets`
   (typed survey); should #239 warn when building selectivity for a fleet
   with no data?
8. Errors abort at the first failing check; decide before #243 whether
   setup validation (9.4) collects messages, and keep both consistent.

## Verification after the review fixes (bd49d07)

* `devtools::test()`: 0 failures (skips and warnings only, in existing tests).
* `R CMD check --no-manual --ignore-vignettes --no-tests`: 2 NOTEs, every
  check line identical to `upstream/dev` 0016794.
* `test-opal-data.R` alone: all pass; roxygen output committed.
