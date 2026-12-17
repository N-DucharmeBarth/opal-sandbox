# #328 pre-PR review: `328-fit-check-failure-paths` @ 0395c78 (base upstream/dev 80a27ec)

Reviewer: Claude (independent; did not write the code). Worktree `/home/user/opal-328`, `devtools::load_all()` only, R 4.6.2.

Counts: **1 blocking, 0 should-fix, 4 nits, 2 design questions.**

## Blocking

### B1. `.opal_blas_test()` sits between `opal_check()`'s roxygen block and the function: re-documenting unexports `opal_check()` and deletes its help page (verified)
`R/opal-lifecycle.R:764-772`. The new helper (with its `#` comment) was inserted after `#' @export` (l.764) and before `opal_check <- function(...)` (l.772), so roxygen attaches the whole `opal_check` block to `.opal_blas_test`.
Reproduced on a copy (`/tmp/rv328`): `roxygen2::roxygenise()` gives
`NAMESPACE`: `+export(.opal_blas_test)`, `-export(opal_check)`; `Deleting 'opal_check.Rd'`; new `man/dot-opal_blas_test.Rd`; and the `@family assessment workflow` cross-links in ~20 other Rd files change.
The committed NAMESPACE/man are unchanged, so `load_all()`, the tests and `R CMD check` at this head do not see it, but the fork's `document.yaml` would push an "Update documentation" commit that removes `opal_check` from the exports (and every later `devtools::document()` does the same).
Fix: move `.opal_blas_test()` (and its comment) above the roxygen block (e.g. next to `.opal_at_bounds_warning()` ~l.506) or below `opal_check()`; re-run `roxygen2::roxygenise()` and confirm no diff in NAMESPACE/man.

## Should-fix

None.

## Nits

### N1. `opal_check()` docs not updated for item 1 (`R/opal-lifecycle.R:742-743`)
"A factorisation that errors fails the test and is kept in `hessian_error`" — now only the error of the test that decides is kept (a full-Hessian error is dropped when the reduced Hessian decides, while `positive_hessian_full` is still `FALSE`). Suggest: "…is kept in `hessian_error` (only for the test that decides)". Same for item 4: the docs could say `status` is also `"check failed"` when the check itself errors (l.731 already implies it).

### N2. Legacy-fit test fixture has a stale runtime identity (`tests/testthat/test-makeadfun-args-reserved.R:213-226`) (verified)
`fit$makeadfun_args <- ...` without refreshing `fit$runtime_id`, so on base the legacy assertions fail for an unrelated reason ("The fit payload was modified without refreshing its runtime identity."). They still fail on base, and run individually they pass at head (see Test integrity), but a realistic file (runtime_id refreshed with `opal:::.opal_fit_runtime_id(fit)`) fails on base differently: intern → TMB Eigen "empty matrix" exception; profile → "Active parameter names or ordering differ from the saved fit". At head both give the advice. Suggest refreshing `runtime_id` in the fixture so the test models a real pre-0.2.1 file.

### N3. NEWS #284 completion wording (`pr-draft.md`)
"warns even on a passing check, when `check_estimability()` errors …" — it warns only when that BLAS check finds a fault (or the failure message notes a failed BLAS check). Suggest "and, on a passing check, warns when it finds a fault".

### N4. `listed` duplicates `.opal_fit_at_bounds()`'s source test (`R/opal-mcmc.R:142-144` vs l.168-172)
Same three conditions in two places; if one changes the wording can disagree with the source. Optional: have `.opal_fit_at_bounds()` return an attribute (`attr(, "listed")`) or a `source` flag.

## Design questions (non-blocking)

### D1. Stored bounds dropped whenever `profile`/`integrate` is dropped
Verified: an object with custom bounds (via `opal_update(bounds=)`) whose stored bounds still match the layout, saved with `profile = "log_B0"`, recovers with default bounds (custom `lower[1]` lost; the message says to reapply with `opal_update()`). Also `integrate` (alternative integration of random effects) does not obviously change the fixed-parameter layout, so dropping bounds there may be unnecessary. An alternative that keeps custom bounds when they fit: emit `bounds = if (identical(names(y$bounds$lower), <names of opt$par of the rebuilt layout>)) y$bounds` — not easily expressible without building; or test `length(y$bounds$lower)` against the stored `y$build$active_names`/parameters at read time and choose the snippet accordingly. The current conservative choice is safe (the snippet always builds) and documented in the message.

### D2. Full-Hessian error discarded entirely
When the reduced Hessian decides, the full-Hessian factorisation error is dropped (only `positive_hessian_full = FALSE` remains). Keeping it as `hessian_error_full` would preserve the diagnostic without the misleading message. Not required by the issue.

## Contract sweep / what was checked and found clean

* **`hessian_error`** (mocked `.opal_hessian_pd`): no at-bounds parameters + full Hessian errors → recorded, "The Hessian test failed: …", BLAS advice "makes the Hessian test fail" (correct). All parameters strictly active + full error → `hessian_error` absent, `positive_hessian = TRUE`, status "converged at bounds", no probe. Random-effect fit (`random = "log_cpue_q"`, optimHess path) + error → recorded. Reduced decides and passes → `NULL` (the new test).
* **BLAS wording** `.opal_blas_test()`: passing path always "estimability check" (positive must be TRUE there); failing path chooses from `positive_hessian`. Other `.opal_blas_advice()` callers (`opal-object.R:578,618`) untouched.
* **`metrics$status`**: `scope = "fit"` evaluation error (incl. random effects, `stop_on_failure = TRUE`) → `"check failed"`; `print()`/`summary()` show "Fit check: failed". `scope = "mcmc"` error path unchanged (`metrics = list()`); no consumer of `metrics$status` outside `opal_check()` (grep R/, vignettes, dev/, data-raw/, sandbox case studies/shared).
* **`.opal_at_bounds_warning(listed=)`**: two callers; class `opal_posterior_at_bounds` unchanged; >5 parameters with `listed = FALSE` gives "and 2 more." without the pointer; fit context unchanged.
* **`opal_mcmc()`**: unchecked fit → "The fitted point has…"; checked fit → "The fit check lists…"; after an errored fit check (`status` only) → "fitted point"; after `opal_update(control=)` (check still current) → "lists". A 0.2.1 record is still `opal_validation_v3` (current) but has no `at_bounds` → "fitted point" (correct). Argument errors (reserved `lower`, unknown sampler, `check = NA`, non-portable setting, random-effect `laplace = TRUE` with stan metric) all error with no at-bounds warning.
* **`opal_read()` recovery snippets, run as printed** (all `opal_build()` OK): built object with `integrate`, with `profile` (altered layout), random-effect object with `integrate`, custom bounds + `intern` (bounds kept), custom bounds + `profile` (defaults; D1); legacy `opal_fit` with `intern`, `profile`, `integrate`, all three together, and custom bounds + `intern` (bounds kept, values verified). Malformed legacy `makeadfun_args` (`"intern"`, unnamed list, `NULL`) error as before ("must be a list", "non-empty, unique names", "missing: makeadfun_args"). Abbreviation ambiguity (`inte`) errors before the remedy (pre-existing).
* **v6 stored fits** in `inst/extdata` (`opaka_quickstart_fit`, `assessment_example`, `io_yft_age_sf_fit`) read; `opaka_mcmc_fit.rds`/`mcmc_fit.rds` are `tmbfit` objects, not opal files, and fail the same on base.
* **Touched test files at head**: blas-check, converged-at-bounds, makeadfun-args-reserved pass.
* **Test integrity** (R/ reverted to 80a27ec in a copy): blas-check 3 failures (l.213, 214, 224), converged-at-bounds 5 failures (l.293, 294, 311, 331, 334), makeadfun-args-reserved 2 failures + 1 error at l.204-206. Legacy assertions run individually on base: all three fail (see N2 for why); pass at head. No weakened assertions, no new skips beyond `skip_if_not_installed("posterior")`; temp files `on.exit(unlink())`; `local_mocked_bindings` scoped; no options/env/setwd leaks.
* Edits in `opal_check()` are local (reset line, handler, two BLAS call sites) — rebase onto #322 should be simple.

## Fix check, Gemini round (5ece708)

Checked `git diff d2920ec 5ece708` (detached at origin/tmp-328-gemini-fixes). Nothing committed or pushed.

* Rows: B1, S2/DQ2, S3, S4, N5, N6 resolved as decided.
* Tests: makeadfun-args-reserved, converged-at-bounds, blas-check pass (get_data aliases: test-data-accessors was not run; the alias test lives in makeadfun-args-reserved).
* Mutations (scratch copy /tmp/fc328, deleted): B1 reverted -> 3 failures; S3 reverted -> 1 failure; S2 reverted (exact-match model) -> 5 failures. All caught.
* Valid inputs probed, none rejected or mishandled:
  * legacy fit, random but only ADreport, no intern/integrate: snippet keeps `y$parameters`;
  * legacy fit with intern and no random: keeps `y$parameters`, no "unreliable";
  * opal_obj saved with "Baseline"/"opal-baseline": `model` kept; "my_model"/NULL: dropped;
  * `.opal_bundled_model_aliases()` against `.resolve_bundled_model()`: no drift (lower, upper, "-" forms);
  * makeadfun_args `list()`, `list(ridge.correct=FALSE)`, `list(intern=FALSE)`: read fine; NULL gives "`opal_fit` is missing: makeadfun_args", an existing validation message;
  * `list(TRUE, intern=TRUE)`: "non-empty, unique names";
  * v6 extdata: assessment_example, io_yft_age_sf_fit, opaka_quickstart_fit read. mcmc_fit.rds and opaka_mcmc_fit.rds are raw tmbfit objects (not Opal files) and fail the same way on d2920ec.
* New findings: none.
