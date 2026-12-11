# #238 review 3 (user's Gemini review of PR #253 at 8b433b7): fixes to make

The user reviewed PR #253 with another model; the orchestrator checked each
finding against the code. Make these changes on `238-opal-data` (PR #253
updates itself); line numbers refer to `R/opal-data.R` at 8b433b7.

## Fix

1. **cv to sd_log precision (was B1).** `sqrt(log(1 + cv^2))` gives 0 for
   cv < ~1e-8 and Inf for cv > ~1e154. Use `sqrt(log1p(cv^2))` and reject a
   converted `sd_log` that is not finite and positive with `data_index_sd`.
   Tests: cv = 1e-9 gives sd_log within 1e-12 relative of 1e-9 and
   re-validates; cv = 1e200 errors.
2. **Composition bin edges (was B2).** Reject negative edges with
   `data_comp_bins` ("bin edges must be non-negative"). Make the gap
   tolerance relative without the floor of 1, e.g.
   `tol <- 1e-8 * pmax(abs(upper[-n]), pmin(width[-n], width[-1]))`
   (`width <- upper - lower`). Tests: `bin_lower = c(-10, 0)` errors; bins
   `c(0, 5e-9)`/`c(1e-8, 2e-8)` (overlap) error; 0.1 + 0.2 vs 0.3 still passes.
3. **Re-validation (was S1).** In the `inherits(fleets, "opal_data")` branch:
   check it is a list whose tables are data frames (else `data_column_type`,
   no recursion), and pass `seasons = NULL` when `seasons` has zero rows, so
   adding seasonal rows to an object built without seasons gets the default
   season table. Tests for both.
4. **cv and sd_log both given (was S2).** Spec §3.3: giving both is an error.
   Error (`data_index_sd`) when both columns are present with any non-NA
   value in each, also row-wise mixes (review 2 had accepted a row-wise mix;
   the spec wins). Remove the early check (around lines 222-224) so a
   missing column gives the catalogue text naming the index. Tests.
5. **Overlap rows (was S3).** `data_time_overlap` must name only the rows
   whose months overlap, not every row of the fleet-year. Word the message
   as "rows ... cover the same months; give each month once per <key> and
   year" (non-overlapping mixes are allowed). Test with the review's case:
   months 1-5 and 7 plus season 3 of four in one year names only the month-7
   and season-3 rows.
6. **Integer columns keep classes (was S4).** `.opal_data_integer()` returns
   `as.integer(value)` for integer input (drops `AsIs`, labels). Test
   `year = I(2001:2003)`.
7. **Empty strings (was S5).** `fleets$area == ""` is `data_missing_value`;
   `fleets$label == ""` defaults to the fleet name like NA. Tests.
8. **Season range (was S6.2).** The early season check only requires whole
   numbers >= 1 (finite); the catalogue ids `data_seasons_uneven` /
   `data_season_unknown` then apply (season 15 with no table: uneven;
   season 99 with a four-season table: unknown). No raw R error for huge
   values (format counts with `%s` or `format()`, not `%d`). Keep
   `data_season_range` only where no catalogue id applies (e.g. season
   numbers in the season table that are not whole); if it then has no use,
   drop the id and its test.
9. **Rd text (was S6.1).** Drop the `dev/CONFIG-SPEC.md` path from
   user-facing docs (it is build-ignored); say conditions are classed
   `opal_<id>` and `opal_condition`, errors and messages alike. (The spec
   catalogue sync is #255's job.)
10. **Test gaps (was S7).** Fleet order with an index-only survey fleet
    (indices before compositions); matrix and list columns
    (`data_column_type`); twelve one-month seasons (label "Jan").
11. **print() on an unvalidated edit (was N2).** `na.rm = TRUE` in the
    year range and fleet-type counts. Test.
12. **Singular message forms (was N3).** "1 equal season", "1 composition
    sample" where cheap.
13. **Test helper (was N4).** Keep array dimensions with one fishery or one
    step (`drop = FALSE` or `matrix()`).

## No change (record in notes)

* N1 (units on survey fleets): allowed; NA units on catchless fisheries stays
  as decided (spec note goes into #255).
* DQ2 (fleets/seasons kept after empty-sample drop): intended.
* DQ3 (several sampling programmes for one fleet): separate fleets with a
  shared selectivity, as the spec's `legacy_sample_collision` implies.
* DQ1 (seasons wrapping December to January: which calendar year, and the
  season midpoint) and DQ4 (default catch units under suppressed messages):
  orchestrator follow-ups for #239 and #255.
