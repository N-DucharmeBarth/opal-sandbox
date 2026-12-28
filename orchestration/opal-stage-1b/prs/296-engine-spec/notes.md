# Notes: #296, `dev/ENGINE-SPEC.md`

* Base: `upstream/dev` b69f483b. Head: 727620c4910d2cfd27d1b68cfc94e83f1631454d on `tmp-296-review-fixes` (second review applied); `296-engine-spec` is at aa99814d.
* Files: `dev/ENGINE-SPEC.md` (new; 55 rules; R51-R55 were added after the review and stand where they belong, so the numbers are not in order), `dev/CONFIG-SPEC.md` (two pointer lines: section 9.5, Appendix A), `.Rbuildignore` (one line).
* Words: 9,856 by `wc -w`, which counts table bars and pseudocode; 8,586 without them. The *(proposed, #n)* markers and the decided/proposed tables of 13.1 added about 500. Before the review: 6,718 and 5,646. The additions could not be paid for in full: the `do_dynamics()` table, repeated reasons and half of 13.1 were cut.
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

**Decided 2026-12-22: B, for both presets.** The options as they were put:

| Option | Consequence |
|---|---|
| **A. Bound (first written)** | cheapest; can cut a catch that could be taken once `hbar` exceeds about 0.96, for legacy models too (invariant 4). R53 makes it report this |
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

Fix check (21ced34a): F1-F5 and F7-F9 done. F6, settled by the orchestrator in 3.3 (one partition group in stage 1b; stage 11a says the rest): `version_index` holds the versions of quantities (growth among them) by partition, not rows of `biology`, so the text did not say how an event or a composition record finds one biology row per partition. Stage 1b has one partition, so nothing there depends on it.

## Second review (`review-2.md`, at aa99814d)

All accepted.

| Finding | Where |
|---|---|
| B1 what the penalty reads | R29, section 5 pseudocode, R49, #351 row, 13.2 |
| S1 fixed initial-age deviations | section 7 after R33, R49, #361 row |
| S2 b in projections | R46, R49, #310 row, 13.2 |
| S3 prior on the uncentred q | R38, 13.2 |
| S4 stable cap | section 5 pseudocode, R26, #351 row |
| S5 multinomial with fractional n | 13.2 |
| S6 constant added twice in simulation | R54, #363 row |
| S7 deviations held by phase | R33, R9, #361 row |
| S8 `get_f()` | R44 |
| S9 what an implementer has to guess | 3.1, 3.4, R23, R18; each read in `R/dynamics.R` and `R/model.R` |
| S10 superseded sentences, one value per component | section 1, #300 row |
| N1-N7 | R26; R54 (kept at 3.87); R23; R36 and R49; R53; PR text (R14 is #239's rule); 3.1 example |

* **S4, plain-R walk with the new form** (start values; largest relative difference from `opal_model()`):

| Model | Spawning biomass | Numbers at age | Catch at age | Smallest `hmax` |
|---|---|---|---|---|
| Opakapaka | 3.5e-16 | 1.5e-15 | 5.7e-15 | 0.012 |
| io_yft | 5.4e-16 | 1.7e-15 | 1.3e-13 | 0.001 |
| opal_baseline | 1.8e-15 | 5.1e-15 | 2.1e-14 | 0.0018 |

  Log B0 lowered by 3: numbers positive on all three, capped rate 0.9993069. At `hmax` 1e13 and 1e17 `hmax * cap` is 0.9993069 (the earlier form: 1.0003 and 0), and no random state of 200 went negative at 1e11 to 1e17 (the earlier form: 21 at 1e13, 100 at 1e15). No bundled model breaks the 1e-10 equality. An event with `hmax` below about 3e-7 would, for its own catch: the factor differs from 1 by about 1e-16 / `hmax`.
* Differs from the suggested form: 1e-12 is added to both sides of `cap = hcap / hmax`. Without it a selectivity that is 0 at every age gives 0 / 0; the rest is unchanged.
* The tape percentages of R28 were measured with the earlier form of the cap, not again with this one.
* B1 checked in the same walk: `opal_baseline` with log B0 lowered by 0.05 has a penalty of 109 from `sum(F)` and 0 from `hmax` (0.487).
* S6 goes one clause beyond the suggestion: a legacy sample in a step without catch has `y` = 0, so `y / sum(y)` is 0 / 0, and it keeps the constant.
* S7: R9 names the exception for deviations and keeps "phases included", because other constants (for example the key product when growth is held in an early phase) do change between phases.
* N2: DESIGN.md section 9 says 3.88 for the same test; this document says 3.87.
* Outside questions: (1) `sel_versions`, R48; it exists on `337-followup`, not yet on `dev`. (2) `survival_deviation`, 13.2: fits CONFIG-SPEC, where `index` is one element number, `parameters` has a key that can take another column, and a new column is a `config_format` step (5.2). (3) `years` under `"per_year"`, R34; `years` and `step_in_year` come with #347, which makes both an error there today.
* Open for #310: R46 does not say how a projection tells a drawn deviation from one given as a fixed value; both arrive in one matrix today.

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

No conflict found, with this list or with the revised DESIGN.md (`design-wave-3`, efd2d07d).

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
| 13 | Rule numbers R1-R55 and CONFIG-SPEC's reservations R1-R16 | cite as "ENGINE-SPEC R5" | |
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
* `git merge-tree --write-tree` of the head: clean with `origin/337-followup` (7610654), `origin/347-setup-start-messages` (c32965f) and `origin/350-attach-retry` (3dd4f8a) and `origin/design-wave-3` (59fe4e03); 350 was not repeated for the second review's fixes.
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
