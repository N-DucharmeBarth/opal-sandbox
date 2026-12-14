Detect a faulty BLAS library on CI runners and in the random-effect start check (#274)

## What this changes

Closes #274.

**Cause.** The intermittent failure of the `phased-estimation` article's
`random` chunk on CI ("Newton drop out: Too many failed attempts") happens
on hosted `ubuntu-22.04` runners with an Intel Xeon 6973P-C CPU, and there
it happens every time. On that CPU, the kernels Ubuntu 22.04's OpenBLAS
0.3.20 selects (Cooperlake) give wrong results. R's own `chol()` fails on a
40 x 40 positive definite matrix, and threaded matrix products are wrong.
TMB's inner Newton factorises with CHOLMOD's supernodal Cholesky, which uses
these kernels. It finds the Hessian "not positive definite" even at the
optimum, keeps its steps damped and gives up after 43 iterations; other
CPUs converge in 9. With `OPENBLAS_CORETYPE=Haswell` (or `SkylakeX`,
`Prescott`) on the same runner, BLAS is correct and the start evaluation
succeeds. The other runner CPUs seen (AMD EPYC 7763, 9V45, 9V74; Intel Xeon
8573C, 8370C) are not affected. Evidence: 538 hosted jobs on a
throwaway fork branch, 21 of them on a 6973P-C.

**Change.**

* CI: `setup-opal-env` runs `.github/scripts/check-blas.R` (base R, under a
  second) after setting up R. It compares a matrix product, a cross product
  and a Cholesky factorisation (n = 40 and 120) with calculations that do
  not use BLAS. On a healthy runner it prints one line and changes nothing.
  On a faulty one (the script exits with status 2) it warns (naming the
  CPU), re-checks with `OPENBLAS_CORETYPE=Haswell`, and sets that variable
  for the rest of the job; any other error of the script fails the step.
* opal: when the random-effect start check fails twice in the inner
  optimisation, it now runs the same checks (`.opal_blas_faulty()`, internal,
  only on that failure path). If BLAS is faulty, the error says so, lists the
  failed operations and the BLAS library, and names `OPENBLAS_CORETYPE` or
  another BLAS library as the remedy, instead of advising other starting
  values.

**Why not the retry the issue proposed.** The issue suggested retrying the
start check with more robust inner settings. On the affected CPU no inner
setting can help, because the factorisation itself is wrong. With the
stall dropout switched off (`tol10 = -Inf`), Newton runs to `maxit` (about
a minute) and then fails its final positive-definiteness test, on 7 of 7
runners. TMB's Newton does not support the simplicial factorisation
(`super = FALSE`) that would avoid these BLAS kernels. Such a retry would
only make every failing build a minute slower. 0.2.1's retry is unchanged.

**benchmark.yaml.** Each benchmark job runs `setup-opal-env` once, from its
own checkout. Variables written to `GITHUB_ENV` apply to all later steps of
that job, so `timing-ab`'s BASE and HEAD children always get the same
setting (both unset on a healthy runner, both Haswell on a faulty one), and
the comparison stays like for like. On a 6973P-C runner, `instructions`
might count other BLAS kernels than the baseline's, though under valgrind
OpenBLAS probably selects Haswell-class kernels on any AVX-512 runner
already (cachegrind's synthetic CPUID has no AVX-512; not checked); before
this change, random-effect work in such a job failed anyway. `OPENBLAS_NUM_THREADS=1`
does not avoid the fault (the one-thread Cholesky also fails).

**NEWS** (for the 0.2.2 section):

```
* On some CPUs, notably the Intel Xeon 6973P-C of some GitHub-hosted
  runners, the kernels Ubuntu 22.04's OpenBLAS 0.3.20 selects give wrong
  results, which made
  the random-effect start check fail with a Newton dropout (#274). When the
  start check fails in the inner optimisation, opal now checks the BLAS
  library and, if it is faulty, says so and names the remedy (e.g.
  `OPENBLAS_CORETYPE=Haswell`). opal's CI setup sets that variable on such
  runners.
```

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

Numerically inert. Healthy runners and machines are unchanged. The new check
runs only after the start check has failed twice. On an affected runner CI
now uses correct BLAS kernels, where before random-effect fits failed.

## Checklist

- [x] `devtools::check()` passes locally (R CMD check, tests OK; see below)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output change)
- [x] Backward compatibility considered, and any breaking change documented (only the error text of a twice-failed start check changes)
- [x] Roxygen documentation regenerated if signatures changed (no signature changes)

Verification: on 3b2c370, the full suite (0 failures, 0 errors, 3 skips,
9171 passes), R CMD check (tests OK, the 2 NOTEs already on `dev`) and the
`phased-estimation.qmd` render (`random` chunk 2168.93 / 1863.91, sigma_R
0.304). The later commits change only the BLAS check, its message, their tests
and the benchmark records (`helper-benchmark.R` also records
`OPENBLAS_CORETYPE`), and were checked with `test-random-effect-validation.R` (21 tests, 0
failures at e7749a2), `test-benchmark-models.R` and `check-blas.R` (one
line, exit 0; exit 2 with an injected NaN). Review fixes (6bef8fc): wording,
exit status 2 for a fault, no empty library name in the message. Copilot's
comment (ef58f0c, e7749a2): a NaN or NA result no longer makes the check
itself error (which would have replaced the start check's message, or
skipped CI's Haswell fallback); it counts as a fault, and an error inside
the opal check never replaces the start check's error. On a 6973P-C runner
with 3b2c370, the setup step flagged the runner and set Haswell, and the
article's `random` chunk gave 2168.93 / 1863.91 and sigma_R 0.304; with the
variable unset, `opal_build()` failed with the new message.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JHudn1DakJg5uocLi
