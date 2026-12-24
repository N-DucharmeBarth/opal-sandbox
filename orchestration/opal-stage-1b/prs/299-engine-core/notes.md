# Notes: #299, engine core and cap

Branch `299-engine-core` (fork), eight commits on 9d7311a5: the five of the design, two for findings on #298 part 1 (below) and the user's decision on the youngest age class. Design: `design.md` (section 12 holds the answers to its review). Head and checks: `pr-draft.md`.

## For the user

Nothing open.

**Decided by the user, 2026-12-24: A.** Under the default preset the youngest age class does not count in spawning output, neither in B0 nor in the walk, so an unfished stock stays at B0. The legacy preset keeps the rule of 0.2.0. Reason: it would be odd for fish to contribute to spawning in the step in which they recruit; the case is rare, and shorter steps deal with it.

* Built in e619e168: `options$spawning_classes` (`"from_second"`, legacy `"all"`), read in the curves, where class 1 of the spawning potential becomes 0.
* **Effect if the bundled models used the default preset:** numbers at age by 1.2e-7 at most and spawning output by 4.3e-8 (`opal_baseline`), 7e-9 on `wcpo_bet`, none on Opakapaka and `io_yft`. In the example of the review (three classes, the youngest as fecund as the next) the legacy rule starts at 150 and goes to 90, 87 and 83.8; the default stays at 150.
* **Message** above 0.1% of the unfished spawning output at the start values (`setup_spawning_youngest`), and an **error** when no other class spawns (`setup_spawning_youngest_only`). Both are written and tested; `opal_setup()` calls them from #301 on. Until then only the tests' tape builder gives the error. The engine itself has no such check (R51).
* **Comparison with 0.2.0 that changed:** one, "the default preset differs from 0.2.0 only where the specification says" (`test-engine-equality.R`). Its maturity at age 1 was above 0 and is now 0. All others use the legacy preset.
* The fixed point holds for mean recruitment. With deviations of 0 and a bias adjustment of 1 the walk has median recruitment, as before, so the test sets the adjustment to 0.

## Settled while building

* **Commit order:** removal and cap come before the walk, so that each commit passes its tests alone.
* **`R/engine-removal.R`** is a third new file; the design had its functions in `R/engine-walk.R`.
* **Legacy initial F of 1e-8** stands in `constants$log_init_F_f`; `initial_removals$source` says where a row's value is. The rows for fleets without a parameter come last.
* **Checks below setup:** partitions with different biologies at a step that an event asks for ("internal: ..."), and fewer than two age classes (`opal_setup_setting`). `opal_setup()` did not refuse one age class when the tables were edited by hand.
* **A fault of #298 in the first commit:** `.opal_engine_version_at()` returned one NA for no targets or steps, so a table without rows got a column of length 1.
* **`.opal_growth_curve()` stays**, and still calls `get_growth()`. The engine's functions take values on the log scale, and the round trip would change start values of the default preset in their last digits. It goes with `get_growth()` (#309). A growth form from a user's script needs it before that (#384).
* **ENGINE-SPEC:** new sentences for the tables, for R15 (functions of forms, start values of a new form; #384) and for R22 (a state in, a state out), and a row in 13.2 (one factor per event cuts the catch of every area; stage 11b). CONFIG-SPEC: the `initial_state()` row.
* **Ties for the largest harvest rate:** tape and central differences agree when the tied ages belong to one fleet. Where a second fleet touches some of the tied ages there is a kink, and only finite values are tested.

## Review fixes and rebase (`tmp-299-rebase`, 44123c62 on 3069dc76)

Unfolded fixes: `tmp-299-review-fixes` (93569707, from d4d3b6cb). `299-engine-core` has not moved.

* **M1, M2, S1, S2, N1 to N5, D1 to D3** are in. Each of the 23 errors put into the code of the fixes (the five of M2, the sixth, and the thin cover of both error lists) makes a hand-worked test fail.
* **S1, one name less than asked:** a stock-recruit form without `B0` is not an error. The specification test of #384 registers such a form, and its author's tests may be changed for the rule of catch not taken only. The engine only reports `B0`. To check it too, add `"B0"` in `.opal_check_form_value()` and `B0 = exp(par[["log_B0"]])` to the form of that test.
* **S1 and S2 use plain errors**, not classed ones: an id needs a row in CONFIG-SPEC section 9, which is for messages of the functions users call. #305 or #384 can class them when users can register forms.
* **Partition stop moved.** Tests of #298 build the tables of models whose partitions differ in biology, so the builder cannot stop on them. `.opal_engine_one_biology()` stops where the engine is set up, like the check of the youngest class; **#301 calls both from `opal_setup()`** (ENGINE-SPEC section 12).
* **Biology of a step when partitions part:** the row of partition 1 and its set. Part 2's lookup took the first row with those versions, which could be the row of an earlier step.
* **One value without a basis** is that value at every age (`.opal_vector_at()`), in ENGINE-SPEC 3.3 and tested.
* **Tests of #298 changed:** two in `test-spec-298-tables.R` (legacy initial F of 1e-8), in their own commit; and in the worker's tests two expected tables with the new columns.
* The first commit fails those two tests until the second.
* **Checks at 44123c62, all pass:** extended suite 26,890 (4 skipped), R CMD check 0 errors, 0 warnings, 2 NOTEs, 9,966 of 9,966 captures identical to 3069dc76, 8 memory cases (`opaka_setup` 15.84 MB, gate 16.06). `document()` changed nothing at 264d8995, before the last small rebase. Tape, value and gradient of three small models (that head, against d4d3b6cb) are identical, except that #359's bias adjustment of 0 for initial deviations of 0 makes one tape 15 operations shorter; with the old adjustment it is identical too.

## Two findings on #298 part 1, the engine's side

Now in part 1 (rebase): the rounding of `first_age`, and the sets of partitions. What follows is the state before.

In their own commits, to be reconciled with part 1's version when this branch is rebased.

* **First age (c781677c).** `options$first_age` is now rounded with `.opal_whole_steps()`, the one line that part 1 changes too: the test needs it. The test runs the engine at 5 / 12 and 7 / 12 of a year by steps of 1 month and at twice those by steps of 2; it fails without the rounding. No double next to 5 / 12 gives exactly 5 steps, so the reference has the whole number written into the options.
  * **Other quotients by `dt`:** the reference ages and the ages of the K multipliers were rounded already. The age offset of cessation growth is not, but nothing compares it. `R/config-defaults.R:349` (start values of selectivity at age) divides without rounding: the start values can differ in their last digit. Left alone, because rounding would change start values of existing models.
* **Biology by partition (6b1ef97d).** Built in the settled form; I see no reason against it. The name of an added set is `biology of p1, p3`, made unique if a group has it. A row is looked up by its versions *and* by covering all partitions: with versions that part or meet at some step, two rows can have the same versions and different sets.
  * **Left for stages 8 and 11a:** `.opal_engine_growth_at_start()` (setup's growth checks) and `.opal_engine_bin_grid()` (weight samples) read the first row of `biology`. The second also matters for a length-weight relationship that changes by step, which would use the first one for every sample. `opal_setup()` stops such a model today (`opal_stage_versions`), so this is for stage 8.

## Checks of phase 2

All at e619e168, all pass: extended suite with the tests against 0.2.1 (22,984 checks), R CMD check, the 8 memory cases (`opaka_setup` 15.78 MB, gate 16.06), 9,966 of 9,966 captures identical to 9d7311a5, `document()` without changes. Commits 1 to 7 passed the engine tests one by one. Timings, tape and the gradient table are from the fifth commit; the later ones do not change the walk or a model under the legacy preset. **To be repeated after the rebase** on part 1 and `dev`.

## Equality with 0.2.0

Largest relative difference at the start values / with every parameter changed. Unfished numbers and spawning output, R0, alpha, beta, M, spawning potential and the initial penalty are identical in all four; the cap is exactly 1.

| | Numbers at age | Spawning output | Harvest rate at age | Index quantity | Composition numbers |
|---|---|---|---|---|---|
| Opakapaka | below 6e-15 in every quantity | | | | |
| `io_yft` | 3.9e-14 / 2.1e-14 | 1.9e-14 / 9.4e-15 | 6.2e-15 / 2.7e-15 | 2.2e-16 | 2.5e-14 / 1.4e-14 |
| `opal_baseline` | 3.0e-14 / 2.8e-14 | 1.2e-14 / 1.0e-14 | 7.6e-15 | 8.4e-15 | 2.8e-14 |
| `wcpo_bet` | 5.0e-14 / 5.1e-14 | 2.4e-14 | 1.1e-14 | 1.7e-14 | 9.4e-16 |

Catch in `io_yft`: 4.3e-16. A single number is the larger of the two points. These were measured before the last changes to the test helpers; the tests now hold every quantity to 1e-12 at both points.

**Gradient** of the scalar of `design.md` section 6, every parameter free, installed (compiled) package, start / changed. Relative to the element itself:

| | Largest absolute difference | Worst element | Its size, beside the largest |
|---|---|---|---|
| Opakapaka | 2.9e-15 / 5.8e-15 | 1.2e-14 (`rdev_y`) / 7.2e-15 (`log_sigma_r`) | 3e-3 of 2.1 / 7e-3 of 2.1 |
| `io_yft` | 1.1e-14 / 1.2e-14 | 8.2e-14 (`par_sel`) / 6.4e-14 (`rdev_y`) | 8e-14 of 16 / 1e-3 of 9 |
| `opal_baseline` | 4.5e-13 / 9.1e-13 | 1.4e-12 (`log_k`) / 1.8e-13 (`rdev_y`) | 0.09 of 119 / 5e-3 of 1,311 |
| `wcpo_bet` | 4.2e-14 / 3.2e-14 | 1.8e-10 / 8.0e-11 (`par_sel`, not estimated) | 5e-8 of 2.8 / 5e-6 of 3.4 |

The tests ask 1e-9 by element, with a floor of 1e-8 of the largest element (the design: 1e-8 with that floor). I first had 1e-10 without a floor, set from runs of code that was not compiled; the extended suite then failed on `wcpo_bet` at 2e-10. The element is 4.8e-8 and differs by 8.6e-18, which is rounding, so the limit was wrong and not the engine.

**Whole objective** (the new engine's records in the likelihood code of 0.2.0): equal to 2e-12 in absolute value. Its gradient at the start values differs by at most 8e-12 of the largest element. By element the worst on `opal_baseline` is 5e-8, in elements that are nearly 0 there: the start is almost an optimum (largest element 0.13), and no element differs by more than 1e-12. With every parameter changed the worst is 3e-14.

**First tape under `load_all()`.** On `opal_baseline` the first tape of a session has 40 operations more than later ones (1,102,100 against 1,102,060), and its gradient differs by 2e-14 (1e-12 for the whole objective). It comes from code that R has not compiled yet: with the installed package, which is compiled, all tapes are the same. A difference of this size between two tapes in a development session is therefore no error.

## Tape, time, memory (Q3)

The whole objective of 0.2.0 against the same likelihood code on the new engine's records, with and without the cap; one thread. 0.2.0 is `opal_model()` as users run it.

| | Tape: 0.2.0 / no cap / with cap | Cap adds | Gradient, ms, same order | First build, s: 0.2.0 / new | Peak memory, MB: 0.2.0 / new |
|---|---|---|---|---|---|
| Opakapaka | 75,401 / 75,401 / 85,871 | +13.9% | 0.59 / 0.60 / 0.72 | 0.7 / 0.5 | 72 / 87 |
| `io_yft` | 954,475 / 954,488 / 1,001,317 | +4.9% | 9.4 / 9.4 / 10.6 | 35 / 1.4 | 267 / 218 |
| `opal_baseline` | 3,703,938 / 3,703,363 / 3,789,788 | +2.3% | 60.8 / 60.0 / 59.8 | 36 to 43 / 5.3 to 6.1 | 625 / 534 |
| `wcpo_bet` | 857,371 / 857,332 / 890,035 | +3.8% | 9.4 / 8.6 / 9.1 | 30 / 1.2 | 260 / 247 |

* Within R28 (about 5%, waived for Opakapaka). R28 quotes +1.5% for `opal_baseline`; the tape that had been measured then was not this one.
* **Gradient time:** medians of 60 interleaved rounds (`opal_baseline`: 25), while the test suite ran on another core. The quartiles overlap. On `io_yft` the new engine was slower in both runs made (12% and 24% by the median, 7% by the lower quartile), and on Opakapaka by about 20%: the cap's share there. On the other two there is no clear difference.
* **Build:** the second build of 0.2.0 in a session is faster (13 to 20 s on the three large models), the new engine's is about the same.
* **Memory** is what building the tape, one value and one gradient add to the peak of the process, two runs each. Only Opakapaka needs more (15 MB).
* Not a user's experience yet: `opal_obj()` uses the new engine from #301 on.

## Do the tests notice errors?

23 errors, put into the walk (16) and the removal (7) one at a time. The hand-calculation tests alone found 21. The two they missed: catch at age of a second removal replacing that of the first, and a snapshot with the wrong fleet's selectivity. Both now have a check, and both are found.

## For other issues

* **#300:** `.opal_engine_object()` takes an objective that calls `.opal_engine()` itself, so that the density of the deviations can come first. The engine returns `vulnerable` with the 1e-6 of 0.2.0.
* **#301:** `.opal_catch_not_taken()` makes the table for the message of R53.
* **#310:** `.opal_walk()` starts from any state, and returns one.
