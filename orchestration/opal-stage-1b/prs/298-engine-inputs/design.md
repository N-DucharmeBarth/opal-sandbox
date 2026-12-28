# Design: setup builds the engine's inputs (#298)

**Accepted by the orchestrator, 2026-12-23, with changes marked (O).** Base: `297-form-registry` e52c3cc4. No package code yet. "Tried" marks what I ran with a throwaway builder on Opakapaka, `io_yft` (legacy and `io_yft_obs`), `opal_baseline`, `wcpo_bet`, swordfish B7 and albacore M3. The examples are from Opakapaka (legacy preset; fleet_3 is its survey).

## 1. What setup returns

* `setup$inputs`: as today, for 0.2.0, until #301. `setup$engine` stays `"0.2.0"` until #301 makes it `"event_walk"`.
* **(O)** The new engine's inputs are the tables below, made by `.opal_engine_inputs(cfg)`. `opal_setup()` calls it for every configuration, so all its errors and messages come at setup, but does **not** store the result: until #301 it is had by `.opal_engine_inputs(setup$config)`, which the tests, #299 and #300 use. #301 stores it as `setup$engine_inputs` when it removes `setup$inputs`. So `setup` does not grow, and no size gate is waived. Built from the configuration tables only, never from the adapter's list or `cfg$legacy`. Imported values agree with 0.2.0's to 1e-12 relative, not to the last bit.
* The adapter's own limits no longer stop setup. When one applies, `inputs` is `NULL`, setup gives the message `setup_new_engine_only` and `opal_obj()` stops (section 5).

| Case | `engine_inputs` | `inputs` until #301 |
|---|---|---|
| `stage_year_start` (lifted) | yes | **yes**: the `timing` table already holds the right steps, and 0.2.0 runs them. Tried: starts in January, July and October, `dt` 1 and 1/4 |
| `stage_vector_basis` (lifted) | yes | `NULL` |
| no length grid, nothing at length | yes | `NULL` |
| cessation growth, a reference age that is not an age class | setup stops, by name, as `biology()` does **(O)** | |
| `growth_plus_group = "ss3_approximation"` with Richards or cessation | setup stops, by name | |
| K multipliers, `growth_ref_age_1` not an age class | setup stops, by name: the curve is built class by class from that age | |

On `dev` setup passes the last three and `opal_obj()` stops (tried). Both `tryCatch(..., error = NA)` in setup go (`.opal_setup_message_grid_short()`, `.opal_setup_check_terminal_mortality()`). Both then read the engine inputs, so they also run when `inputs` is `NULL`.

## 2. The tables

Ages are in steps, rates per step, numbers in `count_units`, weight in `mass_units`, lengths in `length_units`. "int → x" is a row number of table x. Tables marked + are not in ENGINE-SPEC 3; the walk needs them.

| Table | Columns | Example |
|---|---|---|
| `steps` | `step` int, `year` int, `step_in_year` int, `t_start` dbl (years), `dt` dbl (years) | 1, 1949, 1, 1949, 1 (75 rows) |
| `partitions` | `partition` int, `name` chr, `sex`, `area`, `morph`, `natal_origin` chr or NA | 1, all, NA, NA, NA, NA |
| `partition_sets` + | list of int → partitions, named by group | `list(all = 1L)` |
| `length_bins` + | `bin` int, `lower`, `upper`, `mid` dbl; `NULL` without a grid | 1, 5, 10, 7.5 (17 rows) |
| `events` | ENGINE-SPEC 3.1 | below (466 rows) |
| `removals` | ENGINE-SPEC 3.2; `selectivity` int → versions, `accumulator` int → accumulators or NA | 3, fleet_1, 50.52, TRUE, 12, 1 (150 rows) |
| `versions` | `version` int, `quantity`, `name`, `form` chr, `basis` chr or NA. Sorted by quantity and name | 12, selectivity_length, fleet_1, logistic, NA (16 rows) |
| `version_values` + | `version` int, `index` int (slot, age class or bin), `parameter` chr, `position` int: where each value of a version is, in `parameters` or `constants` | 12, 1, par_sel, 1; 4, 1, log_L1, 1 |
| `version_index` | `quantity` chr, `target` chr or NA, `partition` int, `from_step` int, `version` int. A row holds until the next `from_step` | selectivity_length, fleet_1, 1, 1, 12 |
| `biology` | `biology` int, `fraction` dbl, `partition_set` int; int → versions or NA: `growth`, `growth_variability`, `natural_mortality`, `maturity`, `fecundity`, `sex_ratio`, `spawning_potential`, `weight`, `length_weight` | 1, 0, 1, 4, 5, 8, 7, 3, 15, NA, NA, 6 (1 row) |
| `initial_removals` + | `fleet` chr, `initial_f` int (position in `log_init_F_f`), `selectivity` int (version at step 1) | fleet_1, 1, 12 |
| `initial_ages` + | `age_class` int, `deviation` int (position in `init_rdev_a`), `bias_adjustment` dbl | 1, 1, 0.384 (44 rows) |
| `settlement` | `settlement` int, `event` int, `step` int (spawning step, R34), `deviation` int (row of M), `pool` int, `partition_set` int, `share` dbl, `bias_adjustment` dbl | 1, 7, 1, 1, 1, 1, 1, 0.364 (75 rows) |
| `deviation_map` | list: `entries` (`row` int, `column` int = position in `rdev_y`, `weight` dbl), `r0` dbl (one per row) | 1, 1, 1; `r0` 0 |
| `accumulators` | ENGINE-SPEC 3.4 | 1, fleet_1, catch_weighted, 3, 3 (82 rows) |
| `index_records` | `event`, `index` chr, `row`, `obs` int, `sd_log`, `lambda` dbl, `selectivity`, `catchability` int → versions, `in_weight` lgl, `creep_step` int, and positions `creep`, `hyperstability`, `extra_sd` int | 2, index_1, 1, 1, 0.0001, 1, 12, 1, TRUE, 0, 1, 1, 1 (82 rows) |
| `composition_records` | `record`, `accumulator` int, `component` chr, `n` dbl, `scheme` int → schemes, `obs_start`, `obs_end` int, `cells` list of int, `log_norm` dbl (NA for the Dirichlet), `distribution` chr, `constant` dbl, `constant_form` chr (`"proportions"`, `"numbers"`), `dispersion` int or NA, `biology` int, `lambda` dbl; key `fleet`, `type`, `year`, `month`, `season`, `sex` | 1, 1, length_composition, 35.0, 1, 1, 17, 1:17, 60.93, multinomial, 1e-10, numbers, NA, 1, 1; fleet_1, length, 1949, 1, NA, NA (82 rows) |
| `schemes` + | list of `list(type, edges, tails, rebin)`; `rebin` is bins x length bins, pooling included; the legacy weight grid is multiplied in | length, 5 to 90, accumulate, 17 x 17 |
| `index_obs`, `comp_obs` | dbl vectors: log index; counts scaled to `n` (proportions for the Dirichlet) | 0.3732, ...; 3.5e-09, ... |
| `parameters` | named list of dbl **vectors**, engine scale, 0.2.0's names. `par_sel`, `log_cpue_q`: one element per version value; per-index and per-fleet ones: one per `parameters` row | `log_B0` 9.0; `par_sel` 36.08, 3.96, 0, ... |
| `constants` + | same shape: values 0.2.0 holds as data (`M`, `A1`, `A2`, `maturity`, `fecundity`, `sex_ratio`, `weight`, `spawning_potential`, `lw_a`, `lw_b`, `growth_age_offset`). Estimating one later only moves it to `parameters` | `M` 0.135, ... |
| `map`, `random`, `phases` | as 0.2.0's, on these vectors | `map$log_init_F_f` NA, NA, NA |
| `bounds` | `parameter` chr, `position` int, `lower`, `upper` dbl; every element | log_cpue_q, 1, -6.91, 2.30 |
| `priors` | `parameter` chr, `position` int, `distribution` chr, `par1`, `par2`, `lambda` dbl, `use` lgl; engine scale, one row per element with a prior | log_B0, 1, normal, 9.0, 1, 1, TRUE |
| `options` | below | |

Events of Opakapaka's step 1 (`event, step, fraction, fraction_end, kind, ref, biology, fished`):

```
1 0 1 NA spawning   1  1 NA     |  5 1 1 NA ageing     NA NA NA
2 1 0 NA index      1  1 NA     |  6 1 1 NA spawning    2  1 NA
3 1 0 NA removal    1  1 NA     |  7 1 1 NA settlement  1 NA NA
4 1 0  1 survival  NA  1 TRUE   |  466 75 1 NA terminal NA NA NA
```

One `index` event per index row; one `snapshot` event per snapshot accumulator (`ref` = its number). Ties: order of the names, then month.

`options`: `n_age` int; `first_age` dbl (`min_age / dt`; labels and selectivity at age); `first_growth_age` dbl; `growth_plus_group`; `initial_state`; `initial_f_pulses` int (1); `catchability_unit` (`"centred"` under both presets until #302); `prior_mapped_only` lgl; `lambda_recruitment`, `lambda_initial_recruitment`, `lambda_prior`, `lambda_penalty` dbl. #299, #300 and #351 add their own (demand of the penalty, count of a shared prior). No preset name is stored.

`first_growth_age` is 1: 0.2.0 counts growth ages from 1 whatever `min_age` is, and Opakapaka has `min_age` 0. #360 changes it for new configurations; an import must keep 1.

## 3. Functions

New file `R/engine-inputs.R`, plain R, one function per table; `cfg` is a checked `opal_config`.

| Signature | Makes |
|---|---|
| `.opal_engine_inputs(cfg)` | the whole list; calls those below |
| `.opal_engine_partitions(cfg)`, `.opal_engine_length_bins(cfg)`, `.opal_engine_options(cfg)` | `partitions` and `partition_sets`; `length_bins`; `options` |
| `.opal_engine_versions(cfg)`, `.opal_engine_version_index(cfg, versions)`, `.opal_engine_biology(cfg, versions, version_index)` | those tables |
| `.opal_engine_parameters(cfg, versions)` | `parameters`, `constants`, `version_values`, `map`, `bounds`, `random`, `phases` |
| `.opal_engine_map_constants(inputs, cfg, map = inputs$map, random = inputs$random, mode = "fit")` | what depends on the map (R9): `priors`, `deviation_map`, both `bias_adjustment` columns. #361 gives it the rules of R35 |
| `.opal_engine_catch(cfg)` | catch by fleet, step and fraction in model units; fractions by method (R12) |
| `.opal_engine_index_records(cfg, tables)`, `.opal_engine_composition_records(cfg, tables)`, `.opal_engine_accumulators(cfg, tables)` | records, `index_obs`, `comp_obs`, `schemes`; `tables` is the list so far |
| `.opal_engine_events(cfg, tables)`, `.opal_engine_removals(tables)`, `.opal_engine_settlement(cfg, tables)` | those tables |

Shared with the adapter, one source each: `.opal_catch_steps()`, unit conversion, `.opal_row_timing()`, `.opal_version_lookup()`, `.opal_parameter_to_engine()`, `.opal_prior_to_engine()`, the selectivity conversion, `.opal_composition_registry()`, `.opal_pool_composition()`, `.opal_integerize_composition()`. Computed twice, compared in section 6: effective n, scaled counts, creep order.

## 4. Field map from 0.2.0

| 0.2.0 | Here |
|---|---|
| `n_year`, `first_yr`, `last_yr`, `years` | `steps` |
| `n_season`, `n_fishery`, `n_index` | none: counts of rows. `n_season` is 1 until #308 |
| `n_age`, `min_age`, `age_a`; `growth_plus_group_adjust` | `options` |
| `len_bin_start`, `len_bin_width`, `n_len`, `len_lower`, `len_upper`, `len_mid` | `length_bins` |
| `catch_obs_ysf`, `catch_units_f`; `first_yr_catch` | `removals$catch`, `$in_weight`; no removal before it |
| `cpue_data` `ts`, `fishery`, `index`, `value`, `se`, `units` | `index_records` and its event; other columns are unused by 0.2.0 |
| `cpue_switch`, `lf_switch`, `wf_switch`, `removal_switch_f` | none: unused rows have no record; `distribution` |
| `lf_n`, `lf_n_int`, `lf_year`, `lf_fishery`, `lf_scheme`, `lf_rebin_s`, `lf_scheme_edges`, `lf_addtocomp`, `lf_tails` (and `wf_`) | `composition_records`, `schemes` |
| `lf_obs_flat`, `lf_obs_ints`, `lf_obs_prop` | `comp_obs`, by `distribution` |
| `lf_minbin`, `lf_maxbin`, `wt_*`, `wf_rebin_matrix` | in `schemes$rebin` |
| `lf_var_adjust`, `lf_obs_in`, `lf_*_f`, `lf_*_fi`, `lf_nbins*`, `lf_native_i`, `lf_edge_tol`, `lf_season`, `lf_dm_zero_*`, `n_lf` | none: used up in making `n` and `comp_obs`, or another layout of them |
| `sel_type_f`, `sel_basis_f`, `growth_model`, `growth_sd_model` | `versions$form`, `$quantity` |
| `M`, `maturity`, `fecundity`, `sex_ratio`, `weight`, `spawning_potential`, `lw_*`, `A1`, `A2`, `growth_age_offset`; `k_mult_ages` | `constants`; `version_values$index + options$first_age - 1`: the index counts from the model's first age, not from `first_growth_age` |
| `bias_adj_y`, `init_bias_adj_a` | `settlement`, `initial_ages` |
| `lambdas`; `priors`, `prior_mapped_only` | `lambda` of the records and `options`; `priors`, `options` |
| parameters, map, bounds, random, phases | same names. `par_sel[f, k]` is the element of fleet f's version with `index` k |

`rdev_y` keeps its name here. #361 renames it to `rdev_est` with the map that gives the name its meaning.

Exceptions of CONFIG-SPEC 8.5 apply as today. One more, default preset only: a sample in a step where its fleet has no catch is a snapshot, where 0.2.0 has a flat expectation (69 samples of `io_yft_obs`; R18). It takes effect with #301; until then the warning `composition_no_catch` stays true of what runs.

## 5. Conditions

Class is `opal_<id>`. E error, M message. Text in braces is filled in.

| Id | Kind, where | Text |
|---|---|---|
| `setup_new_engine_only` (new) | M, setup, phase "engine" | "opal_setup() accepts this configuration, but opal_obj() cannot build it in this version of opal: {reasons}. It needs the new engine (model contract v7)." |
| `setup_inputs_unavailable` (new) | E, `opal_obj()` | "opal_obj(): this version of opal cannot build this configuration: {reasons}. It needs the new engine, which comes with the first version of opal that has model contract v7; the configuration is kept and will run then." |
| `setup_length_grid_missing` (new) | E, phase "counts" | "The model has no length bins, but {items} need(s) them. Give them with opal_config(length_bins = c(start = , width = , count = )), or give these inputs at age." |
| `setup_setting` (new text) | E, phase "values" | "Growth version '{version}' (form \"{form}\") cannot use growth_plus_group = \"ss3_approximation\": the approximation is defined for von Bertalanffy growth only. Set growth_plus_group to \"none\"." |
| `setup_parameter_value` (new text) | E, phase "values" | "Growth version '{version}' has K multipliers and growth_ref_age_1 = {x} years, which is not the age of an age class ({a}, {b}, ..., {z} years); the curve is built class by class from that age. Give the age of a class." |
| `setup_parameter_value` (new text) **(O)** | E, phase "values" | "Growth version '{version}' (form \"cessation\") has {parameter} = {x} years, which is not the age of an age class ({a}, {b}, ..., {z} years). Give the age of a class." |
| `setup_parameter_value` (new text, after the review) | E, phase "values" | "Growth version '{version}' has growth_k_multiplier rows at index {list} (age {list} years), but the growth curve has the ages {a}, {b}, ..., {z} years only. Remove these rows." |
| `setup_catch_interval` (new) | E, phase "counts" | (1) "`timing`: catch of '{fleet}' has fraction_end = {x}, but catch_method \"{method}\" takes the catch at one instant. Remove fraction_end." (2) "`timing`: catch of '{fleet}' has no fraction_end, but catch_method \"continuous\" takes the catch over an interval. Give fraction_end." |
| same | E, `.opal_engine_events()` | (3) "`timing`: {process} of '{target}' at fraction {f} of step {s} lies inside the interval {a} to {b} of the catch of '{fleet}'. Move it to {a} or {b}." (4) "`timing`: the catch of {fleets} at fraction {f} of step {s} has different fraction_end ({values}). Give them the same." |
| `setup_composition_snapshot` (new) | M, `.opal_engine_accumulators()` | "{n} {type} composition samples of '{fleet}' ask for form \"catch_weighted\" in steps where the fleet has no catch (first: step {s}); they are compared with the numbers at age times the fleet's selectivity." |

* `{reasons}`, joined by "; ": "it has no length bins" / "biology vectors at length ({quantities}) on a length grid with as many bins as there are age classes ({n})".
* `{items}`: "the length compositions of {fleets}", "the weight compositions of {fleets}", "weight from the length-weight relationship", "the {quantity} vector at length". Selectivity at length stays `setup_selectivity_no_grid`; when it applies, `setup_length_grid_missing` is not also given.
* Removed: `stage_year_start`, `stage_vector_basis`, and the `setup_setting` text "every model needs length bins".
* `stage_catch_interval` stays for index and composition rows. For catch, `setup_catch_interval` (1) replaces it, so two tests in `test-opal-setup.R` change. (2) to (4) are reached only below setup, by calling the builder: `"continuous"` stays a stage error. `setup_composition_snapshot` likewise, because `stage_composition_form` stays until #308.
* **(O)** `print()` adds one line only when `inputs` is `NULL`: "Not built by opal_obj() in this version of opal: {reasons}." The line that counts events and records comes with #301.

## 6. Tests

* **Field by field** (section 4) for the bundled models under the legacy preset and `io_yft_obs` under the default one. Tried: catch, indices, n and scaled counts agree to 1e-15; record counts equal; 69 `io_yft` accumulators with `open` NA. Not tried: Dirichlet terms, weight rebinning, `biology`, priors, bounds, phases, a model without a grid.
* **Unchanged**: `inputs`, messages, objective and gradient of every existing configuration, against the base.
* **Model years (O)**: 0.2.0 now runs `stage_year_start` models, so show that they are right, not only that they run: a model from October with annual and monthly rows has the `inputs`, objective and gradient of the same model written with January years and shifted dates.
* **Row order**: every table shuffled; only `index_records$row` changes. Tried on Opakapaka.
* **Swordfish, small**: 5 years, 4 fleets and a survey, `dt = 1`: a fleet split into two by period, a `by_mirror()` pair, double normal and logistic, an index in numbers with age-based double normal selectivity.
* **Albacore, small**: 4 model years from October, 3 fleets, 6 ages, monthly catch, K multipliers at ages 1 to 4, SD growth variability, initial deviations shared as `"ages_2_plus"`, a mirror; and the same with annual rows.
* **Local**: the full B7 and M3 scripts, reported in `notes.md`. Tried: both build and agree to 1e-15 on the same fields.
* **Below setup**: `dt = 1/4`, two partition rows, a `"continuous"` removal, `min_age` 0 and `dt`.

## 7. What later issues read

* **#299**: `events` in order; `removals` by event; `versions`, `version_values`, `biology`, `length_bins` for the curves; `initial_removals`, `initial_ages`, `settlement`, `deviation_map`; `accumulators` for the size of A; `options`.
* **#300**: `index_records` with `index_obs`, `options$catchability_unit`; `composition_records`, `schemes`, `comp_obs`; `priors`. Its rule for shared priors (R57) needs `priors` and `map` only. Several samples per step need no new column.
* **#361**: rewrites `deviation_map`, `settlement$deviation` and `bias_adjustment` in `.opal_engine_map_constants()`; the walk does not change.

## 8. Cost

One machine, medians of 3 (Opakapaka 41; between runs its "now" was 0.16 to 0.26 s). "After" has faster versions of two shared helpers (same catch, bit for bit) and the throwaway builder, which lacks the new checks and some tables: expect somewhat more.

| | Setup now | Setup after, builder included | Allocation | `setup` object |
|---|---|---|---|---|
| `opaka_setup` | 0.26 s | 0.14 + 0.03 s | 15.1 → 16.6 MB (+10%) | 0.58 → 0.72 MB (+24%) |
| `io_yft_setup` | 5.0 s | 2.3 + 0.25 s | 1660 → 1270 MB | 5.4 → 6.4 MB (+19%) |
| `opal_baseline` | 9.3 s | 7.7 + 0.5 s | 5600 → 5450 MB | 40.6 → 44.8 MB (+11%) |

Time falls, because `.opal_catch_steps()` and unit conversion work row by row today (`io_yft_obs`: 2.3 s and 1.4 s, partly the same time).

**(O)** The object does not grow, because setup does not store the new inputs until #301. Opakapaka's allocation must stay inside the 10% gate, measured with the checks included: make the shared helpers or the builder leaner if it does not. Report it early if that fails; do not ask for a label or a baseline refresh.

## 9. Two pull requests

Both are accepted **(O)**. Part 1 on `298-engine-inputs`, part 2 on `298-engine-records`, stacked on it; only part 2 closes #298. After part 1, `.opal_engine_inputs()` returns the tables of part 1.

1. **State**: the faster shared helpers, `partitions`, `length_bins`, versions, biology, parameters, priors, options, initial tables; the grid rule, `stage_vector_basis`, the growth errors, `setup_new_engine_only`, `opal_obj()`'s error, `print()`; CONFIG-SPEC 5.2, 9.4, 9.5.
2. **Time and data**: catch, events, removals, settlement, deviation map, accumulators, records, observations; R12, R14, R18, `stage_year_start`; CONFIG-SPEC 5.3, 5.4, 5.13, 9.5.

The cut is here because `events$ref` and `removals$accumulator` point to the records. #299's curves can start on the first; its walk needs the second.

## 10. Settled here

* `par_sel` is a vector, not fleets x 6; a mirrored version is held once.
* `log_norm`, `cells` and `n` use the rounded counts for the legacy Dirichlet-multinomial, and samples whose n rounds to 0 have no record.
* The legacy import's index order (creep in the source's row order) is not kept: `creep_step` follows time (3.4). No bundled model is affected (creep is 0 in all).

## 11. Questions, as settled

1. **Size of `setup` until #301 (O).** Neither default nor alternative: setup builds and checks the inputs but does not store them (section 1).
2. **Cessation growth with a reference age between classes (O).** Setup refuses it, as `biology()` does. Allowing it would be a new feature outside stage 1b; it can be added later without changing a model.
3. **Imported index with creep, rows out of time order: FOR THE USER, before #301.** Built as ENGINE-SPEC 3.4 says: time order, with a message on import, because creep in row order gives an earlier observation more creep than a later one. It would change such a legacy model against 0.2.0. No bundled model is affected (creep is 0 in all), and nothing changes before #301.

## 12. Readings settled after the spec tests (O)

* `composition_records$cells` counts within the sample, from 1, not along `comp_obs`.
* `initial_ages` has one row per age class with an initial deviation; a value shared between versions by `share` keeps one element per version (R16).
* A split catch row (origin `"data"`) follows the catch method while its fraction is 0 and it has no `fraction_end`; with any other fraction it is edited and stays (R12).
* Weight compositions (part 2): on `dev` setup stops without the `weight_bin_*` settings, also under the default preset. If only the legacy weight grid needs them, that is an adapter limit: setup accepts the model with `inputs = NULL` and says so. The worker checks which it is.
