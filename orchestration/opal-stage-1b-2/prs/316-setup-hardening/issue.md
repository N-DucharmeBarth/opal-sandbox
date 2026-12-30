opal_setup(): validation hardening (follow-up to #243)

Follow-up to #243 (`opal_setup()`, PR #313). Three Copilot reviews, two Claude reviews and a fuzz test found about 45 invalid-input gaps in setup's validation, and #313 fixed them. Further review rounds kept finding new layers, so the remaining work is collected here instead of more rounds on #313.

## Known limits (documented in #313, not fixed)

* The format and structure phases stop at their first problem (`.opal_config_check()` and `.opal_check_structure()`, shared with `opal_config()`). Every other phase reports all of its problems.
* `setup_bins` reports the first failing composition sample, and `setup_duplicate` the first duplicated key of each table (`.opal_composition_mapping()` and `.opal_check_keys()`, #241's helpers).
* A share label that ties a length-selectivity fleet to an age-selectivity fleet is rejected as `setup_share_conflict`. The 0.2.0 adapter cannot keep such a tie without changing legacy map levels. A 0.2.0 model with such a tie would no longer set up after `opal_from_legacy()`; no bundled model has one.
* The required index terms (`index_extra_sd`, `index_hyperstability`) are checked for at least one row overall, not one row per index.

## Classes of invalid input found so far (checklist for new setup checks)

* Required rows missing entirely: a likelihood row per observed index and composition fleet, recruitment deviations, fecundity, B0, growth parameters, index terms.
* Cardinality: a second row of a scalar; rows outside the step, age or slot range; NA `index`.
* Values that the engine cannot use: zero or negative on a log scale (except where the engine takes log 0 = -Inf, such as `index_extra_sd` and `initial_f`); zero terminal natural mortality; equal growth reference ages; a Richards exponent of 0.
* Timing: NA or out-of-range fractions and steps; a stale step after a calendar change; split shares that do not sum to 1.
* Flags: `estimate = TRUE` on data-only inputs; phase schedules that `opal_obj()` rejects (an empty first phase, held in the last phase, NA or zero phases).
* Missing options: `transform`, `tails`, `var_adjust`, `add_to_comp`, including on unused rows.
* Unclassed errors that lose collected problems (a safety net now reports them with the collected problems).

## Proposed

1. Collect every problem in the format and structure phases, composition bins and duplicate keys, so the all-problems rule holds everywhere.
2. Check index terms per index (H2), and review the remaining "drop every row" cases that build on defaults (`initial_f`, `index_creep`, `length_comp_theta`, `initial_deviation`): decide whether each is intended.
3. Extend the fuzz test (`tests/testthat/test-opal-setup-fuzz.R`) with targeted edits for the classes above that random single edits rarely reach (pairs of edits, verb-built configurations, other presets), and move its runtime budget into a tiered CI setting if it grows.
4. A shared map-label namespace when the stage 1b engine replaces the adapter, so cross-quantity ties become representable.
5. Move setup's checks onto the form registry (#297) so each form's required parameters, cardinalities and value domains come from one table.

## Acceptance

* Every phase reports all its problems; the documented limits above are removed from the roxygen and spec §6.1.
* The fuzz test covers each class above with a targeted edit, its known-failure list stays empty, and legacy identity holds.
