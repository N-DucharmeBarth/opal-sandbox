Decision for milestone "Stage 1b: new engine" (dev/CONFIG-SPEC.md §5.12 "Catchability unit"; dev/DESIGN.md invariants 4, 5).

## Question

When stage 1b removes the centring of index predictions, does the legacy preset keep it?

## Context

* 0.2.0 centres each index's log predictions (`get_cpue_like()`): `log pred_i = log(adjust_i) + omega log(sum_n_i) - centre + log_cpue_q`, `centre` the log mean of the index's unscaled predictions. Stage 1a stores q in this centred unit (#285, PR #291).
* CONFIG-SPEC §5.12 reserves for stage 1b: the stored unit becomes the uncentred q, with a `config_format` bump and a migration at the starting values (#{{E6}}).
* For a free q, centred and uncentred q are the same model: same maximum likelihood, same fitted values. But the optimiser's path, the bounds (`log_cpue_q` bounds) and the priors (0.2.0's normal prior on `log_cpue_q`) are in different units, so fitted estimates and the golden Opakapaka test would no longer match bit for bit.

## Options

| Option | For | Against |
|---|---|---|
| 1. **Proposed:** a setting keeps centring under the legacy preset (name proposed `index_centring`, legacy `TRUE`, default `FALSE`) | Invariant 4 stays exact; no numerical-change protocol in 1b; legacy bounds and priors keep their meaning | A legacy-only branch in the index likelihood (resolved in R, not on the tape) |
| 2. Remove centring everywhere; the golden test changes under the numerical-change protocol | One index likelihood | A contract-level numerical change in 1b, before stage 4's v7; every legacy fit moves slightly |

## Acceptance

* Answer recorded in `dev/DESIGN.md` §9 (or in the stage 1b specification, #{{S0}}); this issue closes with it.

## Design note

Invariants 4 and 5; principle 3 (the setting gets a default, a name, a message and an example in #{{E6}}).
