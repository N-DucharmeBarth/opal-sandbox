# opal 0.2.3 release prep: notes

Fork branch `release-0.2.3` (N-DucharmeBarth/opal), head `c9c1637`, base `upstream/main` b9c12b4 (v0.2.2). Nothing else pushed, no PR, no tag.

## Commits

| Commit | What |
|---|---|
| cf592ca | cherry-pick `-m 1 -x` of 8a1ab74 (PR 330, #322) |
| adaf9db | cherry-pick `-m 1 -x` of 5911102 (PR 331, #328) |
| 45c3bfa | Release-only: classed catch error without conditions.R; bundled-model tests for main |
| c9c1637 | release: DESCRIPTION 0.2.3, NEWS 0.2.3, README.Rmd/README.md |

## Conflicts (cherry-picks) and resolutions

* PR 330: one modify/delete conflict, `dev/CONFIG-SPEC.md` (PR edits the 9.1 row; file absent on main). Resolved by `git rm` (row dropped, as the brief says), in the cherry-pick commit.
* PR 331, `R/get-data.R`: dev's PR diff is based on a `.resolve_bundled_model(model, data, fn)` that raises `.opal_abort("fn_option", ...)`; main has the plain `stop()` version without `fn`. Kept main's resolver (no `fn`, `stop(call. = FALSE)`) and took only the PR's change: the alias vector moved into `.opal_bundled_model_aliases()`.
* PR 331, `R/opal-io.R`: main's `opal_read()` still has the old inline remedy (no bundled-alias handling, `m <- ...` absent); dev's pre-PR had that handling from earlier work. Took the PR's version (the `.opal_read_check_args()` helper, legacy-fit check, alias list). Result is identical to dev's file. Consequence: on 0.2.3 the recovery example also keeps `model` for bundled aliases, as the PR's NEWS says.

## Release-only changes (45c3bfa, one commit)

1. `R/opal-validation.R`: `.opal_validate_catch_observations()` raises the error with `stop(structure(list(message, call = NULL, id = "data_catch_invalid"), class = c("opal_data_catch_invalid", "opal_condition", "error", "condition")))`. Dev's `.opal_condition()`/`.opal_abort()` produce exactly this class vector, `id` field, NULL call and message; main has no `R/conditions.R`. Test added pinning class vector, `id` and NULL call.
2. `tests/testthat/test-biological-validation.R`: dev's `wcpo_bet_runnable_object()` needs `opal_setup()`/`opal_from_legacy()` (stage 1a) and `baseline_obj()` is dev-only. Replaced by: the -1 at fleet 12, step 265 of both bundled `get_data()` models (`issues`, warning text); and the slow `opal_diagnose()` of `opal_baseline` built with `opal_obj(data, parameters, map, model = "baseline")`, which on main still holds the -1 and so passes with one warning (like wcpo_bet on dev). The "opal_baseline has none" assertions are dropped (#324 is dev-only).
3. `R/get-data.R`: no `fn` argument (see conflicts).

No other dev-only code: grep of R/man/tests/NAMESPACE finds no `opal_setup`, `opal_config`, `parameter_values`, `.opal_abort`, `CONFIG-SPEC`, `baseline_obj`, `opal_baseline_bounds`. NAMESPACE and man unchanged by `roxygenise` after the release commit; NAMESPACE has no change at all.

## Release diff vs the dev PRs (`80a27ec..5911102`)

* Identical files: `R/opal-io.R`, `R/opal-mcmc.R`, `man/opal_diagnose.Rd`, `test-blas-check.R`, `test-converged-at-bounds.R`, `test-makeadfun-args-reserved.R`. `R/opal-lifecycle.R`, `R/opal-object.R`, `man/opal_check.Rd`, `man/opal_obj.Rd`, `man/opal_update.Rd`: the PR hunks are identical (`diff` of the two diffs' changed lines is empty); whole files differ from dev only by stage 1a.
* `dev/CONFIG-SPEC.md`: absent on main (dropped).
* `R/get-data.R`: no `fn`/`.opal_abort` (above); alias helper identical.
* `R/opal-validation.R`: only the error construction (above).
* `test-biological-validation.R`: bundled-model tests and class-vector test (above); rest identical.
* Added by the release: DESCRIPTION, NEWS.md, README.Rmd, README.md.

## NEWS

0.2.3 section: milestone intro, then Bug fixes with the #322 entry (from the PR's NEWS; "and so `opal_setup()`" dropped; added that the bundled `opal_baseline` and `wcpo_bet` data hold the -1 at fleet 12, step 265), the #328 entry and the #284-completion entry (verbatim from the PR 331 text). Version numbers in README as 0.2.2 did. Model contract stays `opal_model_contract_v6`.

## Verification (R 4.6.2, NOT_CRAN=true, OPAL_SOURCE_ROOT set, private library /tmp/librel)

* Touched test files via `devtools::test()` (biological-validation, blas-check, converged-at-bounds, makeadfun-args-reserved, data-accessors): 0 failures.
* `R CMD check --no-manual --ignore-vignettes` (`_R_CHECK_FORCE_SUGGESTS_=false`) on the built tarball (c9c1637): 0 errors, 0 warnings, 2 NOTEs (hidden `.renvignore`; `head`/`tail` global functions), both already on main. Suite inside: FAIL 0, WARN 32, SKIP 7, PASS 5560.
* `roxygen2::roxygenise()`: no change to NAMESPACE or man.
* Compatibility: extdata `opal_obj` fits (assessment_example, io_yft_age_sf_fit, opaka_quickstart_fit) read; the other extdata rds files give "Invalid or modified Opal file payload" on both 0.2.2 and 0.2.3 (not opal files). An opakapaka fit saved with 0.2.2 (`/tmp/main022-fit.rds`) reads on 0.2.3 and refits to the same objective, 1832.41212838113, as the stored one (both versions).
* Release review (Opus, 18:45Z) S2: R/opal-io.R is dev's file = PR 331 + eb25e1d (#321) alias guard; on 0.2.x it only drops a non-bundled model label from the recovery example (harmless). Documented in release-pr-draft.md; code kept (avoids a main-into-dev conflict).
