# #256 plot.opal_data(): pre-PR review

Reviewer session, 2026-12-11. Diff `8b433b7...3fde39e` on the fork's
`256-plot-opal-data` (5 files: `R/plot-opal-data.R`, the test file, the Rd,
`NAMESPACE`, `_pkgdown.yml`). The branch has since moved to `ab45ae1`
(wrapping seasons); that commit was checked too, as far as it touches B1.
Line numbers are `R/plot-opal-data.R` at `3fde39e` unless stated.
Checked in R 4.6.2 (sandbox `install-r-opal.sh`), opal loaded with
`devtools::load_all()`; edge-case plots rendered and looked at.

Counts: blocking 1 (already fixed on the branch by `ab45ae1`), should-fix 5,
nit 6, design questions 6.

## Blocking

### B1. Seasons wrapping the year end are placed in the wrong part of the year (fixed by `ab45ae1`)
* `R/plot-opal-data.R:119` (`tapply(..., mean)` over the season's months).
* Scenario: `seasons` with season 1 = Dec, Jan, Feb. Rows of season 1 are
  placed at `year + 0.375` (mid-May), after season 2 (Mar-May, `0.292`).
  Verified: times printed `2000.375 2000.292 2000.542 2000.792` for seasons
  1-4.
* `ab45ae1` replaces this with `.opal_season_midpoint()`, which puts DJF at
  mid-January (verified `0.5` months). Resolved, but see S1.

## Should-fix

### S1. `ab45ae1`: a season of non-consecutive months is moved into the previous year
* `R/plot-opal-data.R:129-137` at `ab45ae1` (`.opal_season_midpoint()`).
* Scenario: any season whose months are not one run, which `opal_data()`
  accepts (verified: `seasons = data.frame(season = c(1,1,2,2), month = c(1,7,4,10))`
  builds). The wrap test `diff(range) + 1 > length` is true for every gap,
  not only a wrap, and `start[1]` is then the first month, so all months are
  shifted by -12. Verified midpoints (in months from the start of the row's
  year): `{1,7}` -8.5, `{4,10}` -5.5, `{11,1}` -6.5, `{12,1,2,6}` -1.25.
  At `3fde39e` these were inside the year; at `ab45ae1` they are plotted in
  the year before.
* Fix: shift only when the months form exactly one circular run
  (`length(start) == 1L`); otherwise keep the plain mean of the midpoints
  (or a circular mean). Add `{1,7}` and `{11,1}` to the test of `ab45ae1`.
  The rule stays provisional until #239, as the comment says.

### S2. Catch lines bridge missing periods and changes of resolution
* `R/plot-opal-data.R:196` (`geom_line()` grouped by fleet only).
* Scenario 1 (verified, rendered): catch in 1990-1995 and 2005-2010; the
  line runs flat across 1996-2004. CONFIG-SPEC §3.2 says a missing row means
  no catch, so the line asserts catch that the data say did not happen.
* Scenario 2 (verified, rendered): one fleet with an annual row (2000,
  1200 t) and monthly rows (2001, 100 t each). One line joins them, which
  reads as a 90 % collapse; it is a change of time resolution.
* Fix: group the line by fleet and resolution (monthly, seasonal, annual)
  and break it where a period is missing (a run id per fleet:
  consecutive periods at the row's resolution), or draw points only with
  `geom_segment()` between consecutive periods. Mixed resolutions within a
  fleet could also get a shape per resolution. Test: the layer data has
  one group per run.

### S3. Availability: quarterly points overlap, and small observations vanish
* `R/plot-opal-data.R:180-188` (relative size, `scale_size_area(max_size = 4)`).
* Scenario 1 (verified on io_yft, the worker's `ioyft-availability.png`):
  quarterly points 0.25 years apart at up to size 4 merge into a band; rows
  read as a continuous smear and gaps of one quarter cannot be seen.
* Scenario 2 (verified, rendered): catch 0, 10, 0, 1000, 1 in one row; only
  1000 is visible. `size` relative to the row's maximum in area makes any
  observation under ~1 % of the maximum invisible, so the plot hides data it
  exists to show (fleet_14 and fleet_03 catch in io_yft are nearly
  invisible for decades).
* Fix (prototyped, renders well on io_yft): draw each observation as a tile
  spanning its own period (`width` 1/12 for a month, the season's months/12,
  1 for annual; `height` 0.8), shaded by `0.2 + 0.8 * sqrt(relative size)`
  (alpha or a fill gradient) so every observation is visible and the
  resolution of each row shows. Zero catch could be left out or drawn as an
  outline. If points are kept: `scale_size(range = c(0.6, 3))` and a
  minimum size, and a smaller `max_size` when observations are closer than
  a year.

### S4. Composition facet titles are clipped
* `R/plot-opal-data.R:248` (`"%s, %d %s"`), `:255` (`facet_wrap`).
* Scenario (verified, `ioyft-compositions.png`): "fleet_04: length, 151
  samples" is cut at both ends with four columns at 9 in width; real labels
  ("Longline Japan (NW): length (female), 151 samples") will be worse.
* Fix: put the sample count on its own line
  (`"%s\n%d %s"`) and add `labeller = label_wrap_gen(width = 25)` to
  `facet_wrap()`; prototyped with the labeller alone, which removes the
  clipping but breaks "151 / samples" awkwardly, hence the explicit line.
  The same labeller is worth adding to the indices panels (title includes
  series, fleet label and units).

### S5. Tests pass with six of twelve sampled mutants
Mutation sample against `test-plot-opal-data.R` (each mutant applied alone,
failures counted):

| Mutant | Fails |
|---|---|
| month midpoint `m/12` instead of `(m-0.5)/12` | 1 |
| duplicated labels not disambiguated (`:100`) | **0** |
| density not divided by width (`:240`) | 3 |
| availability size not made relative (`:180`) | **0** |
| `fleets` filter ignored (`:102` in `prepare`) | 3 |
| index interval 1 sd instead of 1.96 (`:207-208`) | **0** |
| no `plot_no_data` message | 9 |
| counts not spread by width, `count / n_cell` (`:236`) | **0** |
| mean size from `bin_lower` not the midpoint (`:144`) | **0** |
| sexes not added in availability (`:165`) | **0** |
| season time `min` instead of `mean` | 1 |
| annual at 0 instead of 0.5 | 1 |

Add, each one line or two: the two-sample pooling test checks the densities
(`c(10, 20, 30, 40, 80)` edges; expected values by hand); `plot(dat, "indices")$data$lower`
equals `exp(log(v) - 1.96 * sd_log)`; mean size of a one-sample composition
equals the midpoint-weighted mean; availability `size` is 1 for the largest
in each row and the sexed composition gives one row per time; two fleets
with the same label give two distinct levels.

## Nits

* N1 `:70-73`: the error reads "type must be one of 'availability', ...
  and 'mean_size'": "or" before the last. `plot(dat, "comp")` is an error,
  where `match.arg()` (used elsewhere in opal) would accept it; either is
  fine, but say which in the docs.
* N2 `:69`: `...` is swallowed silently: `plot(dat, "catch", fleet_name = "x")`
  plots everything with no warning (verified). `rlang::check_dots_empty()`
  (rlang is already imported for `.data`) or a classed warning
  `opal_plot_dots`.
* N3 `pretty_breaks()` on short spans gives fractional years ("2002.2",
  `example-mean_size.png`). Fine for sub-year data; for spans over two years
  integer breaks read better (`breaks = function(l) { b <- pretty(l); if (diff(l) > 2) b[b == round(b)] else b }`).
* N4 Labels repeat or are vague: y "Catch" under panel "Catch (weight)";
  compositions x "Size (length or weight, as in the data)" for panels that
  already say length or weight. Use per-panel units when #255 lands; until
  then y = NULL on catch would do.
* N5 Capitalisation differs: availability rows "Length composition",
  composition panels "fleet: length", mean-size panels "Mean length".
* N6 Availability rows "fleet | Catch" repeat what the colour says; a
  `facet_grid(fleet_label ~ ., switch = "y")` with kinds as rows inside
  would halve the label width (optional; ties in with S3).

## Design questions (non-blocking; DESIGN §2, 6, 7, 8)

* Q1 Pooling (`:236-240`) adds counts over samples, so samples weigh by
  their total count, and the picture depends on whether the user gives
  counts or per-sample proportions (CONFIG-SPEC §3.4 allows pseudo-counts).
  Verified as documented. Alternative: average the per-sample densities
  (each sample weight 1), independent of count scale. Either way the help
  should say "samples are weighted by their total count".
  Pooling itself is honest: area sums to 1 (verified), and a coarse sample
  spread evenly over finer cells is stated in the docs (verified on a
  10-cm sample plus a 50-cm sample: the 50-100 cm mass is flat).
* Q2 §7 "no hard-coded single sex, area": `fleets$area` is ignored. With
  several areas, rows and panels could be grouped or faceted by area. Sex
  is handled with a special `"combined"` value; when the partition axis
  (D1) arrives, faceting should come from the data's partition columns
  generically, not from a named `sex` column.
* Q3 §7 "data types to leave room for": the availability kinds are a fixed
  vector (`:150`, catch, index, length, weight). Conditional age-at-length,
  tags, genetics and covariates will each be a new `opal_data()` table; a
  small per-table registry (kind label, time columns, size column) would let
  each plug in with one entry.
* Q4 Catch at mixed resolutions in one panel compares monthly and annual
  totals on one axis (see S2). Option: a panel or line type per resolution,
  or an `aggregate = "year"` argument that sums to calendar years.
* Q5 Calendar versus model year: seasons wrapping the year end and
  `year_start_month` (#239) will decide which year a DJF row belongs to;
  `ab45ae1`'s helper notes this. The plot should follow CONFIG-SPEC §4.1
  when #239 lands (calendar time, not model years), so a test pinned to
  §4.1's table would catch drift.
* Q6 Units (#255): axis and panel labels say "weight"/"numbers"; with
  named units the labels can carry "t", "1000 fish", "cm", "kg".

## Checked and clean

* Alignment of `tapply(..., sample, ...)` with first-appearance rows
  (`:143`, `:145`): `.opal_comp_sample()` numbers samples in order of first
  appearance, so the vectors line up (verified).
* `NAMESPACE`: only `S3method(plot,opal_data)`; base `plot` not masked or
  re-exported. `tools::checkS3methods()` reports nothing.
* `devtools::document()` at `3fde39e` leaves the tree unchanged (roxygen
  output as committed).
* `pkgdown::check_pkgdown()`: "No problems found" (run on a copy with the
  `articles` section and vignettes removed, because the R `quarto` package
  is absent here; the same error occurs on the base `8b433b7`, so it is not
  this PR's). The reference index lists `plot.opal_data`.
* Rd example runs with no warnings. No new dependencies (ggplot2, rlang
  `.data`, scales `pretty_breaks` already imported).
* Tests: 8 blocks pass; no devices left open, no options changed, no files
  written (`Rplots.pdf` absent).
* Edge cases, each building with `ggplot_build()` without warnings: empty
  `opal_data()`; one fleet; annual only; mixed resolutions; sexes plus
  unsexed; length and weight together; `NA` labels (fleet name used);
  duplicate labels (disambiguated as "Same (a)"); `fleets = character(0)`
  (message "for the chosen fleets"); factor `fleets`; unknown fleet (classed
  `opal_plot_unknown_fleet`, lists known fleets); `type` vector or `NA`
  (classed `opal_plot_type`).
* Messages and errors are classed `opal_plot_*` via `.opal_abort()` /
  `.opal_inform()`, consistent with `opal_data()`'s `opal_data_*`.
* Large data: 30 fleets x 74 years x 12 months, catch 26,640 rows and
  compositions 2.6 million rows: building the plot object 0.6-5 s per
  type, `ggplot_build()` under 0.5 s (`opal_data()` itself 33 s).
* `opal_data()` already rejects non-finite bin edges, non-positive index
  values and missing counts, so `log()`, widths and densities cannot meet
  `Inf`/`NaN` here.
