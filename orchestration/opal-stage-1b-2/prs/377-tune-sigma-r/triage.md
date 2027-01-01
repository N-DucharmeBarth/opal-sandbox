# Triage of the review of `opal_tune_sigma_r()` (#377), head 100af763

Reviewed: `review.md`. Everything it confirmed stays as it is. Fixes go on top of 100af763 (no rebase, no force push).

| Point | Ruling |
| --- | --- |
| B1 saddle point | Fix. Keep returning the value; add a classed warning when the Hessian with b held is not positive definite (also when the standard error is `NA` for any other reason, with its own words). Correct the help and the header: the slope is 0 with b computed again; usually, not always, a minimum with b held. A test on the small model with a seed that gives it |
| B2 b goes round | Fix in the search and in `.opal_sigma_settle_b()`: average the b when its change does not shrink at (nearly) the same `sigma_r`. The settled state must still satisfy the same tolerance between the b used and the b a refit asks for: averaging may only help to reach it, never loosen it. Tests with an invented `evaluate` whose b answers with a slope below -1, and one that shows that ordinary searches take the same path as before. Then run both methods to the end on the bundled WCPO bigeye model and record answer, refits and minutes |
| S1 standard error | Fix: store and print the approximate standard error for both methods; limit 0.5 (stays *proposed* for the project lead). Help: the error is local, and a value near 0 can still fit about as well. Rerun nothing of the study; say from `steps.csv` how many answers the new limit refuses, and correct the counts in the help and `pr-draft.md` |
| S2 message once per call | Fix |
| S3 deviations fixed at a value other than 0 | Fix: under `"ss3"` count them as SS3 does, in both parts. Those fixed at 0 (deviations that do not exist in SS3) stay out: check that against the 28 initial ages of yellowfin. `"update"` is unchanged. A sentence on deviations at a bound |
| S4 on and off a bound | Fix the text: name the deviations, advise wider bounds. Check that the averaging of B2 does not report such a case as settled when it is not |
| S5 fewer than two deviations | Fix: stop before the first refit where it can be known, with advice that can help |
| S6 tests | Add all six: the two named ones and the four less important ones |
| Nits | All as proposed, texts only. Keep r4ss's formula. "May have a second answer". The collapsed message mentions a refit that pointed up |
| `opal_bias_adjust(max_refits = )` | Not in this PR. Run it on the bundled bigeye model with `max_refits = 8`; if it goes round, draft an issue (`issue-draft-bias-adjust-goes-round.md`) in plain language for the user to post |

Also: draft a short correction for issue #377 about the -15% on yellowfin (`issue-comment-yellowfin.md`): 28 fixed deviations were counted by the study's own code; with them put back 0.528, the study had 0.530; without them 0.609 for a true 0.6 on data set 3, and -2.6% on average over 6 data sets.

Check before handing back: the four test files, the whole suite, `R CMD check`, the mistakes on purpose for changed code, the three `identical()` comparisons, and two data sets of each of the six opakapaka cases (same answers as before unless a ruling above explains it).

# Gemini's review (head 981898ac)

Report: `gemini-review.md`. Run again by me: 1 (both cases), 3 (both), 5, 8: as reported. 2 and 4 confirmed by reading the code only.

| Finding | Ruling |
| --- | --- |
| 1 step of `"ss3"` cut off at a half | **Fix with Gemini's form**, `sigma_r * exp(-g / (2 n))`. In my trial the failing model gives 0.5996 (SE 0.0200) after 4 refits, the other SE is 0.0497 as with b held; the usual test model gives 0.476 as before, with 8, 4 and 7 refits from 0.15, 0.6 and 1.5 instead of 4, 4 and 5. (The present form continued as a straight line beyond the limit did not cure the first model.) Say what it does to the refits of the study |
| 2 `opal_update()` resets a tuned `sigma_r` | **Fix**: map and `origins` are set before the early return. Test with a model on opal's defaults |
| 3 settled away from the zero; a maximum accepted | **Fix**: what counts as settled uses the change at the value itself, divided by the slope of the test. The zero of the test's line stays the next step. A held answer needs a falling change on both halves, judged with the settled change at the value, not with the one from before its bias adjustment settled. **Corrected the same day (worker):** this does not catch Gemini's example of a maximum, whose rise lies within 1.7% of the value; no refits are added for it, the answer is then within 3% of a minimum, and the help says that structure within 5% is not seen |
| 4 SE of `"ss3"`: other tolerance, other mask | **Fix**: pass the tolerance on; leave out the active parameters **and** the deviations that do not count because they are held. Other parameters at a bound stay with opal's usual rule |
| 5 fixed deviations of a block with weight 0 | **Fix**: weight 0 does not count; another weight than 1 is refused as for estimated ones |
| 6 test on both sides starts with a small share | **Fix**, first refit there with the full step; bigeye again with both methods (the case it was made for). If it then needs clearly more refits or gives no answer, tell me before going on |
| 7 advice that cannot be followed | **Fix** |
| 8 wrong arguments in `...` | **Fix**, before the first refit, for `opal_bias_adjust()` too if it is the same function |
| 9 phase plan dropped | **Fix** |
| 10 two weak tests | **Fix** |
| 11 wording | **Fix** the first two. The third (a fit taken out of `opal_profile()` has lost its prior) with part C of #301: OPEN-ITEMS |
| Design 1, `parameters` of the result | **No change**: they are what the last refit started from, as in every opal object. One sentence in the help |
| Design 2, prior in the standard error of `"ss3"` | **Say it** in the message, where there is a prior on `sigma_r`, and in the help: the limit of 0.5 can then be met by the prior alone |

Then: the study's 120 opakapaka data sets again with both methods (1, 3 and 6 change the search), 2 yellowfin data sets, bigeye; differences to the present answers; mistakes on purpose per fix; `dev` e0d3c1b2 merged in, with the conflict in ENGINE-SPEC; whole suite with the extended tests; `R CMD check`; `opal_fit()` and `opal_bias_adjust()` bit for bit as before.

# The six choices of the draft (project lead)

1. **Decided 2026-12-30:** no reliable value is an error with the reason; the last fit is in the condition, marked as no estimate.
2. **Decided 2026-12-30:** the limit on the approximate standard error of log(sigma_r) stays at 0.5.
3. **Decided 2026-12-30:** `"ss3"` returns its value without the warning `opal_tune_sigma_r_no_minimum`. The help says plainly that opal calculates the bias adjustment again at every `sigma_r` tried, where Stock Synthesis keeps it fixed in a run, so the two can differ. Why a standard error with b held is missing stays in the stored result.
   **Decided 2026-12-30:** no option to keep b fixed for now; it can be added later, for comparisons with Stock Synthesis runs that estimate `sigma_r`. Trial (`study/held-b.R`, the small test model, truth 0.5; minimum by hand of SS3's objective over all parameters with b held; the lines "b held from" of the function itself in that script do not hold b in the slope and mean nothing):

   | Index error | b calculated again | b held, as computed at `sigma_r` 0.3 | at 0.6 | at 1 |
   | --- | --- | --- | --- | --- |
   | 0.05 | 0.476 | 0.480 | 0.475 | 0.474 |
   | 0.3 | 0.452 | 0.611 | 0.369 | collapses to 0 |
   | 0.6 (another data set) | 0.666 | 1.75 | 0.81 | collapses to 0 |
4. **Decided 2026-12-30:** `"ss3"` counts deviations that the map fixes at a value other than 0, as Stock Synthesis does; `"update"` does not. Trial on the small test model (10 of 30 deviations fixed at the truth, three data sets): at most 8% apart.
5. **Decided 2026-12-30:** the search covers 0.05 to 3 and starts at the fit's own `sigma_r`, or at 0.6 when the fit estimated it.
6. **Decided 2026-12-30:** both new messages stay: the answer with its interval, and that of `opal_fit()` for a `sigma_r` estimated with penalised deviations.

## Check of the fixes at 917536f1 (2026-12-30, "Check after Gemini" in review.md)

Findings 1 to 11 fixed as ruled, the six decisions built as decided.

| Finding | Ruling |
| --- | --- |
| N1 a deviation at its bound makes the test refit beside the answer unsettled; "ss3" gives 2.692 for 2.737 | Fix, required: the reviewer's cure (cap at 0.1, a test refit that still moves fails, with the advice on bounds) |
| N2 `opal_update()` after tuning stops with `opal_bounds_layout` | Fix: mark only parameters and map |
| N3 overflow with a very strong prior | Fix: pass the change on directly |
| N4 a test that passes for anything; `nrow(counted)` not noticed | Fix both |
| Nits: text just below 0.05; "(Proposed)" in DESIGN | Fix |

## Last look at 52eeb08e (2026-12-30)

N1 to N4 fixed. Default bounds and ordinary `sigma_r`: no sound model stopped. A bound set within about 0.01 of the largest deviation stops the function: accepted, said in the pull request. N5 (the advice to widen the bounds is missing in 11 of 19 such stops): fix, text only.
