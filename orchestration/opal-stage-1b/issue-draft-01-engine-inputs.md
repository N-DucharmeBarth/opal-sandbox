Decision for milestone "Stage 1b: new engine" (dev/DESIGN.md §5.2-5.3, §5.8, §8.1; invariants 2-5).

## Decision (project lead, 2026-12-15)

**Part 1: option 1.** The new engine replaces `opal_model()` in stage 1b. The 0.2.0 engine is removed, the contract moves to v7, and v6 saved fits and the 0.2.0 call form `opal_obj(data, parameters, map)` are rebuilt through `opal_from_legacy()` (#{{N3}}). Equality tests run against opal 0.2.1 from a separate library (#{{N1}}); `opal_from_legacy()` learns seasonal models and fixed selectivity at age (#{{N2}}). Users who need the 0.2.0 engine stay on the 0.2.x line. **Part 2: the proposed input format** (P1 findings below). The options below are kept for the record.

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

A minimal event-walk engine on opal's bundled Opakapaka, IO yellowfin and bigeye baseline models (and a two-season Opakapaka variant), against `opal_model()` from `dev` 549945f:

* **Equality.** With compositions evaluated after the walk (batched), the objective difference is exactly 0 at the start values, at a perturbed vector and at Opakapaka's optimum; gradients differ by at most about 5e-15 relative to the largest element (summation order on the tape).
* **Tape and run time.** The same tape (Opakapaka 74,009 operations, identical; IO yellowfin and bigeye within 4 of about a million), and the same `fn` and `gr` time (ratios 0.99-1.02, interleaved runs).
* **Build time.** `MakeADFun` 5-9 times faster on the large models (IO yellowfin 16.7 s -> 3.4 s, bigeye 19.7 s -> 2.3 s; Opakapaka unchanged): 0.2.0's build is spent copying into year-indexed arrays (`do_dynamics()` 52%, `get_selectivity()` 22%).
* **Per-event versus batched compositions.** Evaluating each composition at its own event costs 1.5-1.7 times the gradient time and 1.4-1.9 times the tape inputs, for no gain (one atomic product per observation instead of one per fleet).
* **Not exercised:** Dirichlet and Dirichlet-multinomial compositions, time-varying selectivity, growth variants, the report-only series (`sdreport()` cost).

What it suggests the engine takes: the event list (fraction, kind, reference) in §4.4 order; side tables the events point to (catch pulses, mortality gaps, settlement, spawning, index records), with biology and selectivity versions referenced by index, never copied per year; and a table of observation **accumulators** (form snapshot or catch-weighted, opening and closing event, the observations each feeds: under 0.2.0 a fishery composition sums the catch of the year's pulses, so it is a window, not a point). The walk keeps only those accumulators and one value per index row; likelihoods are evaluated after the walk, batched per fleet and composition scheme, each term still keyed to its observation record.

Proposed: the input format above, with batched likelihood evaluation.

## Acceptance

* Answer recorded in `dev/DESIGN.md` §9 by a docs PR into `dev` (or in #{{S0}}'s PR); this issue closes with it.

## Design note

§5.8 (precompute in R, index versions, fixed iteration counts); invariants 2-5. Option 2 is the reading of §8.1's staging that keeps a working, regression-tested model at every stage.
