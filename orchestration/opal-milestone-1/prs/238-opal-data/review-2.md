# #238 opal_data(): independent pre-PR review (review 2)

* Branch `238-opal-data` @ `bd49d07` (fork), base `upstream/dev` @ `0016794`.
* Diff: `R/opal-data.R`, `R/conditions.R`, tests (`test-opal-data.R`,
  `helper-opal-data.R`), `NAMESPACE`, `_pkgdown.yml`, two Rd files.
* Contract: `dev/CONFIG-SPEC.md` §1, §3, §6.1, §9.1; `dev/DESIGN.md` §2, 5.7, 6, 7.
* Written without reading the first review or the "Follow-ups" (and
  "Pre-PR review") sections of the worker's notes.
* R 4.6.2 from `shared/setup/install-r-opal.sh`; probes run with
  `pkgload::load_all()` on the head.

**Counts: 0 blocking, 2 should-fix, 10 nits, 8 design questions.**

## Blocking

None.

## Should-fix

### S1. A repeated column name is silently ignored (verified)

`R/opal-data.R:197` (`.opal_data_table()`) rebuilds the input with
`setNames(lapply(names(x), function(name) x[[name]]), names(x))`, and then
takes each column with `x[[name]]`, which returns the **first** column of
that name. A second column with the same name is dropped and no error is
raised. That breaks spec §1: "extra columns are an error".

Scenario: `cbind(catch, year = 1999)` (or `data.frame(..., check.names = FALSE)`,
or a `dplyr::bind_cols()` gone wrong) gives `catch` two `year` columns.
`opal_data(catch = x)$catch$year` returns the first column's years.
Reproduced: the second column's values (1999) vanish without a message.

Fix: before the missing/extra checks, error when
`anyDuplicated(names(x))`, e.g. `data_extra_column` with
"`{table}` has column(s) {columns} more than once." (or `data_duplicate`). Add one test.

### S2. Three value checks have no test that fails without them (verified by mutation)

I ran 30 mutations of `R/opal-data.R` against `test-opal-data.R`. 26 were
killed. These survived:

| Mutation | Line | What survives |
|---|---|---|
| drop `\| !is.finite(comps$count)` | 586 | `count = Inf` is accepted (no test gives an infinite count) |
| drop `\| !is.finite(spread)` | 518 | `sd_log = Inf` / `cv = Inf` is accepted (no test) |
| tolerance `1e-8 * ...` changed to `0.5` | 621 | a 0.4 cm gap between bins is accepted (the gap test uses a 1 cm gap) |

(A fourth survivor added an attribute to stored tables. It is a weak mutant
and is not reported.)

These are checks the PR states it makes (notes: "Catch and index values
must be finite", the bin tolerance). The task's test-integrity rule is
that each check has a test that fails when the check is removed.

Fix: add `count = Inf` to the `data_comp_count` test, `sd_log = Inf` to
`data_index_sd`, and to `data_comp_bins` a small gap (e.g.
`bin_lower = 40.01`) that must error, plus float edges (`0.1 + 0.2` vs `0.3`)
that must pass. I checked by hand that the code does both correctly today.

## Nits

1. **Season numbers beyond the integer range give a raw R error** (verified).
   `catch$season = 3e9` passes `.opal_data_check_time()` (a whole number
   `>= 1`, left as a double by `.opal_data_integer()`). Then
   `sprintf("%d seasons ...", n)` at `R/opal-data.R:330` fails with
   "invalid format '%d'; use format %f ...", which is not a classed
   condition. Fix: put an upper bound in the season check (e.g. `<= 12`;
   a season maps to at least one month), or format with `%s`.
2. **`NaN` in `month` or `season` silently becomes annual** (verified).
   `.opal_data_integer()` maps `NaN` to `NA` (`R/opal-data.R:271`), so a
   computed month of `0/0` makes the row annual, with no message. `NaN` in
   `year` is an error (`data_year`). Fix: treat `is.nan()` as invalid in
   the month and season checks (`data_month_range` / the season check).
3. **The `data_units_mixed` text is wrong when the conflict is between `fleets` and `catch`** (verified).
   With `fleets$units = "weight"` and every catch row in `"numbers"`, the
   message reads "Fleet 'LL' has catch in both weight and numbers"
   (`R/opal-data.R:475`). Suggest naming the sources: "... `fleets` says
   weight, `catch` says numbers".
4. **A non-whole month is reported as "outside 1-12"** (verified):
   `month = 2.5` gives `data_month_range` "rows ... have months outside
   1-12". `data_year` says "not whole numbers" for years. Suggest "months that
   are not whole numbers in 1-12".
5. **Season range errors use `data_column_type`** (`R/opal-data.R:314-318`,
   `351-355`; test at `test-opal-data.R:250`). The value is numeric, so
   the type is right and the range is wrong. Year and month range problems
   have their own ids. The id is a public class, so settle it before
   merge: e.g. `data_season_range`, or reuse `data_season_unknown`.
6. **An open upper bin (`bin_upper = Inf`, a plus group) is reported as "bins that overlap or leave gaps"** (verified,
   `R/opal-data.R:617`). Rejecting it is consistent with the spec (bins
   are finite). The message should say why: "bin edges must be finite;
   give the plus group a finite upper edge" (see design question 3).
7. **Fleets are derived before empty samples are dropped** (verified).
   With `fleets = NULL`, a fleet named only in compositions whose samples
   all sum to zero stays in `fleets` as a survey with no data at all
   (`R/opal-data.R:154` vs `:598-606`). This is harmless. Either derive the
   fleets after the drop, or state that it is intended.
8. **Grammar in catalogue texts:** "using 1 equal seasons from January
   (season 1 = Jan-Dec)", "1 composition samples ... were dropped", "rows 2
   have no fleet". These are the spec's templates, so fix them in
   CONFIG-SPEC 9.1 (singular forms) when the additions go in.
9. **Partial argument matching** (verified): `opal_data(comp = x)` and
   `opal_data(season = x)` are accepted as `compositions` and `seasons`.
   This is harmless and standard R. It does mean `data_unknown_argument`
   only catches names that are not prefixes. No change needed; noted
   because `...` was added for the planned-table check.
10. **Test gaps besides S2:** no test of the round trip
    `identical(do.call(opal_data, unclass(d)), d)`. It holds today: I
    verified it with and without a default season table, and it gives no
    messages the second time. #239's identity round trip will depend on
    it, so pin it with a test. Also no zero-row test for `catch`/`compositions`
    (verified to work), and no test that the default-units message names
    only the defaulted fleets when some have units.

## The six message ids not in the spec catalogue

| Id | Assessment |
|---|---|
| `data_column_type` | Needed: spec §1 states types but 9.1 has no id for a wrong one. It is overloaded three ways: a table that is not a data frame, a column of the wrong kind, and a season out of range (nit 5). Keep the first two and move the third. |
| `data_missing_value` | Needed: §3 says "NA: no" for keys, and 9.1 has no id for that. Good. |
| `data_comp_sex` | Needed for the reserved `sex` column. Parallels `data_comp_type`. Good. |
| `data_default_units` | Fills a gap in the spec: §3.1 defaults fleet units "from catch" and §3.2 defaults catch units "the fleet's units", which is circular when neither is given. A message (M) per principle 3 is right. The spec should state the `"weight"` default. |
| `data_index_mixed` | Needed: "one catchability per series" implies one fleet and one unit. It covers two conditions with different fixes. Consider `data_index_units_mixed` and `data_index_fleet_mixed`, parallel to `data_units_mixed`, so a caller can catch one. |
| `data_unknown_argument` | Exists only because the signature adds `...` (not in §6.1). `...` is needed to raise `data_table_planned` (§3.6). The spec signature should show `...`. Good. |

All six are user-visible classes (`opal_<id>`). Add them to CONFIG-SPEC 9.1
before #239 starts copying the pattern, so later PRs cite the spec rather
than this PR's notes.

## Design questions (non-blocking; DESIGN.md §2, 6, 7, 8)

1. **Mixed time resolution in one fleet and year** (verified). One fleet in
   2001 can have an annual catch row, a month-3 row and a season-1 row,
   all accepted (`data.frame(fleet = "LL", year = 2001, month = c(NA, 3, NA), season = c(NA, NA, 1), ...)`).
   Their keys differ, but the times overlap, so the catch is likely
   counted twice. The same holds for a month that falls inside a season
   row. This is a property of the data, not of the configuration (it does
   not depend on dt), so `opal_data()` is the natural place for at least a
   warning (`data_time_overlap`, W). The alternative is a spec rule (§4.3)
   that #239 applies. It needs a decision before #239 splits and aggregates
   catch.
2. **Re-validating an edited `opal_data`.** Invariant 10 lets users edit
   `dat$catch` directly. Today the only re-validation is
   `do.call(opal_data, unclass(dat))`. It is idempotent: identical, and
   silent the second time (verified). `opal_data(dat)` errors ("`fleets`
   must be a data frame, not opal_data"). Suggest the same contract
   `opal_config()` has in §6.1: `opal_data(<opal_data>)` validates and
   returns it `identical()`. Alternatively, an internal
   `.opal_data_validate()` that #239/#244 call, so they do not each
   reinvent `do.call()`.
3. **Plus groups and open bins.** Bins must be finite and contiguous, so a
   length plus group is a finite last bin. Whether that last bin is a plus
   group (as in SS3 and 0.2.0's `len_upper`) is then configuration (tail
   pooling, §5.10). Say so in the `compositions` docs and the spec, or
   allow `bin_upper = Inf` for the last bin of a sample.
4. **`indices` has no `sex` (reserved) column, and `compositions` has no
   `area`.** Compositions reserve `sex`. Indices cannot express a
   sex-specific index (e.g. a female spawning-biomass survey). Area comes
   only through `fleets$area`. That is consistent if "an index's area is
   its fleet's area" holds. With D2 reserving partitions in v7, check
   whether `indices.sex` should be reserved now. Adding a column later is a
   contract bump; the table layout is a public interface (§7 "Interfaces").
5. **Age compositions.** `type` is `length`/`weight` only. `ages` in
   `.opal_data_planned` (`R/opal-data.R:38`) maps to "Conditional
   age-at-length", so a user who passes plain age compositions is told that
   CAAL is planned. Decide whether plain age compositions are a future
   `type = "age"` (room exists in the column) or a planned table. Adjust
   the message for `ages` either way.
6. **Fishery units may be NA** (notes decision 3, a deviation from §3.1's
   "survey: yes"). #239 and #242 must not assume that every fishery has
   units. Record this in the spec.
7. **Legacy dating in the test helper.** `helper-opal-data.R:11-14` dates
   0.2.0 step `y` at the first month of its step (1, 4, 7, 10). By §4.1
   (month midpoints), month 1 in a quarterly model sits at `f = 1/6`, not
   at the step's middle. That does not matter for this PR's counts. #242's
   adapter should not copy the helper without choosing the month (or a
   season table) that reproduces 0.2.0's observation timing.
8. **Condition design for #239+.** `R/conditions.R` is small and fits
   principle 2. Classes `opal_<id>` plus `opal_condition`, `call = NULL`,
   and `id` as a field are a good pattern. `.opal_warn()` is unused so far
   (fine; #239 will need it). The ids `config_*` / `setup_*` will give
   classes like `opal_config_*` and `opal_setup_*`, which sit next to the
   object classes `opal_config` and `opal_setup` without colliding.
   Reserve the rule "a condition id is never a bare table or object name".

## Checked and found clean

* **Spec texts:** every 9.1 id is raised by the code with the catalogue
  text (placeholders filled as specified). Every 9.1 id and every one of the
  six additions has a test that triggers it by class (cross-checked by
  script).
* **Stored shape:** five tables in spec column order, `data.frame` class
  (data.table key/selfref, tibble and grouped-tibble attributes dropped:
  verified), integer time columns, `cv` dropped after conversion, zero-row
  tables with all columns (`opal_data()` and each empty input: verified).
* **Time:** annual, monthly and seasonal rows and their mix within a
  table; default season table (equal seasons from January, message), given
  season tables (non-contiguous, December in season 1); unknown, uneven and
  overlapping seasons; `Date` and character years rejected.
* **Generalised compositions:** each sample on its own bins; unsorted rows
  within a sample; length and weight samples at one time are separate;
  sexes separate; float edges (`0.1 + 0.2`) accepted, 0.01 gap rejected;
  large edges (1e6) accepted.
* **Factors:** numeric levels to numbers; text levels in numeric columns
  are rejected naming "factor".
* **Indices:** `cv` and `sd_log` row-wise mix (verified); both in one row, neither, zero, NA → `data_index_sd`; zero-row
  indices without either column.
* **Large input:** 400,000 composition rows, 40 fleets: `opal_data()`
  3.4 s, `summary()` 0.4 s, `print()` 0.2 s.
* **Downstream:** no existing file changed except `NAMESPACE` (three S3
  methods and one export) and `_pkgdown.yml` (new "Observation data"
  section listing both Rd topics). `roxygen2::roxygenise()` on a copy of the
  head leaves the tree unchanged, so the committed Rd/NAMESPACE match.
  No "Update documentation" commit on the fork branch. Both Rd examples
  run. No internal helper name collides with existing `R/` code or other
  test helpers.
* **Tests:** `test-opal-data.R`: 47 expectations, 0 failures, 0 skips. No
  `options()` or environment-variable changes and no RNG use by the tests
  (state identical before and after with a seed set). No files written,
  no `setwd()`. Mutation sample: 26 of 30 killed (S2 lists the survivors).
* **Design:** no assumed dt or season count (seasons from the data or the
  table; months 1-12 only); no model indices in the stored object
  (invariant 8); names, not positions, in every message; reserved `area`
  and `sex` columns present; the planned tables are rejected by name
  (§3.6).

Not done: the full package test suite and `R CMD check`. The diff touches
no existing code path, and the worker reports both clean at this head.
