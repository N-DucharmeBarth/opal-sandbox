# Raw wcpo_bet inputs and missing length grids (#357); include flag of opal_osa() residuals (#349)

Closes #357
Closes #349

Commits: one per issue, the spec tests for #349, and the fixes of two reviews.

## Changes

**#357: `get_data("wcpo_bet")`**

* `?get_data`, `?wcpo_bet_data` and `?wcpo_bet_parameters` say that these are raw MFCL inputs: they have no compositions, and the objective is not finite at the bundled `log_B0 = 12`. `?get_data` has a worked example (add the length and weight compositions, set the weight bins, start at `log_B0 = 15`) and points to `"opal_baseline"` for fitted examples. `?wcpo_bet_data` no longer lists elements the data do not hold (`n_index`, `lf_minbin`, `lf_maxbin`).
* `?get_data` says that only `"opal_baseline"` is ready for `opal_obj()`. #357 also calls `"opakapaka"` ready, but it is not: its lists do not build as they are. The help points to `opaka_quickstart_inputs()`.
* A data list without `len_lower`, `len_upper` and `len_mid` now gets them from `len_bin_start`, `len_bin_width` and `n_len`, instead of failing with `object 'len_lower' not found`. This applies in `opal_obj()` (also from `opal_setup()`), `opal_update(data = )` and a stored, unbuilt object. The uniform grid comes from one function, which the 0.2.0 adapter now uses too.
* With only some of the three vectors: if both edges are given, `len_mid` is their midpoint (any grid). If the edges do not agree with each other or with `n_len`, or `n_len` is not a number of bins, the list is left as it is. If an edge vector is absent, the given vectors must lie on the uniform grid, and the rest are filled.
* A list that lacks an edge vector and does not define the grid is an error of class `opal_data_length_grid`, naming the fields and `prep_lf_data()`. It is in the message catalogue of `dev/CONFIG-SPEC.md`.
* `opal_from_legacy()` refuses (class `opal_legacy_not_imported`) every list whose length vectors are not the uniform grid of the three fields, or whose fields define no grid. It checked `len_mid` only, so a list with other edges was imported on the wrong lengths. The import is new since 0.2.3.
* `opal_setup()` reports a configuration without a length grid as a setup problem (`setup_setting`), with the calls that set the grid, instead of stopping with a raw R error.
* `?opaka_data` and `?opaka_parameters` say that they are raw inputs, and what `opaka_quickstart_inputs()` changes to make a model from them. Older statements that did not match the objects are corrected (CPUE table and standard errors, priors, parameter values).

**#349: `opal_osa()`**

* `include` in the residual table is `TRUE` only where the row has a finite residual. It was also `TRUE` for constrained final bins, exhausted counts and numerical failures. `reason` is unchanged.
* The residual of an index row with a numerical failure is `NA`, as for compositions (it was `NaN` or infinite).
* `?opal_osa` and the assessment-tools article say what `include` and `reason` mean, and to filter on `include`. `?opal_osa` also says that results stored before 0.2.4 keep the old `include`.

## Numerical impact

No objective value changes, and the scientific contract stays v6. The OSA residuals, the SDNR summary (including `excluded` and `failures`) and the data of `plot_osa_residuals()` and `plot_osa_sdnr()` are the same as on `dev` for all three composition distributions.

No list that builds today is refused by `opal_obj()`. `opal_from_legacy()` now refuses some lists that it imports on `dev`: those with other edges than the uniform grid. One thing changes for a list without `len_mid` that builds today (possible only with weight and selectivity at age supplied): for a stored fit of such a list, `opal_update(x, data = x$data)` adds `len_mid`, so the data differ and the fit is cleared. Before, the fit was kept. `?opal_update` says so.

The engine used to take a grid vector missing from the list from a variable of the same name in the user's workspace, if there was one. Such a list gave an objective that depended on the session; it now gets its own grid.

## Verification

R 4.6.2.

* The head, 5908d4a2, is on `dev` 3c0a5322 (with #354). Ten test files on the length grid, the import, setup, OSA residuals and fit outputs pass there: 2765 expectations, 0 failed, 5 skipped.
* Full test suite (`NOT_CRAN=true`) before the rebase: 14712 expectations passed, 0 failed, 20 skipped, on this branch merged with `dev` 0163d856, #354, #356 and #359. For this branch and `dev` 0163d856 alone: 14056 passed, 0 failed, 20 skipped.
* `R CMD check --no-manual --ignore-vignettes`: (both before the rebase) with tests at c418504d and without tests at 1b64fd0f, after the review fixes: 0 errors, 0 warnings, 2 notes. The notes are not from this change: `.renvignore`, and `head`/`tail` without an import in existing functions.
* A reviewer built 23 list variants and three stored fits at `dev` b69f483b and with the changes: all that built still build, with the same objective.
* The new tests fail without the behaviour they cover, except the two "SDNR summary does not change" tests, which guard against regressions and pass on `dev` too.
* The `?get_data` example was run in full, including the build.

## NEWS

* A model data list without `len_lower`, `len_upper` and `len_mid` gets them from `len_bin_start`, `len_bin_width` and `n_len` in `opal_obj()` and `opal_update()`, instead of failing when built. A list that lacks an edge vector and does not define the grid is an error of class `opal_data_length_grid`. A stored fit made without `len_mid` is cleared when `opal_update(data = )` fills it. `get_data("wcpo_bet")` is documented as raw inputs, with an example of how to build them. The help of `opaka_data` and `opaka_parameters` is corrected to match the objects (#357).
* In the residual table of `opal_osa()`, `include` is `TRUE` only for rows that have a residual. Before, it was also `TRUE` for the constrained final bin, bins with exhausted counts and numerical failures. `reason` and the SDNR summary are unchanged. OSA results stored before 0.2.4 keep the old `include` until `opal_osa()` is run again (#349).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
