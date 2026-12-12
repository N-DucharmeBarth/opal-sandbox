# 226-elapsed-makeadfun-args: worker notes

Fork branch `226-elapsed-makeadfun-args` @ 8990429 (2 commits) on upstream `dev` a856731.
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
* #MAKEADFUN number needed in pr-draft.md (placeholder used).
