# #307: test reconciliation (phase 2)

Implementation: `307-reference-harness` at dfd11c41. Spec tests: rebased on it, run with R 4.6.2, the 0.2.1 library written by `dev/install-reference-library.R`, `OMP_NUM_THREADS=1`, `OPENBLAS_NUM_THREADS=1`, `NOT_CRAN=true`, `OPAL_EXTENDED_TESTS=true`.

## Result

| Run | Tests | Expectations | Failed | Skipped | Time |
|---|---|---|---|---|---|
| As written, library | 74 | 761 | 12 | 0 | 324 s |
| As written, no library | 74 | 715 | 10 | 12 | 124 s |
| After (b) fixes and the point 9 test, library, heavy off | 75 | 748 | 10 | 3 | 131 s |
| After, no library, heavy off | 75 | 704 | 8 | 14 | 48 s |
| Worker's `^reference` tests, library, heavy off | 24 | 161 | 0 | 3 | 53 s |
| Worker's, no library, heavy off | 24 | 156 | 0 | 7 | 14 s |

Classes of the 12 first failures: **(a) 0, (b) 2, (c) 10**. The bit-for-bit comparison, stored values, input hash, skips, messages, precedence, comparison rules, mutant and R50 all passed, the heavy models included.

## Findings for the orchestrator (c)

1. **Argument names in errors.** Clarification 1 says "Invalid arguments are errors that name the argument", then lists `model`, `quantities` and `tolerance`, which all pass. If the sentence is general, the following are (a): `fun`, `env` (`benchmark_child_process`); `fun`, `args` (`reference_run`); `par`; `inputs`, `model` (`reference_objective`); `obj` (`reference_record`, `reference_read`); `points` (`reference_record`, `reference_values`, `expect_matches_reference`); `current`, `reference` (`reference_compare`); `current` (`expect_matches_reference`). Two are accepted without an error: `reference_record(points = 1)` and `reference_run(args = "x")`. If only the listed ones are meant, these ten tests are (b).
2. **BLAS threads and random effects** (not among the 12: the recorded runs set one thread). With the thread variables unset (4 cores), the current Opakapaka with `rdev_y` random differs from 0.2.1 in `gradient` (40 of 52 and 38 values, max abs 3.7e-13); with one thread it is identical. The child is always single-threaded, the caller is not. This fails the worker's "reference_run() evaluates in opal 0.2.1" and the spec "§3 a model with random effects" on such a machine. CI sets one thread and passes. design.md §5 ("any difference comes from opal") does not hold here. Fixed-effect Opakapaka passed with the variables unset.

Minor: `reference_run(library = <missing folder>)` errors naming `library`, but also emits a `normalizePath` warning.

## Spec tests

First result is library / no library. "duplicate" means the worker's test covers the same behaviour; theirs is kept unless "Proposed".

| Spec test | First result | Class | What was done, or note |
|---|---|---|---|
| §2 benchmark_child_process returns the value with the harness's settings | pass / pass | passes, new |  |
| §2 benchmark_child_process: env adds or overrides, errors propagate | pass / pass | passes, new |  |
| §2 benchmark_child_process refuses an invalid fun, args or env | fail / fail | (c) | `fun` and `env` refused, message does not name them. Left failing |
| §2 reference_library: no library is NA with the reason | pass / pass | duplicate of "library found" |  |
| §2 reference_library: the default path, then OPAL_REFERENCE_LIBRARY first | pass / pass | duplicate of "library found" |  |
| §2 reference_library: an unusable default library is not used | pass / pass | passes, new |  |
| §2 reference_run refuses an invalid fun, args or library | fail / fail | (c) | `fun`, `args` not checked; `args = "x"` is accepted. Left failing |
| §2 reference_run: fun returns a value intact | pass / skip | duplicate of "reference_run() evaluates" |  |
| §2 reference_run: an error in fun propagates | pass / skip | duplicate of "reference_run() evaluates" |  |
| §2 reference_run: the child loads opal 0.2.1 from the library | pass / skip | duplicate of "reference_run() evaluates" |  |
| §2 reference_models and reference_quantities | pass / pass | passes, new |  |
| §2 reference_inputs: the shape, Opakapaka and an unknown model | pass / pass | passes, new |  |
| §2 reference_inputs: the other bundled models, wcpo_bet made runnable | pass / pass | duplicate of "reproduces 0.2.1 (four models)" |  |
| §2 reference_points: start and the perturbed vector | fail / fail | (c) | `par` not named. Left failing |
| §2 reference_objective: an RTMB object; invalid inputs or model | fail / fail | (c) | `inputs`, `model` (the function) not named. Left failing |
| §2 reference_record: the shape, the order of points and unnamed gradient | pass / pass | duplicate of "record belongs to its point" |  |
| §11 reference_record reads at its own point after another was evaluated | pass / pass | duplicate of "record belongs to its point" | theirs stronger |
| §2 reference_record refuses an invalid obj, points or read | fail / fail | (c) | `obj`, `points` not named; `points = 1` is accepted. Left failing |
| §2/§4 reference_read: section 4's quantities, then the whole report | fail / fail | (c) | mapping passes; only `obj` not named. Mapping part proposed; near "record belongs to its point" |
| §2 reference_values: the 0.2.1 record, live; points and invalid values | fail / skip | (c) | `points` not named. Left failing |
| §2/C1 reference_stored: a record; an unknown model is an error | fail / fail | (b) | test required exactly three fields; the record also carries `inputs_hash` (meta has the hashes, as §6 says). Now requires the three; passes; near "stored file covers" |
| §2 reference_compare: the data frame and its arguments | fail / fail | (c) | `current`, `reference` not named (`quantities`, `tolerance` pass). Left failing; near "tolerance by quantity, records" |
| §2 expect_matches_reference: give either model or inputs | pass / pass | duplicate of "cannot run says why" |  |
| §2/C1 expect_matches_reference names an invalid argument | fail / fail | (c) | `current` not named. Left failing; near "cannot run says why" |
| §2 expect_matches_reference refuses invalid inputs or points | fail / skip | (c) | `points` not named. Left failing |
| §3 library usable: the current engine matches 0.2.1 live, no skip | pass / skip | duplicate of "reproduces 0.2.1 (four models)" |  |
| §3 library usable: a live difference fails once, listing every row | pass / skip | duplicate of "mutant, live" |  |
| §3 on CRAN: skip with the text, nothing evaluated | pass / pass | duplicate of "on CRAN" |  |
| §3 no library, stored values: compared with them, then skipped | pass / pass | duplicate of "stored comparison, skipped" |  |
| §3 stored values: tolerance is max(tolerance, reference_tolerance()) | pass / pass | passes, new | `OPAL_REFERENCE_TOL` on this path |
| §3 no library: the current engine reproduces the stored Opakapaka values | pass / pass | duplicate of "stored comparison, skipped" |  |
| §3 quantities that are not stored are named in the skip | pass / pass | duplicate of "stored comparison, skipped" |  |
| §3 no library, no stored values: skip with the reason, nothing built | pass / pass | duplicate of "cannot run says why" |  |
| §3 heavy models are skipped without OPAL_EXTENDED_TESTS=true | pass / pass | duplicate of "cannot run says why" |  |
| §3 OPAL_REFERENCE_REQUIRED=true without a library is an error | pass / pass | duplicate of "required or unusable is an error" |  |
| §3/C2 an unusable OPAL_REFERENCE_LIBRARY is an error, never a skip | pass / pass | duplicate of "required or unusable is an error" |  |
| §3/C8 a child that loads another opal is an error | pass / pass | passes, new | theirs calls the check function only. Proposed; near "child with another opal" |
| C5 the CRAN skip comes before every other case | pass / pass | duplicate of "on CRAN" |  |
| C5 an unusable library comes before required and heavy | pass / pass | duplicate of "required or unusable is an error" |  |
| C5 a required library that is missing comes before heavy | pass / pass | passes, new | Proposed |
| C5 heavy without the switch comes before the stored comparison | pass / pass | duplicate of "cannot run says why" |  |
| C6 the stored tolerance is printed with format(digits = 3) | pass / pass | passes, new | non-round values; near "stored comparison, skipped" |
| C9 a named tolerance on the stored path applies by quantity | — (added) | duplicate of "tolerance by quantity, stored" | added for clarification 9; passed first time |
| §11 skip_if_no_reference: skip, or invisible TRUE with a library | pass / pass | passes, new | invisible TRUE |
| §5 tolerance 0: identical values after dropping attributes | pass / pass | duplicate of "one ulp fails" |  |
| §5 one unit in the last place in one year of many fails, with counts | pass / pass | duplicate of "one ulp fails" |  |
| §5 tolerance > 0: max difference against the largest reference value | pass / pass | duplicate of "tolerance by quantity, records" |  |
| §5 the tolerance applies per point | pass / pass | passes, new |  |
| §5 a named tolerance: unnamed quantities stay at 0 | pass / pass | duplicate of "tolerance by quantity, records" |  |
| §5 NA, NaN and Inf on both sides match, on one side fail | pass / pass | duplicate of "NA/Inf unless both" |  |
| §5 NA, NaN or Inf shared by both sides does not hide a finite difference | pass / pass | passes, new | Proposed; near "NA/Inf unless both" |
| §5 zero reference values | pass / pass | duplicate of "tolerance by quantity, records" |  |
| C3 max_rel is max\|current - reference\| over max\|reference\| | pass / pass | duplicate of "tolerance by quantity, records" |  |
| C3 NA, NaN and infinite values match in kind and position | pass / pass | passes, new | positions swapped, kinds at tolerance 10. Proposed; near "NA/Inf unless both" |
| C4 different par_names are an error | pass / pass | duplicate of "other points or parameters" |  |
| §2 wrong length is a failing row with the note | pass / pass | duplicate of "missing/extra/resized" |  |
| §2 a quantity missing on either side fails; extra ones are ignored | pass / pass | duplicate of "missing/extra/resized" |  |
| §2 different point names or different par are an error | fail / fail | (b) | a 1 ulp `par` change at tolerance 1 is allowed by §12. Now: allowed there, 1e-9 relative is an error; passes; near "other points or parameters" |
| §2 non-numeric report elements are compared whole, at any tolerance | pass / pass | duplicate of "NA/Inf unless both" |  |
| R50 each reported quantity changed alone, at either point, is caught | pass / pass | passes, new | Proposed |
| R50 one quantity of the current engine changed, objective unchanged, fails | pass / pass | passes, new | theirs moves only the five unfished quantities; near "mutant, stored" |
| §7 mutant: only the unfished quantities differ from the current engine | pass / pass | duplicate of "mutant, stored" |  |
| §7 mutant: fails against the stored values | pass / pass | duplicate of "mutant, stored" |  |
| §7 mutant: fails against live 0.2.1 | pass / skip | duplicate of "mutant, live" |  |
| §6 the stored file: list(meta, models) with every bundled model | pass / pass | duplicate of "stored file covers" |  |
| §6 the input hash accepts the bundled Opakapaka inputs | pass / pass | duplicate of "stored file covers" |  |
| §6 the input hash accepts the bundled heavy models' inputs | pass / pass | duplicate of "stored file covers" |  |
| C7 the Opakapaka input hash is the same in two processes | pass / pass | duplicate of "hash in another session" |  |
| C7 the heavy models' input hashes are the same in two processes | pass / pass | duplicate of "hash in another session" |  |
| §10(6) stored values for other inputs fail with the message | pass / pass | duplicate of "other inputs ask for refresh" |  |
| §6 the stored Opakapaka values agree with live 0.2.1 at 1e-6 | pass / skip | duplicate of "stored = live 0.2.1" |  |
| §6 the stored heavy-model values agree with live 0.2.1 at 1e-6 | pass / skip | duplicate of "stored = live 0.2.1" |  |
| §4 a record with random effects: fixed par, report at last.par | pass / pass | passes, new | report at `last.par`, without the library; near "reference_run() evaluates" |
| §3 a model with random effects matches 0.2.1 live | pass / skip | duplicate of "reference_run() evaluates" | fails when BLAS threads are not 1 (finding 2) |
| §2 inputs given instead of a model: a changed data list, live | pass / skip | duplicate of "reference_run() evaluates" |  |

## Worker tests

| Worker test | Result (library / none) | Spec side |
|---|---|---|
| an error in the unfished trajectory only is caught by the stored values | pass / pass | counterpart: 3 spec test(s) |
| an error in the unfished trajectory only is caught by opal 0.2.1 itself | pass / skip | counterpart: 2 spec test(s) |
| the stored values are those of opal 0.2.1 | pass / skip | counterpart: 2 spec test(s) |
| the stored file covers every model, quantity and point | pass / pass | counterpart: 4 spec test(s) |
| one unit in the last place of one year fails at tolerance 0 | pass / pass | counterpart: 2 spec test(s) |
| a tolerance is relative to the largest reference value, by quantity | pass / pass | counterpart: 5 spec test(s) |
| missing values and infinities are differences unless both sides have them | pass / pass | counterpart: 4 spec test(s) |
| missing, extra and resized quantities are reported | pass / pass | counterpart: 2 spec test(s) |
| records of other points or parameters are not compared | pass / pass | counterpart: 2 spec test(s) |
| a record's quantities belong to its point, whatever was evaluated before | pass / pass | counterpart: 3 spec test(s) |
| on CRAN nothing is evaluated | pass / pass | counterpart: 2 spec test(s) |
| without the library the stored values are compared and the test shows as skipped | pass / pass | counterpart: 4 spec test(s) |
| a tolerance by quantity applies to that quantity of the stored values | pass / pass | counterpart: 1 spec test(s) |
| a comparison that cannot run says why | pass / pass | counterpart: 5 spec test(s) |
| stored values of other inputs fail and ask for a refresh | pass / pass | counterpart: 1 spec test(s) |
| the input hash is the same in another R session | pass / pass | counterpart: 2 spec test(s) |
| a required or a named library that cannot be used is an error, not a skip | pass / pass | counterpart: 3 spec test(s) |
| the library is found by variable, then in the user cache | pass / pass | counterpart: 2 spec test(s) |
| reference_run() evaluates in opal 0.2.1 and passes errors on | pass / skip | counterpart: 6 spec test(s) |
| a child with another opal is an error | pass / pass | counterpart: 1 spec test(s) |
| the current engine reproduces opal 0.2.1 (opaka) | pass / skip | counterpart: 2 spec test(s) |
| the current engine reproduces opal 0.2.1 (io_yft) | skip / skip | counterpart: 2 spec test(s) |
| the current engine reproduces opal 0.2.1 (opal_baseline) | skip / skip | counterpart: 2 spec test(s) |
| the current engine reproduces opal 0.2.1 (wcpo_bet) | skip / skip | counterpart: 2 spec test(s) |

## Coverage comparison

**Spec tests cover, theirs do not:** each reported quantity changed alone (theirs: the five unfished ones, through the mutant); `reference_read()`'s mapping of `spawning_biomass`, the static depletion, `recruitment_unfished`, `catch_predicted`, `B0` and the other ADREPORT series; NaN/NA or infinities swapped in position, and a finite difference beside a shared one; required-library error before the heavy skip; `reference_run()` itself refusing a child with another opal; `benchmark_child_process()` alone; `reference_models()` and `reference_inputs()` shape; tolerance per point; `OPAL_REFERENCE_TOL` and non-round tolerances in the stored message; a random-effects record without the library.

**Theirs cover, spec tests do not:** `reference_record()` in reversed point order and against `sdreport()`; a `read()` returning `objective` is refused; `points` other than the stored ones, or only unstored quantities, skip without building; stored points given by hand; a `tolerance` naming an uncompared quantity; hash insensitivity to platform rounding and sensitivity to 1e-6; `reference_check_child()`'s exact text.

## Proposed set

Commit **215d994** on `tmp-307-spec-tests`, directly on dfd11c41: five tests, 51 expectations, appended to `tests/testthat/test-reference-harness.R`. All pass with and without the library, none skips. Added time **about 2 s** (1.9 s with the library, 2.0 s without; the file then has 25 tests).

1. each reported quantity, changed alone at one point, is caught (R50)
2. `reference_read()` takes every quantity from its own report element
3. NA, NaN and infinities match in kind and position and hide nothing
4. a required library that is missing comes before the heavy-model skip
5. `reference_run()` refuses a child that loaded another opal

The head e28edeb adds the full spec file for the record, **not for the PR**: cherry-pick 215d994 only.
