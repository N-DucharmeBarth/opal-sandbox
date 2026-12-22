# Notes: #296, `dev/ENGINE-SPEC.md`

* Base: `upstream/dev` b69f483b. Head: 8e859753cf9576acc9ece88a2e3cbc06d3613df1 (fork, `296-engine-spec`).
* Files: `dev/ENGINE-SPEC.md` (new; 50 rules), `dev/CONFIG-SPEC.md` (two pointer lines: section 9.5, Appendix A).
* Words: 6,718 by `wc -w`, which counts table bars and pseudocode; 5,646 without them.
* Issue numbers of the held batch filled in: #360 `min_age`, #361 deviation map, #362 deviation window, #363 `opal_simulate()`, #364 zero-count cells, #365 MCMC without bounds, #366 prior machinery.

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
| 12 | Composition floor formula in proportion units | `(b / sum(b) + a) / (1 + n_bin a)` (R32) | "proportion units" in comment-352; formula is mine, #352's text could not be read here |
| 13 | Rule numbers R1-R50 and CONFIG-SPEC's reservations R1-R16 | cite as "ENGINE-SPEC R5" | |
| 14 | Contract label during 1b | v7 from the first object (R2) | #301's scope; the outline's development label is obsolete |

## Finding: uniform expectations in 0.2.0

69 of the 1,114 length samples of `io_yft_data` (fleets 10, 12, 13) are in a step where the fleet has no catch but has catch in others. 0.2.0 takes the expected composition from the catch at age, which is 0 there, so after `add_to_comp` the expectation is uniform (each bin 1/39 on the three rows inspected). Under the multinomial these samples add a constant to the objective; under the Dirichlet-multinomial they also inform the fleet's dispersion, wrongly. `opal_baseline_data` has none. Not fixed anywhere; the spec keeps it under the legacy preset and uses a snapshot under the default preset. Whether 0.2.x should warn is for the project lead.

## Checks

* Names cited as existing were grepped in `R/` or CONFIG-SPEC at the base; everything else is marked new.
* The pseudocode of sections 4.2 and 5 was written out in plain R and run against `opal_model()`'s report at the start values: spawning biomass (fished, unfished), numbers and catch at age agree to 7e-15 relative or better on Opakapaka, `io_yft` and `opal_baseline`, with the cap factor exactly 1 and equal penalties. With log B0 lowered by 3, `opal_model()` gives NaN on the first two; the walk keeps all numbers positive, largest rate 0.9993.
* Not run: the likelihood formulas of section 6 (compared with `R/likelihoods.R` by reading only), seasonal models, any fit.
* `test-opal-setup-catalogue.R` and `test-spec-338-rename.R` (they parse CONFIG-SPEC): pass. The full test suite was not run (no code change).
* `git merge-tree --write-tree` of the head: clean with `origin/337-followup` (7610654) and `origin/347-setup-start-messages` (c32965f).
* `.Rbuildignore` lists `dev/DESIGN.md` and `dev/CONFIG-SPEC.md` by name but not the new file, so it would ship in the built package, as other `dev/` files do. Not changed (brief: nothing else); the line would be `^dev/ENGINE-SPEC\.md$`.

## Sources of the numbers in the specification

| Number | Source |
|---|---|
| per-event compositions 1.5-1.7 times the gradient time | `prototypes/engine-loop/report.md` |
| cap: 5% tape; 0.04; blue shark `sum(F)` | `posting-2026-12-22/comment-351.md`; prototype patch, `.opal_proto_cap_scalar()` |
| 1e-10 equality | `comment-300.md`, `issue-D5-zero-count-cells.md` |
| q bounds 0.001 to 10 | CONFIG-SPEC 5.12 |
| about 0.06 s per ADREPORTed value | CONFIG-SPEC Appendix A |
| SS3 matrix to 1e-8 | `issue-draft-12-length-grid-tails.md` |
| 69 samples of `io_yft_data` | counted here (above) |

## Left for other pull requests

* DESIGN.md sections 9 and 11 (the decisions; the stock-recruit question of `design-note-stock-recruit.md`) and the pending amendments: the later amendments PR.
* CONFIG-SPEC: the `share` sentence (5.9), "one per settlement step" (5.7), and `config_format` 3 (5.2): with the issues that implement them.
* CONFIG-SPEC section 10, question 9 (double-normal joiners) is "routed to the stage 1b engine", but no 1b issue holds it.
