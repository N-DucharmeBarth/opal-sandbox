# 226-elapsed-makeadfun-args: worker notes

Fork branch `226-elapsed-makeadfun-args` @ 85f1be9 (4 commits) on upstream `dev` a856731.
Commits: 1385505 (#226), 8990429 (makeadfun_args). Cherry-picks onto upstream `main` 34e7515 cleanly.

## Design questions and defaults (no early message sent; none blocking)
* #226: no validation in `opal_attach_fit()` (an existing test stores
  `elapsed = c(1.5, 0.25)`); reader returns NA for unknown shapes; a plain
  number is the total. Documented under `diagnostics`.
* makeadfun_args: one shared helper `.opal_check_makeadfun_args()` in
  R/opal-fit.R replaces both copies. Side effect: opal_obj validation's core
  message is now "`makeadfun_args` must not contain: ..." (was "Core MakeADFun
  arguments cannot be overridden."); no test or doc referenced the old text.
* DESIGN §5-7: fits (no model, contract or parameter-layout change; rejects
  options that would break the single-layer parameter layout).

## Checks
* grep for intern/integrate/profile/ADreport as makeadfun_args in opal
  (R, data-raw, dev, vignettes, tests) and the sandbox: none.
* `git merge-tree --write-tree` of the branch with fork `267-start-check-robust`
  (9b4600d): clean (only the reserved-name check is edited in R/opal-object.R).
* New tests fail without the fix (#226: `$ operator is invalid for atomic
  vectors`; makeadfun: 7 failures incl. the old core message).
* Full suite: 0 failures, 0 errors, 14 skipped, 8596 passed.
* `R CMD check --no-manual --no-build-vignettes`: 0 errors, 0 warnings, 2 NOTEs
  (CRAN/Bioconductor hosts blocked in the container; same class as other branches).
* Both new test files pass on a cherry-pick onto upstream/main 34e7515.

## Open
* none (#265 filled in).

## Review round 1 (S1, S2, nits 1-3)
* S1: names resolved against MakeADFun's formals before `...` (exact, else
  unique abbreviation; ambiguous = error); tests for prof, integ, ADrep, par,
  sil, ambiguous `int`.
* S2: unsupported names rejected only for non-default values; test that an
  object with the defaults validates, builds, saves and reads.
* Nit 1 (core test names the argument), 2 (`.opal_elapsed()` reads only
  numeric elements; tests for list(total = TRUE/"3")), 3 (message says to
  rebuild without it).
* Verification: new tests pass; full suite 0 failures (8613 passed, 14
  skipped); R CMD check 2 NOTEs (blocked hosts); cherry-pick of the 3 commits
  onto upstream/main 34e7515 clean, both test files pass; merge-tree with fork
  267-start-check-robust (#271) clean.

## Copilot round (resolver)
* `.opal_makeadfun_resolve_names()` now abbreviates only against formals not
  already taken (other supplied exact names and opal's injected core names), as
  R does. Consequence: abbreviated core names (`par`, `ran`, `sil`) match no
  open formal, so they go to `...` and are no longer rejected (built and
  checked: harmless); their rejection tests were replaced. Full core names
  are still rejected. Tests: three harmless combinations validate; `int` with
  `integrate = NULL, int = TRUE` and `r` with `random` still fail.
* Verification: new file 29 expectations pass; full suite 0 failures (8618
  passed, 14 skipped); R CMD check 2 NOTEs; 4 commits cherry-pick onto
  upstream/main 34e7515 and both test files pass; merge-tree with fork
  267-start-check-robust clean.
