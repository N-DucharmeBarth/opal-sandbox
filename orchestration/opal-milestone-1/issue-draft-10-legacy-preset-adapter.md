Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §5.7, §6 invariant 4, §8.1 stage 1a).

## Goal

The legacy preset and the temporary adapter: today's models run through the new interface on today's engine, unchanged.

## Scope

* `opal_from_legacy(data, calendar)`: today's data list (plus parameters and map) to an `opal_data` object and configuration tables.
* `opal_config(data, preset = "legacy")`: the configuration that reproduces opal 0.2.0.
* The adapter: configuration to today's data list, parameter list and map, as used by `opal_obj()`. Temporary; removed in stage 1b.

## Acceptance (§8.1 key tests)

* For every bundled model (`opal_baseline`, `opakapaka`, `wcpo_bet`, `io_yft`): `identical()` holds between the original data list, parameter list and map and the adapter's output after `opal_from_legacy()`.
* The golden Opakapaka test (`tests/testthat/test-golden-opaka.R`) passes when the model is built through `opal_config(preset = "legacy")`; objective and gradient identical to 0.2.0.
* No numerical change and no contract bump (engine untouched).

## Dependencies

#{{W3}}, #{{W4}}

## Design note

Invariant 4 (legacy preset reproduces 0.2.0 exactly) and invariant 5 (no numerical change, so no contract bump in 1a). The adapter is internal (principle 1: setup output is not a supported level).
