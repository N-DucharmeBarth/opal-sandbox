# #322 biology check of invalid observed catch: worker brief (0.2.3 orchestrator, 2026-12-17)

Issue: upstream #322, text in `../../issue-draft-25-biology-check-invalid-catch.md`.
Base: upstream `dev` b264781. Fork branch `322-biology-invalid-catch`.
Code: `.opal_diagnose_report()` in `R/opal-validation.R`; its callers `opal_diagnose()`, `.opal_check_draws()` (same file), `R/opal-lifecycle.R` ~830 (`opal_check()` metrics) and `R/opal-reference-points.R` ~56. Tests: `tests/testthat/test-biological-validation.R`.

## Decisions (orchestrator defaults; proceed with them)
1. `max_relative_catch_error` is computed over valid observed cells only (finite and >= 0), with the dimension check kept; if no valid cell exists it stays `Inf`/fails as now.
2. New named check `catch_observations_valid`. Invalid cells (negative, NA, NaN, Inf) are listed with fleet, step (year/season index as the engine uses it) and value. The message suggests MFCL's `-1` code when the value is -1, says the model fishes it as zero (true only for values the engine's `> 0` test treats as zero; check what NA and Inf actually do in `R/dynamics.R` and say the truth), and says to set it to 0.
3. It **warns, not fails**: `passes` ignores it. Find how the result reports a warning-level item (e.g. a `warnings` element, or how `opal_check()` already reports "converged at bounds" warnings from PR 292) and reuse that pattern; do not invent a second one. If the engine does not fish NA/Inf as zero (e.g. they make the objective NaN), those fail instead: say which in notes.
4. Check `.opal_validation_version`: if stored validation records or saved fits (contract v6, `opal_read()`) compare the check names or shape, say whether a version bump is needed and why; bump only if required.

## Checks before reporting ready
* Contract sweep: every consumer of the result's `checks`/`metrics` (opal_check, print/summary, reference points, MCMC draw check `.opal_check_draws` which turns failed check names into reasons) still works; a warning must not become a draw failure reason.
* Tests: a -1, an NA and an Inf each give the new item naming fleet and step; valid data unchanged; the bundled `wcpo_bet` model (which holds the -1 at fleet 12, step 265) now passes `catch_reconstruction` (if it is cheap to build; otherwise a small model with an edited cell). Each new test fails with the change reverted.
* Run the full suite with `NOT_CRAN=true` and `OPAL_SOURCE_ROOT` set, and `R CMD check`, once.

## Rules
* Do not edit `NEWS.md`; put the NEWS entry in `pr-draft.md`.
* Push only `322-biology-invalid-catch` to the fork (origin). Never push to upstream, the fork's dev/main, or other branches. Push the PR branch only before the pre-PR review; fixes after any review go to `tmp-322-*` branches.
* Write `notes.md` (base, head, verification, decisions, design questions) and `pr-draft.md` (title, body with "Closes #322"-free text, NEWS entry) in this folder; the orchestrator commits them.
* No `code-review` skill runs. Do not touch milestone 1 work.
