# #284 faulty BLAS beyond the start check: worker notes

Fork branch `284-blas-check-wider`, commit e0e3bde on `upstream/dev` 7b0d350.
Files: `R/opal-object.R` (helpers, start check), `R/opal-lifecycle.R`
(`opal_check()`, polish progress), `R/opal-fit.R`, `R/utils.R`,
`R/projections.R`, `.github/scripts/check-blas.R`,
`tests/testthat/test-blas-check.R` (new). Not touched: `R/opal-setup*.R`,
`R/opal-forms.R`, the spec, workflow files, NEWS.md (entry in `pr-draft.md`).

## Decisions (orchestrator accepted the design)

* opal never calls `sdreport()`; paths are `opal_check()`'s Hessian test (and
  estimability errors other than "gradients are high"), the two `solve()`
  stops (`get_cor_pairs()`, MVN projection), the attach-time non-finite
  objective, and the polish's `not_pd` progress line.
* `.opal_blas_check(memo)` (errors of the check ignored, optional memo env),
  `.opal_blas_advice(faults, what)`, `.opal_blas_note(what, memo)`. The start
  check uses them; its message is identical (the existing #274 tests pass
  unchanged). No remedy is dropped: the singular-Hessian errors keep their
  `check_estimability()` sentence, the attach error its explanation.
* Memo: each function that can fail twice would share one; in practice every
  path probes once per call (the paths are alternative failures of one call;
  `opal_fit()`'s polish and the later check are separate calls and each probes
  once, only after their own failure).
* `metrics$blas` is absent unless probed; on a failed Hessian test it is the
  fault vector (maybe `character()`). The failure warning carries the advice.
* No new condition class; #288's at-bounds warning is untouched and first.
* `check-blas.R` keeps its `quit(status = 2)` behaviour when run by Rscript;
  `sys.nframe() == 0` guards the run, so sourcing defines `blas_faults()`.
* Drift test locates the script relative to the tests
  (`test_path("..", "..", ".github", ...)`) and skips if absent (installed
  package). Once PR 313 (#243) lands, it can switch to its `OPAL_SOURCE_ROOT`
  mechanism (`spec_path()`; set in `R-CMD-check.yaml` and
  `test-coverage.yaml`); workflow files not edited here.
* Message grammar: "which makes the Hessian test fail / the inversion fail /
  the inner optimisation fail".

## Verification

* New tests: 29 expectations pass. Each of the four path changes reverted
  (`opal-fit.R`, `utils.R`, `projections.R`, `opal-lifecycle.R`) fails its own
  test(s) (checked with separate installs).
* `check-blas.R` run by Rscript: "BLAS check passed", exit 0.
* Neighbouring files: `test-random-effect-validation.R` 91, `test-newton-polish.R`
  42, `test-hessian-pd.R` 38 passes, 0 failures.
* Full suite (`test_dir`, `NOT_CRAN=true`, installed package, e0e3bde): 0
  failures, 0 errors, 3 skips, 10761 passes.
* `R CMD build --no-build-vignettes --no-manual`, `R CMD check --no-manual
  --ignore-vignettes` (`_R_CHECK_FORCE_SUGGESTS_=false`): tests OK, 2 NOTEs
  (see the orchestrator report; same two as on `dev` per #274's notes).

## Review fixes (review.md on claude/opal-0.2.2-284-review, 406bd62)

Commit 388e01f on e0e3bde, on fork branch `tmp-284-review-fixes` only.

* S1: the drift test compares the recorded `(a, b)` of both sides, perturbs
  `ab`, `s` and `r` at 0.5x and 2x their tolerance, and compares
  `blas_results()` with `.opal_blas_results()` (also with a failing chol:
  `.opal_blas_results()` now calls `.opal_chol()`, which tests can mock). All
  five mutants (matrix, both tolerances 100x tighter, the syrk/chol tolerance
  1e5x looser, no `tryCatch` around chol) fail the test.
* S2: `opal_check()` probes on `!positive` (or an estimability error other
  than "gradients are high"), not on `!positive_full`. New test with the #288
  at-bounds fixture in `test-converged-at-bounds.R` (fails with the old
  condition).
* S3: `metrics$blas` documented in `opal_check()`'s roxygen and Rd (edited by
  hand to match).
* N1: the unused memo and its test are dropped; the PR text now says what
  happens. N2: a probe that fails gives `NA_character_`, recorded as `blas`,
  with no advice; the failure warning says the BLAS check itself failed.
  N3, N5, D1, D2: not changed (D1/D2 for the user: a class
  `opal_blas_faulty`, and an exported `opal_blas_check()` or a `print()`
  line, are possible follow-ups). N4: the PR text says the drift test is
  skipped under `R CMD check`; it can use `OPAL_SOURCE_ROOT` once PR 313 lands.

## Copilot review of PR 315 (copilot-315.md; replies in copilot-replies-315.md)

Commit 05a2fbe on 388e01f, on fork branch `tmp-284-copilot-fixes` only.

* C1 (4939878937): `opal_check()` catches an error from `.opal_hessian_pd()`
  around each Hessian test (test failed, message in `metrics$hessian_error`
  and in the failure warning), so the probe still runs and the record keeps
  its metrics.
* C2 (4939878973): faults found while the check passes (estimability error)
  get their own warning; a failing check carries the advice as before (also
  resolves the fix check's F1 nit).
* Two new tests in `test-blas-check.R`, both fail on 388e01f. Roxygen and Rd
  mention the warning and `hessian_error`.
* Full suite (`NOT_CRAN=true`): 0 failures, 0 errors, 3 skips, 10789
  passes. `R CMD check --no-manual --ignore-vignettes`: tests OK, 2 NOTEs
  (as on `dev`).
