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

## Review fixes (tmp-347-review-fixes, on 5cc4bbed)
* B1 opal_diagnose returns the list with `passes = FALSE`, `start_finite` FALSE and `start` lines. B2 report failing: retried with multinomial compositions; B0 line needs no report (tested on io_yft B0/20 and a DM opakapaka). B3 key includes sex. B4: 5cc4bbed has the roxygen and CONFIG-SPEC text (git show --stat 5cc4bbed). S1 sum over fleets of the per-fleet maximum harvest rate, top fleets named. S2/S4 labels from the calendar (derived by `.opal_plot_meta()`; storing it failed the plots memory gate test). S3 `years`/`step_in_year` refuse a deviation map other than per_step. N1 one problem per fleet and type; N2 argument named; N3 origin wording; N4 guard kept with a comment; N5 `setup_dm_integerization` classed with a catalogue row; N6 doc sentence.
* Full suite run on aaba78e: only failure was the plots-configured memory-gate test, fixed in the next commit and re-run (passes), plus catalogue test; R CMD check 0 errors, same warning/notes as before.
