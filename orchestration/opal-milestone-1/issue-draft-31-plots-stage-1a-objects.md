Plots for configured models: calendar time, seasons and names; three-model comparison in the IO yellowfin article

Part of milestone "Configuration contract and stage 1a".

## Problem

The plot functions read the 0.2.0 data list. For a model built with the configuration interface, the stage 1a adapter passes the engine one season per model step (`n_season = 1`) and step numbers as years. So in the IO yellowfin article (`io-yft-new-interface`):

* `plot_cpue()` puts the four quarterly index observations of each year in one panel at the same x. The predicted line zigzags through the quarters, and the facet strips show engine numbers ("1 / 17 / 1": season, fishery, index) instead of names.
* `plot_biomass_spawning()` labels model steps 0-256 as "Year". The other functions that build time from `first_yr:last_yr` will do the same.
* The article compares the refined model with opal 0.2.0's fit C2 only in a table. One plot of the three models (part 1, the refined model, and C2) would show it better.

## Proposed

1. For a configured model (an object made through `opal_setup()`), the plot functions take time, season and names from the configuration and the observation tables:
   * the x axis is calendar time (the start year and `dt`);
   * `plot_cpue()` gives one panel per season, or per catchability version, with the index and season named in the strips, and the predicted line drawn within each season;
   * fleet and index names replace engine numbers in all strips and legends.
   0.2.0 objects plot as before.
2. Check every exported `plot_*()` function for the same step-as-year and engine-number labels, and fix them, or list the ones left for stage 1b with a reason.
3. In `io-yft-new-interface.qmd`:
   * one `plot_biomass_spawning(list(...), labels = )` call overlays the part 1 model, the refined model and C2. C2 is built from `io_yft_data` with C2's cached parameters, with no fit. Do the same for recruitment if it reads well;
   * the CPUE plot shows the four quarters;
   * re-render.

## Acceptance

* Tests on a small configured model with seasons:
  * the time axis is calendar time;
  * `plot_cpue()` has one panel per season with named strips;
  * strip and legend labels are names.
  A 0.2.0 object plots as before, which `vdiffr` snapshots can check, if they are already in use.
* The article renders with the overlay and the per-quarter CPUE plot.
* NEWS entry.
