# Fill a missing length grid, document `wcpo_bet` as raw inputs (#357), and make `include` in the OSA table mean "has a residual" (#349)

Closes #357
Closes #349

One commit per issue.

## Changes

**#357: `get_data("wcpo_bet")`**

* `?get_data`, `?wcpo_bet_data` and `?wcpo_bet_parameters` say that these are raw MFCL inputs: they have no compositions, and the objective is not finite at the bundled `log_B0 = 12`. `?get_data` has a worked example (add the length and weight compositions, set the weight bins, start at `log_B0 = 15`) and points to `"opal_baseline"` for fitted examples. `?wcpo_bet_data` no longer lists elements the data do not hold (`n_index`, `lf_minbin`, `lf_maxbin`).
* A data list without `len_lower`, `len_upper` and `len_mid` now gets them from `len_bin_start`, `len_bin_width` and `n_len`, instead of failing with `object 'len_lower' not found`. This applies in `opal_obj()` (also from `opal_setup()`), `opal_update(data = )` and a stored, unbuilt object. The uniform grid comes from one function, which the 0.2.0 adapter now uses too.
* With only some of the three vectors: if both edges are given, `len_mid` is their midpoint (any grid). Otherwise the given vectors must lie on the uniform grid, and the rest are filled.
* A list that defines no grid is an error of class `opal_data_length_grid`, naming the fields and `prep_lf_data()`. It is in the message catalogue of `dev/CONFIG-SPEC.md`.

**#349: `opal_osa()`**

* `include` in the residual table is `TRUE` only where the row has a finite residual. It was also `TRUE` for constrained final bins, exhausted counts and numerical failures. `reason` is unchanged.
* The residual of an index row with a numerical failure is `NA`, as for compositions (it was `NaN` or infinite).
* `?opal_osa` and the assessment-tools article say what `include` and `reason` mean, and to filter on `include`.

## Numerical impact

None. No list that builds today changes, and the scientific contract stays v6. The OSA residuals, the SDNR summary (including `excluded` and `failures`) and the data of `plot_osa_residuals()` and `plot_osa_sdnr()` are the same as on `dev` for all three composition distributions.

## Verification

* Full test suite (`NOT_CRAN=true`): 13817 expectations, 0 failed, 0 errors, 21 skipped, 32 warnings.
* `R CMD check --no-manual --ignore-vignettes`: 0 errors, 0 warnings, 2 notes; its tests: 13721 passed, 0 failed, 24 skipped. The notes are not from this change: the worktree's `.git` file and `.renvignore`, and `head`/`tail` without an import in existing functions.
* The full suite and `R CMD check` ran on a2658c7f. After that only tests, comments and the `wcpo_bet_data` documentation changed; on the new head `test-length-grid.R` (42 expectations) and `test-opal-setup.R` (767) were run again: 0 failed, 2 skipped (both in `test-opal-setup.R`).
* Each new test fails with its fix reverted.
* The `?get_data` example was run in full, including the build.

## NEWS

* A model data list without `len_lower`, `len_upper` and `len_mid` gets them from `len_bin_start`, `len_bin_width` and `n_len` in `opal_obj()` and `opal_update()`, instead of failing when built. A list that does not define the grid is an error of class `opal_data_length_grid`. `get_data("wcpo_bet")` is documented as raw inputs, with an example of how to build them (#357).
* In the residual table of `opal_osa()`, `include` is `TRUE` only for rows that have a residual. Before, it was also `TRUE` for the constrained final bin, bins with exhausted counts and numerical failures. `reason` and the SDNR summary are unchanged. OSA results stored before 0.2.4 keep the old `include` until `opal_osa()` is run again (#349).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
