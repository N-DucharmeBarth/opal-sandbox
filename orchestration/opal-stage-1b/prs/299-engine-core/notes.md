# Notes: #299, engine core and cap

Branch `tmp-299-rebase` (fork), 13 commits on 3069dc76, head 6985d453; it becomes `299-engine-core`, which still has the state before the review (eight commits on 9d7311a5). Design: `design.md` (section 12 holds the answers to its review). Head and checks: `pr-draft.md`.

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

## Review fixes and rebase (`tmp-299-rebase`, 6985d453 on 3069dc76)

Unfolded fixes: `tmp-299-review-fixes` (93569707, from d4d3b6cb). `299-engine-core` has not moved.

* **M1, M2, S1, S2, N1 to N5, D1 to D3** are in. Each of the 23 errors put into the code of the fixes (the five of M2, the sixth, and the thin cover of both error lists) makes a hand-worked test fail.
* **After the fix check (F1, F2):** the rule is now that a stock-recruit form must return only what the walk uses: `R0`, `recruits` and `equilibrium`. `B0`, `alpha` and `beta` are reported when it returns them and are absent otherwise. In R15, `R/opal-forms.R` and a test with constant recruitment.
* **S1 and S2 use plain errors**, not classed ones: an id needs a row in CONFIG-SPEC section 9, which is for messages of the functions users call. #305 or #384 can class them when users can register forms.
* **Partition stop moved.** Tests of #298 build the tables of models whose partitions differ in biology, so the builder cannot stop on them. `.opal_engine_one_biology()` stops where the engine is set up, like the check of the youngest class; **#301 calls both from `opal_setup()`** (ENGINE-SPEC section 12).
* **Biology of a step when partitions part:** the row of partition 1 and its set. Part 2's lookup took the first row with those versions, which could be the row of an earlier step.
* **One value without a basis** is that value at every age (`.opal_vector_at()`), in ENGINE-SPEC 3.3 and tested.
* **Tests of #298 changed:** two in `test-spec-298-tables.R` (legacy initial F of 1e-8), in their own commit; and in the worker's tests two expected tables with the new columns.
* The first commit fails those two tests until the second.
* **Checks at 44123c62, all pass:** extended suite 26,890 (4 skipped), R CMD check 0 errors, 0 warnings, 2 NOTEs, 9,966 of 9,966 captures identical to 3069dc76, 8 memory cases (`opaka_setup` 15.84 MB, gate 16.06). `document()` changed nothing at 264d8995, before the last small rebase. Tape, value and gradient of three small models (that head, against d4d3b6cb) are identical, except that #359's bias adjustment of 0 for initial deviations of 0 makes one tape 15 operations shorter; with the old adjustment it is identical too.

## Penalty on lost catch (`tmp-299-lost-catch`, ba52831b on 6985d453)

Built as in `lost-catch-brief.md`, with 1e-24 in place of its 1e-30 (below). Tests of the engine and the specification, form registry and extended equality: no failures. The full suite, R CMD check and the captures were not run again.

**Gradient bits.** Under the default preset the gradient is not always bit-identical to 6985d453: with 1e-30, 6 of 477 elements on `io_yft` differed by up to 2e-15 relative; with 1e-24 none did on the four models, which is chance. Which elements differ changes with any operation added to the tape. Adding 1 to 1001 unrelated operations to the old code gave differences of up to 1.5e-14 relative on `io_yft` and `opal_baseline`, with the value unchanged.

**Tape.** Operations added: 1,501 / 36,422 / 30,561 / 30,521 (Opakapaka, `io_yft`, `opal_baseline`, `wcpo_bet`), which is 1.7 / 5.7 / 3.0 / 3.4% of the tape of the walk with a small objective, and 1.7 / 3.6 / 0.8 / 3.4% of the whole objective in the table below. With the cap, `io_yft` is then 8.7% above no cap, against the 5% of R28, which was set for the cap alone. Gradient time: up to about 0.5 to 1 ms more on `io_yft`, within the noise elsewhere.

**V of exactly 0.** Random parameters between the bounds, 20 ages, each form by age and by length, compared with 6985d453:

| Form | Points (V = 0) | Gradient not finite: before / now | Hessian not finite: before / now | Largest gradient, 1e-30 / 1e-24 (now) |
|---|---|---|---|---|
| logistic | 3,000 (1,266) | 0 / 0 | 1,844 / 1,844 | 2e8 / 1e8 |
| double normal | 459 (0) | 16 / 16 | 453 / 453 | 1e6 / 1e6 |
| double Richards | 3,000 (2,263) | 0 / 0 | 0 / 0 | 1e24 / 7e17 |

The new term makes nothing non-finite that was finite. The NaNs come from the curves of 0.2.0 themselves (`exp()` overflows). The double normal reached no V below 1e-12 without `start` and `end` far below their bounds. The double Richards curve is a difference that rounds to 0 while its derivative does not, hence its large gradients.

`nlminb()` with bounds, in a small model with a composition and a weak prior, from starts with V = 0:

| | Takes the catch | Converged |
|---|---|---|
| logistic, before / now (1e-24) | 39 / 127 of 127 | 127 / 127 |
| double Richards, before / now (1e-24) | 59 / 150 of 150 | 97 / 150 |
| double Richards, 1e-30 (the brief) | 148 of 150 | 146 |
| double Richards, 1e-20 | 150 of 150 | 150 |

No error and no value that is not finite in any run. **The guard is 1e-24** (accepted by the orchestrator, 2026-12-24), not 1e-30. The largest gradient at those starts falls from 4.5e17 to 3.4e11, and the value at V = 0 from 3.05e6 to 1.72e6. 1e-20 brings the gradient to 2.6e7, but also changes the term by about 0.1% at a selectivity of 1e-20, which the specification tests check to 1e-6.

**Starts that still fail.** Of 150 double Richards starts with 0 < V < 1e-6, 6 do not take the catch (146 before the term). They end on curves with one or two ages and a height of about 1e-8 (the descending limb starts right behind the ascending one, and this form is not scaled to a maximum of 1) and take 79% to 81% of the catch. A wider curve takes all of it, but fits the composition much worse on the way, and the optimiser does not cross that. They are 500 to 810 units worse than the best fit, and R53 names the fleet. (Explanation from the review, (c).)

### Second part of the rule (L1): built as the bound (46cbd48e)

`hmax + sum_r catch[r] * max(sel[r]) * 1e-6 / ((V[r] + 1e-24) * (V[r] + 1e-6))`, as `lost-catch-brief.md` has it. Tests of `tmp-299-lost-catch-tests-3` (f04d5c90) taken unchanged.

* **Tests at ba52831b, no failures:** engine-walk 186, engine-removal 74, spec-299-cap 146, spec-299-engine 335, spec-299-lost-catch 154, extended equality 130, engine-curves 135, form-registry 869; one amend earlier engine-inputs 3,427 and engine-records 2,422. Not run: full suite, R CMD check, captures (at the final head).
* **Four models, both presets, two points:** objective and every reported value bit-identical to 6985d453, legacy tapes and gradients too. Default-preset gradients: at most 1.2e-14 relative, in 4 elements of `io_yft`, 2 of `wcpo_bet` and 40 of `opal_baseline`, both points together (4e-14 with the first way of writing the bound).
* **Operations added to 6985d453, both parts** (Opakapaka, `io_yft`, `opal_baseline`, `wcpo_bet`): 2,337 / 54,179 / 45,560 / 45,553, or 2.7 / 5.4 / 1.2 / 5.1% of the whole objective; the bound's share 836 / 17,757 / 14,999 / 15,032, or 1.0 / 1.8 / 0.4 / 1.7%. Cap and penalty over no cap: 17.0 / 10.6 / 3.6 / 9.1%.
* **Starts:** logistic 173 of 173 and 127 of 127, double Richards with V = 0 150 of 150 take the catch and converge; with 0 < V < 1e-6 144 of 150 take it, all converge (the 6 above).
* **Changed author values:** two fleets with curves that differ, penalty 2448.216297 to 2556.706093; cap on two overlapping fleets 63.0010000000 to 63.0010010335.

The measurements that led to the choice, in copies of f0ec2099. Share of the whole objective's tape, and gradient time of the walk (medians, one thread):

| | `io_yft` | `wcpo_bet` | `opal_baseline` | Opakapaka |
|---|---|---|---|---|
| Exact rule | +20.7% | +27.7% | +6.5% | +15.5% |
| Only a second maximum, of rates already on the tape | +1.4% | +2.4% | +0.6% | +7.6% |
| Bound (below) | +1.5% | +1.4% | +0.3% | +0.8% |
| Gradient, ms: now / exact / bound | 5.6 / 8.9 / 5.8 | 10.1 / 14.0 / 9.9 | 11.4 / 15.9 / 11.1 | 0.7 / 0.8 / 0.7 |

The cost of the exact rule is the second set of rates at age (ages x fleets per event, 9 to 16 fleets on `io_yft`), not the maximum. One matrix product for both sets has the same tape and changes the last bits of the numbers at age. Every event of the four models has several fleets, so a shortcut for a single fleet saves nothing. No branch on V is possible on the tape.

**Bound:** `hmax + sum_r (C[r] / (V[r] + 1e-24) - C[r] / (V[r] + 1e-6)) * max(sel[r])`. Equal to the exact rule for one fleet, never below it, and equal to about 1e-6 / V for fleets with an ordinary V. It is larger only when a fleet with a V near or below 1e-6 is off the ages with the largest rate. Then it also does not depend on the height of that fleet's curve. Two fleets without shared ages, 60 fish of 100 each, the second at V = 1e-10: 84,873 against 84,832; with a catch of 300: 91,596 against 88,836.

Both: objective and every reported value of the four models bit-identical to 6985d453 under both presets, legacy gradients too; default-preset gradients differ by up to 2e-14 (exact) and 4e-14 (bound) relative.

Starts that take the catch, 20 ages, a composition, `nlminb()` (of 100; random recruitment of 30):

| | logistic: now / exact / bound | double Richards: now / exact / bound |
|---|---|---|
| Low catch, V tiny | 100 / 100 / 100 | 97 / 97 / 97 |
| Low catch, V = 0 | 100 / 100 / 100 | 98 / 99 / 99 |
| High catch (8.5% of the biomass), V tiny | 94 / 100 / 100 | 88 / 98 / 98 |
| High catch, V = 0 | 82 / 100 / 100 | 96 / 99 / 99 |
| Two fleets, one off the fish | 89 / 100 / 100 | 91 / 99 / 99 |
| Two fleets, both off the fish | 92 / 100 / 100 | 87 / 96 / 98 |
| Random recruitment, 8 years | 30 / 30 / 30 | 29 / 30 / 30 |

100 fish and a catch of 300: smallest penalty 4,004 on the fish for both (now 731 at 1e-8); slope at 1e-8 -693 (now +58).

Tests of `tmp-299-lost-catch-tests-3` (25219be8): all hold for the exact rule. For the bound two of the new expectations do not: "two fleets, one off the fish, both on the same age" (4.4%) and "a cap on two overlapping fleets" (1.6e-8 against a tolerance of 1e-8).

## Audit of settings and input fields

Every setting and input field that the code of #299 reads. "Test": does a hand-worked test use a value other than the default, or in which a mistake would show? Found by replacing the read by its default, one at a time (71 changes, at ba52831b), and running the hand-worked tests until one failed. The tests of `tmp-299-gemini-tests` were then run on those that no test had noticed. "Trial": my own, against the author's reference walk or an equal model; all agree to rounding unless stated. **No fault found; one limit, on units, below.**

| Setting or field | Read in | Test | Trial |
|---|---|---|---|
| `cap_eps`, `catch_penalty_eps` (both penalties) | removal | yes | 0.05 and 0.3 |
| `penalty_reads` (both penalties) | removal | yes | `sum_of_rates` |
| `catch_method` | walk | no: there is one method; the tests pass others as a function | |
| `mass_units`, `count_units` | not read: the tables are converted (#298) | no | t against kg, fish against thousands: rates differ by 3e-7 and 3e-10, from the 1e-6 (limit below) |
| `in_weight` of catch and index | removal, walk, report | yes | |
| tolerance of R53 | removal | yes | |
| `initial_f_pulses`; smooth floor | initial state | yes | |
| `initial_removals`: source, selectivity | initial state | yes | initial F as constants; rows reversed |
| `initial_removals`: position of F | initial state | only with the Gemini tests | rows reversed |
| `initial_ages`: class, bias | initial state | yes | rows reversed |
| `initial_ages`: position of the deviation | initial state | only with the Gemini tests | rows reversed |
| `settlement`: step, set, share, bias, deviation, event | walk | yes | two rows with shares 0.3 and 0.7; rows reversed |
| `settlement`: spawning record | walk | only with the Gemini tests | one step earlier |
| `deviation_map`: r0, weight, row, column | walk | yes | weight 2; no entries, one entry less, rows reversed, on the tape |
| `sigma_r` in both bias terms | initial state, walk | yes; for initial ages only through equality with 0.2.0 | |
| `events`: order, ids, `fished`, fraction of survival | walk | yes | ids 17, 27, ...; index just before, at and after a catch at 0.4 (at the same time it sees the fish before the catch) |
| `events`: biology of survival | walk | yes | |
| `events`: biology of the walk and of the report | walk | only with the Gemini tests | |
| `events`: start of an interval that a removal owns | walk | **no** (all start at 0) | a removal that owns 0.25 to 1: right |
| Survival factors, 12 digits of the interval | walk | **no** (a coarser rounding is not noticed) | 1/3 and 0.33333 have their own factors |
| Position of a spawning record | walk | no: equal to the order in every full walk | |
| `removals`: order of rows, event, fleet, accumulator | walk, report | yes | reversed within and across events |
| `index_records`: selectivity, the 1e-6 | walk | yes | |
| `accumulators`: selectivity | walk | only with the Gemini tests | |
| `spawning_classes` | curves, setup | yes | |
| First age: selectivity, K multipliers | curves | yes | `min_age` 0, 2, 3 |
| First age: biology; first age of growth; `growth_plus_group` | curves | only with the Gemini tests | |
| `dt` | not read: rates and ages are per step (#298) | yes, a quarterly model | 0.5 and 0.25 |
| `year_start_month` | not read (#298) | no | 4, with all months 3 later: the same model |
| `versions`: order; `basis` | curves | yes | versions in another order |
| `version_values`: position | curves | yes | rows reversed |
| `version_values`: order of `index` | curves | only with the Gemini tests | rows reversed |
| Options of a form | curves | only with the Gemini tests | |
| Length bins: edges, midpoints | curves | yes | other width and start: 0.2% |
| Length bins of unequal width | curves | **no** | first bin twice as wide: the key equals `pnorm()` by hand |
| `biology`: growth and variability, length-weight, sex ratio, spawning potential | curves | yes | |
| `biology`: selectivity by row | curves | only with the Gemini tests | |
| `biology`: which row step 1 uses | initial state, setup | **no** (always row 1) | rows of `biology` swapped: identical |
| Partitions and sets | walk, initial state | yes | three partitions equal one |
| Tables without rows, with one row, two age classes | all | yes | also on the tape |

**For the author**, the four "no" in bold: an owning removal that starts after 0, two intervals that differ in the fifth digit, unequal length bins, and a `biology` table whose first row is not that of step 1. The first needs a method that owns its interval, which stage 1b does not have.

**Limit: the 1e-6 has no unit.** The harvest rate, index quantity, R53 and the penalty on lost catch use a fixed 1e-6 in units of the model (kg x thousands = t by default). With `mass_units = "t"` the unit is 1,000 t. A small stock then loses more to it. The same small model, in kg and in t:

| Unfished spawning stock | Rates differ by | Penalty on lost catch, kg / t | Rows of R53, kg / t |
|---|---|---|---|
| B0 = 861 | 3e-7 | 0 / 0 | 0 / 0 |
| B0 = 1 | 3e-4 | 0 / 5e-4 | 0 / 10 |
| B0 = 0.05 | 6e-3 | 1e-7 / 0.21 | 10 / 10 |

So R53 lists a fleet that has less than about one unit, whatever that is, and the penalty stops being exactly 0 there. 0.2.0 has the same 1e-6 in the rate. Harmless with the default units (1 t); not with t x thousands. *Proposed:* a row for #351, whether the 1e-6 becomes relative or setup names a stock that is small in its units. Not changed.

## Fixes of the Gemini review (`tmp-299-gemini-fixes`, from 6985d453)

One commit per finding; the rows of N4 and D share the commits named. The author's tests (3d30c822) are on top, unchanged, and pass; no error pattern had to change. The lost-catch commits are not in.

| Finding | Commit | What it does |
|---|---|---|
| B1 | f2acfb22 | M at age from the curves at the starting values, every form and biology: above 0 at the last age, elsewhere finite and not below 0. The second part is new for vectors too: M of -0.1 at a younger age passed setup before |
| S1 | b53b489b | Index quantities, spawning output, compositions, recruits, cap and penalty by event keep their full length, NA where not walked. `numbers` still has the walked steps only, as documented and tested |
| S2 | 8d69ac70 | Internal error |
| S3 | cbff3e79 | Every event: one element per fleet, dimensions of `N`, one cap, one penalty |
| S4 | a6305d4f | Empty `par`; a matrix, a list, several values of R0 or no functions are refused |
| N1 | 2a68481f | Own message, also under `"all"`; id `setup_parameter_value` |
| N2 | bb888a9f | No entry in the map; one expectation of my test in `test-engine-records.R` changed with it |
| N4, N5 | 08266ed1, 8d0fbf91 | |
| D1, D2, D3 | 7167202b | Rows in 13.2; header |
| N3 | 284ad733 | |
| S5 | 86560883 | Once per version, and per growth curve where a form may read mean length (every biology form gets it, and the engine cannot know which reads it) |

* **B1 on `dev` (a53ae269):** the same configuration (one value of M, no basis) passes setup, with 0, -0.1 and also 0.2. Building the model then stops: "M has length 1, which matches neither n_age (6) nor n_len (9)". So no fit was wrong; the new engine is the first to run it.
* **D3: the review is wrong.** `par` of a form with slots has one element per slot and no mean and SD after them (checked with a form of two slots: length 2). What a form's author has to know is the scale: a location is `(value - mean(x)) / sd(x)`, a width `log(value / sd(x))`. The header says that.
* **S3, a trap of RTMB:** on the tape `x * N` loses the dimensions of `N` when both have the same length (one partition), `N * x` keeps them. Catch at age was a plain vector there, harmless. The product now has `N` first; the header says so for users' methods.
* **S3, cost:** 0.1 ms per event with 16 fleets.
* **S5, S3 together, four models, both presets, two points:** value, gradient and every reported value bit-identical to 6985d453. Tape: the same length, but for one operation on `opal_baseline` (the first tape of a session, see "First tape under `load_all()`"). They have one biology row each. Five small models, four of them with two rows: identical too, tape included; RTMB had already merged the repeated operations.
* **Time to build the walk's tape** (s, before S3 / after S5): Opakapaka 0.19 / 0.20, `io_yft` 1.17 / 1.21, `opal_baseline` 1.26 / 1.31, `wcpo_bet` 1.21 / 1.26. With 40 biology rows on two keys, the tape of the curves: 95 / 23 ms.
* **N3, checked at Crossref** (authors, year, title, volume, pages): Fournier et al. 1990 and 1998, Kim, Schnute, Richards (last page is 301, corrected), Maunder et al. 2018, Methot and Wetzel, Thorson et al., Thygesen et al., Trijoulet et al. By a web search only: Candy 2008, Methot and Taylor 2011 (both match). In the source code of Stock Synthesis: SD at age (`SS_ALK.tpl`), growth (`SS_biofxn.tpl`), `Comp_logL_Dirichlet`. Issue 7 of kaskr/adcomp read: it has `posfun` and the smooth forms.
* **N3, not checked:** Mace and Doonan (1988), a report that I could not find online; Maunder (2025), unpublished; Beverton and Holt (1957), found only as the reprint of 1993; Baranov (1918), known only from secondary sources. The text of the papers behind a paywall was not read, Kim (2026) among them.
* **SD at age below 0 with `growth_variability = "cv"`** (note of the author): with L1 = 30, L2 = 60, A1 = 2 and CVs of 0.05 and 0.6, the class of 15 cm has an SD of -3.4. Setup says nothing. The key divides by its own sum, so the class gets exactly the key of +3.4 (to 2e-12); value and gradient are finite. The function is that of 0.2.0. Row in 13.2, for #384.
* **Tests run, no failures:** engine-walk, -curves, -removal, -inputs, -records, extended -equality, spec-298 (records, tables), spec-299 (engine, cap, gemini, steps, findings), form-registry, opal-setup, its fuzz, catalogue and start messages, config-biology. `test-spec-299-gemini.R` gives one warning of its own, at line 242 (`longer object length`): for the author. Not run: full suite, R CMD check, captures.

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

## G1 to G7 and `tmp-299-combined` (2026-12-24)

* `tmp-299-gemini-fixes` 0e5aaed9 has G1 to G7. `tmp-299-combined` e80a348f is `tmp-298-records-final` 098d8a11 (on `dev` c4926d37), #299 with the Gemini fixes, the lost-catch commits, and two commits of its own: the check of `lost_penalty`, and the saving in `opal_setup()`.
* **M is checked for every biology row already**; a test of `test-engine-inputs.R` fails when only the first is read. No row in 13.2 is needed.
* **Ten errors put in one at a time** (keys of the store three, records not walked five, empty `par`, M of the first biology only): all noticed.
* **What `opaka_setup` allocates**, by step, before the last commit: check of shared elements 3.4 MB (also on `dev`), engine tables 2.9, 0.2.0 adapter 1.9 (4.4 on `dev`), composition bins 1.7, format check 1.5, composition steps 1.0. The engine tables and #299's own 0.07 MB (curve of M, settlement, accumulators) are needed. Largest tables: composition records 0.64 MB, parameters 0.48, map constants 0.40, events 0.32, catch 0.28, index records 0.23.
* **After the saving the gate hides growth of about 3 MB** until the baseline is refreshed. Proposed: refresh it openly with the next baseline run.
* **Checked at e80a348f:** 23 test files of the engine, setup and #298/#299 specifications (0 failures), the 8 memory cases, and four models with both presets at two points against 6985d453: values and reports bit-identical; gradients identical under the legacy preset, up to 1.2e-14 apart under the default. Not run there: the full extended suite (nor extended equality), R CMD check, captures.

## Fixes of Gemini's second review (`tmp-299-gemini-b`, from 50122a44, 2026-12-25)

**S1: the guard in the demand stays 1e-24.** On the 150 + 150 double Richards starts of the lost-catch work both guards end alike (150 of 150, and 144 of 150). But the catch there is 1% of the fish, so the penalty on the rate never acts, and the starts cannot tell the two apart. With a larger catch 1e-40 recovers fewer. On the fish at the end, V of 1 or more, seeds 3 and 4, 300 starts each, half of them with V = 0 and half with V below 1e-6:

| Catch over the fish within reach | 0.01 | 2 | 5 | 15 | 30 |
|---|---|---|---|---|---|
| 1e-24 | 591 | 442 | 344 | 253 | 214 |
| 1e-40 | 591 | 378 | 332 | 269 | 237 |

* Split by start (1e-24 / 1e-40): V = 0 at a catch of 2 times 233 / 207, V > 0 209 / 171; at 30 times V = 0 108 / 96, V > 0 106 / 141.
* Earlier seed (2): at 5 times 175 / 147, at 20 times 130 / 120, at 50 times 69 / 77. Logistic at about 14 times (of 300) 89 / 85.
* Likely reason, not tested apart: a narrow curve that finds almost no fish has a very large demand of its own, which 1e-24 leaves out.
* Value, gradient and second derivative, by hand and on the tape, are finite for both guards at catches from 1e-300 to 1e8, three curve shapes, V from 1 to 1e-45, 1e-300 and 0 (900 points each).
* To change it anyway: the one 1e-24 in `.opal_whole_catch_rate()`, the first test of `test-engine-removal.R` that names it, and two points of R29.

**For the PR text:**

* `opal_setup()` stops when natural mortality is given by length and an age class has almost no fish on the length bins (new message `setup_mortality_length_bins`). Such a class got a mortality of 0 without a message; a model with a negative SD of length below L1 stopped with a misleading one. No bundled model has mortality by length.
* The penalty's limit is now stated: with a catch of more than about 14 times the fish it falls again for a curve that finds less than about 1e-24 of a unit, and with more than about 42 times a selectivity of exactly 0 is cheaper than the fish. R53 names the fleet in both cases.
* Messages about a catch method say which type is wrong, and a function is no longer accepted as a number.
* Tests that changed: three message texts in `test-engine-walk.R`.

**N4:** Gemini's 23 changes made again one at a time (two of them in two forms) at edcdaa91: all 23 noticed; three more of my own for S2 and N2 are noticed too. **Checked at edcdaa91:** 26 test files (engine, setup, #298/#299 specifications, reference) without failures, and the tests against opal 0.2.1 with the reference library. Not run: full suite, R CMD check, captures, memory cases, extended equality.

## Last round on `tmp-299-final` (2026-12-25)

**For the PR text** (replaces the first point of the list above): `opal_setup()` stops when natural mortality is given by length and an age class has almost no fish on the length bins (`setup_mortality_length_bins`): such a class got a mortality near 0 instead of the one given, without a message. **Under the legacy preset it warns** and names each class with the mortality it gets (at most five), and the model runs, because opal 0.2.0 does the same. A test imports the Opakapaka example with M by length and bins from 30 cm: the objective is that of 0.2.0 exactly, and the mortality of the new engine too. No bundled model has mortality by length.

* The older checks (M above 0 at the last age, finite and not below 0 at the others) still run under the legacy preset, after the warning. A legacy model whose last age is off the bins, or that gets a rounding value below 0 from a negative SD, stops there although 0.2.0 runs it.
* Beside the stop there is no second message from the older checks. With several biologies each is checked with its own growth, and the same text is given once. Five errors put in there are all noticed, so no row for stage 8.
* Code comment, R29 and the row on tails (#304): several fleets, "42 times what the curve can reach at full height", and M that changes steeply with length just above the limit.
