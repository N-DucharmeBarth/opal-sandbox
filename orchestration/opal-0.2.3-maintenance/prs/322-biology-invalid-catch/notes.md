# #322 notes
Base: upstream/dev b264781. Head: 8f01760 (branch `322-biology-invalid-catch`, pushed after final checks).

## Decisions
* Engine behaviour probed on a small model: -1 gives the same objective as 0 (fished as zero); NA/NaN error "missing value where TRUE/FALSE needed"; Inf "Initial objective or gradient is not finite". So negative -> warning; NA/NaN/Inf -> fail `catch_observations_valid`.
* Warning mechanism: no existing `warnings` element existed; the "converged at bounds" pattern is a `warning()` in `opal_check()` from record metrics. Reused: result of `.opal_diagnose_report()` gains `warnings` (character) and `invalid_catch`; `opal_check()` calls `warning(call. = FALSE)` for them (fit and mcmc scope). `checks` holds only pass/fail items so `.opal_check_draws()` reasons are unaffected; its result carries `warnings` once from the data.
* Step = (year-1)*n_season + season, also year and season reported.
* Validation version stays v3: the changes add names/elements only; no consumer compares them. Stored v3 records that failed because of a -1 would say failed until re-checked (a record that passed cannot change). A bump would mark all stored validations stale.
* wcpo_bet not tested directly: the bundled legacy data need the legacy conversion path (`opal_obj` alone fails with `len_lower`), too costly; tests use a small model with an edited cell.

## Design questions
* Bump `.opal_validation_version` to v4 so stored v3 failures for -1 data become stale? Left unbumped.
* The orchestrator's brief asked to confirm wcpo_bet now passes `catch_reconstruction`; not run end to end.

## Review fixes (branch tmp-322-review-fixes, from 8f01760)
* S1: kinds "negative" (warns), "negative-changes-fleet" (sum(pmax(x,0)) > 0 and sum(x) <= 0 for the fleet; fails `catch_observations_valid`), "non-finite" (fails). Messages say why and are conditional. Rd, comments, NEWS reworded. Tests: tiny-fleet unit test and the reviewer's opaka case (objective differs between 0 and -1).
* S2: `.opal_validate_catch_observations()` in `opal_obj()` (also covers `opal_setup()` objects) and `opal_update(data = )`: `.opal_abort("data_catch_invalid")` (class `opal_data_catch_invalid`, convention of `.opal_abort`), first 5 cells with fleet/year/season/step/value. Biology-check handling kept as fallback. No bundled data (io_yft, opaka, opal_baseline, wcpo_bet, extdata fit) or dev/ script has non-finite catch (checked). CONFIG-SPEC §9 not edited: `test-opal-setup-catalogue.R` requires every spec id to be a setup message tested there, and `data_catch_invalid` is not one (a row made that test fail, reverted).
* Nits: "and N more" replaces "; ..."; `invalid_catch` row names reset; `opal_check()` docs mention the warning and stale records.
* D2 stays: no version bump; NEWS sentence on re-running `opal_check()`.

## Rebase onto dev 80a27ec (after PR 324), branch tmp-322-rebased
* Clean rebase. PR 324 set the -1 (fleet 12, step 265) to 0 in `opal_baseline` (wcpo_bet_data keeps it), so `opal_baseline` no longer holds the -1: it has no `invalid_catch`, no warning, passes the biology check. The earlier statement that opal_baseline carries the -1 no longer applies.
* test-biological-validation.R: the opal_baseline half of the slow test now diagnoses `baseline_obj()` (cached helper) and expects zero invalid catch, no warnings, passes. The wcpo_bet test (fleet 12 warning, passes `catch_reconstruction`) is unchanged; it still needs `prep_lf_data`/`log_B0 = 15` since the raw MFCL data go through the legacy path. Still under `skip_on_cran()`.

## Gemini round (branch tmp-322-gemini-fixes; fix commit before the CONFIG-SPEC-only spec-row commit, which stays last)
* S1: `.opal_catch_numeric()` converts a logical array to double (any other non-numeric array becomes all NA); `.opal_catch_observation_issues()` and the biology check use it, so `array(NA, dim)` gives `data_catch_invalid` in `opal_obj()`/`opal_update()` and fails `catch_observations_valid` (and `catch_reconstruction`, Inf). Logical FALSE is a valid zero catch. The spec row needed no change (NA is covered).
* S2: `opal_check()` calls `warning()` once per catch message (loop), no more glued text.
* S3: negative cells of kind `negative` are compared with target 0 in `catch_reconstruction`; all -1 gives error 0 and passes, same as zeros. Cells of kind `negative-changes-fleet` and non-finite cells stay excluded (the check fails anyway). Inf only when no cell is comparable.
  * Changed assertion (the one S3 requires): "all-invalid array stays Inf" now sets the array to `NA_real_` instead of -1 (test renamed "all-NA").
* N1: tests loop over c(NA, NaN, Inf, -Inf); docs say "infinite".
* N2: singular/plural wording (`1 cell`/`n cells`, `fleet 1`/`fleets 1, 2`, `this cell`/`these cells`, `set it`/`set them`); one cell format `fleet f, year y, season s, step t: value` (`.opal_catch_cells()`) in warnings and error. Assertions updated to the new text, not loosened (each edited string is as specific): `"fleet 1, step 2 (year 2, season 1)"` -> `"fleet 1, year 2, season 1, step 2: "`; `"...fleet 1, step 2"` -> `"...fleet 1, year 2, season 1, step 2"` (two places); `"set them to 0"` -> `"set it to 0"` and `"with these cells at 0"` -> `"with this cell at 0"` (single-cell cases). The spec row keeps `cell(s)` as a template.
* N3: `?opal_obj`, `?opal_update` name `opal_data_catch_invalid` (id `data_catch_invalid`); `?opal_diagnose` says year/season are 1-based indices.
* N4: `stringsAsFactors = FALSE`; per-draw recompute left. No test can fail without it on R >= 4 (the default is already FALSE); the test asserts the kind column is character.
* Each new test was checked to fail with its fix reverted (S1: 4 failures, S2: 1, S3: 3; plural wording tests fail against the old text).
