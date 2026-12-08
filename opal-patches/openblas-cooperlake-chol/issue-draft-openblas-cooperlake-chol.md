# CI: `chol()` rejects positive-definite Hessians on some runners (OpenBLAS 0.3.20 "Cooperlake" kernels)

## Summary

On some GitHub-hosted `ubuntu-22.04` runners, `opal_check()` reports a
positive-definite Hessian as not positive definite, and
`.opal_newton_polish()` stops with `not_pd`. The Hessian itself is the same
on every runner. The fault is in `chol()` (LAPACK `dpotrf`) as provided by
Ubuntu 22.04's system OpenBLAS 0.3.20 when it runs its "Cooperlake" kernels.
It depends on which CPU a job lands on, so it looks like a random failure.

## Where it showed up

PR #196 (`opal_fit(verbose = )`), first attempt: the `ubuntu-22.04 (release)`
R-CMD-check job failed with 8 failures, all in
`tests/testthat/test-newton-polish.R`
([job](https://github.com/N-DucharmeBarth-NOAA/opal/actions/runs/47459333156/job/145480691960)):

* `:67` Newton polish of the quickstart fit: `stopped` is `"not_pd"`, max
  gradient after 0.010526;
* `:85-:90` `opal_fit(newton_steps = 5L)`: no Newton steps taken, check
  fails;
* `:129` the bundled Opakapaka fit fails `opal_check()`.

`:67` and `:129` do not go through any code the PR changed. The same head
passed the `renv` and `oldrel` jobs. The failed job passed on re-run. PRs
#197 and #198 passed the same job on the same base.

## Diagnosis

Temporary workflow on a throwaway branch of the fork: 10 identical
`ubuntu-22.04` jobs, set up like the release job
(`.github/actions/setup-opal-env` with `r-version: release`, R 4.6.2,
RTMB 2.0, TMB 1.9.25). Three runs (fork runs 47461496232, 47462420581 and
47463611826 with three attempts). R's BLAS and LAPACK there are the system
OpenBLAS (`libopenblas0-pthread 0.3.20+ds-1`).

**1. The model is the same on every CPU.** At the bundled fit's point
(`inst/extdata/opaka_quickstart_fit.rds`), on every runner:

* objective 1832.4121283811;
* max |gradient| 1.22e-11;
* Hessian (`obj$he()`) eigenvalues all positive: smallest 3.19865,
  largest 36663.5.

**2. Where two `nlminb()` passes stop depends on the CPU** (the `:67`
sequence: two passes from `obj$par`, then `.opal_newton_polish()`):

| CPU | Jobs | Max gradient after 2 passes | Polish | Test file |
| --- | --- | --- | --- | --- |
| AMD EPYC 7763 | 3 | 0.0017 | target, 2.6e-12 | passes |
| AMD EPYC 9V74 | 11 | 0.0017 | target, 2.6e-12 | passes |
| AMD EPYC 9V45 | 2 | 0.005093 | target, 7.3e-12 | passes |
| Intel Xeon Platinum 8573C | 2 | 0.005093 | target, 7.3e-12 | passes |
| Intel Xeon Platinum 8370C | 1 | 0.01053 | target, 4.4e-12 | passes |
| **Intel Xeon 6973P-C** | 1 | 0.01053 | **`not_pd`, 0 steps** | **8 failures** (alone and in the full suite) |

(Runs 1 and 2; jobs counted by CPU.) The 8370C stops at the same point as
the failing CI job and passes. So the stopping point alone is not the
problem.

**3. On the Xeon 6973P-C, `chol()` fails on a positive-definite matrix.**
That job's Hessian at the bundled fit's point has the same eigenvalues as
everywhere else (smallest 3.19865, none negative). But `chol()` of it
fails, so `opal_check()` reports `positive_hessian = FALSE` (max gradient
1.22e-11, biology checks pass). With `OPENBLAS_VERBOSE=2`, OpenBLAS 0.3.20
reports `Core: Cooperlake` on that CPU (a Granite Rapids part, newer than
0.3.20). On the AMD runners it reports `Zen` or `Barcelona`.

**4. The Cooperlake kernels reproduce it on other CPUs** (run 3). Each job
saved that Hessian (127 x 127) and ran `chol()` and `eigen()` on it in a
fresh R process per `OPENBLAS_CORETYPE` setting:

| CPU | Default kernel | `Haswell` | `SkylakeX` | `Cooperlake` requested |
| --- | --- | --- | --- | --- |
| AMD EPYC 9V74 | `Zen`: chol OK | OK | OK | 0.3.20 prints "Core not found: Cooperlake", then `Core: Cooperlake`: **chol fails** |
| AMD EPYC 9V45 | `Barcelona`: chol OK | OK | OK | same: `Core: Cooperlake`, **chol fails** |
| Intel Xeon Platinum 8573C | chol OK | OK | OK | "Core not found", falls back to `SkylakeX`: chol OK |
| Intel Xeon Platinum 8370C | chol OK | OK | OK | falls back to another kernel: chol OK |

In every case `eigen()` gives the same eigenvalues (all positive, smallest
3.19865), and `chol(h, pivot = TRUE)` reports full rank (127). **Whenever
OpenBLAS 0.3.20 ran its Cooperlake kernels, `chol()` failed. With any
other kernel it succeeded.**

**5. Newer OpenBLAS is fine.** Locally, with conda-forge OpenBLAS 0.3.34 on
an Intel Xeon with AVX-512 and AMX (`Core: Cooperlake` by default), `chol()`
of the same matrix succeeds with the default, `Cooperlake`, `SkylakeX` and
`Haswell` kernels.

I have not looked for, or read, a matching OpenBLAS upstream report. It is
not established whether the fault is in `dpotrf` itself or in a BLAS
kernel it calls.

## Reproduction

The Hessian is the same everywhere, so anyone can compute it on `dev`:

```r
library(opal)
fit <- opal_read(system.file("extdata", "opaka_quickstart_fit.rds", package = "opal"))
h <- opal_rtmb(fit, fresh = TRUE)$he(fit$fit$opt$par)
saveRDS(h, "hessian-bundled.rds")
min(eigen(h, symmetric = TRUE, only.values = TRUE)$values)  # 3.19865
```

Then, in a fresh R process for each setting:

```r
h <- readRDS("hessian-bundled.rds")
inherits(try(chol(h), silent = TRUE), "try-error")  # TRUE means chol() failed
```

This was run on `ubuntu-22.04` runners with R's BLAS/LAPACK from
`libopenblas0-pthread 0.3.20`. With `OPENBLAS_VERBOSE=2`, `chol()` fails
whenever the process reports `Core: Cooperlake`: by default on a Xeon
6973P-C, and with `OPENBLAS_CORETYPE=Cooperlake` on AMD EPYC 9V74/9V45. It
succeeds with every other kernel. Whether a job lands on a 6973P-C is luck:
1 of the 50 diagnostic jobs did (1 of 20 in runs 1-2, none of 30 in run
3's three attempts), besides the failing #196 job.

## Options

(a) **CI: pin the OpenBLAS kernel, or use another BLAS.** For example, add
`echo "OPENBLAS_CORETYPE=Haswell" >> "$GITHUB_ENV"` to
`.github/actions/setup-opal-env`, so every workflow that uses it gets it.
`Haswell` gave a correct `chol()` on every CPU above, and all of them
support it (AVX2). `SkylakeX` needs AVX-512, which the EPYC 7763 lacks.
Alternatives: install a newer OpenBLAS than jammy's 0.3.20, or switch R to
the reference BLAS on CI. Not yet tested on a Xeon 6973P-C itself, because
no job landed on one after the override was added. Costs a little BLAS
speed in CI (Haswell kernels are AVX2), which matters little here; the
timing A/B compares BASE and HEAD on the same runner.

(b) **Package: do not rely on `chol()` alone.** `opal_check()` decides
`positive_hessian` with `chol()`, and `.opal_newton_polish()` stops on a
failed `chol()`. When `chol()` fails, they could confirm with `eigen()`
(e.g. positive definite if the smallest eigenvalue exceeds a small
relative tolerance times the largest), or use `eigen()` throughout. This
protects users on Ubuntu 22.04 (or any system with OpenBLAS 0.3.20) with
new Intel CPUs, who would otherwise see false `opal_check()` failures and
skipped Newton steps. But it changes how the check decides, and `eigen()`
costs more on large models.

(c) **Leave it** and re-run jobs that fail this way.

**Decision:** (b), for both `opal_check()` and `.opal_newton_polish()`:
when `chol()` fails, confirm with `eigen()` before reporting the Hessian as
not positive definite, and in the polish take the Newton step from the
eigendecomposition in that case. Results on healthy systems do not change,
and users on affected systems no longer see false failures or skipped
Newton steps. To be done in its own PR with tests (a Hessian for which
`chol()` is made to fail, and genuinely indefinite and singular Hessians,
which must still be rejected). (a) remains optional for CI.

---
_Generated by [Claude Code](https://claude.ai/code)_
