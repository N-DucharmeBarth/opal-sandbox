# 357-raw-inputs-osa-include: notes

* Base: `upstream/dev` b69f483b. Head: 81891f7a (was a2658c7f before the follow-ups).
* Commits: 19129c8b (#357), 81891f7a (#349). They share no file, so they can be cherry-picked separately.

## What changed

**#357**
* New `R/length-grid.R`: `.opal_uniform_length_grid()` (the code taken out of the adapter in `R/opal-legacy.R`, which now calls it) and `.opal_fill_length_grid()`.
* The fill is called in `opal_obj()` and `.opal_build()` (one line each in `R/opal-object.R`), `opal_update(data = )` (one line in `R/opal-lifecycle.R`) and `.opal_runtime_data()` (`R/lambdas.R`). The last is for `opal_rtmb()` on a stored, unbuilt object, which does not go through `opal_build()`.
* Docs: `get_data()`, `wcpo_bet_data`, `wcpo_bet_parameters`, two lines in `opal_obj()`. One new row in the CONFIG-SPEC message catalogue.
* `?wcpo_bet_data` checked against the object: removed `n_index`, `lf_minbin`, `lf_maxbin` and the `index` column of `cpue_data` (8 columns, not 9), 25 elements (not 26), and `A1`/`A2` are the growth reference ages.
* `test-opal-setup.R`: one comment corrected (it said `wcpo_bet` cannot run for lack of `len_lower`; the skip stays, because its bundled start is not finite).

**#349**
* `R/opal-residuals.R`: `include` is `reason == ""`, set after the residuals are known.
* A failed index residual is now `NA`, as for compositions; it was `NaN` or infinite.

## Decisions

* Some of the three grid vectors given:
  * both edges, no `len_mid`: `len_mid` is the mean of the edges, uniform grid or not. Such a list builds today when the midpoints are not read (weight and selectivity at age supplied), so it must not become an error;
  * any other combination: the given vectors must be on the uniform grid (tolerance 1e-8), then the rest are filled; else the classed error. Those lists fail today;
  * a complete grid is never checked or changed.
* Reading a stored object does not change it or fail: the grid is filled when it is built.
* `opal_setup()` still returns an unchanged legacy record as stored, without the grid; `opal_obj()` fills it.
* The issue's text says to add compositions with `prep_wf_data()`. Running it showed that the raw list also lacks the weight bins (`wt_bin_start`, `wt_bin_width`, `n_wt`), so the docs and the example set them, as `bet.qmd` does.

## Readers of `include` (#349 sweep)

* SDNR summary (`excluded`, `failures`, `n`): counts `reason` and finite residuals. Unchanged.
* `plot_osa_residuals()`, `plot_osa_sdnr()`: filter on finite residuals / use the summary. Unchanged.
* `plot_composition()` and the rounding message use the per-row flag of `.opal_composition_rows()`, not the table. Unchanged, on purpose: a fitted row is still a fitted row.
* Vignettes and `bet.qmd`: use `is.finite(residual)` or the summary. Unchanged.
* So no count or plot was wrong; only the table's `include` was. Checked against `dev` on the test fixture, three distributions with exhausted counts: summary, every other residual column and the built plot data are equal.

## Verification

* Full test suite (`NOT_CRAN=true`): 13817 expectations, 0 failed, 0 errors, 21 skipped, 32 warnings.
* `R CMD check --no-manual --ignore-vignettes`: 0 errors, 0 warnings, 2 notes; its tests: 13721 passed, 0 failed, 24 skipped. The notes are not from this change: the worktree's `.git` file and `.renvignore`, and `head`/`tail` without an import in existing functions.
* The full suite and `R CMD check` ran on a2658c7f. After that only tests, comments and the `wcpo_bet_data` documentation changed; on the new head `test-length-grid.R` (42 expectations) and `test-opal-setup.R` (767) were run again: 0 failed, 2 skipped (both in `test-opal-setup.R`).
* Tests fail with the fix reverted: `test-length-grid.R` with each of the four calls removed in turn, and with the fill disabled; the first new OSA test and the numerical-failure test on the old `opal-residuals.R` (28 failed expectations).
* `?get_data` example run in full, including the build in `\donttest{}`.

## Merge check

`git merge-tree --write-tree` of the head, clean with each: `337-followup` 76106542, `347-setup-start-messages` c32965f4, `350-attach-retry` 3dd4f8a3.

## Open questions

* None. `inst/extdata/assessment_example.rds` keeps its old `include` (48 of 192 rows are `TRUE` without a residual); decided not to refresh it here, and the NEWS entry says so for stored results.
* `test-length-grid.R` takes about 12 s locally (`wcpo_bet` cut to 24 steps). `_test-times.csv` needs its row from the PR's `test-times` artifact.
