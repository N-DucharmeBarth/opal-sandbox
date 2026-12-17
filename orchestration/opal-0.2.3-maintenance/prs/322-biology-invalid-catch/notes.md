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
