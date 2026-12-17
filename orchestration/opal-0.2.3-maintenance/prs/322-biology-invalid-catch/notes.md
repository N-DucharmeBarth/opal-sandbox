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
