# 200-chol-eigen-fallback

* Issue: #200 (CI: `chol()` rejects positive-definite Hessians on OpenBLAS
  0.3.20 "Cooperlake" kernels). Diagnosis: the orchestrator's
  `opal-patches/openblas-cooperlake-chol/issue-draft-openblas-cooperlake-chol.md`.
  Option (b), decided by the user.
* Base: `b0941d5` (upstream `dev`, merge of #196). Written first on `f5698b4`
  (`a0ecf50`, never pushed) and rebased.
* Upstream PR: #201 (opened 2026-12-05 at 4958d52; merged as e32a180)
* Head: `4958d52e3d2c4eddf85c87d9d55e3eb899034355` (fork `200-chol-eigen-fallback`)

## Commit

* `4958d52` Confirm a failed chol() with eigen() before rejecting a Hessian:
  * `.opal_chol()`: one-line `chol()` wrapper, so tests can mock it.
  * `.opal_hessian_pd()`: non-finite/empty -> not PD (method "none");
    `chol()` succeeds -> PD (method "chol", `factor`); else `eigen()` of
    `(H + t(H)) / 2`, PD iff min eigenvalue > `n * eps * max|eigenvalue|`
    (method "eigen", `eigen`).
  * `.opal_hessian_solve()`: chol path is the same `backsolve(forwardsolve())`
    as before; eigen path `V (V'b / lambda)`.
  * `opal_check()`: `positive_hessian <- .opal_hessian_pd(hessian)$positive`;
    roxygen states the rule.
  * `.opal_newton_polish()`: uses both helpers; `"not_pd"` when not PD.
  * NEWS, `man/opal_check.Rd`, `tests/testthat/test-hessian-pd.R`.

## Threshold

`n * .Machine$double.eps * max|lambda|`: the symmetric eigensolver is backward
stable (eigenvalue errors of order `n * eps * ||H||_2`), so smaller eigenvalues
cannot be told from zero; LAPACK/numpy-style relative rank tolerance;
scale-free. Opakapaka Hessian: ~1e-9 (127 * 2.2e-16 * 3.67e4) vs smallest
eigenvalue 3.2. Slightly stricter than a working `chol()` (which accepts e.g.
`diag(1, 1, 1e-18)`); only reached when `chol()` fails.

## Local verification (R 4.6.2, OpenBLAS 0.3.34 — the fault itself does not
reproduce here, so the failure is mocked)

* `devtools::document()`: `man/opal_check.Rd` committed; tree clean.
* `test-hessian-pd.R` 38 pass (NOT_CRAN), `test-newton-polish.R` 42.
* Full `devtools::test()` (NOT_CRAN=true) on `b0941d5`: 0 failures.
* `R CMD check --no-manual --ignore-vignettes --no-tests`: same 2 NOTEs as base.
* Opakapaka quickstart `opal_fit()` (newton 0 and 5) vs `b0941d5` installed
  side by side: `fit$opt`, evaluations, Newton record, whole optimisation
  record identical; check results unchanged.

## Not done / for the user

* No field records which path decided (e.g. `metrics$hessian_method`);
  can be added.
* `R/projections.R:129` `chol(Sigma_unc)` (draws) not touched.
* Overlap with #183 (`.opal_newton_polish()`, a few lines apart, and new
  helpers at the same place in `R/opal-lifecycle.R`): whichever merges
  second rebases.
* CI option (a) (`OPENBLAS_CORETYPE=Haswell`) not part of this PR.

## Hosted

PR #201 merged into upstream `dev` as `e32a180` (merge commit; branch head
`4958d52` unchanged), 2026-12-05. Issue #200 closed by the user.
