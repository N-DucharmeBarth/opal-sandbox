# #238 opal_data(): pre-PR review

* Branch `238-opal-data` @ `5269236` (fork), base `upstream/dev` @ `0016794`
  (`git diff upstream/dev...5269236`: 8 files, +1457, all new code apart from
  NAMESPACE and `_pkgdown.yml` additions).
* Contract: `dev/CONFIG-SPEC.md` §1, §3, §6.1, §9.1; `dev/DESIGN.md` §2, 5.7, 6-8.
* Reviewer: report only. Environment: R 4.6.2, opal deps from `renv.lock`,
  roxygen2 8.1.1, `pkgload::load_all()` of the branch.

**Counts: 0 blocking, 2 should-fix, 8 nits, 8 design questions.**

## Blocking

None.

## Should-fix

### S1. Infinite catch and index values are accepted (verified)

`R/opal-data.R:447` (`bad <- is.na(catch$value) | catch$value < 0`) and
`R/opal-data.R:495` (`bad <- is.na(indices$value) | indices$value <= 0`) do
not check `is.finite()`. Composition counts (`:555`) and `sd_log` (`:505`) do.

Reproduced: `opal_data(catch = data.frame(fleet = "a", year = 2000:2001,
value = c(Inf, 1), units = "weight"))` returns an object with catch `Inf`, and
the same happens for an index value `Inf`. Downstream, the setup or engine
would fail far from the input (a catch of `Inf` gives a non-finite objective,
which breaks invariant 1's "`obj$fn(obj$par)` stays finite" for a reason that
belongs to the data). It is also inconsistent with `count`.

Fix: add `| !is.finite(...)` to both, keep the ids `data_catch_negative` and
`data_index_value` (the text could say "negative, missing or infinite";
that is optional, since the spec text is fixed), and add one `Inf` case to each
test.

### S2. One index series can mix units (and fleets) (verified)

`R/opal-data.R:482-520` checks units per row, but nothing checks that a
series (`index`) has one `units` value. Reproduced:
`opal_data(indices = data.frame(index = "i", fleet = "a", year = 2000:2001,
value = 1, sd_log = 0.2, units = c("weight", "numbers")))` is accepted. A
series has one catchability (spec §3.3, "one catchability per series"), so a
series half in biomass and half in numbers cannot be fitted. Catch has the
matching check (`data_units_mixed`, one unit per fleet), and indices do not.
The same applies to a series with rows from two fleets (also accepted). The
worker's notes list that case as left to configuration, but the spec has no
setup id for it in §9.4.

Fix (pick one, say which in the PR text): (a) raise `data_units_mixed` (or a
new id, e.g. `data_index_mixed`: "Index '{index}' has rows in both weight and
numbers (or from fleets {fleets}); use one per series.") with a test, and add
it to the catalogue additions; or (b) record both checks as deferred to
`opal_setup()` (#243) and add a §9.4 id in the follow-up spec docs change.
I recommend (a) for units, because this is a property of the observations alone.

## Nits

1. **Unknown or unnamed extra arguments raise a plain `simpleError`**
   (`R/opal-data.R:170`, `:179`), not an `opal_condition` (verified:
   `class(tryCatch(opal_data(catches = x), error = identity))` is
   `simpleError`). Every other message is classed, and #239+ will reuse the
   pattern. Suggest an id (e.g. `data_unknown_argument`) or at least the
   `opal_condition` class through `.opal_abort()`.
2. **The `data_comp_empty` row-name test does not catch its own code**
   (verified by mutation: deleting `row.names(comps) <- NULL` at `:574` leaves
   every test passing). The test drops the last sample, so the kept rows are
   already `1:3`. Drop a leading sample (put the zero sample first) so the
   assertion at `test-opal-data.R` ("data_comp_empty") can fail.
3. **A year above `.Machine$integer.max` is stored as double** (verified:
   `year = c(3e9, 2001)` gives `num` in `dat$catch$year`).
   `.opal_data_integer()` (`:260-265`) leaves it double, and
   `.opal_data_check_time()` accepts it as whole. The schema says `int`.
   This edge is harmless in practice, but a `data_year` range check (e.g.
   outside 1-9999) costs one line.
4. **A factor `year` is reported as "not character"** (verified:
   `` `catch`$year must be whole numbers, not character. ``). The factor is converted to text
   first (`:241`), so the message names the wrong class. Name the original
   class, or convert factors whose levels are whole numbers (common from
   `read.csv(stringsAsFactors = TRUE)`).
5. **`data_season_unknown` for a non-whole or zero season with no season
   table** (`:300-305`) says "which is not in the season table" when no table
   was given (verified: season 1.5). `data_column_type` ("must be whole
   numbers from 1"), as the seasons table itself uses at `:340`, would be
   clearer.
6. **A zero-row `indices` without `sd_log`/`cv` columns raises
   `data_index_sd`** (verified; `:199`). Other zero-row tables pass. This is
   harmless, but it is inconsistent; skip the check when `n == 0`.
7. **`print()` says "years 2002"** for one year (verified in the example
   output). Also, `summary()` stores `seasons` (`:670`), which
   `print.summary.opal_data()` never shows. Use it or drop it.
8. **The `opal_data` example sets `catch$units` on a separate line after
   building the tables** (`R/opal-data.R:139`, `man/opal_data.Rd`). Put
   `units = "weight"` in the `data.frame()` call, or drop it to show the
   `data_default_units` message on purpose.

## Design questions (DESIGN.md §2, 6, 7, 8; not blocking)

1. **The four added ids.** All four are justified, and I recommend adding them to
   CONFIG-SPEC §9.1 in the follow-up docs change:
   * `data_column_type`: needed by §1 (types). It is also used for a
     non-data-frame table and for bad season numbers in the season table.
   * `data_missing_value`: needed for the "NA: no" columns of §3 that have no
     other id (fleet, index, type, bin edges, season table). NA years, catch
     values, index values and counts go to their own spec ids, which is right.
   * `data_comp_sex`: the reserved `sex` column needs a closed set now so
     that v7 data stay valid when sex partitions arrive.
   * `data_default_units`: this is a real spec gap. §3.2 says catch `units`
     "NA: no, default the fleet's `units`", and §3.1 says the fleet's units
     default "from `catch`", so with neither given the spec is circular.
     Defaulting to `"weight"` with a message satisfies principle 3. §3.1/3.2
     should state it.

   Also for the spec: `data_index_sd` is reused with different text when
   neither column exists ("Indices need one of ..."), and `data_year` covers
   missing years. Both are reasonable, but record them in §9.1.
2. **The -1 catch in `wcpo_bet` / `opal_baseline` (fleet 12, step 265).** I
   agree with rejecting it in `opal_data()`: §3.2 says `>= 0`, and the 0.2.0
   engine treats it as no catch (`R/dynamics.R` removes catch only where
   `catch_obs_ysf > 0`; `R/model.R:258` tests `sum(...) <= 0` per fleet, and
   fleet 12 has 260 positive steps, so it is unaffected). For #242: (a) the
   §8.2 line "non-zero entries of `catch_obs_ysf`" should read "positive
   entries"; (b) the identity check must still reproduce the -1. Either the
   legacy record keeps the original `catch_obs_ysf`, or the adapter's
   identity is defined up to `pmax(catch, 0)`. The second changes what
   `opal_validate()` compares (`R/opal-validation.R:59` uses `catch_obs_ysf`
   directly) and what `plots.R:45` draws, both trivially. (c) Cleaning the
   bundled data (-1 to 0) would be a data change under invariant 4's
   protocol; I don't recommend it in 1a. The worker's helper
   (`helper-opal-data.R`, positive entries) is consistent with (b).
3. **Annual and monthly catch rows for the same fleet and year are both
   accepted** (verified: `month = c(NA, 3)` for one fleet-year). That is a
   likely double count, or a deliberate "annual total plus a monthly
   breakdown". Neither §3 nor §9.4 says which. A setup message (§9.4) or a
   `data_*` warning should decide it before #240 (calendar) uses it. The same
   question applies to indices and compositions.
4. **Plus-group bins.** `bin_upper = Inf` is rejected as `data_comp_bins`
   (verified). §7 lists generalised size compositions on their own bins. If
   an open last bin (SS3/MFCL plus groups) is wanted later, decide now
   whether it is `Inf` in the data or a likelihood setting (tail pooling,
   §5.10), so that the data contract doesn't change.
5. **`sex` as a closed set versus the partition table (D1).** Under D1,
   partitions are rows of a partitions table. Should composition `sex` stay
   `"female"`/`"male"`/NA (a data property, independent of the model), or
   later reference partition names? The closed set is the safer v7 choice,
   but it should be stated in §3.4.
6. **`area` is free text and unchecked** (`fleets$area`). Compositions and
   indices get their area through the fleet. Does that hold for "any number
   of areas" (§7) when a fleet fishes in several areas, or does a later
   contract need `area` on `catch`/`compositions` rows? It is worth one line
   in §3.1 or §11.
7. **Fleets whose only compositions are dropped as empty stay in `fleets`**
   (verified: they are typed `"survey"`, with no data). This is probably
   right (`fleets` lists what was named), but `opal_config()` (#239) will
   then build selectivity for a fleet with no data. Should #239 warn about
   that?
8. **Condition style.** `R/conditions.R` uses base conditions (no
   rlang/cli dependency), with `call = NULL`, `id` and the class
   `opal_<id>` plus `opal_condition`. This is good for #239+. Errors are not
   collected (the first failing check aborts), so a user with several
   problems fixes them one call at a time. Principle 3 is satisfied, but
   decide before #243 whether setup validation (§9.4) should collect
   messages, and keep the two consistent.

## Checked and found clean

* **Tests**: `test-opal-data.R` passes (156 expectations, 0 failures and
  0 skips here; tibble and data.table installed). It takes ~8 s with the
  bundled models.
* **Mutation sample (15)**: removing the duplicate check, time-both,
  bin gap, `upper <= lower`, label default, sex set, cv drop, empty-sample
  drop, uneven seasons, fleet units in `data_units_mixed`, the default-units
  message, the index-fleet check, the season overlap check and the
  both-cv-and-sd check each fails its test. The one survivor is nit 2.
* **Leaks**: no option or env-var changes by the tests (only data.table's
  options at package load), RNG state unchanged, no temp files, working
  directory unchanged, checkout clean.
* **Catalogue coverage**: every §9.1 id and the four additions has a test
  with `class = "opal_<id>"`, and messages match the spec texts.
* **Edge cases (verified)**: zero-row tables and an empty call (every column,
  spec order, typed), one fleet, NA and logical-NA columns, all-NA `sex`, tibble and
  data.table inputs (stored as plain `data.frame`, no `.internal.selfref`),
  factors to text, annual/monthly/seasonal time and their mix, the default
  and given season tables (partial month coverage allowed, unused tables
  kept), own bins per sample with row order irrelevant, the relative bin
  tolerance at small weight edges, NA fleet or index names, NaN catch, `Inf`
  counts, a survey with catch, fleet-table reordering (identical catch
  table), and a fleet given with type NA defaulted from catch.
* **Downstream**: no existing R file changed; new internals (`.opal_abort`,
  `.opal_warn`, `.opal_inform`, `.opal_enumerate`, `.opal_na`, ...) do not
  collide with existing names (`.opal_warn_tempered` etc. are distinct).
  NAMESPACE adds only `opal_data` and three S3 methods.
* **Roxygen**: `roxygen2::roxygenise()` (8.1.1) on a copy of the branch
  gives no diff, so `document.yaml` should not commit.
* **pkgdown**: `pkgdown::check_pkgdown()` reports no problems.
  `print.opal_data` is covered through `summary.opal_data.Rd`.
* **Examples**: both Rd examples run (with the `data_index_cv` message).
* **Spec conformance**: signature as in §6.1 (plus `...` for planned
  tables), columns, types, keys, defaults (fleets from first appearance;
  type from catch rows; label = fleet; index units `"numbers"`; cv to
  sd_log), and the planned-table error (§3.6) are as specified.
  DESIGN.md §5.7's table (`CV`, "fishery or index") is older wording;
  CONFIG-SPEC wins, as the notes say.
* **Design**: no step length, season count or model index is assumed
  (invariant 8). `sex` and `area` are reserved and stored, and the reserved
  tables have names and messages. No integer codes (invariant 9). Fleet
  terms are consistent with the spec.
* **The -1 catch** in the bundled data is confirmed at `[265, 1, 12]` in both
  `wcpo_bet_data` and `opal_baseline_data`.
