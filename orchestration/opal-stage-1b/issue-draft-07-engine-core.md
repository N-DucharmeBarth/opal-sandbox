Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.1-5.3, §5.6, §5.8; invariants 1, 2, 11).

## Goal

The new engine: state `N[age, p]` on one flat partition axis (length one in 1b) with no time dimension, walking each step's event list from #{{E2}} and dispatching by operator type.

## Scope

* Operators: inflow (settlement through L at the legacy timing, f = 1), survival (M over each gap; catch removal by `"harvest_rate"`, the only catch method in 1b), record (index and composition predictions, spawning output through W), transition (ageing with the plus group at the step end).
* Legacy initial equilibrium; one survivorship calculation for the initial state, the unfished state and reference points (invariant 11).
* Biology versions computed once per version, selectivity per version pair used by an event (§5.5); atomic age-length-key products where 0.2.0 has them.
* Observation accumulators (snapshot or catch-weighted windows, #{{B1}}) kept for the likelihood (#{{E4}}); no history on the tape (outputs rebuild it after the fit, #{{N5}}).
* An internal tape builder (`MakeADFun` on the engine inputs) used by the tests until #{{E5}} wires `opal_obj(setup)`.
* Fixed iteration counts, no branching on parameter values (invariant 2); `obj$fn(obj$par)` finite (invariant 1).

## Acceptance

* At the start values and at a perturbed vector, numbers at age, spawning output, recruitment, harvest rates and predicted catch equal `opal_model()`'s (live, or through the 0.2.1 reference harness #{{N1}}): identical for Opakapaka and `wcpo_bet`; for `opal_baseline` and `io_yft` identical except CONFIG-SPEC §8.5's recompute exceptions, with the tolerance stated.
* Flexible time step: a quarterly model with `dt = 1/4` (ages counted in quarters, every event at `f = 0` or `f = 1`) built from the tables equals 0.2.0 running the same model with quarters as model years (objective, gradient, numbers at age, spawning output), so the step length is exercised before stages 5-7 add within-step timing (work plan Task 1).
* Two identical partitions (the group duplicated, recruitment halved each), built with the internal builder, reproduce the one-partition results (§7; the axis is exercised before stages 11a/11b).
* Laplace inner state independent of evaluation history: on a random-effects model, `obj$fn(par)` after any earlier sequence of evaluations equals a fresh tape's (#232 note).
* Tape size and gradient time no worse than 0.2.0 beyond noise on the benchmark models (principle 2; method from sandbox prototype P1).

## Dependencies

#{{E2}}. May be branched from #{{E2}}'s branch before it merges (stacked PR).

## Design note

§5.1 (flat axis, D1), §5.3 (operators), §7 (nothing hard-codes one sex, area, season or annual steps). Pope and continuous F (stages 6, 10) plug into the survival operator; the catch method stays a setting (invariant 7).
