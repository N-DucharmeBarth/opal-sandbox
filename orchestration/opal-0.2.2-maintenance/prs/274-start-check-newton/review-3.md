# Review 3: `tmp-274-review2-fixes` at e7749a2 (review 2 fixes)

Fork N-DucharmeBarth/opal, `tmp-274-review2-fixes` at e7749a2: one commit on
ef58f0c (the `274-start-check-newton` head); PR 283, issue #274. The diff
`ef58f0c..e7749a2` has 4 files, +28/-5. I did not write this code, and this
review only reports: nothing was pushed to the fork. Earlier reviews:
`review.md` (on `claude/opal-0.2.2-maintenance-274-review`) and
`review-copilot-fix.md` (on `claude/opal-0.2.2-maintenance-274-review2`).
I also read the worker's notes and draft at sandbox 5d2cf6a.

**Counts:** blocking 0, should-fix 0, nit 2, design questions 0 new (review
2's D1 carries over unchanged).

All testing was done here with R 4.6.2 and OpenBLAS 0.3.34. For each variant
I built a separate worktree, installed opal from it into its own library, and
ran `testthat::test_dir(..., load_package = "installed")` with
`NOT_CRAN=true`.

## A. Review 2's findings: all answered

| Finding | Answer in e7749a2 | Verified |
| --- | --- | --- |
| **S1**: the message test requires a BLAS name | The regex now reads `\\(Cholesky factorisation \\(n = 40\\)(; .*)?\\), which ` (`test-random-effect-validation.R:342`) | Yes. The regex was checked against the message built three ways: with an empty name, with this machine's name, and with a 0.3.20 path. The new regex matches all three; the old one does not match the empty-name message. I also ran it end to end with `base::extSoftVersion()` patched to return an empty BLAS name (`assignInNamespace`), on e7749a2's code. e7749a2's test file passes (21/21). ef58f0c's test file fails "a start check that fails on a faulty BLAS library says so". |
| **N1**: the pr-draft's verification paragraph is out of date | Rewritten. It says which commit each check ran on, gives 21 tests at e7749a2 and describes the Copilot fix | Yes, the file has 21 `test_that` blocks and all 21 pass. See nit R1 for one sentence that is still not quite right. |
| **N2**: the NaN path through `opal_build()` has no test | `test-random-effect-validation.R:357-365`, inside the existing NaN test: the Newton-dropout object with a mocked NaN `.opal_blas_results()` must give the dropout reason plus the BLAS remedy (`matrix product (n = 40), cross product`) | **Fails without its fix.** With only `bad()` reverted to `error > tol`, the start check gives "Start from other values". The cause is that N3's `tryCatch()` now absorbs the NA error, so the wrong advice is given silently. The new expectation fails at line 362, independently of the direct check at line 354. So this test is now the only guard against a non-NA-safe comparison, and it works. |
| **N3**: `.opal_blas_faulty()` is not guarded | `R/opal-object.R:541-542`: `tryCatch(.opal_blas_faulty(), error = function(e) character())`, with a comment. New test "an error inside the BLAS check does not replace the start check's error" (`:368-377`) mocks the check to `stop()`. | **Fails without its fix.** With the `tryCatch()` removed, the test errors with "BLAS check broke" from `.opal_blas_faulty()`. With the fix, the start check's message is unchanged and carries the default advice. |
| **N4**: `OPENBLAS_CORETYPE` is not recorded; a stray line break | `helper-benchmark.R:628-630`: added to the `threads` `Sys.getenv()` with a comment. `check-blas.R:5-6` reflowed. | Yes, see B3. |

At e7749a2: `test-random-effect-validation.R` 21 tests, 0 failures, and
`test-benchmark-models.R` 16 tests, 0 failures, 1 skip (the worker's numbers
match). `check-blas.R` prints its one line and exits 0.

## B. General review

### Blocking

None.

### Should-fix

None.

### Nits

* **R1. The pr-draft's verification paragraph leaves out the benchmark file**
  (`pr-draft.md`, "Verification"). The paragraph says "The later commits
  change only the BLAS check, its message and their tests". e7749a2 also
  changes `tests/testthat/helper-benchmark.R`, which CONTRIBUTING describes
  as part of the gate ("Review changes to `tests/testthat/helper-benchmark.R`
  ... as changes to the gate"). The change itself is harmless (B3), but
  the PR text should name it. **Suggested fix:** add the file to that sentence,
  or add a sentence to the "benchmark.yaml" paragraph: "Benchmark metadata
  records `OPENBLAS_CORETYPE` with the thread variables."
  Verified by reading the file.
* **R2. A failure of the BLAS check is now silent** (`R/opal-object.R:542`).
  This is optional. When `.opal_blas_faulty()` errors, the user gets the
  default advice and no sign that the check failed. That is the right
  primary behaviour, and the N3 test pins it. The error's text could still
  help diagnose a broken BLAS, for example a `chol()` that segfaults would
  not reach this point anyway, but a LAPACK symbol error would. One way to
  keep it would be
  `error = function(e) { check_error <<- conditionMessage(e); character() }`
  with a short "(the BLAS check itself failed: ...)" in the message.
  Plausible only: no such error is known after ef58f0c. Leaving it as is is
  fine.

### Design questions

No new ones. D1 (the check runs only on a twice-failed random-effect start;
follow-up `issue-draft-blas-check-wider.md`) is unchanged.

## B1-B5: what I checked and found clean

1. **Bugs.**
   * `tryCatch()` catches errors only. Warnings and interrupts pass through
     as before.
   * The fallback is the existing default-advice branch, so the message still
     ends with a full sentence.
   * The S1 regex's greedy `.*` cannot run past `\\), which `, because the
     BLAS path never contains that text.
   * The reflowed comment in `check-blas.R` is comment-only. The script
     still exits 0 here.
2. **Consistency.**
   * The new test uses the same `failing` construction and the same
     `local_mocked_bindings(..., .package = "opal")` pattern as its siblings.
   * Its message is checked in two ways: a positive regex, plus
     `expect_false(grepl(fixed = TRUE))` for the absent part, as in the #274
     test.
   * `check-blas.R` and `.opal_blas_faulty()` are untouched apart from the
     comment and the guard, so they are still equivalent.
3. **Downstream: N4 against baselines and `timing-ab`.**
   * `threads` is metadata only. Nothing in `R/`, `dev/`, `.github/` or
     `tests/` reads `$threads`. `benchmark_check_baseline()` checks result
     rows only. `benchmark_ab_library_metadata()` moves only `git_sha`,
     `git_dirty` and `source_md5`.
     `combine-`/`update-benchmark-baseline.R` and
     `update-benchmark-trajectories.R` append metadata and never compare it.
   * `source_md5` (which includes `helper-benchmark.R`) is recorded and
     never compared. `test-benchmark-models.R:392` only checks that it moves
     under `harness_checkout`.
   * `timing-ab` sources the harness from HEAD for both libraries, so BASE
     records also get the new element. No committed baseline, checksum or
     golden file changes.
   * Run here with `OPENBLAS_CORETYPE=Haswell`, `benchmark_metadata()$threads`
     is a named character(4) ending `OPENBLAS_CORETYPE = "Haswell"`, and it
     survives `benchmark_ab_library_metadata()`. `test-benchmark-models.R`
     passes.
   * `setup-opal-env` writes the variable to `GITHUB_ENV`, so every later
     benchmark step, and the metadata, sees it.
   * There are no exported API, NAMESPACE, Rd, pkgdown, saved-fit contract or
     `opal_globals()` changes.
4. **Test integrity.**
   * Both new tests fail with their fixes reverted (table above). S1's
     looser regex is a deliberate widening for an empty name, not weakening:
     the BLAS name is still checked wherever it is present.
   * No expectation was removed and no skip was added.
   * The only mocks are `local_mocked_bindings()`, which are restored on
     exit. No options, environment variables, RNG or files are touched.
     (My own `assignInNamespace` patch of `base::extSoftVersion` ran in a
     separate Rscript process, outside the package.)
5. **Forward compatibility.** Nothing new against DESIGN §2, 6, 7, 8. This is
   internal error-path code plus one metadata field.

## Restacking note for the orchestrator

`279-start-check-once` (ddd7bff) and `270-runtime-cache` (e299be0) still sit
on ef58f0c. A scratch `git rebase --onto e7749a2 ef58f0c` of
`270-runtime-cache` (which contains 279's commits) applies with **no
conflicts**. I did not rerun tests on the rebased tree.

## Not checked

* PR 283's CI on e7749a2 (the commit is not on the PR branch yet).
* Windows itself. The empty-name branch was emulated by patching
  `extSoftVersion()`.
