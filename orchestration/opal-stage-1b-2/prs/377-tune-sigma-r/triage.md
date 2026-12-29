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
