# Decisions for the project lead: ENGINE-SPEC (#296)

Numbers and options in full: `notes.md`, "For the project lead". The specification holds option A of each, marked as proposed.

| # | Question | Options | Orchestrator's recommendation |
|---|---|---|---|
| 1 | What the harvest-rate cap bounds (#351) | A: sum of each fleet's largest rate (tape +2.1 / +3.8 / +0.7% on Opakapaka / IO yellowfin / WCPO bigeye; can cut a catch that could be taken: 9% in a two-fleet test). B: the largest harvest rate at age (+14.1 / +4.9 / +1.6%; never cuts such a catch in the test). C: B for legacy, A by default | **B**, accepting that Opakapaka goes over the 5% limit (about 7,200 lines, the smallest model). Known catch should be taken whenever it can be |
| 2 | Constant `add_to_comp` on the observed proportions, default preset, multinomial and Dirichlet-multinomial | A: no longer added (changes the likelihood by 5e-5 to 1e-2 units; lets the engine skip empty cells, IO yellowfin tape -28% instead of -14%). B: as 0.2.0 | **A** |
| 3 | Same constant on predictions, default preset (#352): formula | `(y / sum(y) + a) / (1 + n_bin * a)`, `a` in proportions | **accept** |
| 4 | One estimated value shared by several selectivity versions (`share`) | A: stays allowed; reverses a sentence of CONFIG-SPEC 5.9. B: merge the versions, which drops prior terms in IO yellowfin | **A** |
| 5 | Length samples in steps where their fleet has no catch (69 of 1,114 in `io_yft_data`) | Default preset: compare with the selected numbers at age, instead of 0.2.0's flat composition. Separately: should 0.2.x warn? | **yes** to both |
| 6 | Fixed and tied recruitment deviations, default preset | A: a fixed one leaves the penalty, tied ones count once. B: 0.2.0's counting | **A** |
| 7 | `get_f()` output | harvest rate per removal, and annual F as the sum of `-log(1 - H)` | **accept** |
| 8 | Double-normal joiners that depend on the length unit (CONFIG-SPEC section 10, question 9) | stage 1b, or stage 5 with the other selectivity work | **stage 5** |

The legacy preset keeps 0.2.0's behaviour in 2, 3, 5 and 6.

**Answered 2026-12-22** (relayed by the parent): 5, yes to both (0.2.4 warns); 8, stage 5. Written into R18, R49 and section 13 of the specification and DESIGN.md section 9. 

**Question 1, answered 2026-12-22** (relayed by the parent): B for both presets, one factor per removal event; the 5% limit waived on Opakapaka; R53 kept; #351's MCMC test varies the cap's sharpness as well as the penalty scale. Written into R26-R29, R53 and 13.1.

**Questions 2, 3, 4, 6, 7, answered 2026-12-22** (relayed by the parent): 2, the constant stays on both sides, the same form on each (option B, in proportion units); 3, 4, 6, 7 accepted. New principle: statistical correctness overrides computational gains unless explicitly overruled (R55). All eight are answered.

Raised by checking the principle (13.2 of the specification; `statistics/`): the prior of a shared value is counted once per element; the Dirichlet-multinomial's data are rounded to integers.
