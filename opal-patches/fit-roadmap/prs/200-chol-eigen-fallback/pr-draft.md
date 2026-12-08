## What this changes

Issue: #200

On some CI runners, Ubuntu 22.04's OpenBLAS 0.3.20 runs its "Cooperlake"
kernels (e.g. on an Intel Xeon 6973P-C), and `chol()` then fails on
positive-definite matrices. That made `opal_check()` report the bundled
Opakapaka fit's Hessian (smallest eigenvalue 3.2) as not positive definite
and stopped `.opal_newton_polish()` with `"not_pd"` (8 failures in
`test-newton-polish.R` in #196's release job). See #200 for the
diagnosis.

When `chol()` fails, both now confirm with `eigen()` before rejecting the
Hessian:

* `.opal_hessian_pd()` (one internal helper for both): `chol()` first
  (through `.opal_chol()`, a one-line wrapper so tests can make it fail);
  if it succeeds, the result is used exactly as before. If it fails,
  `eigen()` of the symmetric part `(H + t(H)) / 2` (the `optimHess()` path
  for random effects need not be symmetric, and `chol()` reads only the
  upper triangle) decides: positive definite if the smallest eigenvalue
  exceeds `n * .Machine$double.eps * max|eigenvalue|`. Non-finite and empty
  matrices are not positive definite, as before.
* `opal_check()`: `positive_hessian` comes from the helper.
* `.opal_newton_polish()`: when the helper confirms positive definiteness
  through `eigen()`, the step is `-V diag(1/lambda) V' g`
  (`.opal_hessian_solve()`); otherwise it stops with `"not_pd"` as before.

**Threshold.** A symmetric eigensolver is backward stable: the computed
eigenvalues are exact for a matrix within about `n * eps * ||H||_2` of `H`,
so an eigenvalue below `n * eps * max|lambda|` cannot be told apart from
zero (the same relative tolerance LAPACK-style rank decisions use). It is
relative, so it does not depend on the scale of the objective. For the
Opakapaka Hessian it is about 1e-9, against a smallest eigenvalue of 3.2.
The fallback is slightly stricter than a working `chol()`, which accepts
positive matrices below the threshold (e.g. `diag(c(1, 1, 1e-18))`); such
a Hessian is not usefully positive definite for a check or a Newton step.

* `R/opal-lifecycle.R`: the helpers, `opal_check()` and its roxygen,
  `.opal_newton_polish()`.
* `tests/testthat/test-hessian-pd.R`: `chol()` path unchanged (factor
  returned, `eigen()` not used); with `chol()` mocked to fail: PD,
  slightly asymmetric PD and badly conditioned PD (cond 1e12) accepted;
  indefinite, singular (rank 2 of 3), non-finite and empty rejected on both
  paths; the eigen solve matches the chol solve; the polish takes the same
  step on a quadratic and still stops on an indefinite one; `opal_check()`
  on the small fixture and on the bundled Opakapaka fit still reports a
  positive-definite Hessian and passes, and the quickstart polish reaches
  its target.
* `man/opal_check.Rd`, NEWS.

## Numerical impact

None where `chol()` works (every runner and machine except the affected
OpenBLAS/CPU combination): `eigen()` is not called. Verified locally: the
Opakapaka quickstart `opal_fit()` with and without `newton_steps = 5L`
gives the same `opt`, evaluation counts, Newton record and check results
as `dev`. The smoke timing A/B is expected to be unchanged. On affected
systems, positive-definite Hessians now pass and Newton steps are taken.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (internal only; no API change)
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KaQqDeR9EsZZgFC6D
