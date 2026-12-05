# 185-phases-store: notes

* Issue: #185 (part of #184). Worked from the sandbox drafts
  (`opal-patches/phased-estimation/issue-draft-P1-store-validate.md`,
  `issue-draft-phased-estimation.md`): `gh api` on upstream is refused in
  track sessions (not attached; 403).
* Fork branch: `185-phases-store`
* Base: `f5698b4fba` = upstream `dev` tip (merge of #189), full SHA
  `git rev-parse upstream/dev` at branch time.
* Head: `0b16adced1a397f5e7f81d6150f573f898e06137`

## Commit

`0b16adc` Store and validate phases on opal_obj (#185)

* `R/opal-phases.R` (new): `.opal_phases_form()` (form and types),
  `.opal_phase_sets()` (the one interpretation: cumulative / explicit /
  NULL -> explicit logical sets over every parameter, with all validation
  rules), `.opal_obj_phases()` (hook for `validate_opal_obj()`; full checks
  once parameters and map are resolved), summary/print helpers.
* `R/opal-object.R`: `opal_obj(phases = NULL)` (last argument), stored as
  `x$phases`; validated in `validate_opal_obj()` and in `opal_build()`
  before the objective is built; roxygen details for both forms;
  `summary()$phases`, printed only when set.
* `R/opal-lifecycle.R`: `opal_update(phases = )` (last argument), treated
  like `control` (not configuration: no invalidation).
* Not in `.opal_obj_identity()`; not added to the required elements of an
  `opal_obj` (objects saved before it existed still validate).
* NEWS entry; `man/opal_obj.Rd`, `man/opal_update.Rd`.
* `tests/testthat/test-opal-phases.R` (75 expectations).

## Design choices to confirm (for the user / reviewer)

1. Explicit form: a parameter left out of a phase set is **free** in that
   phase (as a parameter left out of `map` is estimated, and as cumulative
   omits mean phase 1). The alternative (left out = held) would make the
   last set list every parameter.
2. Explicit form is an **unnamed** list; a named list of lists errors.
3. Explicit entries use NA where the map fixes an element (same rule as the
   cumulative form); FALSE there errors.
4. `opal_fit()` silently ignores `phases` in this PR (documented in
   `@param phases` and NEWS). No warning added.
5. "Random effects only partly free in the last phase" is covered by the
   other two rules (free only in the last phase; last phase estimates
   everything), each with its own message.

## Local verification (R 4.6.2, RTMB 2.0)

* `devtools::document()`; man changes committed; `git diff --quiet -- man NAMESPACE` clean afterwards.
* `testthat::test_file("tests/testthat/test-opal-phases.R")`: 75 passed.
* Full `devtools::test()`: 478 test blocks, 4091 passed, 0 failed,
  0 errors, 4 skipped.
* `R CMD check --no-manual --ignore-vignettes --no-tests`: 2 NOTEs, both
  pre-existing and unrelated (`.renvignore` hidden file; `head`/`tail`
  without `importFrom` in composition code). Tests were run separately
  above.
* Default path unchanged: Opakapaka quickstart `opal_fit(check = FALSE)`
  with base (`f5698b4`) and head installed in separate libraries:
  objective 1832.4121283907098 both, `identical(opt)` TRUE, evaluations
  per pass (fn/gr) 179/114 and 32/23 on both, iterations 113 and 22.
* No vignette touched.
* Working tree clean when pushed.

## Hosted results

(pending: upstream CI on the PR)
