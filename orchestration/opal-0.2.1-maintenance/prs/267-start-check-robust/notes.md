# #267 random-effect start check: worker notes

Branch `267-start-check-robust` on the fork: f37b20b, 9b4600d (review round), 2403bf3 (Copilot comment), on `upstream/dev`
8dd3186 (#260 merged). Files: `R/opal-object.R`,
`tests/testthat/test-random-effect-validation.R`.

## Phase 1: investigation

### Not reproduced

Every start evaluation below ran `fn` and `gr` at the start on a new
`RTMB::MakeADFun()` object, then `opal_build()` (`probe.R`). The cases were
the `random` chunk of `vignettes/phased-estimation.qmd` ("vignette":
`rdev_y` random, deviations at 0, `log_sigma_r` free) and the #232
reproduction's build ("repro232": `init_rdev_a` and `rdev_y` random,
`log_sigma_r` free, quickstart start).

| Where | Settings | Evaluations | Non-finite fn / gr / build |
|---|---|---|---|
| this container (Intel Xeon, conda-forge R 4.6.2, OpenBLAS 0.3.34) | 1 and 4 OMP/OpenBLAS threads | 44 | 0 |
| this container (`variants.sh`) | threads 1/4; libm without FMA/AVX2 (`GLIBC_TUNABLES`); OpenBLAS Prescott, SandyBridge, Haswell kernels | 32 | 0 |
| this container | `MALLOC_PERTURB_` 1, 85, 165, 204, 255 (uninitialised memory) | 10 | 0 |
| 12 hosted `ubuntu-22.04` jobs on the fork (`hosted-probe.yaml`; setup-opal-env, R `renv` and `release`) | default threads and 1 thread; AMD EPYC 7763, 9V45, 9V74 | 288 | 0 |

Within one CPU type the values are bit-identical between runs and thread
counts. Across CPU types, and with libm or OpenBLAS kernels switched, only
the last bits differ (vignette fn 67414.987879006207 to ...6250).

The hosted runs also rendered the whole pkgdown site (the `random` chunk
passed) and ran R CMD check (0 failures) once each (`hosted-memory.yaml`).
Throwaway fork branch `tmp-267-start-check-probe` (cce8d24; runs
49001352738 and 49003967728). This session can't delete fork branches; the
user can, as `N-DucharmeBarth`:
`gh api -X DELETE repos/N-DucharmeBarth/opal/git/refs/heads/tmp-267-start-check-probe`

### How close to the edge (`edge.R`, vignette start)

* At the configured random effects (`rdev_y` = 0) the joint Hessian of the
  random effects is indefinite (eigenvalues -43 to 578). TMB's Newton
  therefore damps the first step (`ustep` 0.018; the full Newton step raises
  the joint objective from 67,636 to 517,619). It then converges in 9
  iterations to max|u| 0.95. The Hessian there is positive definite, with
  condition number 178.
* Random relative perturbations of the fixed start of 1e-14 to 1e-2 all
  stay finite. The first non-finite values appear at 5e-2 (1 of 3) and 1e-1
  (1 of 3).

So the start is not at a rounding edge. A change of last bits can't turn
this evaluation into NaN.

### One mechanism that gives exactly the message

The first Laplace evaluation tapes the sparse Hessian of the random effects
(TMB builds it lazily, a promise, inside the first inner optimisation). For
this model that is the memory peak (about 1.75 GB RSS for the whole build).
With `ulimit -v` at 3 GB, the taping fails with `std::bad_alloc` in
`MakeADHessObject2`. TMB's `try()` catches the error, `fn` returns NaN,
`gr`'s inner Newton fails too, and `opal_build()` stops with "Initial
objective or gradient is not finite". With silent = FALSE, the same run
prints the `bad_alloc`.

Memory is not what happened on CI, as far as I can measure. The hosted
pkgdown job used at most 4.2 GB of 16 GB (the article's R process peaked at
2.6 GB), and the hosted R CMD check used at most 2.6 GB. Locally the test
process peaks at 1.7 GB and the article's process at 3.1 GB
(`article-memory.R`). opal's runtime cache (`.opal_obj_cache`) is never
evicted, and R's collector does not see the C++ tape memory. Both make
memory grow in long sessions, but not near 16 GB here.

### Conclusion

I couldn't find the cause on the runner. Numerics, threading, CPU type,
uninitialised memory and memory exhaustion at the measured levels are all
ruled out as explanations for these two models. Whatever failed is hidden,
because TMB catches every inner error and opal printed only the generic
message. The fix therefore (1) makes the check report the inner error, so
the next occurrence can be diagnosed, and (2) retries once, which is
enough if the cause is transient.

## Phase 2: fix

`.opal_obj_make_runtime()` (unfitted branch) calls the new internal
`.opal_runtime_start_check()`:

* Fixed-effect runtimes, including all-mapped random blocks and
  `intern = TRUE` (TMB removes `random` there): exactly the old check and
  message.
* Random effects: one attempt (`.opal_runtime_start_value()`) does this:
  1. Tape the random-effect Hessian (`.opal_runtime_tape_hessian()`, which
     forces `env$spHess`). An error there is caught and kept.
  2. Evaluate `fn` and `gr` at the start. On failure, keep TMB's caught
     error from `geterrmessage()`, after setting a marker first so an older
     error isn't reported.

  A failed attempt is retried once, after `gc()` and #232's
  `.opal_runtime_reset_random()` (inner start back to the configured
  random effects). If the retry also fails, the error names the random
  effects and gives either "Taping the Hessian of the random effects
  (...) failed, twice: <error> / This is usually a lack of memory." or
  "Initial objective or gradient is not finite: the inner optimisation over
  the random effects (...) failed at the starting values, twice (<TMB
  message>). / Start from other values ..., e.g. the estimates of a fit with
  the random effects fixed."

No numerical change: the Hessian tape is the one TMB would build at the
same point, and the evaluation is the same. On success, the only addition
is forcing that promise slightly earlier, so there's no timing change for
fixed-effect or successful random-effect builds. A failing random-effect
build now costs a second attempt before it stops. No contract bump. The
stored-fit branch and stored fits are unchanged, and the article is
unchanged.

Under the 3 GB cap, the vignette build now stops with "Taping the Hessian
of the random effects (rdev_y) failed, twice: Caught exception
'std::bad_alloc' in function 'MakeADHessObject2' / This is usually a lack
of memory." At a 3.5 GB cap it built (the earlier probe ran at 3 GB and
4 GB only, so this is not evidence that the retry helps).

### Tests (`test-random-effect-validation.R`, three new, small fixture, < 0.5 s each)

1. An inner Newton dropout at the start (`makeadfun_args = list(inner.control
   = list(mgcmax = 1e-12))`, deterministic) gives the new message with
   `rdev_y` and TMB's "Newton dropout because inner gradient too steep". A
   fixed-effect object with a NaN objective (mocked `cmb`) keeps the exact
   old message.
2. A mocked failing first attempt, which also moves the inner start, is
   retried once. The retry starts from the configured random effects, and
   the build objective equals a normal build's.
3. A mocked Hessian-taping failure (`bad_alloc` text) gives the taping
   message.

All three fail on `upstream/dev` 8dd3186 (installed from a separate
worktree). With the fix, the file passes (11 tests).

## Verification

* Full suite and `R CMD check`: see "Results" below.
* `vignettes/phased-estimation.qmd` rendered with Quarto (copy of
  `vignettes/`, 1 min 50 s): `random` chunk ok; phases 2168.93 / 1863.91,
  sigma_R 0.304.
* Cherry-pick onto `main` 34e7515: conflicts alone (it needs #260's
  `.opal_runtime_reset_random()`). After `git cherry-pick -m 1 8dd3186`
  (#260's merge) it applies cleanly, and the random-effect test file passes
  there (11 tests, 0 failures). The release branch must take #260 before
  #267.

## Results

On f37b20b, R 4.6.2, installed package:

* Full suite (`test_dir`, `NOT_CRAN=true`): 0 failures, 0 errors, 3 skips,
  8751 passes.
* `R CMD build --no-build-vignettes --no-manual` and `R CMD check
  --no-manual --ignore-vignettes` (`_R_CHECK_FORCE_SUGGESTS_=false`, because
  the quarto R package isn't installed here): tests OK, 2 NOTEs, both already
  present (hidden `.renvignore`; `head`/`tail` without `utils::` in the
  composition helpers).

## Open questions

* The CI cause remains unknown. If it happens again with this change, the
  message will say whether the Hessian taping or the inner Newton failed,
  and how. If the retry rescues it, nothing is visible. Should a
  successful retry emit a `message()` so CI logs show it? I left it silent
  so articles don't print it.
* Not done: opal's runtime cache is never evicted, so long sessions keep
  every built runtime's tapes. That is not the cause here, but it's a
  candidate issue if memory ever is.

## Review round (review.md on claude/opal-0.2.1-maintenance-267-review)

Commit 9b4600d on top of f37b20b. The changes, by review item:

* **S1:** a retry that succeeds emits a `message()` with the first
  attempt's failure ("The start evaluation of the random effects (rdev_y)
  failed once (...) and succeeded when retried.").
* **N1:** the Newton error behind a gradient-only failure can't be
  reached, because TMB's `ff(order = 1)` replaces it with a generic
  `stop()` inside `gr`'s `try()`. The attempt therefore records stage
  "gradient", and the message says "the inner optimisation of the gradient
  evaluation failed". A comment explains why.
* **N2:** when the two attempts fail differently, the error gives both
  ("(first: ...; retry: ...)"). "twice" became "even when retried".
* **N3:** `withCallingHandlers()` muffles only "restarting interrupted
  promise" while the Hessian is taped.
* **N4:** the gc() comment now says cached runtimes stay. My lines are under
  100 characters (the three longer lines in these files are older).
* **N5:** the retry test's first attempt is now real (`mgcmax = 1e-12` set
  and restored around the real attempt). The test expects the message, and
  that the build objective is identical to a clean build's. New test: two
  different failures (mocked taping failure, then a real Newton dropout)
  are both reported.
* **D3:** the memory message ends "free memory (e.g. start a new R
  session), use a machine with more memory, or estimate fewer random
  effects."
* The caught error's trailing period is dropped (it gave "steep.).").

Verification on 9b4600d:

* `test-random-effect-validation.R`: 12 tests, 0 failures, each #267 test
  under 0.5 s.
* Full suite: 0 failures, 0 errors, 3 skips, 8752 passes.
* R CMD check: tests OK, the same 2 pre-existing NOTEs.
* `phased-estimation.qmd` renders: `random` chunk 2168.93 / 1863.91,
  sigma_R 0.304, no retry message in the page.

## Copilot comment on PR #271 (gradient-side errors)

Valid. In TMB 1.9.25, `gr` -> `ff(x, order = 1)` replaces the error with
the generic "inner newton optimization failed during gradient calculation"
only when the inner Newton fails. Any other error after a successful Newton
(the gradient's AD tape, `solveCholesky`, an allocation failure) reaches
`gr`'s `try()` with its own message. 9b4600d dropped that message and gave
the starting-value advice.

Commit 2403bf3: the marker is set again before `gr`. On a gradient failure,
the caught error is kept unless it is TMB's generic one (new helper
`.opal_caught_error()`). The message reads "(the gradient evaluation
failed: <error>)". The starting-value hint is given only when both attempts
were inner-optimisation failures (an objective-side failure, or a gradient
failure with the generic error). New test: a mocked `env$ff` that fails at
`order = 1`, with a specific error (kept, no hint) and then the generic
error (inner wording plus hint). It errors on 9b4600d.

Verification on 2403bf3: RE test file 13/13, full suite 0 failures, 0 errors, 3 skips, 8755 passes.

## User command (open the PR)

```bash
cd /home/user/opal-sandbox && git fetch origin claude/opal-0.2.1-maintenance-start-check && git show origin/claude/opal-0.2.1-maintenance-start-check:orchestration/opal-0.2.1-maintenance/prs/267-start-check-robust/pr-draft.md | tail -n +3 > /tmp/pr-267.md && gh pr create --repo N-DucharmeBarth-NOAA/opal --base dev --head N-DucharmeBarth:267-start-check-robust --no-maintainer-edit --title "Report and retry a failed random-effect start check in opal_build() (#267)" --body-file /tmp/pr-267.md
```
