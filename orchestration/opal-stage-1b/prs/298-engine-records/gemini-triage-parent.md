# Triage of the Gemini review of #298 part 2 (3069dc76), 2026-12-24

The saved review has the user's local paths removed; nothing else is changed. The four blocking findings agree with the code as read at 3069dc76. None changes a fit: models still run on the 0.2.0 engine. B2 reaches users (a stray warning from `opal_setup()`).

| Finding | Ruling |
| --- | --- |
| B1 edges and size limits near a grid edge | accept: snap edges (length to `source`; weight to `grid` for legacy native samples) and the limits first, then `first` and `last`. Compare with 0.2.0's inputs under legacy for lengths and weights, tolerances of 0.05 to 0.5 |
| B2 stray warning, unused or out-of-calendar weight samples | accept: grids only for the types in use. Also the older gap: weight samples with `weight_bin_*` and no `length_weight` get a classed setup error |
| B3 last bin dropped at `weight_edge_tol = 0` | accept: explicit branch, as suggested |
| B4 cache key with 10 digits | accept: full precision; test with the years swapped |
| S1 order by midpoint time | accept (R17); same key as the index records |
| S2 `min_size`, `max_size` unchecked without `weight_bin_*` | accept: not finite, NaN or below 0 is a `setup_likelihood` error for every row. Any finite limit from 0 stays allowed where the sample's own bins are used: correct CONFIG-SPEC 5.10. A range that leaves a fleet without any fish is said (message), not silent |
| S3 surviving mutations | accept all; the proposed tests may be used after each value is checked by hand by the separate author, not by running the code. Then repeat our own mutation list and Gemini's |
| S4 hand-worked fractional weights | accept: the 36/61 and 25/61 example. The two unlisted edits of the author's file: put the deleted test back (hand-worked tests stay, even when another covers them), keep the exact singular text instead of the regular expression, and list every remaining edit in the PR text |
| N1, N2 | accept |
| N3 | keep the tie-breaker as a defence, correct the comment |
| D1 event pointer by position | accept: match by reference, and test shuffled index names with fractions (M07) |
| D1 fields the engine does not read | keep `edges` (#312, #363), `open` and `close`; say in ENGINE-SPEC who reads each |
| D2 `length_weight[1]` | keep; stage 8 note in ENGINE-SPEC 13.2 |
| D3 second warning after the suggested years | accept if it is a few lines: the suggested years must pass the same test themselves; else a sentence in the help |

**Lesson.** Limits, tolerances and units were tested at their defaults only. For #299 to #301: for every setting read by new code, one hand-worked test with a value other than the default.
