Fit outputs by name and in table units (before or with #320)

Part of milestone "Configuration contract and stage 1a". From the milestone 1 handover review, part 1 (findings 5 and 6). The setup messages name fleets, slots and units; after `opal_fit()` the language changes to engine positions. Diagnostics-forward: the fit's diagnostics should speak the configuration's names. Builds on the #337 follow-up (selectivity labels in `summary()` and `opal_compare()`, `opal_estimates()` from the fit's record).

## Changes

1. **Names in diagnostics** (finding 5), for models built from a configuration (engine names stay for legacy objects):
   * bounds and `opal_check()`: `metrics$at_bounds` and its warning carry the `version:slot` label as well as `par_sel[k]`;
   * OSA tables and plots: fleet and index names, and calendar years, instead of `CPUE 1`, `LF 20` and "Model year";
   * `plot_composition()`: strips named by fleet, and `fishery = "F1"` selects by name;
   * `opal_catchability()`: index and fishery names.
2. **All estimates in table units** (finding 6): `opal_estimates()` covers every estimated row of `parameters` (`B0`, catchability, initial F, deviations, dispersion), not only selectivity, with table units, delta-method SE, origin and an at-bound flag. `init_from()` already holds the mapping.

## Acceptance

* Tests that fail on `dev` for each change, on a configured model (io_yft) and a legacy one (unchanged output).
* The fit record stays small (CI memory gate, +10%).
* The user articles that print these outputs are re-rendered.
