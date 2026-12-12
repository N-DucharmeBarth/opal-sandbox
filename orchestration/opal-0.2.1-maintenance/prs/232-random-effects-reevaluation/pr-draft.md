Fix random-effect fits failing with "does not reproduce opt$objective" (#232)

Closes #232.

## Problem

Before a fresh runtime with random effects is used, it is evaluated at the
start to check the objective is finite. That evaluation moved RTMB's inner
start (the random part of `env$last.par.best`) to the inner optimum for the
starting values. The next evaluation, usually `opal_attach_fit()` checking
the optimiser's result at a distant optimum, started its inner Newton from
there and could return NaN. `opal_fit()` then stopped with
"`obj` does not reproduce `opt$objective` at `opt$par`", although the
optimum was fine. Whether a random-effect fit could be attached depended on
the runtime's evaluation history.

## Change

* `.opal_obj_make_runtime()` (unfitted path) now resets a random-effect
  runtime to the state TMB's `MakeADFun()` leaves at construction after its
  check-time evaluation at the start: `last.par`, `last.par.best`,
  `last.par1` and `last.par2` go back to the configured start,
  `last.par.ok` to `NULL` and `value.best` to `Inf` (new internal
  `.opal_runtime_reset_random()`). A fresh runtime's next evaluation is now
  the same as that of a newly constructed `RTMB::MakeADFun()` object.
  Fixed-effect runtimes, all-mapped random blocks and the stored-fit path
  are unchanged.
* `opal_build()` records the start objective from that check instead of
  evaluating the start a second time, so a build costs one start evaluation
  (with random effects, one Laplace inner solve fewer than before).
* One visible consequence: for an **unfitted** random-effect object,
  reports, diagnostics, residuals and plots, and the start of MCMC joint
  sampling (`init = "last.par.best"`), are now at the configured random
  effects. Before, they were at the random effects' inner optimum for the
  starting values. This matches `opal_report()`'s documentation ("the
  configured point if the object is unfitted"). For a model with a poor
  start, the difference can be large.
* Also, jittered or multistart starts (`opal_fit(x, start = ...)`) and the
  final Laplace phase of a phased fit now start their inner solves from the
  configured random effects rather than from the start check's inner
  optimum. Where the inner solves stop can shift within the inner
  tolerance.
* When the objective at `opt$par` is not finite on an object with active
  random effects, attaching now names them and says this usually means the
  inner optimisation failed there, instead of "does not reproduce".
* A comment in `R/opal-phases.R` that described the old runtime state is
  reworded.

The objective at any given point is unchanged, so there is no contract
bump. Fitted objects are unchanged, and the bundled fits have no random
effects.

## Verification

* Issue reproduction (Opakapaka, `log_sigma_r` estimated, `init_rdev_a` and
  `rdev_y` random). Before the fix: the error. With the fix: objective
  1868.41, convergence 0, the fit check passes, `opal_check()` passes, and
  `opal_read(rebuild = TRUE)` reproduces 1868.41.
* New tests in `test-random-effect-validation.R`, all on the small
  test fixture and each under a second:
  * A fresh and a cached runtime are at TMB's construction state, and the
    build objective is the start's value.
  * A fitted point attached with `opal_attach_fit()` to an unfitted runtime
    gives exactly the state (`last_par_best`) and objective of a newly
    constructed `MakeADFun` object.
  * The new error message.
  * An all-mapped random block: no reset, and the generic "does not
    reproduce" error.

  The first two fail with the R changes reverted. They check the mechanism.
  An earlier version also had an Opakapaka test that gave NaN before the
  fix. It was dropped because its extreme start fails opal's start check on
  one CI runner (see below). The end-to-end path in the issue
  (`opal_fit()` -> attach, `opal_check()`, `opal_read(rebuild = TRUE)` on a
  random-effect model with a poor start, ~2.5 min) is verified by the
  issue's reproduction above, not by a test.
* Full test suite (8fbe487): 0 failures, 0 errors, 5557 passes, 3 skips. Reproduction re-run on 8fbe487: same results (fit 127 s). `R CMD check --no-manual --ignore-vignettes`
  (first round): 2 NOTEs, both already present before this change.
* Platform note (not caused by this PR): on the `ubuntu-22.04 (release)`
  runner, the issue's Opakapaka model with `log_sigma_r` estimated already
  fails `opal_build()`'s start check ("Initial objective or gradient is not
  finite"). That check runs before any code this PR changes, so on that
  platform this model needs a better start, as in 0.2.0.

Timing: no tape change. Random-effect builds do one fewer start
evaluation. A fit's first evaluation starts its inner solve from the
configured random effects, which can cost a few more inner Newton steps.
The benchmark smoke models are fixed-effect; for them, `opal_build()` also
skips the repeated start evaluation.

## NEWS

```
## Bug fixes

* `opal_fit()` no longer fails with "`obj` does not reproduce
  `opt$objective`" on a random-effect model whose start is far from the
  optimum. A fresh runtime's check-time evaluation at the start no longer
  leaves the Laplace inner optimisation starting from that point's random
  effects, so re-evaluating a fit no longer depends on the runtime's
  evaluation history. As a result, for an unfitted random-effect object,
  reports, diagnostics, plots and the MCMC joint-sampling start are at the
  configured random effects rather than at their inner optimum for the
  starting values. A non-finite objective with random effects at attach is
  now reported as a likely inner-optimisation failure (#232).
```

Follow-up issue to be posted: refitting an already-fitted random-effect
object (e.g. a multistart from a jittered start) attaches through the
stored-fit path. That path's inner start is the old fit's random effects,
which could fail if a start converges to a distant mode. It is left out of
this PR.

This fix is self-contained and cherry-picks cleanly onto `main` (v0.2.0)
for 0.2.1.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JTqvKz4wZWykp3uv2
