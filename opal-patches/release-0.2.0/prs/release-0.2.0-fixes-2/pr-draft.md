## What this changes

Three fixes from the Copilot re-review of #218 (`dev` -> `main`, opal
0.2.0), each with a regression test that fails on `dev` and passes here:

- **`opal_profile()` with `lambdas$prior_mapped_only = TRUE`**
  (`R/opal-sensitivity.R`, `R/lambdas.R`): prior weights are now resolved
  once against the fitted model's map and used in every conditional fit.
  Before, each conditional fit re-resolved them against its own map, in
  which the profiled element is fixed, so that element's prior was dropped
  and the objective difference at the fitted value was not 0. Test:
  `test-assessment-tools.R`, "profiles keep mapped-only priors resolved
  against the original map".
- **`opal_profile()` on phased fits** (`R/opal-sensitivity.R`): profile
  points are fitted in a single phase (`phases = NULL` on the conditional
  objects). Before, a phase plan naming the profiled parameter failed
  validation against the conditional map and every point failed. Documented
  in `@details`. Test: `test-opal-phases.R`, "profiles of a phased fit use
  one phase when the plan names the parameter".
- **`opal_from_fit()` error message** (`R/opal-io.R`): for a legacy fit with
  unresolved `prior_mapped_only` priors, the advice now works: set
  `x$data$lambdas$prior_mapped_only <- FALSE`, save with `save_opal_fit()`
  (refreshing the runtime identity) and read with `opal_read()`, or refit
  with `opal_obj()`/`opal_fit()`. Editing the fit in memory alone breaks its
  runtime identity, so the old advice failed. Test: `test-lambdas.R`, "the
  advised route converts a legacy fit with unresolved mapped-only priors".

`opal_grid()` was checked for the same pattern: scenarios define their own
map, priors and phases, so it is not the same defect and is unchanged.

`NEWS.md`: three bullets added to the "Bug fixes" list at the end of
`# opal 0.2.0`. No version change.

Not included (to be filed as issues): cessation `log_rmax` start validation,
the Opakapaka fit generator's `unlink()` order, numeric `elapsed` in
`opal_compare()`, and the fragile multistart assumption in the
`opakapaka-fit-review` article.

## Numerical impact

None for default fits: model code, likelihoods and the scientific contract
(v6) are unchanged, and profiles without `prior_mapped_only = TRUE` are
computed exactly as before.

What changes:

- Profiles of models with `lambdas$prior_mapped_only = TRUE` and a prior on
  the profiled element: the conditional objectives now include that prior,
  so `delta` is 0 at the fitted value (before: minus the prior's
  contribution at every point), and the stored conditional fits carry the
  resolved prior weights in `data$priors`.
- Profiles of phased fits whose plan names the profiled parameter now
  return fitted rows (single phase) instead of failed rows.

- [ ] No change to model output
- [x] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check --no-manual --ignore-vignettes`: 2 NOTEs, both already on `dev`; full `devtools::test()`: 0 failures)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no golden outputs change; one new regression test per fix)
- [x] Backward compatibility considered, and any breaking change documented (no breaking change; `prior_mapped_only` profiles change as above)
- [x] Roxygen documentation regenerated if signatures changed (no signature change; `man/opal_profile.Rd` `@details`)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GxFubQxKCGaeim2j1
