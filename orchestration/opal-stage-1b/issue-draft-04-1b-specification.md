Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5, §8.1 stage 1b).

## Goal

`dev/ENGINE-SPEC.md`: the stage 1b counterpart of `dev/CONFIG-SPEC.md`. CONFIG-SPEC stays the contract of the tables; ENGINE-SPEC says how `opal_setup()` turns them into engine inputs and what the engine computes. Every stage 1b pull request is checked against it, as CONFIG-SPEC was for stage 1a (#237).

## Scope

1. Scope and status: what 1b runs, which stage messages (CONFIG-SPEC §9.5) it lifts (`stage_outputs`, `stage_year_start`, `stage_vector_basis` from #243, spline selectivity forms, random effects free before the last phase from #281) and which stay; the contract label of new-engine objects until stage 4 (#{{B1}}).
2. Layers: `opal_config` -> `opal_setup()` -> engine inputs (`setup$engine_inputs`; `setup$engine` becomes `"event_walk"`) -> `opal_obj(setup, ...)`; the adapter, `cfg$legacy` and the 0.2.0 engine are removed by the end of the stage (#{{B1}}, #{{N3}}).
3. Engine inputs (#{{B1}}; P1's accumulator tables): event list per step (CONFIG-SPEC §4.4 order, including the f = 1 boundary order), partition index sets, versions and map, biology versions, observation records, parameter list, map, bounds, priors, random set, phases.
4. The loop: state `N[age, p]`, operators, legacy initial state, one survivorship calculation (invariant 11).
5. Likelihoods by observation event; objective = reported terms (invariant 6); an internal tape builder and a bare optimiser fit used by the engine issues before the object workflow (#{{E5}}).
   Rules to settle here: annual index and composition rows in a model year split by `year_start_month` (placement, as `config_year_start` places moved rows); `parameters.share` across versions after 1b (keep honouring it as map levels, or migrate to `version_map` mirrors with a message; io_yft's shared selectivity levels must keep working).
6. Catchability: `catchability_unit` (`"centred"` / `"uncentred"`), `config_format` 2 migration (a q-specific migration inside 1b; §5.2's stage 4 migration function reworded), start rule (#{{B2}}).
7. Outputs (#{{B3}}): the `get_*()` long tables (columns including sex and area for later partitions, aggregation rule per kind of quantity, DESIGN §5.7), the projection interface at 0.2.0's scope, and the ADREPORT set from `outputs`.
7a. Removal of the 0.2.0 engine (#{{B1}}): contract v7, detection and rebuild of v6 fits through `opal_from_legacy()`, the reference harness against opal 0.2.1 (#{{N1}}). Which stage 2-4 items DESIGN §8.1 moves into 1b.
8. New settings with default, fishery-term name, message and example: `catchability_unit`, length-grid tails (#{{E8}}), spline forms (#{{E9}}).
9. Migration `config_format` 1 -> 2.
10. Tests that define done: golden Opakapaka identical under the legacy preset (invariant 4); other bundled models identical except CONFIG-SPEC §8.5's recompute exceptions, with tolerances; engine inputs against the adapter's data list; Laplace history independence; timing against 0.2.0. Which steps of the numerical-change protocol (CONTRIBUTING.md) the default-preset changes defer to stage 4.
11. Open questions carried (default spawning fraction, fishery-term selectivity, split catch parts, analytic q).

An outline is in opal-sandbox `orchestration/opal-stage-1b/spec-outline.md`.

## Acceptance

* Docs PR into `dev`, reviewed against DESIGN.md §2, 5-7 and CONFIG-SPEC; the decisions #{{B1}}, #{{B2}}, #{{B3}} recorded.
* CONFIG-SPEC §9.5 and Appendix A point to it.
* DESIGN.md §11 gains the stock-recruit parameterisation question (a question to consider, not a commitment); text in opal-sandbox `orchestration/opal-stage-1b/design-note-stock-recruit.md`.

## Dependencies

#{{B1}}, #{{B2}}, #{{B3}} (the draft can start on their proposals).

## Design note

The contract the later issues are checked against; no code.
