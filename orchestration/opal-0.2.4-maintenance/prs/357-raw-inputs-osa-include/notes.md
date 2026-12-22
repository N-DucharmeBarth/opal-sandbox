# 357-raw-inputs-osa-include: notes

* Base: `upstream/dev` b69f483b. PR head c418504d; review fixes at 5b0bbd05 on `tmp-357-review-fixes` (one commit on c418504d).
* Commits: 19129c8b (#357), 81891f7a (#349), c418504d (#349 spec tests), 5b0bbd05 (review fixes, both issues), a4654576 (comment). Gemini fixes: 1b64fd0f on `tmp-357-gemini-fixes`, one commit on a4654576.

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
  * both edges, no `len_mid`: `len_mid` is the mean of the edges, uniform grid or not. When the edges do not agree with each other or with `n_len`, the list is left as it is. Such a list builds today when the midpoints are not read (weight and selectivity at age supplied), so it must not become an error;
  * any other combination: the given vectors must be on the uniform grid (tolerance 1e-8), then the rest are filled; else the classed error. Those lists fail today;
  * a complete grid is never checked or changed.
* Reading a stored object does not change it or fail: the grid is filled when it is built.
* `opal_setup()` still returns an unchanged legacy record as stored, without the grid; `opal_obj()` fills it.
* The issue's text says to add compositions with `prep_wf_data()`. Running it showed that the raw list also lacks the weight bins (`wt_bin_start`, `wt_bin_width`, `n_wt`), so the docs and the example set them, as `bet.qmd` does.

## Review fixes (5b0bbd05)

* S1: only `"opal_baseline"` is called ready. No new test: `test-opal-baseline.R` already builds it, from the bundled lists ("the bundled model reproduces the SC22 objective at its stored estimates") and from `get_data("opal_baseline")` ("an edited copy of the bundled data keeps its four indices (S2)").
* S2: the article reference is dropped; the other two help pages had none.
* S4: test of a complete, off-grid list (vectors and objective); the mocked index failure is `Inf`. Each fails with its behaviour removed.
* N1, N2 (as corrected in the triage): nothing that builds today is refused. Without `len_mid` and with edges that do not agree, the list is left alone, with a test on both cases (`len_upper` too long, `n_len` off by one); it fails with the earlier version, which refused them. One exception stays in the PR text: a stored fit of a list without `len_mid` is cleared when the same data are supplied again.
* N3, N4: help of `opal_update()`, `opal_build()` and `wcpo_bet_parameters` (`log_L2` is the length at age 40; the example comment too).
* S3 (port to `main`) is not here.

## Gemini fixes (1b64fd0f)

* All findings were reproduced at a4654576 first.
* B1: the import checks the three fields and then every given vector against the uniform grid. This refuses the same lists as a check of a filled copy (absent vectors are filled from the uniform grid only when the given ones are on it, and midpoints of right edges are right), without a copy. The checks are shared with the fill (`.opal_length_grid_fields()`, `.opal_length_grid_off()`).
* S1: reported under `setup_setting` (no new id), next to `n_age`. Not reported when a length selectivity version is present, because `setup_selectivity_no_grid` then reports it.
* S2: `n_len` as a function is still refused by `opal_obj()` ("non-portable state"), as at b69f483b; `numeric(0)`, `NA` and `c(3, 3)` fail at build with the same errors as there; `"3"` and `list(3L)` build as there.
* S3: confirmed on a fit written by b69f483b: `opal_update(x, data = x$data)` keeps it there and clears it here.
* S3 and N4 tests pass at a4654576 (they test behaviour it already had). They fail with the fill removed from `opal_update()`, and from `.opal_build()` and `.opal_runtime_data()` together.
* Not changed, found while checking N2: `?opaka_data` and `?opaka_parameters` have older wrong statements: 22 elements (26), a data.table of 8 columns (tibble, 9), standard errors 0.2 and 0.15 (0.0001), priors "none" (normal, 0 and 0.2), and parameter values that differ in the second or third digit (`log_B0` 5.656, is 5.676; `log_cpue_q`, `par_sel`). Both also have the lost braces of N3.

## Readers of `include` (#349 sweep)

* SDNR summary (`excluded`, `failures`, `n`): counts `reason` and finite residuals. Unchanged.
* `plot_osa_residuals()`, `plot_osa_sdnr()`: filter on finite residuals / use the summary. Unchanged.
* `plot_composition()` and the rounding message use the per-row flag of `.opal_composition_rows()`, not the table. Unchanged, on purpose: a fitted row is still a fitted row.
* Vignettes and `bet.qmd`: use `is.finite(residual)` or the summary. Unchanged.
* So no count or plot was wrong; only the table's `include` was. Checked against `dev` on the test fixture, three distributions with exhausted counts: summary, every other residual column and the built plot data are equal.

## Verification

* Full test suite (`NOT_CRAN=true`) at c418504d: 13931 expectations, 0 failed, 0 errors, 20 skipped, 36 warnings.
* `R CMD check --no-manual --ignore-vignettes` at c418504d: 0 errors, 0 warnings, 2 notes; its tests (without `NOT_CRAN`): 13132 passed, 0 failed, 89 skipped. The notes are not from this change: `.renvignore`, and `head`/`tail` without an import in existing functions.
* At 5b0bbd05, after the review fixes: `test-length-grid.R` 52 expectations and `test-osa-residuals.R` 157, 0 failed; `R CMD check` without tests: 0 errors, 0 warnings, 2 notes. The full suite was not run again.
* Tests fail with the fix reverted: `test-length-grid.R` with each of the four calls removed in turn, and with the fill disabled; the first new OSA test and the numerical-failure test on the old `opal-residuals.R` (28 failed expectations).
* `?get_data` example run in full, including the build in `\donttest{}`.

## Merge check

`git merge-tree --write-tree` of 5b0bbd05, clean with each: `337-followup` 05256d34, `347-setup-start-messages` df3bee12, `350-attach-retry` f8adf92b.

Of 1b64fd0f: clean with `upstream/dev` 0163d856, `356-recruitment-deviations` bc545787, `tmp-356-gemini-fixes` 7204ac15 and `359-bias-adjustment` c6fe6d5f. One conflict with `347-setup-start-messages` ad91297e, in the `legacy_not_imported` row of `dev/CONFIG-SPEC.md`: take 347's `n_season` text and the two length-grid texts of this branch.

## Open questions

* None. `inst/extdata/assessment_example.rds` keeps its old `include` (48 of 192 rows are `TRUE` without a residual); decided not to refresh it here, and the NEWS entry says so for stored results.
* `test-length-grid.R` takes about 12 s locally (`wcpo_bet` cut to 24 steps). `_test-times.csv` needs its row from the PR's `test-times` artifact.
