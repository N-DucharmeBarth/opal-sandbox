Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.2-5.5, §5.8; invariant 3).

## Goal

`opal_setup()` builds the stage 1b engine's inputs from the configuration tables in plain R, as specified in #{{S0}}: the event list per step, partition index sets, versions and the version map, biology versions and selectivity-biology pairs, observation records, and the RTMB parameter list, map, bounds, priors, random set and phases.

## Scope

* Events from `calendar` and `timing` rows, ordered by fraction and kind (CONFIG-SPEC §4.4), with operator types (inflow, survival, record, transition).
* Version parameter vectors of the registry's lengths (#{{E1}}) and the map target x step x group -> version.
* Observation records: one per index row and composition sample, with its event, likelihood component and form, weights and data on the model grid (the composition mapping of #241/#243).
* Parameters converted from table units to engine scales (CONFIG-SPEC §5.12).
* Setup output stores these as `setup$engine` (internal level, DESIGN §2); `print.opal_setup()` summarises them.

## Acceptance

* For every bundled model under the legacy preset the inputs carry the same numbers as the adapter's 0.2.0 data list (a test maps each field; the adapter is still present until #{{E5}}).
* Built and tested without AD (invariant 3); no RTMB call.
* `stage_year_start` lifted: a model year split by `year_start_month` (October-September) gives the right steps and events, tested on a MULTIFAN-CL-style calendar.

## Dependencies

#{{S0}}, #{{E1}}.

## Design note

Invariant 3 (mappings are data); §5.8 (precompute in R, index versions); §7 (nothing assumes one partition, one season or annual steps: tests with `dt` = 1/4 and with two partition rows built but rejected by setup until 11a/11b).
