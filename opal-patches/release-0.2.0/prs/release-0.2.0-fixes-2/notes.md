# release-0.2.0-fixes-2: fixes from the Copilot re-review of #218

* Fork branch: `N-DucharmeBarth/opal` `release-0.2.0-fixes-2`, head
  `bfcaad0` (one commit).
* Base: `upstream/dev` `a8f9e8b` (merge of #219).
* PR into `dev`. Version unchanged (0.2.0). `NEWS.md`: three bullets appended
  to the existing "Bug fixes, found in the review of #218" list at the end of
  `# opal 0.2.0`.
* Fixes R1, R2 and R6 of the re-review (STATUS.md). R3, R4, R5 and R7 are not
  fixed here; they become issues.

## Fixes and their tests

Each new test fails on `a8f9e8b` and passes on this branch. To check this,
the `R/`, `man/` and `NEWS.md` changes were stashed and the three touched
test files run: the three new tests fail (R1: 1 error, R2: 3 failures,
R6: 2 failures), then 0 failures after.

R1. **`opal_from_fit()` advice** (`R/opal-io.R`). The old error said to set
   `prior_mapped_only` to FALSE and convert again, but editing `x$data` in
   memory changes the payload behind the legacy fit's `runtime_id`, so the
   retry stopped with "The fit payload was modified without refreshing its
   runtime identity". The error now says: refit with `opal_obj()` and
   `opal_fit()`, or set `x$data$lambdas$prior_mapped_only <- FALSE`, save
   with `save_opal_fit()` (which recomputes `runtime_id`) and read with
   `opal_read()`. No behaviour change.
   *Test:* `test-lambdas.R`, "the advised route converts a legacy fit with
   unresolved mapped-only priors": the message names both functions; the
   in-memory edit alone still errors ("modified"); save + `opal_read()`
   converts without warning, with `fit$opt$objective` and `build$objective`
   equal to the legacy objective and the mapped prior still counted
   (`lp_prior > 0`, the legacy objective's meaning).

R2. **Profiles with `prior_mapped_only = TRUE`** (`R/opal-sensitivity.R`,
   `R/lambdas.R`). Before, each conditional fit re-resolved the priors
   against its conditional map, in which the profiled element is NA, so its
   prior was dropped and delta at the fitted value was minus that prior.
   Now `opal_profile()` resolves the priors once against `x$map`
   (`.opal_runtime_data()` -> `.opal_resolve_prior_lambdas()`, which sets
   attr `opal_mapped_only_resolved`) and passes that data to the conditional
   `opal_update()`; `.opal_runtime_data()` leaves priors that carry the
   attribute as they are. Only when the flag is TRUE and priors exist; the
   default path passes no `data` and is unchanged. `@details` documents it.
   *Test:* `test-assessment-tools.R`, "profiles keep mapped-only priors
   resolved against the original map": priors on `log_B0` (profiled) and
   `log_cpue_q` (fixed by the map); delta 0 at the fitted value
   (tolerance 1e-7), the conditional fit's `lp_prior` equals the original's,
   table objectives match fresh runtimes, and a saved/read profile's fit
   rebuilds to the same objective.

R6. **Profiles of phased fits** (`R/opal-sensitivity.R`). The conditional
   `opal_update()` now gets `phases = NULL`; before, a plan naming the
   profiled element failed phase validation ("NA exactly where the map fixes
   an element") and every point was a failed row. `@details` says profile
   fits use a single phase. `x` keeps its plan.
   *Test:* `test-opal-phases.R`, "profiles of a phased fit use one phase when
   the plan names the parameter": the phased fixture (`par_sel` in phase 2),
   profile `par_sel[1]`; no errors, delta 0 at the fitted value
   (1e-6), conditional fits have no plan and no phase records, `x$phases`
   unchanged.

### Other helpers in `R/opal-sensitivity.R`

Not the same defect, so unchanged:

* `opal_grid()`: each scenario's map, priors and phases are the user's
  definition of that scenario; resolving priors against the scenario's own
  map is intended, and a scenario that changes the map can set
  `phases = NULL` itself (`opal_update()` already refuses a contradicting
  plan with a clear error). No reference objective is compared across maps.
* `opal_grid_mcmc()`, `opal_grid_draws()`, `plot_opal_profile()`: no refit
  with a changed map.
* Elsewhere, phase tapes (`.opal_phase_runtime()`) already resolve priors
  against the object's full map, not the phase map.

## Numerical impact

None for default fits and for profiles without `prior_mapped_only = TRUE`.
Profiles of models with `lambdas$prior_mapped_only = TRUE` and a prior on
the profiled element change: their conditional objectives now include that
prior (delta 0 at the fitted value instead of minus the prior), and their
stored conditional fits carry resolved priors in `data$priors`. Profiles of
phased fits that used to fail now return fitted rows (single phase).

## Verification (once, on `bfcaad0`)

* `devtools::document()`: only `man/opal_profile.Rd` (the new `@details`).
* Full `devtools::test()`: 0 failures, 0 errors, 4 skips (benchmark, installed-package fresh load, two opaka self-tests; all env-gated as on `dev`).
* `R CMD check --no-manual --ignore-vignettes`: Status: 2 NOTEs, both pre-existing on `dev` (hidden `.renvignore`; `head`/`tail` without `utils::` in `R/composition-schemes.R`).

R 4.6.2 from `shared/setup/install-r-opal.sh` (renv.lock versions).

## Design notes

* The resolved-priors marker is the existing attribute
  `opal_mapped_only_resolved`, so `opal_model()`'s "not resolved" warning
  stays quiet for the conditional fits. Side effect: if a user later changes
  the map of a stored conditional fit with `opal_update()`, its priors are
  not re-resolved against that map. Considered acceptable (the conditional
  fits are results, not configurations); an alternative would be to strip
  the attribute in `opal_update(map = )`.
* `opal_update()` is called through `do.call()` so `data` is passed only
  when resolved; passing it always would re-run the lambda checks and their
  warnings per point.
