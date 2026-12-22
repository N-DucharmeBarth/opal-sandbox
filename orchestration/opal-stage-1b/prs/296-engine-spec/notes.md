# Notes: #296, `dev/ENGINE-SPEC.md`

* Base: `upstream/dev` b69f483b. Head after the review fixes: 21ced34a9ee5c9a347aacf8926b8b2257c40b782 on the fork branch `tmp-296-review-fixes`; `296-engine-spec` is still at the reviewed 8e859753 and moves after the fix check.
* Files: `dev/ENGINE-SPEC.md` (new; 54 rules; R51-R54 were added after the review and stand where they belong, so the numbers are not in order), `dev/CONFIG-SPEC.md` (two pointer lines: section 9.5, Appendix A), `.Rbuildignore` (one line).
* Words: 8,432 by `wc -w`, which counts table bars and pseudocode; 7,255 without them. The *(proposed, #n)* markers and the decided/proposed tables of 13.1 added about 500. Before the review: 6,718 and 5,646. The additions could not be paid for in full: the `do_dynamics()` table, repeated reasons and half of 13.1 were cut.
* Issue numbers of the held batch filled in: #360 `min_age`, #361 deviation map, #362 deviation window, #363 `opal_simulate()`, #364 zero-count cells, #365 MCMC without bounds, #366 prior machinery.

## For the project lead

**1. The cap (R26-R28).** Script and results: `cap-form/cap-form.R`, `.log`, `tape.csv`, `infeasible.csv`; `cap-form.patch` goes on the engine prototype. Tape of the recommended lean engine against the same loop without a cap:

| Model | Selectivity | No cap, lines | Bound `sum(F * smax)` | Largest rate at age |
|---|---|---|---|---|
| Opakapaka | constant | 51,093 | +2.1% | **+14.1%** |
| Opakapaka | per step | 70,137 | +1.6% | **+10.3%** |
| io_yft | constant | 347,035 | +3.8% | +4.9% |
| io_yft | per step | 448,321 | +3.2% | +3.8% |
| opal_baseline | constant | 1,603,223 | +0.7% | +1.6% |
| opal_baseline | per step | 1,742,802 | +0.7% | +1.4% |

* Start values: objective difference 0 for both forms on every model; gradient to 2.9e-14.
* Two fleets that share no ages, 55% of their fish each (Opakapaka, step 30): bound factor 0.9085, so 90.8% of a catch that could be taken; age-based factor 1. Gradients agree with central differences where the cap binds.
* Log B0 lowered by 1.5 and 3: NaN without a cap on all three models; both forms finite, all numbers positive.

| Option | Consequence |
|---|---|
| **A. Bound (written; proposed)** | cheapest; can cut a catch that could be taken once `hbar` exceeds about 0.96, for legacy models too (invariant 4). R53 makes it report this |
| B. Largest rate at age | binds only when an age loses more than about 96%; fails the 5% limit on Opakapaka, though that is about 7,200 lines on the smallest model. It cannot be made much cheaper: a maximum over 44 ages needs 43 comparisons a step, and 5% is 34 lines a step |
| C. B under the legacy preset, A by default | legacy exact in more models; two forms to test |

The age-based form was not timed for Laplace or MCMC. Its kink is for #351's MCMC test.

**2. The constant `add_to_comp` on the data (R54).** 0.2.0 adds it to the observations too.

| Option | Consequence |
|---|---|
| **A. Default preset: none on the data for the two multinomials (written; proposed)** | true zeros drop out exactly; multinomial NLL differs from 0.2.0 by -4.9e-05 (Opakapaka), -5.1e-05 (io_yft), -1.5e-03 and -1.0e-02 (opal_baseline length, weight; review). A row of R49 |
| B. As 0.2.0 on both sides | no change; the zero-cell rule finds no multinomial cell |

Dirichlet-multinomial integer counts: identical with and without the constant, except 58 cells in 11 of 1,114 io_yft samples that differ by 1. These are ties: their remainders agree to 9e-16, and the constant decides the order. No count above 0 appears in a cell that has no fish.

**3. Constant in proportion units on the prediction (R32).** `(y / sum(y) + a) / (1 + n_bin a)` for the default preset. Alternative: keep 0.2.0's numbers, whose effect depends on `count_units`.

**4. `share` across versions stays valid (R16).** Reverses a sentence of CONFIG-SPEC 5.9. Merging versions instead drops prior terms in io_yft (fleets 14-16 and 17-20).

**5. Samples in a step without catch (R18).** Default preset: snapshot instead of 0.2.0's uniform expectation (69 of 1,114 io_yft samples). Should 0.2.x warn about them?

**6. Fixed and tied deviations (R33, R36).** Default preset: fixed ones leave the density, tied ones count once. Alternative: 0.2.0's counting everywhere.

**7. Shape of `get_f()` (R44).** Harvest rate per removal, and `-log(1 - H)` summed over removals, over `dt`, averaged over the year.

## #364: what the study's zero-cell patch did

`cap-form/zero-cells.R` and `.log`, on opal b69f483b plus `dm-zero-cell.patch`. The patch skips cells whose unmarked input count (`*_obs_flat`) is exactly 0. With 0.2.0's data there are none for the multinomial. It also replaces `RTMB::dmultinom()` on `OBS()` data by a written-out density on plain numbers, and that alone gave the reported reduction:

| Model | 0.2.0, lines | Patch, 0.2.0's data (0 zero cells) | Patch, constant removed | Zero cells then |
|---|---|---|---|---|
| Opakapaka | 75,401 | -7.0% | -9.1% | 349 of 1,394 |
| io_yft | 954,475 | -13.8% | -27.8% | 33,392 of 43,446 |
| opal_baseline | 3,703,938 | -22.7% | -32.5% | 140,840 of 292,760 |

So the 14-23% holds for 0.2.0's data, but it is not from zero cells; skipping them adds to it only with option A above. (Opakapaka: the review counts 10 cells with no fish; 339 more have a raw proportion above 0 but below 1e-12, which the script treats as 0.) The Dirichlet-multinomial figures hold as stated: its integer counts have true zeros (36,403 on io_yft). #364's text should say this; it is not edited here.

## Review findings

All accepted: B1, B2, S1-S18, N1-N8, P1-P3, D1-D3. Two are met in part:

* N8, length: see the top.
* D2: `biology_timing` allows `"auto"`, `"exact"` and `"interpolated"`, so setup has no value for "start of step" to record. The gap is a row of 13.2.

## Wave 3 list of DESIGN.md proposals against this document

| Entry | Rule |
|---|---|
| Phased fits with random effects; refits skip the start check | not for this document (#281, #267); the stage message is in section 1 |
| Runtime cache bounded by count | not for this document |
| Form registry | 3.3, #297 row of section 12 |
| Selectivity of any length | 3.3 (slot count may depend on options; options that are not parameters have a place), #297 row |
| Engine readability | R51, R4, #299 row |
| Simulation and residuals for every model | R52, R7, #300 and #363 rows |
| Diagnostics-forward presentation | not for this document |
| #248 usability review (default priors, origin of rows, argument names) | not for this document |
| `sdreport` cost | R45, superseded list of section 1 |

No conflict found with this list. The revised DESIGN.md (`design-wave-3`, d080cdc8) differs from the specification in three places:

* DESIGN 5.6 (proposed text) has one cap factor per step; R26 has one per removal event. They differ only with several pulses in a step (imported seasons). Per event is what a pulse needs: each solves its rates from the numbers at its own time.
* DESIGN 5.7 says the `get_*()` functions return `data.table`s; R44 says `data.frame`, as CONFIG-SPEC does for every table.
* DESIGN 5.6 quotes 0.5% to 2.6% for the cap with constant selectivity. `cap-form/` gives +2.1, +3.8 and +0.7% against the same lean loop. The per-step figures (3.2% and 0.7%) agree. "Exact forms of the cap cost more tape" (DESIGN 11) holds: +1.4% to +14.1%, within 5% on IO yellowfin and WCPO bigeye but not on Opakapaka.

The readability check of the pseudocode renamed two clashes: `b` was both the bias factor and the biology version (now `v`), and `M` both the deviation map and natural mortality (now `M_a`). Nothing in the pseudocode is a step for setup; the centred q and the constant in numbers are named forms that setup selects (R4).

## Decisions where the inputs were silent or disagreed

| # | Question | Taken | Why |
|---|---|---|---|
| 1 | `config_format`: brief and issues say "1 to 2" / "format 2 migration" | 2 to 3 (R40) | `.opal_config_format` is already 2 (#337); CONFIG-SPEC 5.12a says the later change takes 3 |
| 2 | Annual index and composition rows with `year_start_month` | the model year holding the midpoint, not split (R14) | CONFIG-SPEC 4.2-4.3, and what `opal_config()` writes today (`.opal_row_timing()`, run for start months 1, 4, 7, 10) |
| 3 | `share` across versions | stays valid (R16) | in `io_yft` fleets 14-16 and 17-20 share all estimated slots with one version each; the `par_sel` prior is evaluated on every element, so merging versions drops prior terms. Contradicts a sentence of CONFIG-SPEC 5.9, not edited here (brief: pointers only) |
| 4 | Composition sample in a step where its fleet has no catch | default preset: snapshot (CONFIG-SPEC 4.6 as written); legacy: 0.2.0's uniform expectation (R18) | see the finding below |
| 5 | Migration and `length_grid_tails` | a format 2 configuration without the row gets `"renormalise"` (R41) | migration must not change a model silently; #304 is silent |
| 6 | Fixed or tied deviations in the density | default: outside the density / counted once; legacy: identity map with 0.2.0's penalty over all elements (R33, R36) | golden test needs 0.2.0's counting |
| 7 | Deviation fixed at a value other than 0 | offset `r0`, b = 0 (R33) | silent in #361; the simplest form that keeps the value |
| 8 | b for MCMC after a penalised fit | the MCMC build uses b = 1 (R35) | "b = 1 for MCMC fits" (2026-12-20) |
| 9 | Event `kind` as string or integer code | string in the table (3.1) | invariant 9; P1 proposed integer codes for speed, which the builder may still use |
| 10 | Explicit `survival` rows (P1) or a gap column (phase 3 prototype) | explicit rows, with `fished` for owned intervals (R11, R12) | the two sequences are the same; rows are testable |
| 11 | Shape of `get_f()` | harvest rate per removal and `-log(1 - H) / dt` (10.1) | #311 leaves the shape to #296; proposal for review |
| 12 | Composition constant in proportion units | `(y / sum(y) + a) / (1 + n_bin a)` (R32) | "proportion units" in comment-352; formula is mine, #352's text could not be read here |
| 13 | Rule numbers R1-R54 and CONFIG-SPEC's reservations R1-R16 | cite as "ENGINE-SPEC R5" | |
| 14 | Contract label during 1b | v7 from the first object (R2) | #301's scope; the outline's development label is obsolete |

## Finding: uniform expectations in 0.2.0

69 of the 1,114 length samples of `io_yft_data` (fleets 10, 12, 13) are in a step where the fleet has no catch but has catch in others. 0.2.0 takes the expected composition from the catch at age, which is 0 there, so after `add_to_comp` the expectation is uniform (each bin 1/39 on the three rows inspected). Under the multinomial these samples add a constant to the objective; under the Dirichlet-multinomial they also inform the fleet's dispersion, wrongly. `opal_baseline_data` has none. Not fixed anywhere; the spec keeps it under the legacy preset and uses a snapshot under the default preset. Whether 0.2.x should warn is for the project lead.

## Checks

* Names cited as existing were grepped in `R/` or CONFIG-SPEC at the base; everything else is marked new.
* The pseudocode of sections 4.2 and 5 was written out in plain R and run against `opal_model()`'s report at the start values: spawning biomass (fished, unfished), numbers and catch at age agree to 7e-15 relative or better on Opakapaka, `io_yft` and `opal_baseline`, with the cap factor exactly 1 and equal penalties. With log B0 lowered by 3, `opal_model()` gives NaN on all three (the third run by the reviewer); the walk keeps all numbers positive, largest rate 0.9993.
* Re-run after the review fixes on the three models: same agreement.
* Run by the reviewer: the pseudocode on a two-season Opakapaka (difference 0), and the likelihood formulas of section 6 (index 3e-13; compositions 6e-14; skipping zero cells 5e-15).
* Not run: any fit; the uncentred q, the proportion-unit constant and the per-year map, which 0.2.0 has nothing to compare with.
* `test-opal-setup-catalogue.R` and `test-spec-338-rename.R` (they parse CONFIG-SPEC): pass (12 and 99 expectations, re-run after the fixes). The full test suite and R CMD check were not run (no code change).
* `git merge-tree --write-tree` of the head: clean with `origin/337-followup` (7610654), `origin/347-setup-start-messages` (c32965f) and `origin/350-attach-retry` (3dd4f8a) and `origin/design-wave-3` (d080cdc8).
* `.Rbuildignore` now excludes the file, as it does the two other `dev/` specifications.

## Sources of the numbers in the specification

| Number | Source |
|---|---|
| per-event compositions 1.5-1.7 times the gradient time | `prototypes/engine-loop/report.md` |
| cap: tape percentages, 0.55 / 1.1 / 0.91 | `cap-form/` (above); the study's +0.5, +1.8 and +2.6% in comment-351 are for another combination |
| cap: 5% limit; blue shark `sum(F)` | `posting-2026-12-22/comment-351.md`; prototype patch, `.opal_proto_cap_scalar()` |
| 1e-10 equality | `comment-300.md`, `issue-D5-zero-count-cells.md` |
| q bounds 0.001 to 10 | CONFIG-SPEC 5.12 |
| `sdreport()`: 10 to 17 s plus 2 ms per value | `opal-milestone-1/README.md`, wave 3 list (io-yft prototype) |
| SS3 matrix to 1e-8 | `issue-draft-12-length-grid-tails.md` |
| 69 samples of `io_yft_data` | counted here (above) |

## Left for other pull requests

* DESIGN.md: the design pull request (`design-wave-3`), merged before this one.
* CONFIG-SPEC: the `share` sentence (5.9), "one per settlement step" (5.7), and `config_format` 3 (5.2): with the issues that implement them.
* CONFIG-SPEC section 10, question 9 (double-normal joiners) is "routed to the stage 1b engine", but no 1b issue holds it.
