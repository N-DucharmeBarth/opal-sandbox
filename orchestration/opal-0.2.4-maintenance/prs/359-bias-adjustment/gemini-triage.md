# Triage of the Gemini review (PR C, #359 #368), 2026-12-22

Review: `gemini-review.md`, at c6fe6d5f. Fixes go on `tmp-359-gemini-fixes`, rebased on dev 0163d856 (B3 moves code into a function that #355 changed); the PR branch moves after the fix check.

| Finding | Ruling | Action |
| --- | --- | --- |
| B1 a list that fits on dev stops in the no-catch check (`first_yr_catch` after the catch array) | accept | a step outside the catch array has no catch; no index can fail. The check must never stop a fit |
| B2 a test depends on the sign of rounding error (fails on Windows) | accept | put the bound slightly inside the optimum, so that the gradient has a known sign |
| B3 the start warnings run before validation and the build | accept | move them after the build and the check of `start`, in `.opal_optimise()`; still once per call in `opal_multistart()` |
| S1 `bias_adj_y` set to 0 when every `rdev_y` is fixed | accept, **not Gemini's fix** | the rule below |
| S2 `opal_setup()` advises a function that then refuses | accept | one shared predicate for the lambda and prior conditions; the message only for b = 1 |
| S3 unused season columns count as catch | accept | only `n_season` columns for "fished"; the fleet total stays over the whole array, as in the engine |
| S4 a line starting with `1.` becomes a list | accept | rewrap |
| S5 NEWS; test times | NEWS as planned (release commit). Times: accept | one cached Opakapaka fit for all five files; small models where they test the same; no check dropped. On dev CONTRIBUTING sets 60 s per file, not 10 s |
| N1 weak assertion in a spec test | accept | `expect_length(hit, 1L)`: the design says once |
| N2 to N6 | accept | as suggested |
| Question 1 `init_from()` does not carry b | accept in part | `?opal_bias_adjust` shows the working sequence, tested as written; an issue draft for the verb |
| Question 2 return shape of `methot_taylor_ramp()` under #361 | passed on | OPEN-ITEMS, with #361 |
| Question 3 check on each refit | accept if the results stay identical | one `opal_check()`, on the last refit |

## The rule for b (S1), for recruitment and initial ages alike
1. An estimated deviation: `1 - SE^2 / sigma_R^2`, limited to 0-1 (0 at a bound); under `"ramp"`, the ramp for the recruitment steps.
2. A deviation fixed at 0: b = 0, whether one or all are fixed (DESIGN 5.6). Reason: a deviation that is known has no variance, so the mean recruitment equals the curve only without a correction.
3. A deviation fixed at another value: its b stays as supplied (or the engine's default when the vector is absent: 1 for recruitment, 0 for initial ages). The value came from somewhere else, together with its b, and changing b alone would change that recruitment.

`methot_taylor_ramp()` returns the same values. `opal_bias_adjust()` says, in a classed message, how many deviations that were not estimated had their b changed. On Gemini's fixture this still lowers B0 by 15 %: that is the size of a wrong b = 1 on fixed deviations, and the message says that it changed. The Opus reviewer checks the statistics.

## Open with the user: keep easy to change
* the default of `max_refits` (5 or 1): one place;
* whether fits with shared deviations are refused: one predicate, next to the lambda and prior conditions.
