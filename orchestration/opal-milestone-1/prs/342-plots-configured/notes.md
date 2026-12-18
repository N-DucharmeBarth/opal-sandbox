# #342 plots for configured models: worker notes

Fork branch `342-plots-configured` (from upstream `dev` 64258db). Design approved by the orchestrator, with one change: no second copy of the metadata (below).

## What an object keeps (checked first)

`opal_obj(opal_setup(cfg))` kept nothing of the configuration: it re-calls `opal_obj()` on the adapter's inputs, which carry `first_yr = 1`, `years = 1..n_step`, `n_season = 1`, and `cpue_data` with integer `fishery`/`index` and `ts` = step. `x$configuration` had only `model` and `origins`. `opal_fit()` objects of the new interface are `opal_obj`s, so they carry whatever `opal_obj` carries; `opal_from_fit()` (legacy `opal_fit`) objects have no configuration and stay on the old path.

**Chosen:** the minimum, under `x$configuration$setup`, written by `opal_obj()` when it is given an `opal_setup`: the calendar (step, year, step_in_year, t_start, dt), the seasons table, the fleet names and the engine's index map (index, version, label). It is not a separate `plot_meta`, and not part of the identity (the identity hashes `data`, `parameters`, `map`, ...; `validate_opal_obj()` still passes). `.opal_plot_meta(x)` (`R/plot-meta.R`) derives everything the plots need from it (slot labels from month and the seasons table, calendar time, names) and returns NULL otherwise. `opal_save()`/`opal_read()` round-trip it (tested).

Consequence: setup-built objects saved before this PR have no `configuration$setup` and plot on the old path. 0.2.0 objects are unaffected.

## What changed

* `R/plot-meta.R` (new), `R/opal-object.R` (`configuration$setup`), `R/plots.R`.
* `plot_cpue()`: configured models get one panel per index and season (one per index when there is one step a year), strips `"<index> | Season k (Jan-Mar)"` (index label carries `(version)` only when setup split one index into several engine indices), x = calendar time, the predicted line grouped by panel. Faceting by season, not catchability version: versions are a parameter concept; a fleet with one version would still zigzag through its quarters, and the article's model has one.
* `plot_biomass_spawning()`, `plot_recruitment()`, `plot_catch()`, `plot_hrate()`: calendar time (state series have `n_step + 1` points, the last at the end of the final step); fleet names (catch); no season panels when the model has one engine season; age in years (`plot_hrate()`, `plot_initial_numbers()`).
* Existing bug fixed on the way: `plot_hrate()` and `plot_initial_numbers()` failed on objects built through the adapter (`data$min_age`/`max_age` absent): `.opal_plot_age_classes()` uses `min_age` (default 1) and `n_age`.
* Article `io-yft-new-interface.qmd`: only the plotting chunks and the text next to them. C2 is rebuilt as a configuration with `opal_from_legacy(io_yft_data, list(first_year = 1952, dt = 0.25), cache$c2$parameters, io_yft_map)`, then `opal_obj(opal_setup(.))`, no fit; its `B0` is 4095647, the table's C2 value. A bare `opal_obj(io_yft_data, params, map)` would put C2 on step numbers, not on the calendar of the other two, so the overlay needs it configured. One `plot_biomass_spawning(list(fit1, fit_r, c2), labels = )` and a recruitment overlay (three lines through a small `ggplot()`; `plot_recruitment()` takes one model). Figures: `article-*.png` here.

## Style requirements added by the user (same PR)

* **Opal plot style** (`R/plot-style.R`, #256): `.opal_theme()` on every `plot_*()` I touched (`plot_catch`, `plot_cpue`, `plot_biomass_spawning`, `plot_recruitment`, `plot_hrate`, `plot_initial_numbers`, `plot_natural_mortality`) and, as one-line changes, on `plot_composition`, `plot_prior_posterior`, `plot_osa_sdnr`, `plot_osa_residuals` and `plot_opal_profile` (their `theme_bw()`). Discrete colours come from the brand palette (turbo beyond six), through the new `.opal_label_colours()` / `.opal_scale_colour_labels()`. This changes the 0.2.0 objects' colours and theme too (the style is applied to every plot); their data, axes, panels and strips are as before.
* **Consistent labels and colours:** `plot_recruitment(data, object = NULL, labels = NULL)` takes a list of fits like `plot_biomass_spawning()`. Colours are a named vector mapped by label (position in `labels`), so the same `labels` vector gives the same colours in every plot (tested for biomass, recruitment and CPUE, and for order). A subset of the models needs its own `labels` of that length: colour follows the label's position in the vector given, not the string, so pass the same vector (the article does).
* **`plot_cpue()`:** observations (points and ranges) are dark grey (`truth`, `#4D4D4D`); the fit is a line in the first brand colour (teal), labelled "Predicted"; `plot_cpue(list_of_fits, labels = )` draws one coloured line per model on the first model's observations. Legacy objects keep their `season / fishery / index` strips, now as one text strip `1 / 17 / 1` in the same order.
* Recruitment: solid trend line, dotted mean (R0), both in the model's colour. `plot_cpue()` of several models matches rows across models by fleet and step, so models that split an index differently (the refined model's quarterly catchabilities) share panels.
* The article uses one `labels` vector for the biomass, recruitment and CPUE overlays (`plot_cpue(models, labels = labels)`). Test: the same labels give the same colours in `plot_cpue()` and `plot_recruitment()`.

## Audit of every exported `plot_*()`

| Function | Result |
| --- | --- |
| `plot_catch`, `plot_cpue`, `plot_biomass_spawning`, `plot_recruitment`, `plot_hrate`, `plot_initial_numbers` | fixed here |
| `plot.opal_data` | already calendar and named (wave 1) |
| `plot_prior_posterior`, `plot_opal_profile`, `plot_osa_sdnr` | parameter, profile and dataset names; no step or number labels (style only) |
| `plot_natural_mortality(data, object)` | **left for 1b**: takes the data list and objective, not an object, so it cannot see the configuration; it shows age in engine steps. 1b ports it to objects |
| `plot_composition()` | **left for 1b**: facets by `fishery + year + row` from `.opal_composition_rows()`, which stores the engine's fishery number and step; naming and dating them needs that function to carry the metadata, which is also the stage 1b output port. The article does not call it |
| `plot_osa_residuals()` | **left for 1b**: x "Model year" (a step) and datasets from the stored OSA table, written when the residuals are computed, before a plot knows the configuration. Not in the article |

## Tests

`tests/testthat/test-plots-configured.R` (about 10 s, most of it building the setup once): the tables on the object and the identity, `opal_save()`/`opal_read()`, calendar axis for biomass and recruitment, overlay labels, `plot_cpue()` panels, strips, per-panel line and times, catch/hrate/initial numbers, the annual case, and a 0.2.0 object unchanged. No `vdiffr` is in use, so assertions are on plot data, facets and labels.

## Verification

Final code `b681e07` on the fork branch.

* Full suite, `NOT_CRAN=true OPAL_SOURCE_ROOT=/home/user/opal`: no failures. Skipped: the `OPAL_EXTENDED_TESTS`, `OPAL_BENCHMARK` and `OPAL_SELFTEST` tiers and the fresh-process load test. The article's default-tier tests (`test-io-yft-new-interface-*`) pass.
* `R CMD check --no-manual --ignore-vignettes` (tests run): Status 2 NOTEs, both on `dev` already (hidden `.renvignore`; `head`/`tail` without `importFrom("utils")` in the composition code). No warnings or errors.
* The article rendered with `quarto render` against the installed branch (about 6 min): `article-cpue.png` (first model), `article-overlay.png`, `article-recruitment.png`, `article-cpue-models.png` (three models).
* `plot_cpue(relative = NULL)`: for several models each series (index x season) is divided by its own model's mean observation (axis "CPUE (relative to series mean)", 1 = average), TRUE by default for several models, FALSE for one. After scaling, the observations of the first model and of C2 (built from 0.2.0 data, index scaled per quarter) differ by at most 0 (checked on io_yft), so they are drawn once. Test: two models whose index differs by a factor of 1000 give identical scaled observations and predictions on one scale.
* The earlier rescaling into the first model's units is gone (mean-centring replaces it). **C2 needs no special handling**: with `relative = TRUE` its per-quarter-scaled index and the raw index coincide exactly after dividing by each series' mean (maximum difference 0 on io_yft), and row matching by step puts it in the same panels. With `relative = FALSE` and several models each is in its own units, as asked.
* `colours =` (named vector, label to colour) on `plot_biomass_spawning()`, `plot_recruitment()` and `plot_cpue()`; default is position in `labels`. It must name every label drawn (error otherwise), so a subset keeps its colours; tested for all three plots. The article passes one `colours` vector to all three.
* (Superseded) Found by the render: C2 rebuilt from 0.2.0 data has fleets `fleet_xx`, four quarterly indices and CPUE scaled per series, so `plot_cpue()` of several models matches rows by step and order within it, and draws a model fitted to scaled series in the first model's units (ratio of the observations). Not unit-tested (needs the io-yft legacy model, several seconds); covered by the article render.
