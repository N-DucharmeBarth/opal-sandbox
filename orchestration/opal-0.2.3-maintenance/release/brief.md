# 0.2.3 release: worker brief (orchestrator, 2026-12-17)

Template: the 0.2.2 release (`orchestration/opal-0.2.2-maintenance/release/notes.md` and `release-pr-draft.md` on sandbox branch `claude/opal-0.2.2-maintenance`; devlog `devlog/nico/2026-12-17-opal-0.2.2-released.md`). Read them first.

Base: upstream `main` b9c12b4 (v0.2.2). Branch `release-0.2.3` (fork).

## Content
* `git cherry-pick -m 1 -x 8a1ab74` (PR 330, #322) and then `git cherry-pick -m 1 -x 5911102` (PR 331, #328).
* main is 0.2.2 and lacks stage 1a: no `dev/CONFIG-SPEC.md`, no `R/conditions.R`/`.opal_abort()`, and PR 324's new `opal_baseline` (main's still holds MFCL's -1 at fleet 12, step 265; no `opal_baseline_bounds`). Expect release-only adaptations; each goes in ONE separate commit "Release-only: ..." after the cherry-picks (as 0.2.2 did for `parameter_values()`), listed in notes.md with the reason:
  * drop the CONFIG-SPEC 9.1 row (file absent on main);
  * the classed error `opal_data_catch_invalid`: keep the same class vector users see on dev (check what `.opal_abort("data_catch_invalid", ...)` produces on dev: class names, message) using main's existing error style, so code written against 0.2.3 works on 0.2.4/dev;
  * tests that depend on dev-only fixtures or helpers (opal_baseline without the -1 -> on main it warns like wcpo_bet; `baseline_obj()`; `.opal_bundled_model_aliases()` must match main's `.resolve_bundled_model()` aliases);
  * anything else dev-only that leaks in (no stage 1a function, argument or advice may appear in 0.2.3).
* Release commit: DESCRIPTION Version 0.2.3; NEWS.md `# opal 0.2.3` section from the two PR texts (`../prs/322-biology-invalid-catch/pr-body.md`, `../prs/328-fit-check-failure-paths/pr-body.md`, NEWS parts only, adapted to what main actually has), including the note completing 0.2.2's #284 entry; README version mentions as 0.2.2 did.
* Model contract unchanged (v6); 0.2.2-saved fits must read and refit identically (check with the extdata fits and one saved under main).

## Verification
Full suite (NOT_CRAN=true, OPAL_SOURCE_ROOT set) and `_R_CHECK_FORCE_SUGGESTS_=false R CMD check --no-manual`; roxygenise and confirm NAMESPACE/man unchanged after the release commit. Diff `upstream/main..release-0.2.3` against `80a27ec..5911102` (the two PRs on dev) and explain every difference in notes.md.

## Rules
Push only `release-0.2.3` to the fork. Never push main/dev or upstream. Write `notes.md` (commit table as 0.2.2's) and `release-pr-draft.md` (title, body; start the body with the two attribution lines from `../prs/328-fit-check-failure-paths/pr-body.md` and end with its footer) in this folder; do not commit in the sandbox.
