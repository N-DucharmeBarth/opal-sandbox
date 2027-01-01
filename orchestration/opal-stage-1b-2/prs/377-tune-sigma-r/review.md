# Review of `opal_tune_sigma_r()` (#377)

Reviewed: 100af763 (the head of `tmp-377-tune-sigma-r` on 2026-12-29) against `upstream/dev` 2085bf64. My own scripts are in `review/`; each expects `lib_head` (100af763 installed) and `head/` (its checkout) in the working folder.

**Result: both rules are derived and computed correctly, and the numbers repeat exactly. Two blocking points: `"ss3"` can return, without a word, a value that is not a minimum of Stock Synthesis' objective (B1), and `"update"` fails on the bundled WCPO bigeye model after 40 refits, although an answer exists (B2). Six more points should be fixed.**

## Blocking

**B1. `"ss3"` returns a saddle point without a message.** (`R/tune-sigma-r.R`, end of `opal_tune_sigma_r()`; `.opal_sigma_ss3_se()`)
The function tests its answer with b settled again at each value. Stock Synthesis holds b. Where `se_log_sigma_r` is `NA`, the point is no minimum with b held, and an SS3 run leaves it. The only sign is that `NA` in the record, and one sentence far down in the help.

* Frequency: 11 of 20 answers at 0.3 with a tenth of the data (the author's csv).
* Reproduce with `review/saddle.R` (the tests' small model, index error 0.5; my own joint fit of SS3's objective, b held, started 5% to either side):

| Seed | Answer returned | Smallest eigenvalue of the Hessian | SS3's objective, started 5% below, ends at | Started 5% above, ends at |
| --- | --- | --- | --- | --- |
| 1 | 0.403 | -1.2 | 0.02 (my lower bound) | 0.547 |
| 3 | 0.255 | -3.8 | 0.02 | 0.936 |
| 4 | 0.364 | -2.1 | 0.02 | 0.651 |

* The value itself is sensible (close to `"update"`), so I would keep returning it, with a **warning** of its own class: Stock Synthesis, with b held, would not stay at this value, so it cannot be used to compare with an SS3 estimate.
* The help and the header say that `"ss3"` "finds the minimum of the objective of Stock Synthesis". Say instead: the value at which the slope is 0 when b is computed again; usually, not always, a minimum with b held.

**B2. On the bundled WCPO bigeye model the search never settles, although the answer is there after about ten refits.** (`.opal_sigma_search()`: each refit takes the new b as it is)
`"update"` stops with `opal_tune_sigma_r_not_settled` after 40 refits and 98 minutes (`review/base.R`: `opal_baseline_*`, 268 deviations, start 0.6).

* Cause: the b of one poorly informed deviation, step 202. A refit with b = 0 there asks for 0.113; a refit with 0.113 asks for less than 0, which is cut to 0. So it alternates for ever. `sigma_r` itself stays within 0.7866 to 0.7869. No deviation is at a bound (`review/trace.R`, six refits with `sigma_r` fixed at 0.78675).
* The solution exists: with b half way between the one used and the new one, it settles at b = 0.056 in 2 to 4 refits (change 0.0013, 0.0004, 0.0001; `review/damp.R`, started from the trace). `"update"` then implies 0.78674 at 0.78675, and `"ss3"` implies 0.78636.
* Suggestion: take the average when the change of b does not get smaller from one refit to the next at the same value. The same is needed in `.opal_sigma_settle_b()`, whose 10 refits would otherwise go round too. Test it with an invented `evaluate` whose b answers with a slope below -1.
* The advice ("Allow more with `max_refits`, or try another `start`") cannot help here.
* `opal_bias_adjust(max_refits = )` repeats refits in the same way and should go round as well. I did not run it. That is existing behaviour, so an issue of its own rather than part of #377.
* I stopped `"ss3"` on this model during its run, once the cause was known, so its outcome is not known. It uses the same b and the same search.

## Should fix

**S1. The limit of 1 on the standard error lets almost uninformed values through, and `"update"` never shows the number.** (`.opal_sigma_largest_se`, `.opal_sigma_record()`)
`review/few.R` and `review/flat.R`, true value 0.5; marginal likelihood from my own Laplace fits with b = 1:

| Case | `"update"` returns | Approximate SE of the log | Negative log-likelihood at 0.05, above the lowest of my grid |
| --- | --- | --- | --- |
| index error 1, seed 4 | 0.426 | 0.82 | 0.09 |
| index error 0.5, seed 3 | 0.272 | 0.57 | 0.35 |
| index error 3, seed 2 | 1.873 | 0.32 | 1.48 |
| 3 deviations, seed 3 | 0.059 | 0.72 | not run |
| 2 deviations, seed 3 | 0.081 | 0.70 | not run |

In the first three a `sigma_r` of almost 0 fits about as well (less than 1.92 worse), yet the function gives a value and no hint. This contradicts DESIGN ("When the data do not determine `sigma_r` it stops").
* Store the approximate SE for both methods. The probe already has it. For `"update"` it has a proper meaning: `2 n log(implied / given)` is close to the slope of the marginal log-likelihood, so `-2 n slope` is its information.
* Lower the limit to 0.5 (a 95% interval of a factor 7 instead of 50). That refuses four of the five. In the author's `steps.csv` it would refuse 1 of 10 answers per method at 0.3 with a tenth of the data and none in the other five cases. The third needs the SE to be read together with the lower end, so the help should say that the SE is local and that a value near 0 can still fit.

**S2. The new message comes once per refit from `opal_bias_adjust()`.** `max_refits = 5` on a fit that estimates `sigma_r` gave 3 refits and 3 identical messages (`review/ba.R`). The brief and CONFIG-SPEC say once per call. `.opal_bias_warn_once()` is the place.

**S3. Deviations fixed at a value other than 0 are not treated as in SS3.** SS3 counts them in both parts: `norm2(recdev(recdev_first, recdev_end))` takes every deviation (`SS_objfunc.tpl` 766, without autocorrelation), and years with read deviations get `biasadj_full` whatever their phase (`SS_popdyn.tpl` 52-60), so they are in `sum(biasadj)`. opal leaves both out but keeps b in recruitment. With six deviations fixed near ±1 of 30, `"ss3"` gives 0.471, and 0.625 when they are counted as in SS3 (`review/ss3fix.R`; an extreme case on purpose). Either count them under `"ss3"`, which I prefer because the method exists for the comparison, or say in the help that SS3 does. The same holds for `dev^2` of deviations at a bound; there a sentence is enough.

**S4. A deviation that moves on and off its bound never settles, and the advice is wrong.** (Averaging, as for B2, may not help here, because b jumps at the bound.) At the bound b is 0, so the deviation leaves the bound; then b is about 1 and it returns. With an upper bound of 0.5 and four deviations at it, the search alternates between 0.7121 and 0.7125 with a b change of 0.99 until `max_refits`, also with 100 (`review/bnd.R`). Stopping is right. The text says "Allow more with `max_refits`", which cannot help. Name the deviations at a bound and advise wider bounds. With opal's default bounds of ±5 this is rare.

**S5. "Fewer than two deviations" ends with "Try another `start`"**, which cannot help. It is known before the first refit, apart from deviations at a bound. Two or three deviations are accepted and give values such as 0.06 and 0.08 (S1); the limit of 0.5 catches these.

**S6. Tests: six of my 16 changes are not noticed** (`review/mymut.R`). Worth a test:
* `several` always `FALSE` in `opal_tune_sigma_r()`: the warning is tested only as a helper, never through the function;
* a number instead of `NA` for the standard error at a saddle point: no test covers that case (goes with B1).

Less important: one deviation accepted; `.opal_bias_warn_once()` removed; the user's gradient tolerance not passed on; `origins` not set to "supplied".

## Nits

* The help says "In the simulations above" for the coverage of 90 to 96%. Those are the study's runs, 100 data sets per case with its own code, not the 20 of the table.
* The B0 columns have no standard error; it is 0.9 to 2.1 points, so most of the differences between the methods in B0 are within it.
* `var()` divides by n - 1 and the mean of `SE^2` by n. Because the joint Hessian already holds the uncertainty of mean recruitment, the exact divisor in a linear normal model is n for both. The effect is +0.5% on opakapaka (119 deviations: 0.4635 against 0.4612) and grows with few deviations. It is r4ss's formula (`SS_output()`: `sd()^2 + mean(SE^2)`), so keep it.
* `opal_tune_sigma_r_collapsed` always says that the data show no more variation than the standard errors explain. When a refit on the way pointed up, there is probably an answer higher up; say so and advise another `start`. In 2,500 invented relations 25 searches ended at a limit although an informed answer existed, 3 of them with such a refit (`review/fuzz2.R`).
* The warning about a second answer can be false when b lags: 47 of those 2,500, 44 of them without any second turning point. None in the 120 opakapaka data sets. "May have" is safer than "probably has".
* `max_refits` does not count the refits of the test (4 to 20 more each time). The help says so only under `n_refits`.

## The questions

**1. Statistics: right.**
* `"update"`: the maximum of the marginal likelihood satisfies `n sigma^2 = sum(E[dev^2])`, that is `sum(dev^2) + sum(SE^2)` with the SE from the joint Hessian (all parameters, not only the deviations). Correlations between deviations do not enter, because only the expectations of the squares do. The prior mean is 0; `var()` takes the mean out, which changes nothing here (mean -0.002).
* `"ss3"`: by the envelope argument the slope at a refit is the partial derivative with everything else held, which needs a converged refit (tested). The constant weight on `log(sigma_r)` does not move a refit with `sigma_r` fixed. `sigma_r` enters the penalty, mean recruitment and initial numbers through b, and its prior; the tape has all of them. b is held.
* Own calculation on opakapaka (`review/indep.R`: own tape, optimiser and b iteration; for `"ss3"` differences of re-optimised objectives, no derivative in `sigma_r`):

| | Mine, interpolated on a grid | The function |
| --- | --- | --- |
| `"update"` | 0.46349 | 0.46350 |
| `"ss3"` | 0.46072 | 0.46064 |

* Prior on `sigma_r`: used by `"ss3"`, also with `prior_mapped_only = TRUE` and when the fit estimated `sigma_r`.

**2. False answers.** B1 and S1. No maximum, flat place or limit was returned as settled in 6,000 invented relations, apart from one value exactly at the upper limit whose zero lay within the tolerance beyond it. Starts of 0.05, 0.1 and 3, a start fit that had not converged, and a block bias ramp all gave the same answer.

Real models: opakapaka is right (question 1). The bundled WCPO bigeye model gives no false answer, but no answer either: B2.

**3. The -15% on yellowfin: confirmed.** In the study's `lib.R` the weight taken out is `nd - sum(b)`, where `nd` counts only deviations on the tape (`tape_info()`), while opal's penalty counts all elements, also the 28 fixed initial ones. So `sum(b) + 28` was left. SS3 has no such term: `biasadj` starts at 0 and is filled only for years with deviations (`SS_popdyn.tpl` 15-50), `sd_offset_rec` is its sum (line 62), and a deviation that does not exist is not in `norm2()`.
My runs on yellowfin data set 3 (true value 0.6): `"ss3"` 0.6095 and `"update"` 0.6311, equal to the committed rows in `sigma_r`, B0, SE and number of refits. With the 28 terms put back into the slope (`study/yft-check.R`) `"ss3"` gives 0.528, and the study had 0.530 with its looser stopping rule. So the 28 terms explain the difference.
On deviations fixed at a value other than 0: not what SS3 does, see S3.

**4. Numbers.** Two data sets of each of three cases (0.3 with a tenth, 0.6 with all, 0.9 with a tenth), both methods: all 12 rows equal the committed ones to the last digit in `sigma_r`, B0, SE and number of refits. The table in `pr-draft.md` and the help agree with the csv files. Twenty data sets are enough for what is promised (a mean error with its standard error of 2 to 6 points). "An answer for every one" of 20 means at least 86% with 95% confidence, so keep the count next to it, as now.

**5. The nine proposed points.**

| | |
| --- | --- |
| 1 error, not an object | Agree. A script cannot go on with it, and `last_fit` keeps the work |
| 2 test on both sides | Agree. For `"ss3"` it is not the test of SS3's minimum: B1 |
| 3 limit of 1 on the SE | 0.5, and show the SE for both methods: S1 |
| 4 warning about a second answer | Agree, with softer words |
| 5 limits 0.05 to 3, start 0.6 | Agree |
| 6 prior only for `"ss3"` | Agree |
| 7 fixed at another value | Keeping b is right for `"update"`; for `"ss3"` count them: S3 |
| 8 message when one block is penalised | Agree |
| 9 SE `NA` at a point that is no minimum | Right, but not enough alone: B1 |

**6. Nothing else changes: confirmed.** A refit, `opal_bias_adjust()` and a fit that estimates `sigma_r` are identical (`identical()`) with both versions: parameters, objective, gradient, report, standard errors. The message comes once for `opal_fit()` with and without phases; the exception is S2.

**7. Help and code.** An assessor can use it: when to prefer random effects, what an error means and that intervals ignore `sigma_r` are all there. The missing part is B1 and S1 in plain words near the top. Credits are as the issue asks. The code is long for its task (about 380 lines without help and comments), but I found nothing that is not used; the comments give the reasons.

**8. Tests.** The four files pass here (210 expectations). See S6.

## Not checked

The whole test suite, `R CMD check`, the plain-against-secant comparison (`steps.csv`), the other yellowfin data sets, `"ss3"` to its end on the bigeye model, the bundled yellowfin data themselves (only a data set simulated from that model), `opal_grid()` by a run (it uses the same wrapper as `opal_profile()`), and a real SS3 run (I read the source at b2b0b03 and coded its formula).

# Check of the fixes

Checked: 5009f5d4 against 100af763, on 2026-12-29. Scripts: `review/fixfuzz.R`, `real.R`, `mymut3.R`, `bigeye2.R`, `ba06.R`; each expects `lib_fix` (5009f5d4 installed) and `fix/` (its checkout).

**Result: both blocking points and all "should fix" points are solved, and the averaging does not report a false answer. No calculation has to change. Before Gemini: put the list of decisions into the PR text (it now points to a file that its readers do not have). Five missing test cases and three sentences are small and can go in the same commit.**

## What still has to change

**C1. PR text: "see the list in the pull request's notes" leads nowhere.** The notes are in the sandbox. Put the decisions into the text. The project lead should see these six:

1. no estimate is an error, not an object (the last fit is in the condition);
2. the limit of 0.5 on the approximate standard error, above which there is no estimate;
3. `"ss3"` returns a value also where Stock Synthesis would not stay, with a warning;
4. `"ss3"` counts deviations fixed at a value other than 0, `"update"` does not;
5. the search range 0.05 to 3, and the start of 0.6 when the fit estimated `sigma_r`;
6. two new messages: the one on an answer with its interval, and the one of `opal_fit()` on an estimated `sigma_r`.

The others (test on both sides, warning about a second answer, prior, fixed deviations keep b, one penalised block, averaging) are technical; one line saying that they are marked in `dev/` is enough. In `notes.md`, points 7 and 12 are about the same deviations and could be one.

**C2. Tests: five of my 16 new mistakes that matter are not noticed** (all of my earlier 16 now are):

* the initial-age block is left out of the averaging (`.opal_sigma_between()`). The code is right, I checked it by a call; the tests have no case with a share below 1 for that block;
* fixed deviations counted in the `n` of the standard error (`n = nrow(counted)`): `approximate_se` would be wrong under `"ss3"`;
* the advice names the wrong deviation (`rdev_y[9]` instead of `rdev_y[8]`);
* the deviations that were at a bound in the refit before are lost (`was_at_bound`);
* the interval in the message is not 1.96 standard errors.

A sixth, `nrow(counted)` in the step of `"ss3"`, is not noticed either. It moves no zero of the slope, so I do not count it.

**C3. Three sentences.**

* The message says "a 95% interval of 0.643 to 0.961. It is local: a lower value can still fit about as well." The second sentence takes back the first. Suggestion: "The interval describes the fit close to this value. Values well below it can still fit about as well: compare fits with `sigma_r` fixed there."
* PR text, "1 to 2 hours on bigeye": 44 minutes here, 79 and 110 in the notes with several runs side by side. "Three quarters of an hour to 2 hours".
* Issue draft, "about 4 to 5 minutes each": 2.3 to 3 minutes here. "2 to 5 minutes".

## The points of the review

| Point | Now |
| --- | --- |
| B1 | Solved. Seeds 1 and 4 give the value with `opal_tune_sigma_r_no_minimum`; seed 3 is refused by the new limit (0.57 and 0.64). Header and help are right |
| B2 | Solved, see below |
| S1 | Solved. Standard error for both methods; the case with SE 0.57 is refused. Two and three deviations: three of four calls refused, the fourth (0.514) has 0.47 |
| S2 | Solved: 3 refits, 1 message |
| S3 | Solved: 0.625, as in my own count. By the slope of my own SS3 objective the answer is 0.0002 (in the log) from the zero, and my own standard error with b held is the same (0.1422). Deviations fixed at 0 stay out |
| S4 | Solved: an error with 4 and with 40 refits, both methods; the deviations are named and wider bounds advised |
| S5 | Solved: with one deviation, an error before the first refit |
| S6 | Solved: all 16 noticed |
| Nits | Done |

A small remark on S4: the text says "More refits will not help" also when `max_refits` is so small that a deviation leaves its bound only once. With the default of 40 this should be rare.

## Averaging

* 3,500 invented relations with five deviations each (`fixfuzz.R`, two seeds). 1,841 searches settled. In all of them the b used and the b asked for differ by less than 0.001, and the answer lies within 0.0015 (in the log) of a zero of the relation with b settled.
* Where b goes round, 717 searches that failed before now settle; 68 of 1,121 still reach `max_refits`.
* Where b jumps, as at a bound (1,214 relations), none was reported as settled.
* Where b settles by itself (1,165), the path, the test and the number of refits are identical to 100af763. One value is now refused because of the limit of 0.5.
* **Bigeye, `"update"`, to its end:** 0.7859, approximate standard error 0.102, 11 + 7 refits, 44 minutes; the same as in the notes. A refit of my own from the first fit, with the `sigma_r` and b returned, asks for 0.7861 and changes b by at most 0.0001. The answer lies 0.1% below the 0.7867 of my own averaged refits, within the tolerance.

## The new message

The numbers are right: the interval is `sigma_r * exp(±1.96 SE)`. On the author's `steps.csv` this interval holds the true value in 68 of 75 (`"ss3"`) and 70 of 75 (`"update"`) data sets, so 91 and 93% instead of 95%. That is good enough for "approximate". It is clear apart from its last sentence (C3).

## The texts

Computed again from the csv files: the whole table of `pr-draft.md` and of the help, the 19 of 20, the 10 warnings of 19, the median 0.3% and largest 1.5% difference from the study, the yellowfin means and times. All agree.
* `issue-comment-yellowfin.md`: every number agrees. Ready to post.
* `issue-draft-bias-adjust-goes-round.md`: the table is what my own trace shows. At `sigma_r` 0.6 the change falls to 0.0004 and 0.0002 at refits 5 and 6 here too. Only the minutes need changing (C3).

## Not checked

The whole suite and `R CMD check` at this head (the author reports both as passing), `"ss3"` to its end on bigeye, the repeated opakapaka runs, and the comparison of unchanged fits, which I ran only at 100af763. The six test files pass here (298 expectations).

# Check after Gemini

Checked: 917536f1 against 981898ac and `dev` c8b95748, on 2026-12-30. Scripts in `review/`: they expect `lib_917`, `lib_dev917`, `lib_fix` (5009f5d4) installed and the checkouts `g917/`, `fix/` in the working folder.

**Result: all eleven findings of Gemini are dealt with as ruled, and the six decisions are built as decided. One wrong value can still come back without an error (N1): it needs a deviation that reaches its bound within 5% of the answer. I saw it in one of 14 small models, with a `sigma_r` of 2.7. It should be fixed before the pull request; the cure is two lines. N2 to N4 are small.**

## New findings

**N1, should fix: a test refit whose bias adjustment does not settle is used as a measurement.** (`.opal_sigma_settle_b()`)
In the refit 5% above the answer a deviation reaches its bound. Its b then goes between 0 and 1 for ever, and the implied value jumps. The loop stops when b changes by less than the measured change (`enough <- max(tolerance, abs(fit$change))`), and here that change is itself the jump. The slope of the test comes out about 20 times too steep, so the distance to the answer and the standard error come out too small.

* `review/jump.R` (small model, simulated `sigma_r` 2.9, opal's own bounds of ±5, `"ss3"`, start 0.6):

| | `sigma_r` | Approximate SE | Test refit above: change of b |
| --- | --- | --- | --- |
| Returned, without a warning | 2.692 | 0.023 | 0.99 |
| My own calculation | 2.737 | 0.095 | |
| The function at 5009f5d4 | 2.736 | 0.093 | 0.06 |

  At the value returned the refit asks for 2.76, so it is 1.7% from the answer, 17 times the tolerance. The start of 2.5 does not settle within 40 refits; 5009f5d4 found the answer from 0.6, so this case is new since then.
* 3,000 invented relations with one such deviation (`review/jumpfuzz.R`): 2,560 settled, 127 of them outside the tolerance (up to 9%), and 449 with a standard error more than 30% too small.
* How likely on ordinary models: 98 runs of the small model with `sigma_r` 0.5 to 1.4 and a bound set 0.002 to 0.04 above the largest deviation gave no wrong value (`review/bndscan.R`, `bndscan2.R`). With bounds of ±5 it needs a very large `sigma_r`; narrow bounds make it more likely.
* Cure, tried in `review/trial.R`: `enough <- max(tolerance, min(abs(fit$change), 0.1))`, and a test refit whose b still changes by more than 0.1 after the 10 refits is a failure, with the advice to widen the bounds. Then none of the 3,000 is wrong, the model above gives 2.7367 (0.094), and the usual model stays at 0.4758.

**N2, should fix (small): after tuning, `opal_update()` refuses a new map or random effects on a model with default bounds.** (`.opal_sigma_fix()`)
The cure of Gemini's finding 2 marks the bounds as "supplied" too. `opal_update(tuned, map = )` that fixes or frees a parameter, and `opal_update(tuned, random = "rdev_y")`, then stop with `opal_bounds_layout`; the same calls work on the fit before tuning and after `opal_bias_adjust()` (`review/life.R`). It is an error, no wrong result, and `bounds = NULL` in the call helps. Cure: mark only `parameters` and `map`. Default bounds are then made again, as before; supplied ones stay supplied.

**N3, small: a very narrow prior on `sigma_r` ends in a bare R error.** With `"ss3"` and a prior with a standard deviation of 0.003 or less, `-g / (2 n)` can pass 745. `exp()` then gives 0 or Inf, the slope of the test is NaN and R stops with "missing value where TRUE/FALSE needed", without a class (`review/tiny.R`; 0.01 works from every start tried). Cure: hand on the change itself instead of `log(implied / sigma_r)`.

**N4, tests: one check cannot fail.** `test-tune-sigma-r-inputs.R:45-46`, `expect_equal(se, 0.02, tolerance = 0.03)`: testthat compares absolutely when the expected value is below the tolerance, so everything from 0 to 0.05 passes. A step cut off at a half on one side gives 0.0277 and is not noticed. Use `expect_equal(se / 0.02, 1, tolerance = 0.03)`. The other mistake not noticed, `nrow(counted)` in the step of `"ss3"`, now also changes the approximate standard error when deviations are fixed at a value (the step and `n` in the test have to agree). One line with fixed deviations would cover it.

**Nits**
* The collapsed message says that the data show no more variation than the standard errors explain. With a true value of 0.04, just below the limit, that is not so: add "or `sigma_r` is below the limit".
* DESIGN section on `sigma_r`: "*(Proposed, #377)* When the data do not determine ..." was decided on 2026-12-30.
* `opal_bias_adjust(fit, n_pass = 1)` (a shortened name) worked on `dev` and is refused now. I think that is right.

## Gemini's findings

| Finding | Now |
| --- | --- |
| 1 step of `"ss3"` | Fixed: 0.5996 (0.0200), and 0.0497 for the second model |
| 2 `opal_update()` resets the value | Fixed; side effect N2 |
| 3 off the zero; a maximum | Fixed as ruled: 0.0009 from the zero. The maximum with minima within 3% stays accepted (known) |
| 4 tolerance and mask of the standard error | Fixed: 0.1377 at every tolerance |
| 5 blocks of weight 0 | Fixed; weight 2 is refused. Fixed values under weight 0 still act on the stock, so the answer rightly differs from that with zeros |
| 6 small first step in the test | Fixed: standard error 1.0 in both cases. See N1 for what full steps can do at a bound |
| 7 advice | Fixed, five cases |
| 8 arguments | Fixed, before the first refit, in both functions |
| 9 phases | Fixed: six plans in both forms keep their other phases, and the phased refit ends at the same objective |
| 10, 11 | Fixed; the third part of 11 is with part C of #301 |

## The questions

**1. Is the value the zero it claims to be?** `review/own.R`: my own tape, optimiser, b and, for `"ss3"`, differences of re-optimised objectives; all zeros on a grid from 0.05 to 3; three starts (0.06, 0.6, 2.5); 14 models, both methods, 84 calls.

| Model | `"update"`: mine, function | `"ss3"`: mine, function |
| --- | --- | --- |
| usual | 0.4827, 0.4826 to 0.4829 | 0.4758, 0.4758 |
| 3 deviations | 0.5788, 0.5788 to 0.5790 | 0.8370, 0.8362 to 0.8370 |
| 4 deviations, prior 0.6 (0.02) | 0.3084, 0.3084 | 0.5996, 0.5996 |
| 5 deviations | 0.5457, 0.5454 to 0.5461 | 0.4841, 0.4837 to 0.4843 |
| prior 1.5 (0.05) against the data | not used | 1.4067, 1.4066 to 1.4068 |
| hardly informed, SE 0.83 and 0.99 | refused | refused |
| near the lower limit | 0.0686, 0.0686 | 0.0675, 0.0675 |
| below the lower limit | collapsed | collapsed |
| near the upper limit | 2.3812, 2.3833 to 2.3834 | 2.3202, 2.3202 |
| near 3, deviations at their bounds | no zero; upper limit or not settled | 2.737, **2.692 (N1)** or not settled |
| fixed at values other than 0 | 0.4674, 0.4672 to 0.4675 | 0.6256, 0.6255 to 0.6256 |

Apart from N1 every value returned lies within about 0.001 (in the log) of my zero, and the approximate standard errors agree. From 0.06, 40 refits are sometimes too few on weak data, because the search climbs in steps of 5%; the error then rightly advises another `start`. In 1,200 more invented relations with slopes from 0.02 to 60 no false value was settled.

**2. The six decisions: as decided.** Error with `last_fit`; limit 0.5; `"ss3"` gives its value without a warning, `se_note` gives the reason, and the help says that opal calculates b again at every `sigma_r` tried while Stock Synthesis keeps it fixed; fixed values other than 0 count under `"ss3"` (equal to my own count) and not under `"update"`; range and start; both messages.

**3. What is refused.** 18 sets of arguments on `dev` and here, for both functions: only the shortened name differs. Nothing sound is stopped by the weight check in the cases I tried (weights 0, 1, 2; fixed values, zeros).

**4. Afterwards.** Control settings, phases, new data and new parameters work on the tuned fit, with `sigma_r` kept; map and random effects: N2.

**5. Otherwise as `dev`.** Identical (`identical()`) on opakapaka: a refit, a phased fit, a fit that estimates `sigma_r`, `opal_bias_adjust()` with one refit, with four, and as a ramp with its own settings (parameters, objective, gradient, report, standard errors, b). `opal_multistart()` differs only in the seconds.

**6. Texts.** Calculated again from the new csv files: the table of the draft and the help, 19 and 10 of 20, median 0.3% and largest 1.5%, the yellowfin and bigeye rows. All agree. NEWS and draft describe what the code does; the draft holds the decisions now.

**Mistakes on purpose:** 24 in the changed code, 22 noticed (N4). The six tune files and `test-bias-adjustment.R` pass.

## Not checked

The whole suite, `R CMD check`, bigeye and yellowfin runs at this head, `opal_profile()` and `opal_grid()`, the 98 mistakes of the author.

# Last look: 52eeb08e

Checked: the difference from 917536f1 only, with my own inputs, on 2026-12-30.

**Result: N1 to N4 and the nits are fixed. The cure of N1 stops no model with opal's own bounds at an ordinary `sigma_r`. One new small point, N5: in about half of the stops at a bound the advice leaves out the bounds, and what it says instead does not help.**

| Point | Now |
| --- | --- |
| N1 | Fixed: 2.7367 (0.0942) from the start of 0.6. None of the 3,000 invented relations settles on a wrong value |
| N2 | Fixed: another map (one parameter fixed, or `sigma_r` free) and random effects work after tuning, and the value is kept |
| N3 | Fixed: prior standard deviations of 0.01 to 0.0001, from 0.6 and 0.06, give 0.5999 to 0.6 and the standard error of the prior |
| N4 | Fixed: ratios in the test; the divisor of the step is tested. I read this and did not run the two mistakes again |
| Nits | Fixed (message, DESIGN) |

The tune files and the bias adjustment files pass.

## Does the cure stop a sound model?

**With opal's bounds of ±5: no, at an ordinary `sigma_r`.**
* The largest deviation is 0.98 on opakapaka and 1.24 on bigeye, far from 5.
* Small model, `"ss3"`, 68 simulated data sets (`review/dflt.R`, `dflt2.R`):

| Simulated `sigma_r` | Data sets | Value found | Stopped |
| --- | --- | --- | --- |
| 1.0 | 25 | 25 | 0 |
| 1.5 | 16 | 16 | 0 |
| 2.0 | 20 | 17 | 3 |
| 2.5 | 7 | 7 | 0 |

  The three have a deviation at 5.00 and stop in the search ("not settled"), not in the new test. Data sets whose simulated deviations lie outside ±5 are left out, so the rows for 2.0 and 2.5 are favourable.

**With narrow bounds of the user: only when a bound lies within about 0.01 of the largest deviation.** Opakapaka, upper bound of the deviations moved to the largest one at the answer (0.98) plus:

| Bound minus largest | 917536f1, `"ss3"` | 52eeb08e, both methods |
| --- | --- | --- |
| 0.05, 0.02, 0.01 | not run | found, same value |
| 0.005, 0.002, 0 | 0.4611 (right) after 26 refits | **stopped**, `failed`: this is what the cure costs |
| -0.005 to -0.12 | not settled (-0.005 and -0.03 run) | not settled |
| -0.3 | not run | `"ss3"` stopped; `"update"` 0.4218, with deviations at their bound |

On the small model 72 runs with a bound 0.003 to 0.04 above the largest deviation all gave the right value. I think the price is fair: the bound is in the way in such a fit, and widening it cures it.

## N5, should fix, small: the advice often leaves out the bounds

Of the 19 stops on opakapaka, 11 say "Try another `start`" or "Allow more with `max_refits`" and nothing on bounds; so do 2 of the 3 on the small model. That advice does not help: another start (0.35) ended in the same place.

Reason: `.opal_sigma_at_bound_moves()` looks at the last refit and the one before. When only part of the way is taken (`share` below 1), the deviation needs several refits to come back to its bound, and in between it is at none. Opakapaka, bound + 0.002 (`review/why.R`): `rdev_y[68]` is at its bound in the first and the sixth of the 10 test refits, and still moves by 0.118 in the last.

Cure: keep the deviations that were at a bound in any refit of this search or test, and name those whose adjustment still moves.

Widening the bounds, as the other message says, is true and works: `opal_fit(opal_update(fit, bounds = b))` with ±5 again, then `opal_tune_sigma_r()`, gave the usual value in all 19 cases, and with ±15 a value in the 3 others.
