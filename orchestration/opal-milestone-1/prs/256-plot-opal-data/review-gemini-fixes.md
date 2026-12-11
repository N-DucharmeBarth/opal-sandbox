# #256 (PR #257): fixes from the user's Gemini review (2026-12-11)

The review ran on 530c6d8 (before the rebase; same code as e0bddc3). The
orchestrator checked each finding against the code. Line references are to
`R/plot-opal-data.R` there. Make these changes on `256-plot-opal-data`
(PR #257 updates itself).

## Fix

1. **"for the chosen fleets" inverted.** `.opal_plot_why()` tests
   `nrow(data$fleets)`; record whether `fleets` was given
   (`filtered = !is.null(fleets)`) and use that. Assert the message texts.
2. **Catch bar width.** `geom_col()` without a width spans gaps between
   years (2000 and 2005 give 4.5-year bars). Fix the width to 0.9 of one year.
   Test that the bar extents are within one year (`ggplot_build()`).
3. **Fleet labels.** Empty labels fall back to the fleet name like NA;
   disambiguation of duplicated labels must give unique labels even when
   the result collides with another fleet's label (fall back to
   `make.unique()`), so `factor(levels = labels)` never fails. Test the
   review's case (labels Longline, Longline, "Longline (a)").
4. **`fleets` argument.** Must be character (or factor) without NA, else a
   classed `plot_fleets` error (names only: invariant 9). With an empty
   fleets table say "the fleets table is empty". Fix `.opal_enumerate()` in
   `R/conditions.R` so `character(0)` gives "" (check the length before
   pasting quotes); this one-line change to `R/conditions.R` is allowed.
5. **Tests (surviving mutants).** `d$fleet_label` instead of the partial
   `d$fleet`; a second numeric row in the bubble test (row-relative size);
   assertions for row order in availability, title wrapping over 25
   characters, whole-year breaks, the no-data message text and
   `.opal_scale_colour(9)` using turbo.
6. **`type` default and dots.** `type = c("availability", "catch",
   "indices", "compositions", "mean_size")` in the signature (as other opal
   plot functions) with `if (missing(type)) type <- "availability"`, and a
   strict single-value check otherwise (a length-5 vector is an error).
   Unknown arguments in `...` raise a classed `plot_unknown_argument`
   (opal_condition) instead of rlang's error.
7. **Panel order.** Composition panels ordered by fleet (fleets table
   order), then type (length, weight), then sex; index panels by fleet then
   first appearance of the series (factor, not alphabetical: index_10 after
   index_2).
8. **Year breaks on catch.** Catch x is an integer year: breaks are whole
   years only (fall back to the years present). Single-year series in the
   other types: no fractional ticks either (whole years when the span is
   under two years and covers one calendar year).
9. **mean_size levels.** `droplevels()` on `fleet_label` before plotting.
10. **Prepare only what `type` needs** (all three tables for availability,
    one otherwise).
11. **Composition edges.** Replace `signif(edge, 10)` snapping with a
    tolerance relative to the smallest bin width, so narrow valid bins are
    kept.
12. **Zero catch.** `"catch"` drops zero rows like availability (zero and
    missing both mean no catch); with nothing left, `plot_no_data`.

## Readability (from the design questions; do these too)

13. Index bubbles in availability at a mid size (about 0.4 of the maximum),
    not the maximum, so quarterly series show gaps.
14. Gold on white is weak: in the brand order keep gold away from small
    points and legends where possible (e.g. teal, navy, coral, midblue,
    gold, aqua), or draw points with a thin darker outline; check the
    legend dots are visible.
15. `mean_size` points with `alpha = 0.7`.
16. Composition bars: no border (or a border in the fill colour) when a
    panel has many bins, so fine bins keep their colour.
17. Axis titles: compositions x "Length" / "Weight" per panel type ("Size"
    if mixed in one panel cannot happen: panels are per type); catch and
    composition y axes start at 0 with no padding below
    (`expansion(mult = c(0, 0.05))`), indices from 0 as `plot_cpue()` does.

## No change (record in notes as follow-ups)

* Per-sex normalisation of compositions (sex ratio not shown): keep; a
  joint sex-by-length view is a later option.
* Areas (stage 11b) and planned tables in availability: later.
* Wrapping seasons: availability/indices place them in the previous year,
  catch sums by the row's year. Settle with #239 (follow-up there).
* Unit conversion of catch and bins: #255 (after this PR merges).
