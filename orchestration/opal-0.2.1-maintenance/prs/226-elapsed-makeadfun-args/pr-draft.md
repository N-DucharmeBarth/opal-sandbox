Read a numeric `elapsed` safely; reserve unsupported makeadfun_args (#226, #265)

Closes #226.
Closes #265.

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

## #265: unsupported `makeadfun_args`

`intern`, `integrate`, `profile` and `ADreport` set to a non-default value
(`intern = TRUE`, `ADreport = TRUE`, non-`NULL` `integrate`/`profile`) are
now rejected with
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
* Names are resolved as R matches them against `RTMB::MakeADFun()`'s
  formals: exact names first (the other supplied names and the arguments
  opal injects itself: `func`, `parameters`, `map`, `random`, `silent`), then
  a unique abbreviation among the formals still open. So `prof`, `integ` and
  `ADrep` are checked as `profile`, `integrate` and `ADreport`, while
  `list(integrate = NULL, int = FALSE)` (`int` is `intern`), `list(r = FALSE)`
  (`ridge.correct`, since `random` is injected) and `list(p = NULL)`
  (`profile`) stay valid. An ambiguous abbreviation (`i`, `int` with
  `integrate` open) is an error. Core names are rejected when given in full.
* Behaviour change: the check runs in `validate_opal_obj()`, so saved objects
  that carry a harmless default (`intern = FALSE`, `ADreport = FALSE`,
  `integrate = NULL`, `profile = NULL`) stay valid and readable; only
  non-default values are rejected, and the message says to rebuild the object
  without them.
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
* `opal_obj()`/`opal_fit()` now reject `intern = TRUE`, `ADreport = TRUE` and
  non-`NULL` `integrate`/`profile` in `makeadfun_args` (also under abbreviated
  names; the defaults stay accepted) with an error saying opal does not support
  them (#265).

## Verification

* New tests fail on `upstream/dev` without the R changes; both test files
  pass on a cherry-pick onto `upstream/main` (34e7515).
* Full test suite and `R CMD check`: see notes.md.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KSbYYah5LD5jByGLr
