# Pre-PR review: #322 `322-biology-invalid-catch` (head 8f01760, base upstream/dev b264781)

Reviewer: Claude (pre-PR review, 2026-12-17). Report only; nothing committed or pushed.

Summary: 0 blocking, 2 should-fix, 3 nits, 2 design questions.

## Blocking

None.

## Should-fix

### S1. "A negative catch is fished as zero" is false when it flips a fleet's `sum(catch) <= 0` test (verified)

`R/model.R:265` (unchanged) treats a fleet as having no catch when
`sum(catch_obs_ysf[, , f]) <= 0` and then predicts its compositions from
`number_ysa * sel_fya` instead of the catch. A `-1` lowers that sum by 1. For a
fleet whose positive catch totals at most the number of negative cells (small
units, a fleet with a few small catches), the `-1` flips the branch and the
model is no longer the same as with a 0.

Reproduced on `opaka_quickstart_inputs()`: scale fleet 1 (which has 75 LF
rows) to a total of 1e-4, put one cell at 0 versus -1:

| cell | fleet-1 sum | objective |
| --- | --- | --- |
| 0 | 9.9e-05 | 67710.47 |
| -1 | -0.9999 | 67702.60 |

Yet `.opal_diagnose_report()` only warns (passes = TRUE), and the warning,
the `opal_diagnose()` Rd (`R/opal-validation.R:27-30`), the code comment
(`:89-95`, `:119`) and the NEWS entry all say the model fishes it as zero.
On realistic data (e.g. `opal_baseline_data`, fleet 12 total 33528.8) the
claim holds; the case is rare but the statement is unconditional.

Fix (cheap, pick one): in `.opal_catch_observation_issues()` mark a negative
cell `kind = "non-finite"`/a third kind that fails when its fleet has
`sum(x[, , f]) <= 0 && sum(pmax(x[, , f], 0)) > 0`; or qualify the text ("is
removed as zero; it also lowers the fleet's total catch, which decides whether
a fleet with no catch has catch-based compositions"). A test with a tiny-catch
fleet would pin it.

### S2. The NA/NaN/Inf branch is unreachable through the public API; users still get the bare engine error (verified)

`catch_observations_valid = FALSE` (`R/opal-validation.R:65`) needs a report,
but with NA or Inf in `catch_obs_ysf` no report can be made:

* `opal_diagnose(x)` on a configured object: `missing value where TRUE/FALSE needed` (NA), `Initial objective or gradient is not finite.` (Inf);
* `opal_fit(x)`: the same unclassed `simpleError`;
* `opal_check()`: data cannot differ from the fit's; `.opal_check_draws()` uses the same data.

`opal_obj()` accepts the NA without complaint. So the documented behaviour
("NA, NaN and Inf cannot be evaluated and fail `catch_observations_valid`",
Rd and NEWS) is seen only by internal callers (`dev/seasonal-cpue/compare.R`
style). Fix: call `.opal_catch_observation_issues()` in `opal_obj()`/
`opal_update()` data validation (or `opal_rtmb()`) and raise a classed error
(`.opal_abort("opal_catch_invalid", ...)`) naming fleet/year/season/step for
non-finite cells; keep the check as a backstop. If that is out of scope for
0.2.3, reword the Rd/NEWS to say what the user actually sees and open a
follow-up issue.

## Nits

* N1 `R/opal-validation.R:117`: with more than 10 cells the text reads
  `...; fleet 1, step 10 (...): -1; .... -1 is MFCL's` (four dots: `"; ..."`
  then `". "`). Verified with a 5x4x1 array of -1. Use `"; ..."` without the
  following `". "`, or `" and N more"`.
* N2 `R/opal-validation.R:105`: `invalid_catch` keeps `which(arr.ind = TRUE)`
  row names (one-row result printed with row name `dim3`). Add
  `rownames(out) <- NULL`.
* N3 `R/opal-lifecycle.R:741-748` (`opal_check()` @details): lists the other
  non-failing warnings (at bounds, zero lambda) but not the new
  negative-catch warning; add one sentence pointing to
  `metrics$biology$warnings`/`invalid_catch`.

## Design questions (non-blocking)

* D1 Channel. Storing the text in `metrics$biology$warnings` and calling
  `warning()` from `opal_check()` matches the existing `at_bounds` and
  `lambda_identifiability` pattern (stored metric + warning), so it is
  consistent. But unlike at-bounds, `summary()`/`print()` of the object does
  not show it (`R/opal-object.R:877-912`), so after `opal_read()` the only
  trace is inside `x$validation$fit$metrics$biology`. Consider a
  "Fit check: passed (negative catch in 1 cell)" note next to the at-bounds
  note. The warning also repeats on every `opal_fit()`/`opal_check()` (in
  `opal_multistart()` it lands in every row's `table$warning`; verified),
  which seems acceptable for a data defect.
* D2 Version bump. Not bumping is defensible (fields only added; no consumer
  compares names or shape; payload hashes are computed over whatever fields
  exist). Concrete costs of not bumping: a stored v3 fit record that failed
  only because of a -1 stays "failed" until re-checked, and `opal_grid(resume
  = TRUE)` keys checkpoints on `.opal_validation_version`
  (`R/opal-sensitivity.R:157-159`), so a checkpointed scenario with -1 data is
  reused with its old "failed" status. Bumping to v4 marks every stored
  validation stale, including the bundled extdata fits that the examples
  read, so it would need those regenerated. Recommend: leave v3, mention the
  re-check in NEWS ("re-run `opal_check()` on fits whose biology check failed
  only for negative catch; `opal_grid()` checkpoints made before 0.2.3 keep
  their status").
* Forward compatibility: `.opal_catch_observation_issues()` assumes a
  year x season x fleet array (`length(dim) != 3` returns no issues). With a
  future area dimension the invalid cells would be excluded from the error
  metric (mask at `:72`) yet not reported, i.e. silently ignored. Worth a
  `stop()` on unexpected rank rather than an empty table.

## What I checked and found clean

* Contract sweep: callers of `.opal_diagnose_report()`: `opal_diagnose()`,
  `opal_check()` fit scope (`R/opal-lifecycle.R:830`, uses `$passes`),
  `.opal_check_draws()` (reasons from `names(checks)[!checks]`; warnings are
  not in `checks`, so never a draw reason; verified `failures` has 0 rows with
  a -1), `opal_msy()` (`R/opal-reference-points.R:56`, `$passes`; with a -1 it
  now runs instead of stopping "Biologically invalid source", verified, which
  is the intended effect), `opal_grid()`/profile (`$passes` via
  `opal_diagnose()`), `dev/seasonal-cpue/compare.R` (`$passes`). No sandbox
  case study reads `checks`, `metrics$max_relative_catch_error` or the new
  fields (grep). `record$metrics$biology$warnings` is `NULL` for old records
  and for errored checks (`metrics = list()`), so `length()` is 0.
* Saved fits: `opal_read()` of `opaka_quickstart_fit.rds` and
  `assessment_example.rds` (records without `warnings`) reads, `summary()`
  works, validation status unchanged. `opaka_mcmc_fit.rds` and `mcmc_fit.rds`
  fail "Invalid or modified Opal file payload" under `load_all()` on both base
  and head: pre-existing, not this PR.
* Paths: -1 through `opal_fit()` (check runs, warns, passes); after
  `opal_update(parameters = )`; after `opal_update(data = )` with the cell set
  to 0 (no warning, passes); random effects (`small_opal_object(TRUE)` with a
  -1, warns, passes); MCMC scope with a mock sampler (warning once, no draw
  failures); -1e-12 (warns, `-1e-12` printed, no MFCL hint); -3 (no MFCL hint);
  multi-season step numbering ((year-1)*n_season + season, checked on a
  3x4x2 array); `opal_baseline_data` gives exactly fleet 12, step 265, -1.
  A fleet with all-zero catch, catch units in numbers and zero catch are not
  affected (validity is per cell; units not involved).
* `max_relative_catch_error` over valid cells; with no valid cell stays `Inf`
  and fails `catch_reconstruction`; a non-numeric or misdimensioned array
  still gives `Inf`.
* Test integrity: `test-biological-validation.R` passes at head (all
  expectations). With `R/` reverted to upstream/dev the four new tests fail
  (7 failures/errors); the "all-invalid stays Inf" expectations pass on base
  too (regression guard, fine). No leaks (no options/env/RNG/setwd/files), no
  existing assertion loosened or removed.
* Docs: `devtools::document()` at head gives no diff; `opal_check` and later
  examples run (only pre-existing warnings). The PR adds or changes no
  examples. No NEWS.md edit (entry in pr-draft.md, as the brief requires).

## Fix check (a608de3)

Result: S1, S2, N1-N3 resolved; no new findings.

* S1 resolved. Fleet with +1e-4 and a -1 gets `kind = "negative-changes-fleet"` and fails `catch_observations_valid`; with a positive total, or an all-nonpositive fleet, it stays "negative" (warns). Mutation (rule disabled) fails 6 expectations (lines 110-113, 126, 142).
* S2 resolved. NA, NaN, Inf and -Inf raise class `opal_catch_invalid` (cells named: fleet, year, season, step, value) from `opal_obj()` and `opal_update(data=)`. Mutations fail 4 (opal_obj) and 2 (opal_update) expectations. A directly edited `x$data` is caught earlier by "Model state was modified directly".
* Nits: "and N more", row names reset, `opal_check()` docs verified in the diff and tests.
* Valid inputs still accepted (verified, quickstart data): zero catch in a fleet, a single-fleet array, integer storage, -1 cells, `opal_update(parameters/map/bounds/lambdas/metadata)`, `random = "log_cpue_q"` plus fit and `opal_update(fit, data = fit$data)`. `opal_from_legacy()` then `opal_obj(opal_setup(cfg))` builds opal_baseline and wcpo_bet (min catch -1), opakapaka and io_yft, as does direct `opal_obj()`. Each followed by `opal_update(data=)`/`(parameters=)`. No build took more than 10 s.
* Tests: test-biological-validation.R (0 failures), test-opal-object.R (300 pass, 1 skip), test-opal-legacy.R (872 pass).
* Scratch worktree removed.

## Fix check, Gemini round (f0696cc)

Checked head 0503bde (detached, /home/user/opal). test-biological-validation.R: 147 pass, 0 fail.

Rows: S1, S2, S3, N1, N2, N3, N4 all resolved as decided (diff 1f054a1..f0696cc read; N4 only checkable by reading, as the notes say).

Mutation (scratch worktree, removed): S1 reverted -> 4 failures (test "logical all-NA ... S1"); S3 reverted -> 3 failures ("all-negative catch ... S3"); S2 reverted -> 1 failure ("one warning per catch message").

Probes (all verified by running):
* integer catch array: accepted, no issues.
* logical TRUE/FALSE array: accepted; coerced to 1/0 for the checks, engine evaluates it, diagnose passes. Sensible (TRUE = catch 1); not an error.
* logical all-NA: opal_update errors `opal_data_catch_invalid`.
* -1 cell with predicted catch 1e-12 / 1e-8: reconstruction passes (error = pred/pmax(1,0) = pred; same semantics as catch_tolerance, 1e-6). 1e-3 or NaN prediction there: fails (intended). No spurious failure.
* MCMC fit with -1: one warning, not per draw. Two kinds at once: 2 messages, one warning each (checked on the message builder; opal_obj blocks NA, so not end to end).
* random effects object: diagnose runs, checks intact.
* opaka quickstart: biology checks all pass, no catch warning; but opal_check on a default fit fails on max_gradient 0.0058 (> 1e-3) identically at 1f054a1, so not caused by this PR; "passes" not reproduced with my plain opal_fit.

No new findings.
