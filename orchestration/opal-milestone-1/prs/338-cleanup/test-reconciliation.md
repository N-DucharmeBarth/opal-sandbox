# 338 cleanup: test reconciliation (spec tests vs worker tests)

Worker: fork `338-milestone-1-cleanup` at 070316f. Spec tests: fork `tmp-338-spec-tests`
at 84432ce, plus the corrections below (pushed, head noted below). Both sets run
against 070316f.

## Counts
Spec set: 55 tests. Worker set: 15 in `test-cleanup-338.R` plus 2 in
`test-benchmark-models.R` = 17.

| Class | Spec tests | Worker tests |
| --- | --- | --- |
| duplicate (spec test kept, it covers more paths) | 15 | 15 |
| new and passing (become regression tests) | 38 | - |
| failing (finding) | 0 | 0 |
| disagreement | 2 | - |
| worker test with no spec counterpart | - | 2 |

Both of the worker's files pass (15/15 and its benchmark tests). Of the spec set, 53
pass against 070316f and 2 are disagreements. First run on 070316f: 9 spec tests
failed because of my own tests, not the code (list under "Corrections"); there were
no other failures.

## Duplicates (worker test -> spec tests that cover it and more)
* A1 wording -> `catch` A1 (5 tests: per value, -Inf, both groups, error text, opal_check).
* A2 -> `makeadfun-args` A2 (both reproductions by eval; adds the build and the abbreviation check).
* A3 -> `makeadfun-args` A3 (from_fit and save, snippet runs, one check in opal_read).
* alias hint -> `makeadfun-args` C (five label spellings, an unknown label).
* A4 (two worker tests) -> `catch` A4 (build, fit, profile, read, random effects, every bundled model).
* A5 -> `catch` A5. A6 -> `catch` A6. B -> `rename` (7 tests).
* index q length -> `errors` index q (three bundled models, lengths 0..2n).
* bounds layout -> `errors` bounds (list and data frame, random effects, after opal_update, valid neighbours).
* failure line -> `errors` failure line (disagreement below).
* rebuild once -> `errors` rebuild (unbuilt, built, fitted, random effects).
* weights zero-length -> `errors` weights. Runner layer -> `docs` E.

## New and passing (38)
Everything in the spec set that has no worker counterpart: the rest of A1/A4/A5/A6,
the stored-object paths (random effects, after opal_update, every bundled model, the
valid -1 and 0 neighbours), B's spec/Rd/default-message checks, C's data-frame bounds and
invalid-bounds neighbour, Hessian-error recording, the BLAS ruling, summary Rd,
?opal_data, README quick start (runs it, opal_check passes) and the baseline-metadata test.

## Disagreements (2)
1. **`opal_update(x, parameters = <wrong-length log_cpue_q>)` raises no `opal_obj_index_q_length`.** The design names only opal_obj(); my expectation was inferred (notes item 4). It errors with an unclassed error. Ask: classify opal_update() too, or drop my expectation.
2. **Wording of the failed fit line.** Design: "max free-parameter gradient ...". Worker: "check failed (max gradient of the free parameters 5.77e-03); see the warning", the same phrase as the passed line, which is what the brief says ("as the passed line does"). The design text and the brief differ; the worker's reading is the brief's. Ask: accept, and I change the test to the worker's string.

## Settled (rulings of 2026-12-18)
* C opal_check BLAS probe after a non-"gradients are high" estimability error: kept as on dev. My test of the change is rewritten to assert the kept behaviour (resolved disagreement).
* A2 kept duplicate pair: the snippet drops the later entry (`args <- args[-1L]; names(args) <- ...`). My test checks that what is kept passes the same check, not that no unsupported name remains.
* A6: wcpo_bet is the warning model, opal_baseline clean (as the tests assert).

## Worker tests with no spec counterpart (2)
* `opal_data_weights()` stops when the objective or its terms are not finite (#246 review 5): a held review nit; the spec does not describe it. Implementation detail.
* `benchmark_updated_metadata()` names the CPU models (`cpu_models`): E says only "note the AMD/Intel mix"; the metadata field is the worker's choice (spec gap).

## Corrections to my tests after the first run (test bugs, not findings)
1. catch/opal_check: built the -Inf fit with opal_fit(), which A4 now rejects; it now stores a fit and edits it.
2. A2 snippet: required no unsupported name among the kept entries; for `list(p = NULL, prof = ...)` the kept `p` resolves to `profile` with value NULL (inert), accepted by the check. Also `ridge.correct = TRUE` (from `r`) cannot be built without random effects (RTMB), so that case only runs the snippet.
3. A3 snippet: I looked for `y <- <the legacy fit object>`; the design's text is `y <- x`, which the worker produces.
4. A3 once-check: my mock had the old two-argument signature; `.opal_read_check_args` has an extra argument now.
5. B spec text: punctuation after `stage_distribution` differs from my literal.
6. Bounds after opal_update(map): default bounds are recomputed, so that case never errors; removed the expectation.
7. BLAS: rewritten for the ruling.
8. ?opal_data: I asked for "1992.25"; the Rd uses "2001.25". Now checks "fractional year".
9. E: the AMD/Intel note is in `tests/testthat/helper-benchmark.R`, not the script; the test reads there.

## Pilot measures
* Design errors found before implementation: 2 (A6 named opal_baseline as the -1 holder, but wcpo_bet is; the design named a class `opal_makeadfun_unsupported_args` that does not exist).
* Spec tests failing on the worker's code: 0 (9 failed on the first run, all test bugs, fixed).
* Disagreements: 2, both ruled (opal_update() will raise `opal_obj_index_q_length`; the worker's failure-line wording stays and its test string is adjusted).
* New regression tests: 38 (15 more duplicate worker tests).
* Spec tests that failed on dev: 32 of 55, i.e. they exercise the new behaviour.
* My time: roughly 1.3 hours from the brief to the reconciliation table.
