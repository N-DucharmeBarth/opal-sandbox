# Pre-PR review: 226-elapsed-makeadfun-args @ 8990429 (#226, #265)

Base upstream/dev a856731. R 4.6.2 from `shared/setup/install-r-opal.sh`; code
run with `pkgload::load_all()`. I did not run the full suite or `R CMD check`.

Summary: 0 blocking, 2 should-fix, 3 nit. Merge-safe with #269 and #271.

## Blocking

None.

## Should-fix

1. **Partial matching bypasses the new reserved names (and the old ones).**
   `R/opal-fit.R:1466-1479` compares names exactly, but
   `do.call(RTMB::MakeADFun, ...)` (`R/opal-object.R:405`, `R/opal-fit.R:1012`,
   `R/opal-phases.R:310`, `R/opal-mcmc.R:116`) matches abbreviated names to
   formals. Verified (`opal_obj()` then `opal_build()` + `opal_rtmb(fresh = TRUE)`):
   `list(prof = NULL)`, `list(integ = NULL)`, `list(par = list())`,
   `list(ran = "x")`, `list(sil = FALSE)` all pass the check and build;
   `int = TRUE` and `ADrep = TRUE` pass the check and fail inside MakeADFun
   (ambiguous match, odd coercion error). So `makeadfun_args = list(integ = ...)`
   still reaches MakeADFun as `integrate`, which is the failure #265 describes.
   The core-name gap is pre-existing but the helper is now the single place to
   close it. Verified.
   Fix: also reject names that `pmatch()` to any reserved name, e.g.
   `bad <- supplied[!is.na(pmatch(supplied, reserved, duplicates.ok = TRUE))]`
   (mind that exact full names of other formals, e.g. `inner.control`,
   `ridge.correct`, must stay allowed, and `pmatch` of a name equal to a longer
   formal is not a match); add a test for `prof`.
2. **Saved objects carrying a harmless value now fail to read.**
   `validate_opal_obj()` runs the check (`R/opal-object.R:243`), and
   `opal_read()`, `opal_save()`, `opal_update()` and every consumer validate.
   The check keys on the name, so `intern = FALSE`, `profile = NULL`,
   `ADreport = FALSE` (the MakeADFun defaults) are rejected too. Verified for
   `opal_obj()`, `opal_save()` and `opal_update()`; `opal_read()` of such a
   file follows from `R/opal-io.R:93,133` (plausible, not run). Objects with
   `TRUE` values could not be fitted anyway, so the practical impact is small
   (the notes' grep found none in the repo or sandbox), but a user's older
   file with `intern = FALSE` becomes unreadable with an error that says
   nothing about how to recover.
   Fix: either accept (state it in the PR text under "Behaviour change" and
   NEWS: objects with these names in `makeadfun_args` must be rebuilt without
   them) or reject only non-default values. Accepting is reasonable; the PR
   text currently says only that nothing in the repo uses them.

## Nits

1. `tests/testthat/test-makeadfun-args-reserved.R:12`: the core-name loop only
   matches "must not contain", so it would pass if the wrong name were
   reported. Use `paste0("must not contain: ", name)` with `fixed = TRUE`.
2. `.opal_elapsed()` (`R/opal-compare.R:47-53`): `list(total = TRUE)` reads as
   1, `list(total = "3")` as 3, and `NaN`/negative numbers pass through, while
   the docs say "any other shape reads as NA". Harmless; could test
   `is.numeric` on the element before `.opal_scalar()` if the docs should be
   literal.
3. `R/opal-fit.R:1474`: the unsupported-name message is long and the same text
   is used when reading a saved object; add "rebuild the object without it" or
   similar if should-fix 2 is accepted.

## Checked and clean

* Readers of `elapsed`: grep of `R/`, `vignettes/`, `dev/`, `data-raw/`,
  `tests/` shows the only readers of a stored fit's `optimisation$elapsed` are
  `R/opal-compare.R` (the two columns and both `opal_phase_records()` branches),
  all through `.opal_elapsed()`. Writers (`opal-lifecycle.R`, `opal-phases.R`)
  always store the list; multistart's `elapsed` is its own run time, not the
  stored field; print/summary/profile paths do not read it.
* `.opal_elapsed()` shapes run: integer, NA, named number, list with string,
  vector total, only `build`, unnamed list, logical, NaN, POSIXct, complex,
  `total = NULL`, data.frame, `numeric(0)`, factor, `NULL`: no errors, NA
  except where noted in nit 2. A numeric `elapsed` is the total; build is NA.
* Tests: both new test files pass on the branch (0 failures, 0 errors).
  With `R/` and `man/` reverted to a856731 the makeadfun file fails in all 6
  tests and the #226 test errors, so they test the change. Expectations were
  not weakened: the old "Core MakeADFun arguments cannot be overridden."
  text appears in no test, doc, vignette or script in the repo, and
  `opal_fit()`'s wording is unchanged.
* Consistency: `opal_obj()` validation now uses the `opal_fit()` wording for
  core names; one shared helper, no other copy of the list
  (`R/opal-mcmc.R`, `opal-phases.R` build with `x$makeadfun_args` after
  validation). `opal_update()` rebuilds through `opal_obj()` so is covered.
  Rd for `opal_obj` and `opal_attach_fit` match the roxygen text.
* Downstream: no caller in the package, vignettes, `dev/`, `data-raw/` or
  the sandbox case studies sets `intern`, `integrate`, `profile` or
  `ADreport`; the three callers that copy `old$makeadfun_args`
  (`data-raw/generate-io-yft-fits.R:321`, `dev/generate-object-portability.R:12`,
  `vignettes/seasonal-cpue-impact.qmd:196`) copy empty lists. No contract or
  `opal_globals()` change needed (no stored-field change).
* Merges: `git merge-tree` of 8990429 with origin/221-pooled-composition-bins
  and origin/267-start-check-robust are both conflict-free (#269 does not touch
  `R/opal-object.R`; #271's edits are elsewhere in the file). #271's tests do
  not reference the old message.
* Cherry-pick of 1385505 and 8990429 onto upstream/main 34e7515: clean, and
  both new test files pass there (6 and 12 tests, 0 failures).

## Design questions (not blocking)

* §6/§7 (stored-fit contract): is rejecting by name in `validate_opal_obj()`
  the right layer, or should it be at construction only so existing saved
  objects stay readable? (Ties to should-fix 2.)
* §2 (single-layer parameter layout): should the supported `makeadfun_args`
  set be an allowlist (e.g. `inner.control`, `ridge.correct`, `DLL` options)
  rather than a growing blocklist? That would also remove the partial-match
  hole in should-fix 1.
* #226: should `opal_attach_fit()` normalise a numeric `elapsed` to
  `list(total = x)` at attach time, so stored fits have one shape and the
  reader is only needed for old files?
