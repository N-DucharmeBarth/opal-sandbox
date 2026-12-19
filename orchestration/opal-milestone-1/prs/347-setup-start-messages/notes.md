# #347 notes (worker)

* Fork branch `347-setup-start-messages`, head 5ab39f6, base upstream `dev` b69f483 (#346 merged; rebased, no conflict).
* Design approved by the orchestrator with changes: the within-year selector is `step_in_year =` (not `steps =`); the samples message does not call summing neutral; finite-start `opal_diagnose()` prints nothing new; the width message is setup's only.
* `opal_diagnose()` on a non-finite start stops with the same error as `opal_fit()` (it builds the runtime through the start check); it does not return a result list. Say so if a returned diagnosis is wanted.
* B0 origin: `opal_obj(opal_setup(cfg))` records `x$configuration$setup$b0_origin`; an object built without a configuration omits the origin.
* "Catch above the vulnerable biomass" = first step and fleet with harvest rate > 1 in `hrate_ysfa` (the report has no vulnerable biomass array).
* `.opal_estimates_width_guard()` is kept (called directly by tests) but `opal_estimates()` no longer calls it.
* Existing tests touched: test-opal-setup.R (baseline var_adjust), test-selectivity-units.R, test-random-effect-validation.R and test-runtime-cache.R (mocks take `...`).

## Verification
* New file `tests/testthat/test-setup-start-messages.R`: 36 expectations, failures on `dev` for every block except the finite-start one (which is a no-regression check).
* Full suite after rebase: no failures (R 4.6.2, `NOT_CRAN=true`).
* `R CMD check` (no tests, no vignettes, no manual): 0 errors; 1 warning (tests' unstated-dependency check needs CRAN/Bioconductor, blocked here) and notes (`.renvignore`, `dev`, `head`/`tail` imports in old code, clock), none from this change.
* `opal_setup()` on io_yft, median of 7 runs, alternating runs: dev 2.79-3.00 s, branch 2.78-3.10 s (noise); the new check alone 13 ms.
* `devtools::document()` run; man pages for `priors`, `parameter_values`, `opal_estimates` updated.
