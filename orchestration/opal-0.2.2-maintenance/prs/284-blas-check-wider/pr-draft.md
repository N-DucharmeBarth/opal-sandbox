Diagnose a faulty BLAS library on the Hessian and non-finite objective failure paths (#284)

## What this changes

Closes #284. Follow-up to #274.

On some CPUs the BLAS kernels give wrong results (on a Xeon 6973P-C, the
kernels Ubuntu 22.04's OpenBLAS 0.3.20 selects). #274 diagnosed it when the
random-effect start check failed. Other work that uses BLAS failed without a
diagnosis. `.opal_blas_faulty()` (well under a second) now runs on these
failure paths, and only after the failure:

* `opal_check()` when the positive-definite Hessian test that decides the
  check fails (not when a held parameter's block leaves the full Hessian out
  of a passing check, #288), or the estimability check cannot factorise the
  Hessian. The fit metrics gain `blas`: the faults found, `character()` when
  the probe found none, `NA` when the probe itself failed, and absent when no
  probe ran. The failure warning names the fault (or says the check failed).
* The Hessian inversions in `get_cor_pairs()` and in the MVN projection
  (`project_dynamics()`), whose "Hessian is singular" errors keep their
  `check_estimability()` advice and add the BLAS advice.
* The non-finite objective of a random-effect fit at attach
  (`opal_fit(data, obj, opt)`, `opal_attach_fit()`), where the start check had
  passed.
* The Newton polish's "Hessian not positive definite" stop, on the progress
  line (`verbose >= 1`).

One helper, `.opal_blas_advice()`, writes the sentence for all of them and
the start check (its message is unchanged): the faults, the BLAS library, what
fails, and `OPENBLAS_CORETYPE` (e.g. Haswell) or another BLAS library. Where a
message had other advice it is kept. The checks run only after a failure and take
about 0.3 s each; each failure path runs them once (a call whose polish and
check both fail runs them twice). A healthy machine gets no new text.
opal does not call `sdreport()`; the inversions above are its equivalents.

`.github/scripts/check-blas.R` and `.opal_blas_faulty()` make the same checks
(the script cannot use opal: it runs before renv restores). The script now
defines `blas_faults()` when sourced, and a test compares both: the matrices
each passes to its checks, errors at half and twice each tolerance, NaN, a
missing Cholesky factor, and the results functions (also with a failing
`chol()`). That test needs the source tree (`.github` is not in the built
package), so it is skipped under `R CMD check`.

**NEWS** (for the 0.2.2 section):

```
* A faulty BLAS library is now diagnosed beyond the random-effect start
  check (#284). When `opal_check()`'s Hessian test fails, a Hessian cannot be
  inverted (`get_cor_pairs()`, the MVN projection), or a random-effect fit's
  objective is not finite at attach, opal runs its BLAS check (under a second,
  only after the failure) and, if the library gives wrong results, names the
  faults and the remedy (`OPENBLAS_CORETYPE`, e.g. Haswell, or another BLAS).
  `opal_check()` records the result in the fit metric `blas`.
```

## Verification

`tests/testthat/test-blas-check.R` mocks `.opal_blas_faulty()` on each path
(also healthy, a check that errors, and the memo); each test fails with its
path's change reverted. Full suite and `R CMD check`: see notes.md.
