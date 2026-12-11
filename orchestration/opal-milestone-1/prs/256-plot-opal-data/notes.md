# #256 plot.opal_data(): notes

* Branch `256-plot-opal-data` (fork), head `3fde39e`, one commit on top of base `238-opal-data` @ `8b433b7` (#253, not merged). `R/opal-data.R` and `R/conditions.R` untouched.
* Files: `R/plot-opal-data.R`, `tests/testthat/test-plot-opal-data.R`, `man/plot.opal_data.Rd`, `NAMESPACE` (S3method), `_pkgdown.yml` (after `summary.opal_data`). No new dependencies (ggplot2, `.data`, `pretty_breaks` already imported).
* Verification: new tests pass (each type on small data, io_yft and wcpo_bet observations, mixed resolutions, sexes, empty tables, unknown fleet/type); full suite: no failures (only the existing prep-wf warnings); `R CMD check --no-manual --ignore-vignettes --no-tests`: 2 NOTEs (`.renvignore`, `head`/`tail` imports), both pre-existing and none in the new code; examples run. `pkgdown::check_pkgdown()` could not run (the R `quarto` package is not installed in this container); instead every non-internal Rd topic was confirmed listed in `_pkgdown.yml`. Vignette build skipped (Quarto packages absent).
* PNGs here: `example-*.png` (the roxygen example, all five types), `ioyft-availability.png`, `ioyft-compositions.png`.

## Decisions
* Time: year + (month-0.5)/12; season = mean of its months' midpoints (a season wrapping the year end is placed at the mean of its calendar months); annual = year+0.5.
* availability: one row per fleet label x kind (catch, each index series, length, weight); point area relative to the largest in its row (index points constant); sexes added together per time. Caption says so.
* catch: lines and points by fleet, panel per units. indices: point and range of exp(log(v) +- 1.96 sd_log), free y per series (panel title: series, fleet label, units).
* compositions: counts pooled per fleet/type/sex over samples; each sample spread uniformly within its bins over the union of edges; bars at bin edges, y = proportion per unit of size (area = proportion). Strip shows sample count.
* mean_size: bin-midpoint mean per sample; panel per type (and sex).
* Empty: message `plot_no_data` plus an empty ggplot with a note (no error), including when `fleets` leaves nothing.
* Default ggplot2 theme as in `R/plots.R`; `...` unused.

## Message ids for the spec (section 9)
* `plot_no_data` (message): "plot(): no <what> to plot[ for the chosen fleets]."
* `plot_unknown_fleet` (error): a name in `fleets` is not in the fleets table.
* `plot_type` (error): `type` is not one of the five.

## Open
* The #255 named units, when merged, could replace the "weight/numbers" panel and axis labels.
