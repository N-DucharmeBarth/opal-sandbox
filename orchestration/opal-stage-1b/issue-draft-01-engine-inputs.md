Decision for milestone "Stage 1b: new engine" (dev/DESIGN.md §5.2-5.3, §5.8, §8.1; invariants 2-5).

## Question

What does `opal_setup()` hand the stage 1b engine, and what happens to the 0.2.0 engine (`opal_model()`) during stage 1b?

## Context

* §8.1 stage 1b: "the event-walk loop in operator form, with the state carrying a partition axis; likelihoods indexed by observation event; adapter removed". Key test: golden tests match under the legacy preset.
* Stage 4 owns the contract bump to `opal_model_contract_v7` and the rebuild path for saved fits (§8.1). Saved v6 fits store 0.2.0 data lists; invariant 5 forbids reinterpreting them silently.
* Stage 1a keeps the 0.2.0 call form `opal_obj(data, parameters, map)` unchanged (#243).
* Sandbox prototype P1 ([report](https://github.com/N-DucharmeBarth/opal-sandbox/blob/claude/opal-stage-1b-orchestrator/orchestration/opal-stage-1b/prototypes/engine-loop/report.md)): an event-walk engine against `opal_model()` on bundled models: equality, tape size, gradient and build time, per-event versus batched composition records. Its findings are summarised below.

## Part 1: the fate of the 0.2.0 engine

| Option | For | Against |
|---|---|---|
| 1. Replace `opal_model()` in 1b; the 0.2.0 call form and v6 fits go through `opal_from_legacy()` and the new engine | One engine from 1b | Pulls stage 4's saved-fit rebuild into 1b; no reference engine left for equality tests in stages 1b-3 |
| 2. **Proposed:** keep `opal_model()` frozen (no new features) for v6 objects and the 0.2.0 call form until stage 4; every configuration runs on the new engine | Golden and equality tests keep their reference; stage 4 keeps its scope; v6 fits are never reinterpreted | Two engines in the package for a few months |

Under option 2, objects built on the new engine carry a development contract label until stage 4; stage 4 rebuilds them from their stored configuration (a saved model is its configuration, DESIGN §5.7), so no 1b-3 fit is stranded.

## Part 2: the engine's inputs

Proposed (the stage 1b specification, #{{S0}}, writes it out): plain-R tables built by setup, testable without AD (invariant 3):

* `events`: one row per event in each step, with operator type, target, partition set, version and biology-version ids, ordered as CONFIG-SPEC §4.4: within a fraction in [0, 1) settlement, records, catch; at the step boundary (f = 1) movement, ageing, spawning records, settlement (0.2.0's sequence, which the legacy preset writes at f = 1);
* partition index sets (length one in 1b), version parameter vectors of any length with the version map, the biology versions and selectivity-biology pairs events use;
* one observation record per index row and composition sample, keyed by its event;
* the RTMB parameter list, map, bounds, priors, random set and phases from the `parameters` and `phases` tables.

## P1 findings

{{P1}}

P1 informs whether composition records are evaluated per event or batched at the end, and whether the loop is unrolled per step or per event.

## Acceptance

* Answer recorded in `dev/DESIGN.md` §9 by a docs PR into `dev` (or in #{{S0}}'s PR); this issue closes with it.

## Design note

§5.8 (precompute in R, index versions, fixed iteration counts); invariants 2-5. Option 2 is the reading of §8.1's staging that keeps a working, regression-tested model at every stage.
