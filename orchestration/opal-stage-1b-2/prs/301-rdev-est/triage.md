# Rulings on the review of the rename (a8839b36), 2026-12-31

| Finding | Ruling |
| --- | --- |
| 1 `opal_from_legacy(random = "rdev_est")`, or any unknown name, gives a model without random effects and no message | Fix: an unknown name is an error; for `rdev_est` it names `rdev_y`. NEWS |
| 2 object read with `readRDS()`: the error does not say that `opal_save()` and `opal_read()` mend it | Fix: one sentence, only when the object has a former name |
| No hint for `rdev_est` on 0.2.0's engine | Stays: "unknown parameter" is clear |
| Hint in errors of arguments that are refused anyway | Out: the cut of about 16 lines |
| Cut `.opal_stored_names()`; one helper for the two directions | Yes, if point 2 does not need them |
| Merge with #303 | Whoever is second. `derived` of #303 may hold the engine's names: look then |

## Gemini's review of ec643924 (2026-12-31, `gemini-review.md`)

Run again by me: S2, S3 (a map that fixes `rdev_est` is lost: 75 deviations estimated instead of 0) and B1 for `opal_check()`; as reported. S1 and S4 read in the code.

| Finding | Ruling |
| --- | --- |
| B1 objects read with `readRDS()` pass by the check of the names in several functions; `opal_check()` replaces a good check by a failed one | Fix as proposed: the check stands once, in `validate_opal_obj()` after the identity, and `opal_read()` migrates before it validates; the scattered calls go. Concerns only objects of the development version read past `opal_read()` |
| S1 the migration also renames metadata, fleets and versions of a user that are called "rdev_y" | Fix as proposed: only the fields that hold parameter names |
| S2 text with NA | Fix |
| S3 `map` and `phases` of `opal_from_legacy()`: unknown names are lost without a word | **Fix, the most important one for users:** an error with the same hint, also for `parameters`. NEWS |
| S4 tests that hold without the migration of priors and phases, and never meet another signature | Fix as proposed |
| N1 warning three times | `OPEN-ITEMS.md`, #309 (known) |
| N2 simpler helpers | Yes |
| N3 comments and help | Yes |
| Design 1 names in supplied `diagnostics` | No: only by hand, with a file of its own |
| Design 2 a list from `parList()` | The hint in the error for unknown names covers it: `rdev_est` is named `rdev_y` on 0.2.0; no more |

Then merged into profiles, grid and MCMC when these have their Gemini reviews; their heads stay as they are until then.
