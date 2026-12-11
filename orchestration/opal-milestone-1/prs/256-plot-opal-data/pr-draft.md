# plot.opal_data(): see observations in calendar time (#256)

Stacked on #253 (`238-opal-data`): base the PR on `dev` once #253 has merged (until then the diff includes #253's commits).

## Body

Adds `plot()` for `opal_data` objects, so users can see what observations they have, when, and how they look before any model is configured.

`plot(x, type = c("availability", "catch", "indices", "compositions", "mean_size"), fleets = NULL)` returns a ggplot:

* `"availability"` (default): one row per fleet and kind of data, a point at each observation's time (month or season midpoint, annual rows mid-year), area relative within the row.
* `"catch"`: by fleet, one panel per units. `"indices"`: each series with a 1.96 sd (log scale) interval. `"compositions"`: pooled per fleet, type and sex, bars at the bins' own edges (proportion per unit of size). `"mean_size"`: mean length or weight per sample.
* Fleet labels from `fleets$label`; `fleets` selects fleets; empty tables give a message (`opal_plot_no_data`) and an empty plot with a note.

Reads the tables only (invariant 8); no new dependencies. Tests cover every type on the bundled observations and on edge cases; the reference index lists `plot.opal_data` with `opal_data()`.

New message ids for the spec: `plot_no_data`, `plot_unknown_fleet`, `plot_type`.

Closes #256

## NEWS entry

* New `plot()` method for `opal_data` objects: data availability, catch, indices, compositions and mean size in calendar time, labelled with the fleets' labels (#256).
