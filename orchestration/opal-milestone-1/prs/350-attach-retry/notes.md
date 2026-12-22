# 350-attach-retry notes
Base upstream/dev 12864ad3; fork branch 350-attach-retry: patch 0002 of the engine-bugs study (applied cleanly with `git am`) plus a message on retry and its test expectation. Verification: see pr-draft.md. Scripts used (not committed): io-yft check and small-model check as in the PR text.

## Gemini fixes (fork branch tmp-355-gemini-fixes, from 3dd4f8a3)

| Finding | Commit | Test (fails without the fix) |
| --- | --- | --- |
| SF1 `opal_compare()` NA / atomic diagnostics | `Gemini review fixes (#355)` | "opal_compare() gives NA for fits without opal_fit()'s record ..." (errors without it) |
| SF2 retry honours every `random.start` expression; start checked before the first attempt | same | "a retry starts every random.start expression ..."; bad-start expectations in the first test |
| SF3 only attach-evaluation errors retried (class `opal_attach_eval_error`) | same | "only a failed attach evaluation is retried ...", "an invalid optimiser result is not retried (real constructor)" |
| SF4 fast file (51 expectations, ~6 s), one unmocked end-to-end test, `_test-times.csv` row | same | "a genuinely failed fresh-start attach is retried end to end" |
| N1 first line in message and double-failure error | same | "the retry message ... keep only the first line" |
| N2 `gc(verbose = FALSE)` | same | "the retry's garbage collection is silent under options(verbose = TRUE)" |
| N4 docs (`attach` is NULL unless retried; field lists; class name) | same | docs |
| DQ1 refit around a retried fit | same | documented in `?opal_fit` with the way out (`opal_update(parameters = )`, `init_from()`) |
| N3, DQ2, DQ3 | not changed (per triage) | |

The end-to-end test's failing start is a `random.start` expression that gives NaN until the retry message is seen (the genuine two-year trigger from the review was not found: no `mgcmax`/`maxit`/catch combination tried failed the attach without failing the start check). The fix-check follow-up commit also guards the fit columns and phase records against a non-list record, and closes mutations G3 (class of "does not reproduce"), G4 (end-to-end `random.start` now needs `par[random]`) and G11 (finite-modes guard); each now fails a test.
