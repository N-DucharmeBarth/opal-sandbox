# Review 2: `274-start-check-newton` at ef58f0c (Copilot comment 4909395175 + full review)

Head ef58f0c (fork), base `upstream/dev` 3efc6f8; PR 283. Diff
`upstream/dev...ef58f0c`: 4 files, +140/-6. Reviewer did not write the code.
Report only. Earlier review: `review.md` on
`claude/opal-0.2.2-maintenance-274-review` (2d1de3d), not repeated here.

**Counts:** blocking 0, should-fix 1, nit 4, design questions 1.

## A. The Copilot fix (ef58f0c)

**Fully and correctly answered, in both implementations.**

* `.opal_blas_faulty()` (`R/opal-object.R:568`) and `.github/scripts/check-blas.R:9`
  both use `bad <- function(error, tol) !isTRUE(error <= tol)` for every
  comparison (product, cross product, Cholesky; three per size in each).
  No other comparison remains that a NaN/NA could break: the tolerances come
  from the BLAS-free references only, and a `chol()` error (which a NaN input
  produces) is already caught as `NULL`. Inf was already a fault and still is.
* **Script, verified.** Injected NaN, NA and Inf into each of `%*%`,
  `crossprod` and `chol` in turn (9 cases), on 6bef8fc's and ef58f0c's
  script: 6bef8fc exits 1 for every NaN/NA case ("missing value where
  TRUE/FALSE needed", so the step would fail instead of falling back);
  ef58f0c exits 2 in all 9 and names the right operation at both sizes. All
  results NaN at once: exit 2, all six named. Unmodified: "BLAS check passed",
  exit 0. The action's status-2 branch is unchanged and correct for this.
* **opal, verified end to end.** With the Newton-dropout stand-in of the
  #274 test (`mgcmax = 1e-12`) and `.opal_blas_results()` returning a NaN
  product, `opal_build()` at ef58f0c gives the start-check error with the
  BLAS remedy; with only `bad()` reverted to `error > tol`, it gives just
  "missing value where TRUE/FALSE needed" (the masking Copilot described).
* **The new test fails without the fix, verified meaningfully.** Not only
  on 6bef8fc (where the mocked helper does not exist), but with
  `.opal_blas_results()` kept and only `bad()` reverted: 2 failures in "a
  non-finite BLAS result is a fault" (installed package; the file's other 19
  tests pass). At ef58f0c: 20 tests, 0 failures.
* The `.opal_blas_results()` split keeps the script and the function
  equivalent (same matrices, same `crossprod(a) + diag(n)`, same `chol()`
  catch); only the labels differ, as before.
* Gap (nit N2 below): the new test calls `.opal_blas_faulty()` directly; the
  start-check path with NaN results is covered only by my manual run.

## Restacked branches

* `279-start-check-once` ddd7bff and `270-runtime-cache` e299be0 both contain
  ef58f0c (`git merge-base --is-ancestor`); the 279 and 270 diffs on top of
  ef58f0c do not touch `.opal_blas_*` or the advice code, and e299be0's
  `R/opal-object.R` still has `bad()`.
* **Test-file conflict:** `git diff ef58f0c ddd7bff --
  tests/testthat/test-random-effect-validation.R` is a pure append after
  #274's last test: all 20 tests of ef58f0c unchanged, plus `count_start_checks()`
  and #279's three tests (first fit once, two-phase fit once, jitter
  evaluates nothing), which match the 279 notes' test list (20 + 3 = 23
  `test_that` blocks at ddd7bff and e299be0). `test-makeadfun-args-reserved.R`
  (not touched by #274) has #279's read-time test.
* **Not done as asked:** the pre-restack heads c8901b7 and f3d8eb5 are no
  longer on any fork ref, the sandbox records only their short SHAs, and
  this session's `gh api` is refused for the fork and upstream, so they
  could not be fetched for a direct diff. The check above (pure append,
  matching counts and names) is the substitute. If the orchestrator has the
  full SHAs, `git fetch origin <full sha>` would allow the direct diff.
* At e299be0, `test-random-effect-validation`, `test-makeadfun-args-reserved`,
  `test-runtime-cache` and `test-opal-object`: 61 tests, 0 failures
  (installed package, `NOT_CRAN=true`).

## B. General review

### Blocking

None.

### Should-fix

**S1. The #274 message test fails where R cannot name the BLAS library
(Windows) (verified).** `tests/testthat/test-random-effect-validation.R:342`
expects `\\(Cholesky factorisation \\(n = 40\\); .*\\)`, i.e. a `; <BLAS>`
part. Since the earlier review's N4 fix, `R/opal-object.R:545` leaves that
part out when `extSoftVersion()[["BLAS"]]` is empty, which R's help says
happens on Windows ("The detection does not work on Windows nor for some
uses of the Accelerate framework on macOS"). The regex against the message
as built with an empty BLAS name: no match (checked); with a name: match.
So `devtools::test()` on Windows fails this test though the code is right.
opal's CI is Ubuntu only, so CI stays green. **Fix:** make the part optional,
`\\(Cholesky factorisation \\(n = 40\\)(; .*)?\\), which `.

### Nits

* **N1. `pr-draft.md` verification paragraph is stale:** it reports 19 tests
  and names 3b2c370/6bef8fc; at ef58f0c the file has 20 tests (0 failures,
  verified), and the Copilot fix is not mentioned. Only matters if the PR body
  is edited; the notes are up to date.
* **N2. No test of the NaN path through the start check:** the new test
  covers `.opal_blas_faulty()` alone. One `expect_error(opal_build(failing), "The BLAS library gives wrong results")`
  with `.opal_blas_results()` mocked to NaN (the existing `failing` object)
  would pin the masking Copilot described; I ran exactly that by hand
  (section A).
* **N3. `.opal_blas_faulty()` is not guarded:** any other error inside it
  would still replace the start-check error. After ef58f0c no such error is
  known (all comparisons are NA-safe, `chol()` is caught), so this is only
  defence in depth: `faults <- tryCatch(.opal_blas_faulty(), error = function(e) character())`.
* **N4. Benchmark provenance:** `tests/testthat/helper-benchmark.R:628`
  records `OMP/OPENBLAS/MKL_NUM_THREADS` but not `OPENBLAS_CORETYPE`, so a
  record or baseline refresh made on a 6973P-C runner (Haswell kernels after
  this PR) is not marked as such. Adding it to that `Sys.getenv()` is
  harmless for `timing-ab` (the harness runs from HEAD for both libraries).
  Cosmetic, also: `check-blas.R:5-6` has a stray line break ("Newton fail.
  Exits" / "with status 2 ...").

### Design questions (non-blocking)

* D1. (DESIGN §2, diagnostics) Unchanged from the earlier review's D1 (follow-up
  `issue-draft-blas-check-wider.md` exists): the check runs only on a
  twice-failed random-effect start. Nothing new from ef58f0c.

## Earlier review's fixes: still hold at ef58f0c

* S1 wording: action comment, script header, R comment, PR text, notes and
  NEWS all say "the kernels Ubuntu 22.04's OpenBLAS 0.3.20 selects (on this
  CPU) give wrong results".
* N2: script exits 2 on a fault; the step sets Haswell only for status 2,
  fails on any other status, and the Haswell re-check failing fails the step
  (composite bash `-e`). ef58f0c makes NaN/NA results reach status 2 too.
* N4: BLAS name omitted when empty (but see S1 above for its test).
* N5: instructions caveat softened in the PR text and notes.
* N6: comment on the strict `expect_identical(.opal_blas_faulty(), character())`.

## Checked and clean

* Callers: `.opal_blas_faulty()` is called only from
  `.opal_runtime_start_check()` (`R/opal-object.R:541`), only when both
  attempts failed in the inner stage; `.opal_blas_results()` only from
  `.opal_blas_faulty()`. No exported API, NAMESPACE, Rd, pkgdown, saved-fit
  contract or `opal_globals()` change. `check = FALSE` rebuilds and refits
  never reach it.
* No other workflow or script sets `OPENBLAS_CORETYPE`; the composite action
  is the single place.
* Test integrity: only `local_mocked_bindings()`; no options, env vars, RNG
  or files touched; no expectation loosened, no new skips.
* Local check here passes: `check-blas.R` exits 0 on OpenBLAS 0.3.34.
* Not checked: PR 283's CI logs ("BLAS check passed" per job, earlier N1),
  because `gh api` is refused for upstream in this session.
