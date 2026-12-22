# #274 Newton dropout in the random-effect start check: worker notes

Fork branch `274-start-check-newton`, one commit on `upstream/dev` 3efc6f8.
Files: `.github/actions/setup-opal-env/action.yml`,
`.github/scripts/check-blas.R` (new), `R/opal-object.R`,
`tests/testthat/test-random-effect-validation.R`. Not touched:
`R/opal-config*.R`, CONFIG-SPEC, `NEWS.md` (entry in `pr-draft.md`).

## Cause (reproduced)

The dropout happens only on hosted runners with an **Intel Xeon 6973P-C**
(Granite Rapids). There, the kernels that Ubuntu 22.04's OpenBLAS 0.3.20
(installed on the runner and used by R from `r-lib/actions/setup-r`)
selects (`OPENBLAS_VERBOSE=2`: "Core: Cooperlake") give wrong results. This
is not a claim about the Cooperlake kernels in general: the core OpenBLAS
selects on the healthy Xeon 8573C was not logged (review S1).

The faults:

* R's own `chol()` fails on a 40 x 40 positive definite matrix, both
  threaded and with one thread;
* a threaded 120 x 120 `%*%` is off by up to 64 (one thread: correct).

TMB's inner Newton factorises `H + tI` with CHOLMOD's supernodal Cholesky,
which calls these BLAS kernels. It therefore finds the Hessian "not positive
definite" even at the optimum, keeps its step damped (`ustep` 0.02-0.04
throughout), and after 43 iterations gives up with "Newton drop out: Too many
failed attempts" (six stall tests at a "non-PD" Hessian). On the other CPUs
it converges in 9 iterations, as #267 found. The first iteration already
differs (value 67413.32 against 67413.49 at the same `ustep`), so it is not
a last-bits effect.

With `OPENBLAS_CORETYPE=Haswell`, `SkylakeX` or `Prescott` on the same
runner, all BLAS checks pass and the start evaluation succeeds (fn
67414.987879006207 / ...236 / ...221, as on other CPUs).

### Runner CPUs (`ubuntu-22.04`, fork, throwaway branch `tmp-274-newton-probe`)

| Run | Jobs | CPUs | Result |
| --- | --- | --- | --- |
| 49178470571 (probe 1: Newton trace + `opal_build()`, 3 reps per job) | 16 | EPYC 7763 3, 9V45 2, 9V74 7, Xeon 8573C 2, Xeon 8370C 1, **Xeon 6973P-C 1** | 6973P-C: 3/3 fail (43 iterations, "Too many failed attempts", `opal_build()` gives the issue's message). Others: 45/45 ok, 9 iterations |
| 49179481126 / 49179572257 (probe 2, target-only) | 24 + 48 | EPYC 7763 23, 9V45 12, 9V74 16, Xeon 8573C 16, Xeon 8370C 5 | no 6973P-C |
| 49179756061 (probe 2 on 6973P-C) | 150 | 7 on 6973P-C | default: 7/7 fail ("Too many failed attempts"); `tol10 = -Inf`: 7/7 fail ("Newton failed to find minimum", ~56 s, maxit 1000); `super = FALSE`: not supported by TMB's Newton (error in `updateCholesky`) |
| 49180307710 (probe 3 on 6973P-C) | 150 | 6 on 6973P-C | BLAS check and start evaluation per setting; see below |
| 49181019099 (probe 4 on 6973P-C, with this PR's commit) | 150 | 7 on 6973P-C | setup step flags the runner and sets Haswell; `opal_build()` ok, article `random` chunk 2168.93 / 1863.91, sigma_R 0.3038; with the variable unset, `opal_build()` fails with the new BLAS message |

Probe 3, the same on all 6 runners:

| Setting | OpenBLAS core | chol n=40 | gemm n=120 | start evaluation |
| --- | --- | --- | --- | --- |
| default | Cooperlake | fails | off by 63.7 | dropout |
| 1 thread | Cooperlake | fails | ok | "leading principal minor of order 19 is not positive" |
| `OPENBLAS_CORETYPE=Haswell` | Haswell | ok | ok | 67414.987879006207 |
| `OPENBLAS_CORETYPE=SkylakeX` | SkylakeX | ok | ok | 67414.987879006236 |
| `OPENBLAS_CORETYPE=Prescott` | Prescott | ok | ok | 67414.987879006221 |

The Xeon 8573C (Emerald Rapids, also AVX-512 and AMX) is fine, so this is
specific to the 6973P-C with this OpenBLAS. Its share of runners varied:
1 of 88 jobs in the first three runs, then 7, 6 and 7 of 150.

Scripts: `probes/` here (`probe1.R`-`probe4.R`, the workflow). The local
emulations (`path.R`: inner start and line-search settings, 96 runs;
`emulate.R`, `grid.R`: perturbed fixed starts) never gave this dropout; the
perturbed starts fail differently (non-finite inner gradient at once).

## Why not the retry the issue proposed

On the affected CPU no inner setting helps, because the factorisation itself
is wrong: with the stall test off (`tol10 = -Inf`) Newton runs to `maxit` and
fails the final positive-definiteness test (7/7), and TMB's Newton does not
support the simplicial Cholesky (`super = FALSE`). The retry would only
add about a minute to every failing build. 0.2.1's retry is unchanged.

## Change

1. **CI** (`setup-opal-env`, after `setup-r`): `.github/scripts/check-blas.R`
   (base R, ~0.2 s) compares a matrix product, a cross product and a
   Cholesky factorisation (n = 40 and 120, deterministic matrices) with
   calculations that do not use BLAS. On a healthy runner it prints one line
   ("BLAS check passed (BLAS ..., LAPACK ...)") and sets nothing. On a failure
   (exit status 2; any other error fails the step) the step prints a
   `::warning::` with the CPU, re-checks with
   `OPENBLAS_CORETYPE=Haswell` (the step fails if that check fails too) and
   writes `OPENBLAS_CORETYPE=Haswell` to `GITHUB_ENV`, so every later step of
   the job uses those kernels.
2. **opal** (`R/opal-object.R`): when the random-effect start check fails
   twice in the inner optimisation (the case that advised other starting
   values), `.opal_blas_faulty()` runs the same checks. If any fails, the
   error says that the machine's BLAS gives wrong results, lists the failed
   operations and the BLAS library, and names `OPENBLAS_CORETYPE` (or another
   BLAS) instead of advising other starting values. Costs nothing on success.
3. Test: `.opal_blas_faulty()` is empty here; a dropout with a mocked faulty
   BLAS gives the new message and no starting-value advice. It fails on
   `upstream/dev` (no `.opal_blas_faulty()`).

### benchmark.yaml

`timing-ab`, `memory` and `instructions` each run `setup-opal-env` once per
job, from the job's checkout (for a PR, the merge commit). `GITHUB_ENV`
applies to every later step of the job, so in `timing-ab` the BASE and HEAD
children get the same `OPENBLAS_CORETYPE` (both set or both unset): the
comparison stays like for like. On a 6973P-C runner, `instructions` might
count other kernels than the baseline's, though under valgrind OpenBLAS
probably selects Haswell-class kernels on any AVX-512 runner already
(cachegrind's synthetic CPUID has no AVX-512; review N5, not checked);
without this change such a job's random-effect work would fail anyway. The benchmark
environment's `OPENBLAS_NUM_THREADS=1` does not avoid the fault (the
one-thread Cholesky also fails).

## Verification

* `test-random-effect-validation.R`: 19 tests, 0 failures.
* Full suite (`test_dir`, `NOT_CRAN=true`, installed package):
  0 failures, 0 errors, 3 skips, 9171 passes.
* `R CMD build --no-build-vignettes --no-manual`, `R CMD check --no-manual --ignore-vignettes` (`_R_CHECK_FORCE_SUGGESTS_=false`): tests OK, 2 NOTEs, both already on `dev` (hidden `.renvignore`; `head`/`tail` without `utils::`).
* `phased-estimation.qmd` rendered with Quarto (copy of `vignettes/`, 1 min 44 s): `random` chunk 2168.93 / 1863.91, sigma_R 0.304, no retry message.
* On the affected CPU (probe 4): see the table.

## Open questions

* Other users on Ubuntu 22.04 with a Granite Rapids CPU hit the same fault
  in any random-effect fit; the new message tells them. Upstream OpenBLAS
  fixes (Granite Rapids support came after 0.3.20) are outside opal.
* The fault would also affect fixed-effect work that uses BLAS (e.g. `sdreport`
  Hessian inversion) on such a machine; opal only diagnoses it at the
  random-effect start check. A wider check (e.g. in `opal_check()`) is
  possible but not done.

## Clean-up (user, `N-DucharmeBarth` account)

```bash
gh api -X DELETE repos/N-DucharmeBarth/opal/git/refs/heads/tmp-274-newton-probe
```

## Review round (review.md on claude/opal-0.2.2-maintenance-274-review, 2d1de3d)

Commit 6bef8fc on 3b2c370:

* S1: wording in the code comments, PR text, notes and NEWS: "the kernels
  OpenBLAS 0.3.20 selects (Cooperlake) on this CPU give wrong results".
* N2: `check-blas.R` exits with status 2 on a fault; the step sets
  `OPENBLAS_CORETYPE` only for status 2 and fails on any other status
  (checked with stub scripts exiting 0, 1 and 2).
* N4: the BLAS library is left out of the message when
  `extSoftVersion()[["BLAS"]]` is empty.
* N5: the instructions caveat is softened (PR text, notes).
* N6: a comment on the strict `.opal_blas_faulty()` expectation.
* N1 (confirm "BLAS check passed" in the PR's CI logs) and N3 (keep the
  script and `.opal_blas_faulty()` in step): no change. D1: follow-up issue
  draft `../../issue-draft-blas-check-wider.md`.

Verification on 6bef8fc: `test-random-effect-validation.R` 19 tests, 0
failures; `check-blas.R` passes here (one line, exit 0).

## Copilot comment 4909395175 on PR 283 (non-finite BLAS results)

Valid. A NaN or NA result made the comparisons inside `if()` error ("missing
value where TRUE/FALSE needed"). In opal, that error would have replaced the
start check's message and remedy. In `check-blas.R`, the script exited with
status 1, so the setup step failed instead of falling back to Haswell.

Commit ef58f0c on 6bef8fc:

* Both `.opal_blas_faulty()` and `check-blas.R` now compare with
  `bad <- function(error, tol) !isTRUE(error <= tol)`, so a non-finite result
  is a fault.
* `.opal_blas_results()` (new, internal) computes the checked BLAS results, so
  a test can mock them.
* New test: with NaN results mocked, `.opal_blas_faulty()` reports all six
  faults without an error. It fails on 6bef8fc, where the helper does not
  exist.
* The script was checked with an injected NaN product: it reports
  "gemm n=40, gemm n=120" and exits 2. With the old comparison it errors with
  "missing value where TRUE/FALSE needed".
* `test-random-effect-validation.R`: 20 tests, 0 failures.

The #279 and #270 branches are restacked on ef58f0c: 279 is ddd7bff (the
test file's appended blocks conflicted; both kept), and 270 is e299be0. The
four affected test files pass on e299be0.

## Review 2 (review-copilot-fix.md on claude/opal-0.2.2-maintenance-274-review2, cdd1a2f)

Commit e7749a2 on ef58f0c. It is on fork branch `tmp-274-review2-fixes`
only; `274-start-check-newton` stays at ef58f0c until the review.

* S1: the message test's BLAS part is optional (`(; .*)?`), so it passes
  when R cannot name the BLAS library (Windows). Checked against both forms
  of the message.
* N1: `pr-draft.md`'s verification paragraph is refreshed and mentions the
  Copilot fix.
* N2: the NaN path through `opal_build()`: with `.opal_blas_results()`
  mocked to NaN and a Newton dropout, the error names the dropout and the
  BLAS remedy.
* N3: `tryCatch()` around `.opal_blas_faulty()` in the error path. Test: a
  mocked error inside the check leaves the start check's error and advice.
* N4: `helper-benchmark.R` records `OPENBLAS_CORETYPE` with the thread
  variables (`source_md5` is metadata only, never compared); the line break
  in `check-blas.R`'s comment is fixed.

Verification on e7749a2: `test-random-effect-validation.R` 21 tests, 0
failures; `test-benchmark-models.R` 16 tests, 0 failures, 1 skip;
`check-blas.R` passes (one line, exit 0).

Review 3 (claude/opal-0.2.2-maintenance-274-review3): clean. Then
`274-start-check-newton` was fast-forwarded to e7749a2, and 279 (dae48ae +
119e33d) and 270 (e2cec9e + 98d1fe3) were restacked on it. On 98d1fe3:
`test-random-effect-validation.R` 24, `test-makeadfun-args-reserved.R` 10,
`test-runtime-cache.R` 7, `test-opal-object.R` 21 and
`test-benchmark-models.R` 16 (1 skip) tests, 0 failures.
