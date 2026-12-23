# Brief: port of the 0.2.4 wave to `main`

Read first: `release/plan.md`, `release/port-notes.md`, `README.md` ("Release" and the #338 line), `worker-rules.md`, `prs/*/pr-draft.md` of 356, 357 and 359, and how 0.2.3 did it: `orchestration/opal-0.2.3-maintenance/release/{brief,notes}.md` (sandbox `origin/main`). #338: `issue-draft-29-*` in `orchestration/opal-0.2.3-maintenance/` and `orchestration/opal-milestone-1/prs/338-cleanup/`.

Worktree: `/home/user/opal-rel`, branch `release-0.2.4` from `upstream/main` 898a3853. Push that branch to the fork only.

## Commits, in this order
1. `git cherry-pick -m 1 -x` of 8a046d15 (PR 370), c0128cf5 (PR 372), 1e212697 (PR 374).
2. One release-only commit: `R/conditions.R`, messages without the new configuration's names, tests that do not need stage 1a, whatever else `main` needs.
3. #338, by hand from b69f483b (PR 346): only its points that are about `main`'s own code.
4. Help sentences, one commit of their own (they may change or go):
   * `opal_check()` message and help (#358): integrated or sampled deviations need 1, or 1/m for one that m steps or ages share. This one is certain.
   * `?opal_build` or where `simulate()` is described on `main`: multinomial sample sizes are cut to whole numbers (`release/simulate-sample-sizes.md`).
   * `?methot_taylor_ramp`, `?opal_bias_adjust` (#377): a penalised fit underestimates sigma_R when it is estimated; fix it where you can. Check on a bundled model that this is so in opal, and give the numbers in the notes.
   * `?prep_lf_data`, `?prep_wf_data`: `tails = "truncate"` pools observed fish outside the size range into the end bins but drops the predicted ones, so the end bins compare different things; `"accumulate"`, the default, is not affected. Check it in the code and with a small example.

No version, NEWS or README change: that commit waits. Write the NEWS section as `release/news-draft.md` instead, for users of 0.2.3 (nothing about stage 1a). #369 is added later as the last piece.

## Rules
* **Nothing that prepares, builds, fits, reads or loads with 0.2.3 may be refused.** #338 and #372 added refusals on dev: port a check only where the input already failed on 0.2.3, or as a warning. List each such decision.
* No fitted value changes. Contract v6.
* A clean cherry-pick proves nothing. Search R, man, tests, vignettes and NAMESPACE for functions, arguments and data that exist only on dev (`.opal_abort`, `.opal_inform`, `.opal_warn`, `.opal_enumerate`, `opal_setup`, `opal_config`, `parameter_values`, `weights(`, `opal_from_legacy`, `init_from`, `CONFIG-SPEC`, `baseline_obj`, `opal_baseline_bounds`, issue texts naming them). Also list every global function that the ported code calls and `main` does not define (`codetools::checkUsageNamespace()` or R CMD check's note).
* Compare each ported file with dev's and explain every difference in `release/notes.md`.

## Checks
1. Full suite (`NOT_CRAN=true`), extended tests included, one R process at a time.
2. R CMD check without vignettes: 0 errors, 0 warnings, the notes of `main`.
3. Against an installed 0.2.3 in your own library: objective and gradient of every bundled model identical; every stored fit reads and evaluates the same; default fits of opakapaka start and end the same; the exported functions of 0.2.3 all exist with the same arguments (new ones at the end).
4. `roxygenise()` leaves no change.

Notes in `release/notes.md`: commits, conflicts and how each was resolved, what was left out and why, decisions, checks with real counts, open questions.
