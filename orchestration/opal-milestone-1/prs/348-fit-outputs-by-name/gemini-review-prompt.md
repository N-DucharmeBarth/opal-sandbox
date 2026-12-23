You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change, push or comment on anything.

Use R 4.6.2 (the version opal's CI uses). On Windows Rscript is usually not on the PATH; look in "$LOCALAPPDATA/Programs/R" and "C:\Program Files\R". If you do not find R 4.6.2, say so.

Setup (Git Bash):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-348 && cd opal-review-348
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-348-review-fixes
  git checkout --detach a2352e6794f3ad0b90d54bb8f6888bd34e4d58b3        # stop and say so if this commit is not there
  git diff b2fa93c0...HEAD            # the change, issue #348
If packages are missing, restore the project's library as .github/CONTRIBUTING.md describes. Tests of the change, a few minutes (set NOT_CRAN, or many are skipped):
  NOT_CRAN=true "$RSCRIPT" -e "testthat::test_local(filter = '^(outputs-by-name|spec-348|selectivity-units|opal-setup-catalogue|osa-residuals)')"
Read the diff in full with the code around it, plus dev/DESIGN.md sections 2 and 5 to 7 and dev/CONFIG-SPEC.md 4.2, 5.9, 5.12a and 9. Read the pull request's text only after you have written your own findings. Reproduce every claim you make.

What it does: after a fit, opal speaks the names and units of the configuration. `opal_estimates()` returns one row per estimate of every parameter block (label, table keys, unit, value, standard error, effect, shared, at_bound, origin, engine name). Bound warnings, `summary()`, `opal_compare()`, residual tables and plots, `plot_composition()` and `opal_catchability()` use fleet, index and version names and calendar years. Age-based selectivity slots are `a50`, `a95_minus_a50` and so on. The catalogue test covers every condition id.

Intended decisions (do not report them as bugs, but do report code that does not implement them):
1. No objective, gradient, stored value or contract changes. Objects without a configuration record keep their engine names; `fishery = "1"` on them is now an error.
2. `at_bound` is TRUE exactly for the parameters in `metrics$at_bounds` (within the tolerance of a bound and the gradient points out of it). It is NA when nothing gives a gradient: an unchecked fit with `sdreport = FALSE`.
3. Random effects are predictions; their standard error is that of `sdreport()`'s random block, which includes the uncertainty of the fixed effects. Recruitment deviations are shown as deviations, not as recruitment.
4. `estimate` of a log-transformed parameter is the exponential (a median), with a delta-method standard error and no bias correction.
5. One row per estimate, labelled by its first element; `shared` names the others. Labels are always unique, numbered " (1)", " (2)" as a last resort.
6. `year` in `opal_estimates()` is the model year, the value that `parameter_values(years = )` takes. Residual tables, plots and strips use the calendar year; a step that crosses a year end is named by the year in which it ends.
7. `B0` has a mass unit only while spawning output is mature biomass; otherwise NA.
8. A number selects a fishery by position, a string by id or label; no partial matching. A string that is one fleet's id and another's label is an error.
9. A `cfg` that does not match the fit (fleets, indices, steps, ages) is an error, as is an `sdreport` made at other values.
10. Rows of fixed parameters are not shown. Splitting the change is not wanted.

Review areas (examples, not a checklist):
1. **A name on the wrong estimate** is the worst failure here, because it looks right. Recompute by your own code, from `opt$par`, the map and the covariance, for: maps with NA and shared levels, levels out of order, mirrored and split selectivity, blocks and seasons, several catchability versions of one index, one recycled q, quarterly and monthly steps, a year that does not start in January, fleets given in another order.
2. Standard errors and units of every parameter type, including growth, theta, initial fishing mortality and selectivity widths; a parameter at a bound; a Hessian that is not positive definite.
3. Entry paths: `opal_config()`, `opal_from_legacy()`, `opal_update()`, `opal_read()` of fits saved by 0.2.x and by dev, `opal_from_fit()`, `init_from()`, phases, `opal_multistart()`, MCMC.
4. Plots: open the figures and compare names, years and values with the data.
5. Other readers of the changed columns, labels and dataset names, in R/, tests/, vignettes/ and dev/.
6. Memory and time: the fit's record, `summary()` and `opal_estimates(sdreport = FALSE)` must not evaluate the model.
7. Fleet and index names with spaces, quotes, digits only, or non-ASCII letters; Windows locale.
8. Tests that skip, or would still pass if the change were reverted; assertions that became weaker.
9. Help, CONFIG-SPEC and messages against behaviour.

Output: one markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each: file:line, a concrete input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean, what you did not run, and your system and R version.
