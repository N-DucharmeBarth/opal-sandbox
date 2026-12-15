Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.2-5.5, §5.8; invariant 3).

## Goal

`opal_setup()` builds the stage 1b engine's inputs from the configuration tables in plain R, as specified in #{{S0}}: the event list per step, partition index sets, versions and the version map, biology versions and selectivity-biology pairs, observation records, and the RTMB parameter list, map, bounds, priors, random set and phases.

## Scope

* Events from `calendar` and `timing` rows in CONFIG-SPEC §4.4's order: within a fraction in [0, 1) settlement, records, catch; at the step boundary (f = 1) movement, ageing, spawning records, settlement.
* Version parameter vectors of the registry's lengths (#{{E1}}) and the map target x step x group -> version; `parameters.share` across versions as #{{S0}} decides.
* Observation records: one per index row and composition sample, with its event, likelihood component and form, weights and data on the model grid (the composition mapping of #241/#243).
* Parameters converted from table units to engine scales (CONFIG-SPEC §5.12).
* Stored as `setup$engine_inputs`; `setup$engine` becomes `"event_walk"` (#243's field, `"0.2.0"` today); `print.opal_setup()` summarises the inputs.
* Lifts `stage_year_start`: model years split by `year_start_month` (October-September models), with #{{S0}}'s rule for annual index and composition rows that span two model years.
* Lifts `stage_vector_basis` (#243): biology vectors at length on a grid with as many bins as age classes, told apart by the version's basis.

## Acceptance

* For every bundled model under the legacy preset the inputs carry the same numbers as the adapter's 0.2.0 data list (a test maps each field), identical except CONFIG-SPEC §8.5's recompute exceptions; the record-guarded entries of §8.4 (`values`, `derived`, `weights`) derived from the tables.
* A unit test of the legacy preset's event table: ageing, then spawning at f = 1, then settlement.
* Built and tested without AD (invariant 3); no RTMB call.
* A MULTIFAN-CL-style calendar (`year_start_month` 10) with an annual index row gives the stated steps and events; a length-basis vector on an `n_age`-bin grid equals the explicit basis.

## Dependencies

#{{S0}}, #{{E1}}.

## Design note

Invariant 3 (mappings are data); §5.8 (precompute in R, index versions); §7 (nothing assumes one partition, one season or annual steps: tests with `dt` = 1/4, and the internal builder called directly with two partition rows, which setup still rejects until stages 11a/11b).
