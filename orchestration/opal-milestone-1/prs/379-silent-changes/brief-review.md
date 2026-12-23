# Pre-PR review of #379

You are the pre-PR reviewer. Follow the "Reviewer prompt (v2...)" in `opal-patches/ORCHESTRATION.md` of this checkout, both passes, with these values:

* Branch `379-silent-changes`, fork `N-DucharmeBarth/opal`, head `8c6d7bfc`, base `upstream/dev` `b2fa93c0`; issue #379, text in `orchestration/opal-milestone-1/posting-2026-12-23/issue-silent-changes.md`.
* The project lead's decisions: the numbered rulings 1 to 18 at the top of `design-accepted.md` here (not in question; the worker's design below them is). Say if one is wrong for results.
* Do not read before pass 2: the worker's `notes.md`, `pr-draft.md`, `test-reconciliation.md` (sandbox branch `claude/opal-milestone-1-379`).

Give these extra weight:
1. **Results.** Does any configuration give other numbers than on `dev` beyond the deviations fixed at 0 and the moved default priors? Is the new number the right one: `exp(-b sigma_R^2 / 2)` by hand, for recruitment and initial ages, estimated, fixed, random, phase-held and shared deviations, and after `opal_bias_adjust()`?
2. **`init_from()` round trip**: the rebuilt model's objective equals the fit's, also with a value put into a fixed deviation, a ramp, and a b given as one number or a vector. The prior does not move.
3. **Default priors**: every prior the default rule writes, on units and scales that make centres look equal by accident; two calls in a row; versions and slots by name.
4. **Printed calls**: run each as printed. It must change nothing it does not name.
5. **Once per call** (ruling 18, untested by the worker): `opal_multistart()`, `opal_bias_adjust()`, `opal_jitter()`, `opal_update()`, retrospectives, stored objects. No message for a user who did nothing.
6. **The messages**: true, short, and clear to an assessment scientist who does not know opal's internals.
7. The corrected CONFIG-SPEC sentences: true at this head.

The branch will be rebased on #297 and #348 later; report where their changes would change this one in meaning, not only in text (`tmp-297-gemini-fixes`, `tmp-348-gemini-fixes`).

Keep slow runs parallel and short. Write `review.md` in this folder on sandbox branch `claude/opal-milestone-1-379-review`, and send one final message to the parent session.
