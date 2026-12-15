# Stage 1b specification: outline (for S0)

S0 writes `dev/ENGINE-SPEC.md` in opal (docs PR into `dev`), the stage 1b
counterpart of `dev/CONFIG-SPEC.md`. CONFIG-SPEC stays the contract of the
tables; ENGINE-SPEC says how setup turns them into engine inputs and what the
engine computes. Every stage 1b PR is checked against it, as CONFIG-SPEC was
for 1a. Decisions B1-B3 (and B4, B5) are settled before it is final; the
draft can start on the recommendations.

Assumed recommendations (overridable in the decision issues): B1 (2) old
engine frozen for v6 objects and the 0.2.0 call form until stage 4; B2 (1)
`catchability_unit` setting (legacy `"centred"`); B3 (1) 0.2.0-shaped report for one-partition
models; B4 plus-group setting, default preset `"accumulate"`; B5 splines in
1b.

## 1. Scope and status
* What 1b runs (the 0.2.0 feature set from tables), what stays rejected by
  stage (CONFIG-SPEC §9.5 rows unchanged except `stage_outputs`,
  `stage_year_start`, spline forms, random effects free before the last
  phase (#281)).
* Contract: new-engine objects carry a development contract label until
  stage 4's v7; v6 objects keep running on the frozen 0.2.0 engine (B1).

## 2. Layers
`opal_config` -> `opal_setup()` -> engine inputs (`setup$engine_inputs`;
`setup$engine = "event_walk"`) ->
`opal_obj(setup, ...)` -> RTMB tape. The adapter (`.opal_adapter()`) and
`cfg$legacy` are removed; `opal_from_legacy()` writes tables only.

## 3. Engine inputs (what setup hands the engine; B1, P1)
* `steps`: calendar rows (step, year, season, dt).
* `events`: one row per event, ordered as CONFIG-SPEC §4.4 (within a
  fraction in [0, 1): settlement, records, catch; at f = 1: movement,
  ageing, spawning records, settlement): step,
  fraction, kind, operator (inflow / survival / record / transition), target
  (fleet, index, pool), partition set, version ids, biology version id.
* `partitions`: index sets over `p` built from `partitions` and
  `partition_groups` (length 1 in 1b).
* `versions`: per quantity, version id -> parameter vector (any length; slot
  counts from the registry), and the map (target x step x group -> version).
* `biology`: the list of distinct biology versions (fraction x group x growth
  version) and selectivity-biology pairs that events use.
* `observations`: one record per observation event (index row, composition
  sample) with its event id, likelihood component, form, weights and data.
* `parameters`: the RTMB parameter list, map, bounds, priors, random set and
  phases, built from `parameters` and `phases` rows (table units converted
  to engine scales, CONFIG-SPEC §5.12).
All plain R, testable without AD (invariant 3).

## 4. The engine loop
* State `N[age, p]`; no time dimension; history stored only for what records
  and the report need.
* Per step, walk `events`: inflow (settlement through L, legacy f = 1
  timing), survival (M over each gap; catch removal by the catch method,
  only `"harvest_rate"` in 1b), record (index and composition predictions,
  spawning output through W), transition (ageing with plus group at the
  step end).
* Initial state: legacy equilibrium (one survivorship calculation for the
  initial state, unfished state, reference points; invariant 11).
* Fixed iteration counts, no parameter-dependent branching (invariant 2).

## 5. Likelihoods by observation event
* Each observation record contributes one term; the objective is the sum of
  the reported weighted likelihood, prior and penalty terms (invariant 6).
* Forms: lognormal index (centred under the legacy setting, B2), multinomial,
  Dirichlet, Dirichlet-multinomial (linear) for length and weight
  compositions, with 0.2.0's rebinning and tail rules.
* Batched or per-event evaluation as P1 recommends; the record keeps the
  event identity either way.

## 6. Catchability (E6)
Uncentred q from `config_format` 2: the migration rule (CONFIG-SPEC §5.12),
the start rule, the legacy centring setting, `opal_catchability()`.

## 7. Report (B3)
* 0.2.0-shaped fields for one-partition models (names and dimensions listed),
  so projections, plots, sensitivity, validation and MSY keep working.
* ADREPORT set from `outputs` rows (E7); default 0.2.0's four series.

## 8. Settings added in 1b
`catchability_unit` (legacy `"centred"`, default `"uncentred"`), `length_grid_tails` (name proposed; `"renormalise"` /
`"accumulate"`), `config_format` 2; spline forms in the registry with stage
1b. Each with default, fishery-term name, message and example (principle 3).

## 9. Migration
`config_format` 1 -> 2 on read and in `opal_setup()`: q converted at the
start values with a message (CONFIG-SPEC §5.12). Saved v6 fits: unchanged
(old engine).

## 10. Tests that define done
* Golden Opakapaka and every bundled model under the legacy preset:
  objective, gradient and fitted estimates identical to 0.2.0 (invariant 4).
* Engine inputs equal the adapter's data list for every bundled model, before
  the adapter is deleted.
* Laplace: `obj$fn` at a parameter vector is the same after any sequence of
  earlier evaluations as on a fresh runtime (#232).
* Timing against 0.2.0 on the benchmark models (principle 2).

## 11. Open questions carried
Default spawning fraction (stage 7), fishery-term selectivity (stage 5),
split catch parts (stage 6), analytic q (stage 8).

## Revision (2026-12-15, decisions 1, 1, 3)
§7 becomes the `get_*()` output tables (columns with sex and area, aggregation rules) and the projection interface at 0.2.0 scope; no 0.2.0 view. New §7a: removal of the 0.2.0 engine, contract v7, v6 rebuild, reference harness against opal 0.2.1.
