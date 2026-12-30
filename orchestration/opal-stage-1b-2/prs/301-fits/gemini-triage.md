# Gemini's review of #301 B2 (42470ee1): what is done with it

Report: `gemini-review.md`. No finding changes a result of a fit. Run again by me: 1, 3, 4 (as reported) and 8 (its input cannot be made by opal). For the others the worker runs the input first; when it does not behave as reported, say so and change nothing.

| Finding | Ruling |
| --- | --- |
| 1 advice splits a shared set | Fix. The printed calls cover every row of the configuration that shares the value, also of an index or fleet that is not used or has no data; a set is never cut by the limit of five. Tests run the calls as printed (this takes D3 of the last check off the list) |
| 2A multinomial with a shared dispersion, 0.2.0 | Fix: a fleet informs the dispersion only with switch 2 or 3 (D4 of the last check) |
| 2B index table without rows | Fix, a small guard |
| 3 advice for a missing `initial_bias_adjustment` | Fix: the warning of an integrated or sampled block without rows says how to add them; the calls run as printed. Same for `recruitment_bias_adjustment`, if its rows can be missing |
| 4 `get_bounds()`, `check_bounds()`, `check_estimability()` without fixed effects | Fix: an empty table; a classed error in plain words for `check_estimability()` |
| 5 weight 0 and all observations outside the calendar | Fix if it stays small: these estimates are named as on 0.2.0. If not, tell me why |
| 6 `max(0, x)` hides a negative rate | Fix. The engine cannot give one today, but a check must not hide it |
| 7 selectivity at length; several stock-recruit versions | Fix both. Say whether `opal_setup()` can make a model with two such versions today |
| 8 bias adjustments by `settlement$deviation` | Cannot go wrong today: `opal_setup()` wants one deviation per step, so the map is one to one. Read them through `deviation_map` all the same, in a few lines, and correct the test. Deviations that several steps share stay with #361 |
| 9 two tests that notice nothing | Fix both as proposed, and look for other `expect_error()` without a class or pattern in the files of this branch |
| 10 text cut at 1000 characters | Fix with runs (`rep()`); look at the other printed calls that can become long |
| 11 `'NA' NA` in a message | Fix |
| 12 order of the checks | Fix |
| 13 help of `opal_setup()` | Fix: what works and what does not yet |
| Design 1, several pulses of a fleet in a step | Not now: only #308 makes such models. On the list there |
| Design 2, `pmax(1, catch)` | Stays: same rule as 0.2.0, and the new warning names small catches that are not taken |
| Design 3, two numeric passes after a fit | Stays, about 1 ms |

Afterwards: affected files, whole suite, extended tests of touched files, `R CMD check`, a mistake on purpose for each fix, the default engine compared with 103bd2cf (only the texts of 2 may differ). Then a reviewer looks at the difference, and the pull request opens once 431 is merged.

## Fixes

All 13 fixed: bcc875c6 and aad96fff (tests), then `dev` 537af4df merged without a change of files: **5611a1d24d7ecee19a6620e37f531d83a02f284b**. I read the difference. The same fault of finding 3 on 0.2.0's engine: OPEN-ITEMS. Two texts can still pass 1,000 characters (phases that alternate all the time; both bias blocks without rows and shared deviations): left, rare. Now with the usual reviewer: the difference 42470ee1..5611a1d2.

Usual reviewer: nothing blocking. E1 (a second version of catchability without observations, weight 0) fixed by me in 370a2be9, with a test that fails without it. E2 (a theta row with target NA) is solved by #427, which refuses such a row. E3 left. **Final head 9992dbe117bef1e1c83553a68feafb8beae1ad0a**, branch `301-fits`.
