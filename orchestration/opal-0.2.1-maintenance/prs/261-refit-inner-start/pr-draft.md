Refits of fitted random-effect objects no longer start inner optimisations from the old fit (#261)

Closes #261.

## Problem

`opal_fit()` on an already-fitted random-effect object (`opal_fit(x)`,
`opal_fit(x, start = ...)`, and so `opal_multistart()` around a fit) and
`opal_attach_fit()` on one built their runtimes through the stored-fit
branch of `.opal_obj_make_runtime()`. Each Laplace inner optimisation then
started from the **old** fit's random effects. When those are far from the
new point's, the inner solve can fail:

* Opakapaka quickstart with `log_sigma_r` estimated and `init_rdev_a`,
  `rdev_y` random: a fit stopped after 3 iterations (objective 2932.86),
  then `opal_fit()` on it. The optimiser reaches 1868.41, and the attach
  stops with "`obj` returned a non-finite objective at `opt$par`; ... the
  inner optimisation failed there." The result is lost.
* The same model with a fit stored at its start values, refitted with
  `start = ` the optimum: `nlminb()` stops with "NA/NaN gradient
  evaluation". A converged fit refitted from the start values ends with
  convergence code 1 (max gradient 7e-4).

## Change

* New internal `.opal_refit_runtime()` (`R/opal-lifecycle.R`), used by
  `opal_attach_fit()` and by `opal_fit()`'s object path instead of
  `opal_rtmb(x, fresh = TRUE)`. For a fitted object with random effects it
  builds the runtime from an unfitted copy of the object, so the inner start
  is the configured random effects, as for a first fit, and sets the default
  start to the fitted optimum, as before. Unfitted and fixed-effect objects
  are unchanged.
* As a result, a refit's optimisation is a first fit's from the same start,
  and the attached state is that of a newly constructed object evaluated at
  the new optimum (the invariant #232 set for first fits). The stored fit is
  rebuilt from its own random effects, as before.
* Why not pass the optimiser's `env$last.par.best[env$random]` to the
  attach: it exists only inside `opal_fit()` (not for a user's
  `opal_attach_fit()`), and it depends on the optimiser's path, the kind of
  history dependence #232 removed.
* `.opal_jitter_centre()` uses the same new unfitted-copy helper.
* `?opal_fit` says that a refit with random effects starts its inner
  optimisations from the configured random effects.

With the change, the three Opakapaka cases above end at 1868.41 with
convergence 0. Refits with the default start are unchanged (same objective
to all printed digits, same iterations and evaluations, for a converged and
an early-stopped fit).

## Numerical impact

None on first fits, fixed-effect models, stored fits or objectives at any
point; no contract change. Refits of fitted random-effect objects can end
at a different point in the last digits (a different inner start), or
succeed where they failed.

Cost, for refits of fitted random-effect objects only: both runtimes run the
start check at the configured start (Hessian tape, one Laplace evaluation,
one gradient) instead of one evaluation at the stored optimum. A refit
therefore also stops if the configured start fails that check, as a first
fit would.

## Verification

* New tests in `test-random-effect-validation.R` (small fixture, < 2 s):
  an earlier "fit" with different random effects, then `opal_attach_fit()`
  of the optimum, `opal_fit(old, start = )` and `opal_fit(old)`; the
  attached state must be identical to a plain `RTMB::MakeADFun()` object's
  at the new point, the refit's optimum identical to a first fit's from the
  same start, the default start the fitted optimum, and `opal_check()` must
  pass. A fixed-effect refit attaches as before. Before the change, 4
  expectations fail (the attached state). The end-to-end Opakapaka cases
  take minutes and are platform-sensitive, so they are reproductions, not
  tests.
* Full test suite: 0 failures, 9115 passes. `R CMD check --no-manual
  --ignore-vignettes`: 0 errors, 0 warnings, 2 notes, both there before
  this change (`.renvignore`; `head`/`tail` in the composition code).
* #232's reproduction still passes (objective 1868.41, `opal_check()` and
  `opal_read(rebuild = TRUE)` reproduce it).
* Cherry-picks cleanly onto `main` (34e7515) after #260 and #271; the
  full suite passes there (0 failures, 5021 passes).

Timing: no tape change; benchmark smoke models have fixed effects.

## NEWS

```
## Bug fixes

* `opal_fit()` on an already-fitted object with random effects (a refit,
  e.g. `opal_fit(x, start = )` or `opal_multistart()` around a fit) and
  `opal_attach_fit()` on one no longer start the Laplace inner optimisations
  from the old fit's random effects, which could make the inner optimisation
  fail far from them and lose the new fit. They start from the configured
  random effects, as a first fit does, so a refit gives the same result as
  fitting the unfitted object from the same start (#261).
```

This fix is self-contained and cherry-picks cleanly onto `main` (v0.2.0)
after #260 and #271, for 0.2.1.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2G21rRdWXK6uz5DwFb
