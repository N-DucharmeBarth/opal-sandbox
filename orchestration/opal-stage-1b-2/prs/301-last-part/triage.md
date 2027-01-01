# Rulings on the review of the last part of #301 (8db54c7c, 8085efe7), 2026-12-31

| Finding | Ruling |
| --- | --- |
| 1 (blocking) `setup_prior_random` stops models that are right: random effects that are no deviations, and deviations whose own term has weight 0 | Fix as tried: only recruitment and initial deviations whose own weight is not 0; ENGINE-SPEC section 6 with the same condition; both cases as tests |
| 2 `opaka_setup` near the limit of the memory job | Renew the row in the benchmarks pull request, with the table of where it comes from in the text (checks that were wanted, no time lost); that one is merged first |
| 3 advice of `legacy_creep_order` | Fix: by `ts` and `month` |
| 4 nine mistakes no test notices | A test each |
| 5 message for a curve that takes everything | Only when the selected fish of an age differ in mean length from all of it (a simple limit) |
| 6 text of `setup_weight_of_selected` | The reviewer's proposal, with fleets |
| 7 to 11 | Yes |
| Design 1 random deviations with weight 0 and no prior | #361: refused there (decided 2026-12-31); with a prior they are right, as finding 1 says |
| Design 2 own configuration with creep and unsorted rows | The same message at setup, until #309, if it is a line or two |
| Design 3 `wcpo_bet` has a catch of -1 | Stays; the message is true |
| Three cuts | Yes |

## Check of the fixes at d806760d and d60d0906 (2026-12-31)

Benchmarks ready. Import: A (internal error for a curve that is 0 on all bins), B (the side "longer/shorter" is often wrong: left out) and C (two tests): fix, then Gemini.

## Gemini's review of 67ff9d03 (`gemini-review.md`), 2027-01-01 (UTC)

Run again by the orchestrator: 1 (two of three cases), 2, 5: as reported.

| Finding | Ruling |
| --- | --- |
| 1 `simulate()` stops for random effects whose only density is a prior, with a false reason | True; **fixed in #361's branch**, which has the density of the deviations and their priors in one place. Here only the text of the specification and the draft: until then `simulate()` stops |
| 2 `length_weight` asked for weight samples outside the calendar | Fix with `.opal_setup_composition_fleets()`, as proposed |
| 3 `legacy_creep_order` | Fix all five. Case 5 (several observations of an index in one step, out of order, with creep: the engines differ without a word) is the one that matters; results of imports and of sorted data stay the same to the last bit |
| 4 pairs of biology and selectivity | Fix by pairs, if it does not grow; partitions come with stage 11a |
| 5 zero spawning output on the engine of 0.2.0 | Fix |
| 6 to 10 | Fix |
| Question 1: second tape when all random elements are fixed | New engine: if it is one line, yes. 0.2.0's stays |
| Questions 2 and 3: limits of the message on selected weight | Stay: it is a message, and 1% of length is a sign, not a test |
