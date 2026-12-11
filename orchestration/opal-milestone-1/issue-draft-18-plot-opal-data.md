Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §2 principle 3, §5.7).

## Goal

A `plot()` method for `opal_data` objects (#238), so users can see what observations they have, when, and how they look, before any model is configured. opal's existing plots (`plot_catch()`, `plot_cpue()` in `R/plots.R`) work on fitted objects and model-indexed data lists, not on calendar-time tables, and nothing shows data availability.

## Scope

`plot.opal_data(x, type = c("availability", "catch", "indices", "compositions", "mean_size"), fleets = NULL, ...)` returning a `ggplot` object (ggplot2 is already imported):

* `"availability"` (default): one row per fleet and data type (catch, index series, length and weight compositions), time on the x axis at each observation's calendar time (year plus month or season midpoint; annual rows at mid-year); point area by catch magnitude, or by number of samples or total count for compositions.
* `"catch"`: catch by fleet over time, one panel per units (weight or numbers).
* `"indices"`: each index series over time with an interval from `sd_log` (e.g. ±1.96 sd on the log scale), one panel per series.
* `"compositions"`: compositions aggregated over time per fleet, type and sex (proportions by bin, bins drawn at their own edges so variable widths are honest).
* `"mean_size"`: mean length or weight per sample over time, by fleet.
* `fleets` selects fleets by name; labels use `fleets$label`.
* Works with zero-row tables (types with no data are skipped with a message, or an empty plot with a note), one fleet, annual-only data and mixed time resolutions.

## Acceptance

* Each `type` tested on the bundled observations (the #238 test helper's `opal_data` objects) and on edge cases (empty tables, one fleet, annual only): returns a `ggplot`, builds without warnings (`ggplot2::ggplot_build()`).
* Roxygen docs with a runnable example; pkgdown reference index (with `opal_data()`).
* No visual-snapshot dependency added unless opal already uses one.

## Dependencies

#238 (merged). Independent of #239-#247; if the named-units issue merges first, axis labels use the unit names.

## Design note

Principle 3 (users see their data in their own terms: fleet labels, calendar time, their units). Plots read the tables only (invariant 8: no model indices); no assumption of one sex, area or season (§7: facets by sex where present).
