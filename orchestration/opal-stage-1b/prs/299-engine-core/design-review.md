# Design review: the engine core and the cap (#299, #351)

Reviewed: `design.md` in this folder, against opal 9d7311a5 (`dev/ENGINE-SPEC.md`; `dev/DESIGN.md` sections 2, 5.1 to 5.4, 5.8, 6, 7, 8.1; `R/dynamics.R`, `R/model.R`, `R/engine-inputs.R`, `R/engine-records.R`, the growth, key and selectivity functions), the prototype report and the cap's log. Read cold; no status file, note or other review was opened.

**Verdict.** The equations are those of ENGINE-SPEC and of 0.2.0; I found no error in them. Every answer of section 5 that I recomputed agrees, except the last digits of case 9 with two pulses. The findings are about what is not tested where the cap acts, and about four interfaces that later stages would have to reopen.

Counts: 1 must-fix, 9 should-fix, 6 questions.

## Must-fix

**M1. No test has a cap that acts on more than one fleet** (section 5, cases 13 to 16; section 6). Case 13 has two fleets and a factor of exactly 1; case 15 has a factor of 0.4997 and one fleet with selectivity 1 at every age; in the four models the factor is exactly 1. So nothing checks the lines that only matter when the cap acts on several fleets: one factor from the summed rate at age, every fleet and age scaled by it, catch at age *after* the cap in each accumulator, catch not taken by fleet, the penalty read before the cap. An engine that capped each fleet by its own largest rate, or put uncapped catch at age in `A`, passes every listed test. *Change:* add hand case A below (answers given) as a known answer, under both `penalty_reads`, with the accumulators and the balance of fish; use it, not only case 15, for the central-difference check. *I would withdraw this* if such a case is already in the test file under another number.

## Should-fix

| # | Place | What goes wrong | Proposed change |
|---|---|---|---|
| S1 | section 2, `.opal_engine()`; section 3 "For #310" | The walk can only be entered through `.opal_engine()`, which makes the initial state itself. R46 and the checklist ask for a walk from a supplied state, one step at a time; R22 asks that operators take and return a state with an empty slot for a per-step random effect. The design gives `numbers_end` but no function that starts from it, and does not mention R22. #310 would have to cut `.opal_engine()` open. | Split now: curves, initial state, and `.opal_walk(state, events, curves, inputs, ...)` with `state = list(numbers, numbers_unfished, spawning, ...)`. `.opal_engine()` is the three calls. Say in the design how R22 is met or that it is put off. |
| S2 | units paragraph; `.opal_harvest_rate_removal(selectivity = [age, fleet])` | "A curve is a vector and applies to every partition" is written into a signature. With sexes (11a) weight, selectivity at age and spawning potential differ by partition; with areas (11b) a fleet fishes some partitions only. `[age, fleet]` has no room for either. | Give each fleet's curve as one element of a list (like `catch_at_age`), a vector or `[age, partition]`; `N * sel`, `sum()`, `H` and `max(H)` are then the same lines. An area is a curve that is 0 in the other partitions. One test with a curve that differs between two partitions. |
| S3 | `.opal_catch_limits`; `eps` defaults of `.opal_harvest_cap()`, `.opal_catch_penalty()` | The two `eps` are package constants reached through default arguments, and `.opal_harvest_rate_removal()` has no argument for them. #351's MCMC test must vary both, and R29 says neither is final: the test would have to edit the namespace, and a stored fit does not say which values it used. R4: the engine reads the inputs and the parameters. | Setup writes `options$cap_eps` and `options$catch_penalty_eps`; the removal reads them. No user setting is added (9.1 stays true). |
| S4 | removal signature, `penalty_reads` | "A removal of any method has the same arguments", but `penalty_reads` belongs to `"harvest_rate"` only, and a continuous removal will need its own choices (Newton steps, `f_cap`). | One `options` argument (the list of S3) instead of `penalty_reads`. |
| S5 | section 5, cases 8, 9, 12 | (a) "The curve at 110 gives R1 again" checks recruitment only. Nothing checks that the initial numbers, plus group included, are a fixed point of one walked step, which is invariant 11. (b) Two *equal* partitions cannot show fish put in the wrong partition (ageing, plus group or settlement across columns): the result is symmetric. (c) No case has an index or snapshot at a fraction above 0, so "the record sees the state before the removal of its fraction, after the survival to it" is untested. | (a) hand case B below, for one pulse and for two; (b) run case 12 again with entries 0.3 and 0.7: each partition is that share of cases 1 to 3; (c) in case 5 add an index of fleet A in numbers at 0.5: `V` = 56.568542 (+1e-6). |
| S6 | section 5, case 9, two pulses | I get (94.545399, 42.413709, 34.507277); the design has (94.545404, 42.413705, 34.507276). The second differs by 9e-8 relative, at the edge of the 1e-7 the tests use. One pulse agrees to all digits. | Correct the table; if the test holds stored numbers, recompute them. |
| S7 | section 1 "Start values"; `entry` | `e[p]`, the share of recruits entering partition p in the initial state, has no stated source. If it is not the same number that settlement uses (`share / m` over the row's set), the initial state is not an equilibrium of the walk. | Say that `e` is computed from the settlement rows of step 1, by the function settlement uses. |
| S8 | section 6, gradient scalar | "1e-10 of the largest element" lets a wrong derivative of a weak parameter pass (with a largest element of 1e4, an error of 1e-6 in an element of 1e-3). And the gradient is taken for the free parameters only: where growth, M or steepness are fixed in the four models, the derivative through the key, weight at age and M at length is never compared. | Compare by element, relative with a small absolute floor (the prototype reported it so). One run per model with every parameter free, gradient only. |
| S9 | sections 2, 3 | Names a fisheries reader will trip on. `spawning` is the output series in the return value and the potential at age in `biology[[b]]$spawning`; `mortality` is M at age in `biology` and M x interval in the removal. `floor()` in the equations reads as R's integer `floor()`. `k` is the number of pulses, the growth rate and a record number. `index_quantity` says nothing. The `x` of the stock-recruit function is `phi0`, not what the curve is evaluated at. | `spawning_output` / `spawning_potential`; `natural_mortality` / `mortality_in_interval`; `smooth_floor()` in the equations; `n_pulse`; `vulnerable`; `x = NULL, par, options = list(spawning_per_recruit = )`. `history` -> `keep_history`. |

Also in this rank, one line: section 8 item 5 has the engine stop when a biology row does not cover all partitions, and the same section says "the engine catches no error". R51 puts the check in setup.

## Questions

1. **Settlement reads "the latest spawning record".** With several pools, or a settlement delay (stage 7), "latest" is wrong. This pull request already changes the tables: a column in `settlement` that names its spawning record would cost one line now. ENGINE-SPEC 4.2 says "latest" too, so this is a question to the specification.
2. **Survival factors.** ENGINE-SPEC 4.2 computes `S[v, d]` once per biology and interval; the design computes `exp(-M * interval)` in each `survival` event. Free while M is a constant; `n_age` operations per event once M is estimated (stage 8). Is the per-event form meant?
3. **Speed and memory.** The design's build time of 0.2.0 on `io_yft` is 36 s; the prototype measured 16.7 s (and 5 to 9 times faster, not "more than 20"). Without the cap the gradient is 4.6 against 5.1 ms on equal tapes. Is the 0.2.0 side the test's copy with values kept on the tape? Section 7 gives no memory figure; the prototype had peak RSS. Phase 2 should give both, like for like.
4. **Design question 1, age class 1 spawning.** I agree with keeping 0.2.0's rule under the legacy preset. Size of the effect: T with f = (1, 1, 2) settles at an unfished spawning output of 78, 52% of B0. Under the default preset invariant 11 is broken by R23 as written; see "ENGINE-SPEC" below.
5. **Design questions 2 to 4.** 2: yes, in the tables; `initial_removals` then needs to say whether its position is in `parameters` or `constants`. 3: equal split is the only reading that keeps recruits; see S7. 4: 1e-6 is reached at `hmax` = 0.99240, as stated; the factor first differs from 1 at 0.96950, not 0.96 (harmless).
6. **One age class.** `ageing` as written (`N[1] = 0`, `N[n] = N[n-1] + N[n]`) has no meaning for `n` = 1. Does setup refuse it?

## Hand cases

Model T throughout: `exp(-M)` = 0.5, w = (1, 2, 3), f = (0, 1, 2), h = 0.6, B0 = 150; `eps` = 0.001, `hlim` = 1 - 0.001 log 2 = 0.99930685. The 1e-6 in the denominators moves the results below by less than 1e-8 relative and is left out of the working.

**A. Two fleets, cap acts.** N = (100, 50, 50). Fleet A, sel (0, 1, 1), 200 in weight; fleet B, sel (1, 0.5, 0), 75 in numbers.

| Line | Working | Value |
|---|---|---|
| u | A: 200 / (50x2 + 50x3); B: 75 / (100 + 25) | 0.8, 0.6 |
| H, hmax | (0.6, 0.8 + 0.3, 0.8) | (0.6, 1.1, 0.8); 1.1; sum(u) 1.4 |
| cap | exp((1.1/hlim - 1)/eps) = exp(100.76), so cap = hlim / 1.1 | 0.90846078 |
| H after | H x cap | (0.545076, 0.999307, 0.726769) |
| N after | N (1 - H cap) | (45.492354, 0.034657, 13.661569), sum 59.188580 |
| catch at age | A: 0.726769 x (0, 50, 50); B: 0.545076 x (100, 25, 0) | (0, 36.338431, 36.338431) = 181.692155 in weight; (54.507646, 13.626912, 0) = 68.134558 fish |
| not taken | catch x (1 - cap) | 18.307844 (weight), 6.865442 (fish) |
| penalty | v = eps log(1 + exp((eps - (1 - demand))/eps)); v^2/eps | default: v = 0.101, 10.201; legacy: v = 0.401, 160.801 |
| balance | 200 - 72.676862 - 68.134558 | 59.188580, the sum of N after |

The test plan has no answer to compare with (M1). Its nearest cases agree with my working: 13 (factor exactly 1, N 45, penalties 0 and 10.201), 14 (N 97, 0.0017246), 15 (0.49965343, N 0.0693147, 400.27726 not taken, 1002.001) and 16 (9.9930685e-14 and e-201; 9.6534264e-14 at `eps` 0.05; exactly 1 at 0 to 0.95). With RTMB the gradient of case A agrees with central differences to 1e-9, and is finite at a catch of 1e13 times the stock.

**B. Plus group and initial state.** Initial F with exp(-F) = 0.8, sel (0, 1, 1), one pulse.

| Line | Working | Value |
|---|---|---|
| unfished | L0 = (1, 0.5, 0.25/0.5); phi0 = 0.5 + 2 x 0.5 | R0 100, alpha 120, beta 30 |
| survival | x = (1, 0.8, 0.8); SF = (0.5, 0.4, 0.4) | |
| survivorship | LF = (1, 0.5, 0.5 x 0.4 / (1 - 0.4)) | (1, 0.5, 1/3); phi 7/6 |
| numbers | R1 = 120 - 30 x 6/7 | (94.285714, 47.142857, 31.428571), SB 110 |
| one step | u = 0.2 on classes 2, 3: (94.2857, 37.7143, 25.1429); x 0.5: (47.1429, 18.8571, 12.5714); age: (0, 47.1429, 18.8571 + 12.5714) | plus group 31.428571 again |
| recruits | SB = 47.1429 + 2 x 31.4286 = 110; 120 x 110 / 140 | 94.285714 again |

This is case 8, and it agrees; the last two rows are what S5(a) asks to test (run in R with the 1e-6: fixed point to 3e-9). With two pulses (`k` = 2, u = 1 - sqrt(0.8) each, half the M between them) the start is a fixed point too. Cases 1 to 3, 4 to 7, 9 with one pulse, 10, 11 and 17 to 19 agree as well (17 to 19 against `.growth_vb()`, `get_sd_at_age()` and `get_pla()`); 9 with two pulses is S6. Section 8 item 1 agrees: (60, 30, 30), then 90 and 54.

## Checked and found right

* **Order (point 1).** Section 1's order is R10 and what `.opal_engine_events()` writes. Recruits of deviation s enter after the spawning record of the end of step s, as `do_dynamics()` does.
* **Conservation and the cap (2).** Catch at age summed over fleets is `H cap N`, exactly what leaves `N`. `H cap` stays below `hlim`, so numbers stay positive. The smooth floor is 0.2.0's `constrain_initial()` and has a continuous first derivative at `eps`.
* **Plus group, initial state (3).** As 0.2.0, one survivorship function for both (R24); fixed point shown above.
* **Step length (4).** The engine never reads `dt`: rates are per step, intervals are fractions. A month, a quarter and a year differ only in the tables.
* **Tape (5).** `max()` is safe on an RTMB tape: I taped it where one element was largest and evaluated where another was; value and gradient were right. Exact ties of one fleet's plateau are harmless. Where a second fleet touches some of the tied ages the derivative is one-sided (AD 1.54, central difference -1.62 in my example); R27 says so, and it only arises where the cap acts. No branch on a parameter in section 1.
* **Legacy against 0.2.0 (7).** The three stated differences of the default preset are R18, R29 and the initial F. Change 3 of section 4 is needed: 0.2.0 gives every fleet 1e-8 when `log_init_F_f` is absent. `sum(u)` over the fleets of one event is 0.2.0's `sum_F`.
* **Cap tape (8).** The added operations (7,051; 16,063; 23,049) match the cap's own log (4.9% of 347,035 and 1.55% of 1,603,223) and stay within R28 once the likelihoods are on the tape.
* **Strings for `kind`.** The prototype advised integer codes; invariant 9 asks for strings and the cost is at build only. Fine as designed.

## ENGINE-SPEC, apart

* R23 with 4.2: the initial state counts age class 1 in spawning output and the walk never does, so with f[1] > 0 the unfished stock is not an equilibrium of the walk (invariant 11). The design reports it (section 8 item 1). Under the default preset the cure is one line (leave class 1 out of `phi`), and worth a decision before v7 fixes it.
* R26, one factor per removal event: with areas, an infeasible catch in one area would cut the catch of every area in the same event. For stage 11b.

## Not checked

The four models, tape counts and timings (not rerun); CONFIG-SPEC and DESIGN 5.5 to 5.7 (not read); `simulate()` with the density evaluated before `.opal_engine()` is called (4.2's warning about helpers); Richards and cessation growth; the process-function table beyond its consistency with `opal_model()`; the credit table; anything of #300.

## What would change my mind

* S1, S2, S4: a statement that stages 10, 11a and #310 are expected to change these signatures, with the equality tests as the safety net. They are then choices, not gaps.
* S3: if #351's test is meant to build its own removal through `removal =`.
* S8: if the four models already estimate growth, M and steepness.
