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
