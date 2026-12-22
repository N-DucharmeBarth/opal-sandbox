# Plot configured models in calendar time, with seasons, names and units (#342)

## Body

Closes #342. Part of milestone "Configuration contract and stage 1a".

A model built with `opal_setup()` ran with one engine season and step numbers as years, so its plots showed the four quarterly index observations of a year at one x, a zigzag predicted line, engine numbers in the strips, "Year" for steps 0-256, and recruitment in the wrong unit. This PR makes the plot functions read time, seasons, names and units from the configuration, puts every `plot_*()` in opal's plot style, and adds overlays of several models.

### What users will notice

* **Calendar time and names.** For a model made through `opal_setup()` the x axis is calendar time (start year and `dt`), fleets and indices are named, and age is in years. `plot_cpue()` has one panel per index and season, strips such as `llcpue | Season 2 (Apr-Jun)`, and the predicted line drawn within each panel (one panel per index for a model with one step a year). A step that covers several seasons is labelled by its months. Panels are one for each index and season whatever its catchability versions (`by_blocks()` does not split them). Objects of 0.2.0, legacy fits and data lists plot as before in data, axes and panels; only the plot style differs (the CPUE strips are one text strip such as `1 / 15 / 1` instead of three stacked ones, recruitment is a solid line with a dotted mean, and the colours and theme are opal's).
* **Units.** Recruitment and initial numbers are in millions of fish in the model's count units (`count_units`, `1000s` by default; the article's recruitment is about 102 million fish a quarter). `plot_catch()` labels catch with the biomass unit (e.g. `t`) and catch in numbers with the count unit (`1000s of fish`). `plot_biomass_spawning(relative = FALSE)` labels spawning output with the biomass unit for configured models that share one; `units` overrides it.
* **Overlays of several models.** `plot_biomass_spawning()`, `plot_recruitment()` and `plot_cpue()` take a list of fits with `labels =`; `colours =` (a named vector) keeps a model's colour when a subset is plotted, and the same `labels` give the same colours in all three. Overlapping lines differ in width (the first model widest and drawn first), so a refined model under C2 stays visible. Recruitment is a solid line with its mean (R0) dotted, in the model's colour.
* **CPUE of several models.**
  * Panels are the union of the models' indices and calendar times by month of the year: a model is drawn where it has values, in any order. Models with different step lengths stop with `opal_plot_dt_mismatch`; a list mixing configured and 0.2.0 models stops with `opal_plot_model_mix` (convert 0.2.0 models with `opal_from_legacy()`); a model without CPUE stops with `opal_plot_no_cpue`.
  * `relative = ` (default `TRUE` for several models): each panel has one divisor, the mean of its observed values over the union of times, applied to the observations and to every model's predictions (axis "CPUE (relative to series mean)", 1 is the average). Models that share an index name are taken to be in the same units and are never rescaled, so a sensitivity run with a revised index keeps its level.
  * A model whose index names all differ from the earlier models' and that split the year between them (the quarterly indices of an imported 0.2.0 model, like C2) is drawn as the first model's series by month of the year, with the message `opal_plot_series_mapped` naming the mapping and the unit ratio it applied; where it shares no times with the earlier models its units are assumed equal and the message says so. The heuristic cannot tell such a model from two surveys that sample different quarters; the message says that and suggests a separate call.
  * Observations are grey and drawn once, from the first model that has them.
* **Fixes on the way.** `plot_hrate()` and `plot_initial_numbers()` failed on objects built through the adapter and on the 0.2.0 quickstart and baseline objects (`min_age`/`max_age` absent from the engine data); they use `min_age` (default 1) and `n_age`. `plot_hrate()` reads the first catch year from `first_yr`, so imported models with another first year work. `labels` must be unique, not missing and not "Observed"; `colours` must be a clean named character vector; every plot reports at the best point found.
* **Plot style.** Every `plot_*()` uses the style of #256 (`R/plot-style.R`): the white theme and the brand palette for up to six categories, turbo beyond; the prior line of `plot_prior_posterior()` takes its colour from the palette. Previously only `plot.opal_data()` did.
* **Article.** `vignettes/io-yft-new-interface.qmd` (plot chunks and neighbouring text only; #341 edits the weights chunk): the CPUE plot shows the four quarters; one `plot_biomass_spawning(models, labels = , colours = )` overlays the first model, the refined model and C2, with recruitment and CPUE overlays that use the same labels and colours. C2 is built from `io_yft_data`, its stored parameters and `io_yft_map` as a configuration (`opal_from_legacy()`) so it shares the calendar; no fit (its `B0` is the table's 4095647).

### How it works

`opal_obj(opal_setup(cfg))` keeps a small record under `x$configuration$setup`, built from the configuration itself (`.opal_plot_tables()`): first year, `dt`, `year_start_month`, the seasons as two vectors, fleet ids and labels, one index name per engine index, and the count and mass units. It holds raw scalars and short vectors only; the calendar is derived when a plot needs it (`.opal_plot_meta()`). It is not in the object's identity, round-trips through `opal_save()`/`opal_read()`, and `opal_update(x, data = )` drops it when the data change. Setup-built objects saved before this PR have no record and plot on the engine's numbers.

### Left for stage 1b

* `plot_natural_mortality()` takes a data list and objective, not an object, so it cannot see the configuration (age in engine steps).
* `plot_composition()` (engine fishery number and step in `.opal_composition_rows()`) and `plot_osa_residuals()` (step and dataset from the stored OSA table): they need the outputs port.
* Plots rebuild a tape on every call (the article builds nine for the three overlays): route to opal_report() or plain-R trajectories in 1b. Annual outputs of a quarterly model, partitions, pools and areas in the plots belong to stages 3, 11a, 11b and 7.
* The record is a copy of configuration content for the 0.2.0 engine; 1b's saved model is its configuration tables, from which `.opal_plot_meta()` should be derived.

## Memory and timing

Steady-state `opal_obj(setup)` against `dev` (the memory job's build case; `bench::mark`/`profmem`, median of 5): opaka 486,064 -> 487,512 bytes (+0.3%), io_yft 9,575,424 -> 9,579,656 (+0.04%); `opal_setup()` allocation is unchanged. Build time, 40 iterations: opaka 6.4-7.0 ms on `dev` against 6.8-9.6 ms (noisy; opaka's build is the case to watch in the timing job), io_yft 27.8-30.1 against 28.4-29.0 ms. An earlier version of the record, built from the adapter's context, raised the build allocation by 13% (opaka) and 20% (io_yft) and failed the memory gate; this one builds the record straight from the configuration.

## Tests

* `tests/testthat/test-plots-configured.R`: the default tier has 208 expectations and takes about 31 s in this container (`_test-times.csv` row: 31.3 s, 208). The small models and the 0.2.0 objects are built once, in memoised helpers; building the models dominates the time. It covers the record and the identity, `opal_save()`/`opal_read()`, `opal_update()`, calendar axes, season panels and strips, units and labels, `plot_hrate()`, panels over the union of indices and years in either order, the mapped-series message and unit ratios (a three-model chain, a same-name revised index, no shared times), the dt, mixed-model and no-CPUE errors, relative scaling per panel and under `by_blocks()`, colours, labels, and two 0.2.0 models in both orders. Six tests of combinations (calendar-month matching with another year start, differently named quarterly series, annual strips with different year starts, month-of-year mapping over other years, panels by name and step, line widths) are in the extended tier: the whole file is 233 expectations in about 34 s there.
* The extended tier (`OPAL_EXTENDED_TESTS`) runs the article's `r-plot` chunk (C2 through `opal_from_legacy()`) and the three overlays in `test-io-yft-new-interface-refined.R` (about 2.5 minutes).
* Full suite with `NOT_CRAN=true` and `OPAL_SOURCE_ROOT`: no failures (the skips are the extended, benchmark and self-test tiers). `R CMD check --no-manual --ignore-vignettes` with tests (run on an earlier head of this branch): 2 NOTEs, both on `dev` already. The article was rendered with `quarto render` and every figure looked at.

## NEWS (new bullets in the development section)

- Plots of models built with `opal_setup()` use calendar time (the configuration's start year and `dt`), the fleet and index names, and the count and mass units: `plot_cpue()` has one panel for each index and season with the predicted line drawn within the season, and `plot_biomass_spawning()`, `plot_recruitment()`, `plot_catch()` and `plot_hrate()` no longer label model steps as years. Recruitment and initial numbers are shown in millions of fish in the model's count units, catch with its biomass or count unit, and age in years. `opal_obj(opal_setup(cfg))` keeps a small record of the first year, `dt`, seasons and names for this under `configuration$setup`. Objects of 0.2.0 plot as before apart from the plot style: the CPUE strips are one text strip instead of three stacked ones, and recruitment is a solid line with a dotted mean. `plot_hrate()` and `plot_initial_numbers()`, which failed on objects built through the adapter and on the 0.2.0 quickstart and baseline objects (`min_age`/`max_age` absent), now work (#342).
- All `plot_*()` functions use opal's plot style (the white theme and the opal palette, turbo for more than six categories). `plot_biomass_spawning()`, `plot_recruitment()` and `plot_cpue()` take a list of models with `labels =` and `colours =`, and a label has the same colour in each plot; overlapping lines differ in width. `plot_cpue()` draws the observations in grey, has one panel for each index and month of the year over the union of the models' times (models with different step lengths, or a mix of configured and 0.2.0 models, stop with an error), and with several models shows each series relative to its mean (`relative =`). A model whose quarterly indices were imported from 0.2.0 is drawn as the first model's index, with a message (#342).

## Performance rationale

None: plotting only; no engine or fit code changes. The build allocation of `opal_obj()` is within +0.3% of `dev` (see above).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
