Diagnose a faulty BLAS library beyond the random-effect start check

Follow-up to #274 (PR for #274).

On some CPUs the BLAS kernels R uses give wrong results. On the Intel Xeon
6973P-C of some GitHub-hosted runners, Ubuntu 22.04's OpenBLAS 0.3.20 selects
kernels (Cooperlake) that fail a Cholesky factorisation of a 40 x 40
positive definite matrix and give wrong threaded matrix products.
`OPENBLAS_CORETYPE=Haswell` avoids it. #274's PR handles this in two places:

* CI: `setup-opal-env` checks BLAS (`.github/scripts/check-blas.R`) and sets
  `OPENBLAS_CORETYPE=Haswell` on a faulty runner;
* opal: when the random-effect start check fails twice in the inner
  optimisation, `.opal_blas_faulty()` runs the same checks and, if BLAS is
  faulty, the error says so and names the remedy.

A faulty BLAS also breaks work that does not reach that start check, and
there opal gives no diagnosis:

* fixed-effect fits: `sdreport()`'s Hessian inversion, the Hessian checks in
  `opal_fit()`/`opal_check()` (eigenvalues, Cholesky), which would report a
  well-determined fit as not positive definite;
* random-effect fits that pass the start check but fail later (inner
  optimisations during the outer fit, `opal_attach_fit()`).

Proposed:

* Call `.opal_blas_faulty()` (well under a second) on the failure paths
  where a wrong factorisation is a plausible cause: a non-positive-definite
  or non-invertible Hessian in `opal_fit()`'s checks and in `sdreport`,
  and a non-finite objective after the start check. Name the fault and the
  remedy in the message, as the start check now does.
* Optionally, report the result in `opal_check()` (one line, e.g. a
  `blas` entry in its checks), so a user can confirm a machine is healthy.
* Keep `.github/scripts/check-blas.R` and `.opal_blas_faulty()` in step
  (the script cannot use opal: it runs before renv restores).

Tests: mock `.opal_blas_faulty()` on each new failure path, as #274's test
does.

Low priority: on CI the setup action already avoids the fault.
