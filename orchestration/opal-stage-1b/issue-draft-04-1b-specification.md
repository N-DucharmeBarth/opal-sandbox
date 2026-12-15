Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5, §8.1 stage 1b).

## Goal

`dev/ENGINE-SPEC.md`: the stage 1b counterpart of `dev/CONFIG-SPEC.md`. CONFIG-SPEC stays the contract of the tables; ENGINE-SPEC says how `opal_setup()` turns them into engine inputs and what the engine computes. Every stage 1b pull request is checked against it, as CONFIG-SPEC was for stage 1a (#237).

## Scope

1. Scope and status: what 1b runs, which stage messages (CONFIG-SPEC §9.5) it lifts (`stage_outputs`, `stage_year_start`, spline selectivity forms, random effects free before the last phase from #281) and which stay; the contract label of new-engine objects until stage 4 (#{{B1}}).
2. Layers: `opal_config` -> `opal_setup()` -> engine inputs -> `opal_obj(setup, ...)`; the adapter and `cfg$legacy` removed.
3. Engine inputs (#{{B1}}): event list per step, partition index sets, versions and map, biology versions, observation records, parameter list, map, bounds, priors, random set, phases.
4. The loop: state `N[age, p]`, operators, legacy initial state, one survivorship calculation (invariant 11).
5. Likelihoods by observation event; objective = reported terms (invariant 6).
6. Catchability: uncentred unit, `config_format` 2 migration, start rule, legacy centring (#{{B2}}).
7. Report: 0.2.0-shaped fields (#{{B3}}) and the ADREPORT set from `outputs`.
8. New settings with default, fishery-term name, message and example: legacy centring, length-grid tails (#{{E8}}), spline forms (#{{E9}}).
9. Migration `config_format` 1 -> 2.
10. Tests that define done (golden under legacy; engine inputs against the adapter's data list; Laplace history independence; timing against 0.2.0).
11. Open questions carried (default spawning fraction, fishery-term selectivity, split catch parts, analytic q).

An outline is in opal-sandbox `orchestration/opal-stage-1b/spec-outline.md`.

## Acceptance

* Docs PR into `dev`, reviewed against DESIGN.md §2, 5-7 and CONFIG-SPEC; the decisions #{{B1}}, #{{B2}}, #{{B3}} recorded.
* CONFIG-SPEC §9.5 and Appendix A point to it.

## Dependencies

#{{B1}}, #{{B2}}, #{{B3}} (the draft can start on their proposals).

## Design note

The contract the later issues are checked against; no code.
