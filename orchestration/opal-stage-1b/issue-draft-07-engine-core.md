Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.1-5.3, §5.6, §5.8; invariants 1, 2, 11).

## Goal

The new engine: state `N[age, p]` on one flat partition axis (length one in 1b) with no time dimension, walking each step's event list from #{{E2}} and dispatching by operator type, run from setup output.

## Scope

* Operators: inflow (settlement through L at the legacy timing, f = 1), survival (M over each gap; catch removal by `"harvest_rate"`, the only catch method in 1b), record (index and composition predictions, spawning output through W), transition (ageing with the plus group at the step end).
* Legacy initial equilibrium; one survivorship calculation for the initial state, the unfished state and reference points (invariant 11).
* Biology versions computed once per version, selectivity per version pair used by an event (§5.5); atomic age-length-key products where 0.2.0 has them.
* Records kept for the likelihood (#{{E4}}) and for the report (#{{B3}}).
* Fixed iteration counts, no branching on parameter values (invariant 2); `obj$fn(obj$par)` finite (invariant 1).

## Acceptance

* At the start values and at a perturbed vector, numbers at age, spawning output, recruitment, harvest rates and predicted catch equal `opal_model()`'s for every bundled model under the legacy preset (identical, or a stated floating-point tolerance with the reason).
* Tape size and gradient time no worse than 0.2.0 beyond noise on the benchmark models (principle 2; method from sandbox prototype P1).

## Dependencies

#{{E2}}.

## Design note

§5.1 (flat axis, D1), §5.3 (operators), §7 (nothing hard-codes one sex, area, season or annual steps). Pope and continuous F (stages 6, 10) plug into the survival operator; the catch method stays a setting (invariant 7).
