Decision for milestone "Stage 1b: new engine" (dev/CONFIG-SPEC.md §5.12 "Catchability unit"; dev/DESIGN.md invariants 4, 5, 9).

## Decision (project lead, 2026-12-15)

**Option 1**: the string setting `catchability_unit` (`"centred"` / `"uncentred"`), legacy `"centred"`, default `"uncentred"`, with the migration below. The options below are kept for the record.

## Question

When stage 1b removes the centring of index predictions, what unit does the stored catchability have, and does the legacy preset keep centring?

## Context

* 0.2.0 centres each index's log predictions (`get_cpue_like()`): `log pred_i = log(adjust_i) + omega log(sum_n_i) - centre + log_cpue_q`, `centre` the log mean of the index's unscaled predictions, one centre per index. Stage 1a stores q in this centred unit (#285, PR #291).
* CONFIG-SPEC §5.12 reserves for stage 1b: the stored unit becomes the uncentred q, with a `config_format` bump and a migration at the starting values (#{{E6}}).
* For an **estimated** q of one index, centred and uncentred q are the same model (same maximum likelihood, same fitted values), but the optimiser's path, the bounds and 0.2.0's prior on `log_cpue_q` are in different units, so the golden Opakapaka test would no longer match bit for bit. For a **fixed** q, or a q **shared** by several indices (one value, one centre per index), no uncentred value reproduces the centred model: converting them changes the model.

## Options

| Option | For | Against |
|---|---|---|
| 1. **Proposed:** a string setting `catchability_unit`, `"centred"` (0.2.0) or `"uncentred"`; the stored q is in that unit. Legacy preset `"centred"`, default preset `"uncentred"` | Invariant 4 stays exact; no numerical-change protocol in 1b; legacy bounds and priors keep their meaning; a model is never changed silently | One more branch in the index likelihood (resolved in R, not on the tape) |
| 2. Remove centring everywhere; the golden test changes under the numerical-change protocol | One index likelihood | A numerical change before stage 4's v7; every legacy fit moves slightly; fixed and shared q change meaning |

Migration from `config_format` 1 under option 1 (#{{E6}}): a legacy-preset configuration gets `"centred"` and keeps its q unchanged; a default-preset configuration whose catchability rows are all estimated and unshared is converted at its start values to `"uncentred"` with a message; one with a fixed or shared q stays `"centred"`, with a message saying how to switch and that switching changes the model.

## Acceptance

* Answer recorded in `dev/DESIGN.md` §9 (or in the stage 1b specification, #{{S0}}); this issue closes with it.

## Design note

Invariants 4, 5 (never reinterpret silently), 9 (string option); principle 3 (default, name, message and example in #{{E6}}).
