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
* Article `io-yft-new-interface.qmd`: only the plotting chunks and the text next to them. C2 is rebuilt as a configuration with `opal_from_legacy(io_yft_data, list(first_year = 1952, dt = 0.25), cache$c2$parameters, io_yft_map)`, then `opal_obj(opal_setup(.))`, no fit; its `B0` is 4095647, the table's C2 value. A bare `opal_obj(io_yft_data, params, map)` would put C2 on step numbers, not on the calendar of the other two, so the overlay needs it configured. One `plot_biomass_spawning(list(fit1, fit_r, c2), labels = )` and a recruitment overlay (three lines through a small `ggplot()`; `plot_recruitment()` takes a list of models with `labels =` and `colours =`). Figures: `article-*.png` here.

## Style requirements added by the user (same PR)

* **Opal plot style** (`R/plot-style.R`, #256): `.opal_theme()` on every `plot_*()` I touched (`plot_catch`, `plot_cpue`, `plot_biomass_spawning`, `plot_recruitment`, `plot_hrate`, `plot_initial_numbers`, `plot_natural_mortality`) and, as one-line changes, on `plot_composition`, `plot_prior_posterior`, `plot_osa_sdnr`, `plot_osa_residuals` and `plot_opal_profile` (their `theme_bw()`). Discrete colours come from the brand palette (turbo beyond six), through the new `.opal_label_colours()` / `.opal_scale_colour_labels()`. This changes the 0.2.0 objects' colours and theme too (the style is applied to every plot); their data, axes, panels and strips are as before.
* **Consistent labels and colours:** `plot_recruitment(data, object = NULL, labels = NULL)` takes a list of fits like `plot_biomass_spawning()`. Colours are a named vector mapped by label (position in `labels`), so the same `labels` vector gives the same colours in every plot (tested for biomass, recruitment and CPUE, and for order). A subset of the models needs its own `labels` of that length: colour follows the label's position in the vector given, not the string, so pass the same vector (the article does).
* **`plot_cpue()`:** observations (points and ranges) are dark grey (`truth`, `#4D4D4D`); the fit is a line in the first brand colour (teal), labelled "Predicted"; `plot_cpue(list_of_fits, labels = )` draws one coloured line per model on the first model's observations. Legacy objects keep their `season / fishery / index` strips, now as one text strip `1 / 17 / 1` in the same order.
* Recruitment: solid trend line, dotted mean (R0), both in the model's colour. `plot_cpue()` of several models matches rows across models (see the review fixes), (see the review fixes below for the matching rules).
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

## Review fixes (branch `tmp-342-review-fixes`, from b681e07; review at 78e389d)

| Item | Fix | Test (fails on b681e07) |
| --- | --- | --- |
| B1 | Several models match on index name and step. A model whose index names differ (0.2.0-built, like C2) matches on the step alone only when both models have one series per step. Anything else stops with `opal_plot_series_unmatched`, naming the model, the rows and the series; no row is dropped (the legacy path and a final guard follow the same rule). Put the model with the most series first. | two-index, one-index and fewer-years models; C2-like quarterly split; the reviewer's M2 and M4 now fail |
| S1 | `.opal_plot_check_kinds()` in `plot_biomass_spawning()`, `plot_recruitment()` and `plot_cpue()`: `opal_plot_model_mix`, pointing to `opal_from_legacy()` | all three functions, both orders |
| S2 | the setup tables keep the fleets table's `label` (the id when unset; ids when labels repeat); `plot_catch()` strips use it | `fleets$label` set |
| S3 | tests for multi-model panel sharing and the `plot_hrate()` first-catch filter (M3); the article's `r-plot` chunk with C2 through `opal_from_legacy()`, then the three plots, is in the **extended** tier: it takes about 2.5 minutes (three tapes per plot for 310-parameter models), far over a few seconds. The default tier has the small C2-like split instead | |
| N1 | `plot_hrate(years = )` matches `floor(year)` for a configured model (documented): every quarter of those years | yes |
| N2 | `labels` must be unique, not missing or empty | yes |
| N3 | the label "Observed" is rejected in `plot_cpue()` | yes |
| N4 | `.opal_plot_fleets()` removed | |
| N5 | pr-draft and NEWS: strips and line types changed for 0.2.0 objects, new arguments listed | |
| N6 | NEWS names the `plot_hrate()`/`plot_initial_numbers()` fix for 0.2.0 objects; stale notes lines corrected above | |
| N7 | `opal_update(x, data = )` drops `configuration$setup` when the data changed (plots then use the engine's numbers until `opal_setup()` is run again); unchanged data and other updates keep it | yes |

None of the nits was wrong.

### Design questions (answers and proposals; nothing implemented)

* **Q1 (partitions, seasons).** Agreed: `number_ysa[, 1, 1]` and `[1, 1, ]` are the one engine season and partition of stage 1a. Proposal: stage 3 replaces them with `get_*()` calls that take season and partition arguments and return the tables the plots draw (a `get_number()`/`get_recruitment()` with `partition` and `step`), so the plots do not index arrays.
* **Q2 (annual outputs from a quarterly model).** Per step is the intended display until stage 3, because that is what the engine reports and what the quarterly calendar axis shows (recruitment is per step by construction: `recruitment: per_step`). Proposal: stage 3 adds an `annual = TRUE` option to the plots, summing recruitment and catch over the steps of a year and taking spawning biomass at a stated step of the year, and keeps the per-step plot the default for a quarterly model. `plot_hrate()` keeps one ridge per step (a sum of harvest rates is not a rate; an annual version would be 1 - prod(1 - h)).
* **Q3 (decision 7).** The copy is a stopgap for the 0.2.0 engine, which keeps no configuration. Proposal: in stage 1b the saved model holds the configuration tables themselves (calendar, fleets, versions), `.opal_plot_meta()` is derived from them (its one reader), and `configuration$setup` and the `opal_update()` drop of N7 go away; until then N7's drop keeps the copy from going stale.

## Gemini review fixes (branch `tmp-342-memory`, on b5ab164)

* **Record (DQ1, memory gate):** `configuration$setup` is built from the configuration by `.opal_plot_tables(cfg)`: first year, dt, year_start_month, seasons as two vectors, fleet ids and labels, one index name per engine index, count and mass units. No table, no adapter context. The index split reads the version map only when the configuration has more than one catchability version. The calendar is derived in `.opal_plot_meta()`.
* **Memory/timing vs dev** (steady-state `opal_obj(setup)`, profmem, median of 5; the first bench iterations include JIT compilation, which the CI warm-up absorbs): opaka 486,064 -> 487,512 bytes (+0.3%), io_yft 9,575,424 -> 9,579,656 (+0.04%). Setup case unchanged (the record is built in `opal_obj()`). Build time, 40 iterations: opaka 6.4-7.0 ms (dev) vs 6.8-9.6 ms; io_yft 27.8-30.1 vs 28.4-29.0 ms, within noise.
* **B1 units:** recruitment and initial numbers use `count_factor` (1000 for `1000s`); catch labels use the biomass unit name. R0 of io-yft is about 102 million fish in the figure.
* **B2:** multi-model CPUE matches on index name and calendar month (absolute start month), the month alone for a model with different index names (one series per month); different `dt` stops with `opal_plot_dt_mismatch`.
* **B3:** panels by index name and season; relative scaling by (model, index, season), independent of model order and of `by_blocks()`.
* **S1-S7, N1-N4:** hrate first catch from `first_yr`; season labels from all the months of a step; `opal_plot_no_cpue`; one `.opal_plot_report()`; `colours` validation; stale comment and the tautological order test; `_test-times.csv` row; built objects cached in the test helper; prior colour from the palette; roxygen `@param data` and `@details`; x breaks on recruitment, duplicate-label grammar, empty list error; the article says the refined model and C2 overlap.

## Fix check 3 (branch `tmp-342-fixcheck3`, on 857d74d)

* **R1:** numbers fleets in `plot_catch()` are labelled with the count unit (`longline (1000s of fish)`; `numbers` for `n`); `plot_biomass_spawning(relative = FALSE)` takes the biomass unit (`t`) for configured models that share one, `units` overrides it, 0.2.0 models keep "model units".
* **R2:** CPUE panels are one for each index and month of the year over the union of the models' calendar times: partly overlapping years (2001-04 and 2003-06) draw in either order, each model where it has values; observations are drawn once, from the first model that has them. Still errors: a different `dt` (`opal_plot_dt_mismatch`) and an index no earlier model has (`opal_plot_series_unmatched`). A model whose index names all differ is matched to the first model's series only when it has several series that split the year between them (a 0.2.0 model's quarterly fisheries, like C2); a single other series is a different index, so it is an error.
* **R3:** test that relative values are scaled per index and season panel: a blocked model whose blocks differ by a factor of 3 keeps that ratio; the mutation to per-block scaling fails it.
* Tests that fail on 857d74d: R1 (2 expectations), R2 (partial overlap) and the series test; R3 fails under the mutation.

## Fix check 4 (branch `tmp-342-fixcheck4`, on bc1b30a)

* **N2:** panels are the union of the index names over all models, by season and month: a model without an index has no line in its panels, in any order; no error for an unshared index. `opal_plot_series_unmatched` is gone (nothing can fail to match a panel now); the 0.2.0 path takes the union of its panel strings the same way. A different `dt` still stops.
* **F1:** when the split-year fallback maps a model's differently named indices onto the first model's index (C2's `index_1`..`index_4`, or two surveys that sample different quarters), a message `opal_plot_series_mapped` names the model, its series and the series they are drawn as. It still cannot tell the two cases apart, so it says so and suggests a separate call.
* **N1:** the "put the model with the most series first" advice is gone with the error it belonged to; the `plot_cpue()` docs describe the union and the mapping.

## Round 2 fixes (branch `tmp-342-round2-fixes`, on dc67867)

* **S1:** with `relative = TRUE` each panel (index, season) has one divisor, the mean of its observed values over the union of times, applied to the observations and to every model's predictions in it. One refinement of the ruling, needed for the article: a model fitted to the same index in other units (C2's index is scaled per quarter) is first put in the units of the panel's first model by the ratio of the two models' observations at the times they share; without shared times the units are taken as the same. For models in the same units this is exactly the ruling. Test with partly overlapping years under the default `relative`: fails on dc67867.
* **N1:** the split-year mapping goes by month of the year (first model's series of each month of the year, when it has one for each), so a model over other years is mapped. **N2:** documented (the first model's names are kept). **N3:** annual models whose years start in different months get strips naming the months (`ll_cpue | Jul-Jun`). **N4:** the vacuous assertion is gone, the coincidence is asserted, and the article test expects the message. **N6:** the `@details` of each plot say what it draws.
* **N5 (my choice):** overlapping lines differ in width: the first model widest and drawn first (1.1), the last thinnest and on top (0.4); one model keeps 0.5; the width legend is hidden. All three overlays use the same rule, so the refined model shows as a navy edge around C2's red line. The CPUE legend is titled "Model" like the other two. A linetype for C2 was the alternative; width keeps lines readable where models differ.
* DQs: no change. Answers if wanted: D1 read the engine output first when 1b provides names; D2 keep area and partition as short vectors like `index_names`; D3 yes, an index group column would remove the mapping heuristic and its message.

## Round 2 fix check (branch `tmp-342-round2-fixes2`, on 6240654)

* **Ruling:** models that share the index name are assumed to be in the same units and are never rescaled (D4: a sensitivity run with a revised index keeps its level; with `relative = TRUE` it is divided by the panel's one divisor like every model). The unit ratio applies only to a model whose series were mapped onto the index (`opal_plot_series_mapped`, C2 in the article).
* **F1:** the ratio is taken against the observations already placed in the panel from all earlier models (converted, pooled by time), not only the first. Chain case (A 2001-02, B x1000 over 2001-06, C x1000 over 2005-08): C is on A's scale through B.
* **F2 and the ratio in the message:** the mapped message gives the ratio (median over panels) and, for panels where the model shares no times with the earlier models, says its units are assumed equal there (or in all panels). Limitation: a mapped model that overlaps in time only with models that are themselves unscaled by assumption inherits that assumption; the order of models matters then (earlier models define the units).
* Tests that fail on 6240654: the same-name revised index in both orders, the three-model chain, and the message wording.

## Verification

Final code `b681e07` on the fork branch.

* Full suite, `NOT_CRAN=true OPAL_SOURCE_ROOT=/home/user/opal`: no failures. Skipped: the `OPAL_EXTENDED_TESTS`, `OPAL_BENCHMARK` and `OPAL_SELFTEST` tiers and the fresh-process load test. The article's default-tier tests (`test-io-yft-new-interface-*`) pass.
* `R CMD check --no-manual --ignore-vignettes` (tests run): Status 2 NOTEs, both on `dev` already (hidden `.renvignore`; `head`/`tail` without `importFrom("utils")` in the composition code). No warnings or errors.
* The article rendered with `quarto render` against the installed branch (about 6 min): `article-cpue.png` (first model), `article-overlay.png`, `article-recruitment.png`, `article-cpue-models.png` (three models).
* `plot_cpue(relative = NULL)`: for several models each series (index x season) is divided by its own model's mean observation (axis "CPUE (relative to series mean)", 1 = average), TRUE by default for several models, FALSE for one. After scaling, the observations of the first model and of C2 (built from 0.2.0 data, index scaled per quarter) differ by at most 0 (checked on io_yft), so they are drawn once. Test: two models whose index differs by a factor of 1000 give identical scaled observations and predictions on one scale.
* The earlier rescaling into the first model's units is gone (mean-centring replaces it). **C2 needs no special handling**: with `relative = TRUE` its per-quarter-scaled index and the raw index coincide exactly after dividing by each series' mean (maximum difference 0 on io_yft), and row matching by step puts it in the same panels. With `relative = FALSE` and several models each is in its own units, as asked.
* `colours =` (named vector, label to colour) on `plot_biomass_spawning()`, `plot_recruitment()` and `plot_cpue()`; default is position in `labels`. It must name every label drawn (error otherwise), so a subset keeps its colours; tested for all three plots. The article passes one `colours` vector to all three.
* (Superseded) Found by the render: C2 rebuilt from 0.2.0 data has fleets `fleet_xx`, four quarterly indices and CPUE scaled per series, so `plot_cpue()` of several models matches rows by step and order within it, and draws a model fitted to scaled series in the first model's units (ratio of the observations). Not unit-tested (needs the io-yft legacy model, several seconds); covered by the article render.
