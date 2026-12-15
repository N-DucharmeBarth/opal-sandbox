Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.7 outputs, §7 interfaces; CONFIG-SPEC §5.11, reservation R8, `stage_outputs`).

## Goal

The `outputs` table sets the reported (ADREPORTed) quantities on the new engine; `stage_outputs` is lifted except for the stage 3 F options.

## Scope

* Default rows: opal 0.2.0's four series (unchanged).
* `adreport` on or off for each of the table's quantities, including `recruitment` and `numbers` (DESIGN §5.7: opt-in), and off for a default row.
* `age_lower`, `age_upper` on `numbers` and `recruitment`; `target` (fleet, index, pool); `vulnerable_biomass` by fishery and index at the observation time (§7 interfaces; swordfish MSE).
* `by_partition = TRUE` accepted (one partition in 1b, so the same values; tested with the internal two-partition builder of #{{E3}}).
* `fishing_mortality_*` rows stay rejected with `stage_outputs` naming stage 3.
* `sdreport()` cost stays proportional to what is asked (App. A: about 0.06 s per reported value); a message when a row adds many values.

## Acceptance

* Default outputs give the same `sdreport()` as 0.2.0 on the bundled models.
* Each accepted row kind is tested (value against the report, SE present); rejected kinds give the stage message.

## Dependencies

#{{E5}}.

## Design note

§5.7 (ADREPORT set is configuration; per-partition opt-in); §7 (vulnerable biomass at the observation time); principle 2 (sdreport cost measured).
