Read a numeric `elapsed` safely; reserve unsupported makeadfun_args (#226, #MAKEADFUN)

Closes #226.
Closes #MAKEADFUN.

## #226: numeric `elapsed`

`opal_attach_fit(diagnostics = list(optimisation = list(elapsed = <number>)))`
was accepted, but `opal_compare()` (default call) and `opal_phase_records()`
read `o$elapsed$build` / `o$elapsed$total`, which errors on an atomic value.
Fits from `opal_fit()` store `list(build, passes, total)` and were unaffected.

* New internal reader `.opal_elapsed(o, "build" | "total")` (R/opal-compare.R),
  used by every reader of `elapsed` (the two columns of `opal_compare()` and
  both branches of `opal_phase_records()`). A list is read by name; a single
  number counts as the total (build is `NA`); any other shape (a vector of
  several numbers, a string, `NULL`) is `NA_real_`.
* No validation in `opal_attach_fit()`: diagnostics stay free-form (an
  existing test stores `elapsed = c(1.5, 0.25)`). The shape the readers use
  is documented under `diagnostics` in `?opal_attach_fit`.
* Test: a hand-built fit with a numeric `elapsed` (and the other shapes);
  it fails with `$ operator is invalid for atomic vectors` without the fix.

## #MAKEADFUN: unsupported `makeadfun_args`

`intern`, `integrate`, `profile` and `ADreport` are now rejected with
"`makeadfun_args` cannot set <names>: opal does not support it/them (...)",
next to the already reserved `func`, `parameters`, `map`, `random`, `silent`.
`intern = TRUE`, for example, builds a small model and then fails in
`opal_fit()` with an unrelated message (or runs out of memory in
`MakeADGradObject` on Opakapaka).

* One shared check, `.opal_check_makeadfun_args()` (R/opal-fit.R), called
  from `opal_obj()`'s validation (R/opal-object.R) and from `opal_fit()`'s
  legacy path, replacing the two copies of the reserved list. The only edit in
  R/opal-object.R is that check, so it merges cleanly with #267's change to
  `.opal_obj_make_runtime()` (`git merge-tree` against `267-start-check-robust`
  is clean).
* The message for the core names from `opal_obj()` validation changes from
  "Core MakeADFun arguments cannot be overridden." to the `opal_fit()` wording
  ("`makeadfun_args` must not contain: ...").
* `?opal_obj` documents `makeadfun_args`. One test per name, plus the
  combined message and the `opal_fit()` path.
* Nothing in the package, `data-raw/`, `dev/`, vignettes or the sandbox case
  studies passes any of these four names (grep); stored objects only carry
  `makeadfun_args` copied from earlier objects (empty).

## NEWS

* `opal_compare()` and `opal_phase_records()` no longer error on a fit whose
  `diagnostics$optimisation$elapsed` is a plain number (hand-built fits
  attached with `opal_attach_fit()`): a number counts as the total elapsed
  time, other shapes read as `NA` (#226).
* `opal_obj()`/`opal_fit()` now reject `intern`, `integrate`, `profile` and
  `ADreport` in `makeadfun_args` with an error saying opal does not support
  them (#MAKEADFUN).

## Verification

* New tests fail on `upstream/dev` without the R changes; both test files
  pass on a cherry-pick onto `upstream/main` (34e7515).
* Full test suite and `R CMD check`: see notes.md.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KSbYYah5LD5jByGLr
