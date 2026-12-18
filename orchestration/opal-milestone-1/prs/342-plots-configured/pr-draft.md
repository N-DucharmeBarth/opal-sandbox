# Plot configured models in calendar time, with seasons and names (#342)

## Body

Closes #342. Part of milestone "Configuration contract and stage 1a".

A model built with `opal_setup()` ran with `n_season = 1` and step numbers as years, so its plots showed four quarterly index observations at one x, a zigzag predicted line, engine numbers in the strips and "Year" for steps 0-256. Now:

* `opal_obj(opal_setup(cfg))` keeps, under `x$configuration$setup`, a small record built from the configuration: first year, `dt`, `year_start_month`, the seasons as two vectors, fleet ids and labels, the index name of each engine index, and the count and mass units (raw scalars and names; the calendar is derived when a plot needs it). It is not part of the object's identity and round-trips through `opal_save()`/`opal_read()`. Objects without it (0.2.0 objects, legacy fits, data lists, setup-built objects saved before this PR) plot as before in data, axes and panels; only the plot style (below) differs: the CPUE strips are one text strip (`1 / 15 / 1`) instead of three stacked ones, recruitment is a solid line, and the colours and theme are opal's.
* `plot_cpue()`: x is calendar time; one panel per index and season (one per index when the model has one step a year), strips `ll | Season 2 (Apr-Jun)`, the predicted line drawn within each panel. One panel for each index and season whatever its catchability versions (`by_blocks()` does not split panels); season rather than version because versions are a parameter concept. With several models, series are matched on index name and calendar month, and models with different step lengths stop with an error.
* Recruitment and initial numbers are shown in millions of fish in the model's count units (`count_units`, 1000s by default); `plot_catch()` labels catch with the biomass unit (e.g. `t`). `plot_biomass_spawning()`, `plot_recruitment()`, `plot_catch()` and `plot_hrate()` use calendar time; `plot_catch()` names fleets and drops its season panels when there is one engine season; `plot_hrate()` and `plot_initial_numbers()` show age in years.
* Fix on the way: `plot_hrate()` and `plot_initial_numbers()` failed on setup-built objects and on the 0.2.0 quickstart and baseline objects (`min_age`/`max_age` absent from the engine data). They use `min_age` (default 1) and `n_age`.
* Audit of the other exported plots: `plot_natural_mortality()` (takes a data list and objective), `plot_composition()` and `plot_osa_residuals()` (engine step and fishery number from the stored tables) stay for stage 1b, when the outputs are ported; the rest show no step or number labels.
* `vignettes/io-yft-new-interface.qmd`: the CPUE plot shows the four quarters; one `plot_biomass_spawning(list(fit1, fit_r, c2), labels = )` overlays the first model, the refined model and C2, with a recruitment overlay. C2 is built from `io_yft_data`, its stored parameters and `io_yft_map` as a configuration (`opal_from_legacy()`) so it shares the calendar; no fit (its `B0` is the table's 4095647). Only the plotting chunks and the text beside them changed (#341 edits the weights chunk).

## Plot style, labels and colours

* Every `plot_*()` uses opal's plot style from #256 (`R/plot-style.R`): the white theme and the brand palette for up to six discrete colours, turbo beyond. Previously only `plot.opal_data()` did.
* `plot_recruitment()` takes a list of fits with `labels =`, and the three overlay plots take `colours =` (named vector, label to colour) to keep a model's colour when a subset is drawn, like `plot_biomass_spawning()`. Colours are mapped by label (named values), so the same `labels` vector gives a model the same colour in every plot; the article passes one `labels` vector to both overlays.
* `plot_cpue()`: observations are grey, the fit is a line in the first brand colour; with a list of fits and `labels =`, one coloured line per model, named in the legend like the other plots. `plot_cpue(relative = )` shows each series relative to its own mean for several models (default), so a model fitted to the index in other units (opal 0.2.0 scales it per quarter) shares the axis. In `plot_recruitment()` the trend is solid and the mean (R0) dotted, in the model's colour.

## Tests

`tests/testthat/test-plots-configured.R` (about 30 s, mostly building the small models): the tables on the object, identity, `opal_save()`/`opal_read()`, `opal_update()` dropping them when the data change, calendar axis, season panels and named strips, the per-panel line, fleet labels, the annual case, `plot_hrate()` (first catch, calendar `years`, a model year starting in October), several models matched by index name and step (two indices, fewer years, a C2-like quarterly split, unmatched series stopping with a classed error), a list mixing configured and 0.2.0 models stopping with one error, unique labels and the reserved label "Observed", colours by label and `colours =`, `relative =`, and a 0.2.0 object unchanged. An extended-tier test in `test-io-yft-new-interface-refined.R` runs the article's `r-plot` chunk (C2 through `opal_from_legacy()`) and the three overlays (about 2.5 minutes). Full suite with `NOT_CRAN=true` and `OPAL_SOURCE_ROOT`: no failures (skips are the `OPAL_EXTENDED_TESTS`, benchmark and self-test tiers). The article rendered (see its figures in the orchestration notes).

## NEWS (new bullet in the development section)

- Plots of models built with `opal_setup()` use calendar time (the configuration's start year and `dt`) and the fleet and index names: `plot_cpue()` has one panel for each index and season with the predicted line drawn within the season, and `plot_biomass_spawning()`, `plot_recruitment()`, `plot_catch()` and `plot_hrate()` no longer label model steps as years. `opal_obj(opal_setup(cfg))` keeps the calendar, seasons, fleet names and index map under `configuration$setup` for this. Objects of 0.2.0 plot as before, apart from the plot style below: the CPUE strips are one text strip (`1 / 15 / 1`) instead of three stacked ones, recruitment is a solid line (the mean is dotted), and the colours and theme are opal's. `plot_hrate()` and `plot_initial_numbers()`, which failed on objects built through the adapter and on the 0.2.0 quickstart and baseline objects (`min_age`/`max_age` absent), now work. `plot_cpue()` takes `relative =` (each series relative to its mean; the default for several models) and, with `plot_biomass_spawning()` and `plot_recruitment()`, `labels =` and `colours =`; models in one call must all be configured or all 0.2.0, and `plot_cpue()` of several models matches series by index name and step, stopping with an error for series it cannot match (#342).

- All `plot_*()` functions use opal's plot style (the white theme and the opal palette, turbo for more than six categories). `plot_recruitment()` and `plot_cpue()` take a list of models with `labels =`, as `plot_biomass_spawning()` does; a label has the same colour in each plot. `plot_cpue()` draws the observations in grey and the fit in colour (#342).

## Performance rationale

None: plotting only; no engine or fit code changes.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
