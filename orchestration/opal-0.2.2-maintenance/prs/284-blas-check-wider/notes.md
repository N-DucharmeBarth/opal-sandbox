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
