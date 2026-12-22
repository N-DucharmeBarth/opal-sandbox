<!-- Copy of upstream issue #232 as posted (read 2026-12-12 by a reader session), so workers need not read upstream. -->
# #232 opal_fit() fails on a random-effects model ("obj does not reproduce opt$objective") because the fresh runtime was first evaluated at the start

## Symptom

`opal_fit()` on an `opal_obj` with random effects can stop after the
optimiser has converged:

```
Error: `obj` does not reproduce `opt$objective` at `opt$par`.
```

The optimum itself is fine: the objective that ran the passes returns it
(1868.41 below), and a new `RTMB::MakeADFun()` object evaluated at the
optimum first also returns 1868.41. The failure comes from how `opal_fit()`
re-evaluates the optimum on a fresh runtime.

Found while moving the opal-documentation 'opakapaka vignette to 0.2.0
(opal-documentation #5); the vignette now starts its random-effects model
from the fixed-effects estimates, which avoids it.

## Reproduction (opal 0.2.0, `v0.2.0` = `02a0ad2`; RTMB 2.0; R 4.6.2; ~4 min)

```r
library(opal)
inputs <- opaka_quickstart_inputs()
map <- inputs$map
map$log_sigma_r <- factor(1)  # estimate sigma_R
x <- opal_obj(inputs$data, inputs$parameters, map,
              random = c("init_rdev_a", "rdev_y"))

opal_fit(x, n_passes = 2L)
#> Error: `obj` does not reproduce `opt$objective` at `opt$par`.

x <- opal_build(x)
obj <- opal_rtmb(x, fresh = TRUE)
opt <- nlminb(obj$par, obj$fn, obj$gr,
              lower = x$bounds$lower, upper = x$bounds$upper)
obj$fn(opt$par)                     # 1868.41 (the object that optimised)

fresh <- opal_rtmb(x, fresh = TRUE)
fresh$fn(fresh$par)                 # 67371.29 (the start)
fresh$fn(opt$par)                   # NaN: inner Newton, non-finite gradient

plain <- RTMB::MakeADFun(cmb(opal_model, x$data), x$parameters,
                         map = x$map, random = x$random, silent = TRUE)
plain$fn(opt$par)                   # 1868.41 (optimum evaluated first)
```

## Mechanism

* `.opal_optimise()` -> `.opal_optimise_attach()` -> `opal_attach_fit()`
  builds `opal_rtmb(x, fresh = TRUE)` and the legacy `opal_fit()`
  constructor then checks `obj$fn(opt$par)` against `opt$objective`
  (`R/opal-fit.R`, "does not reproduce").
* For an object with no stored fit, `.opal_obj_make_runtime()`
  (`R/opal-object.R`, the `else` branch after the stored-fit block, around
  lines 426-432) first evaluates `object$fn(object$par)` and
  `object$gr(object$par)` at the **start** to check they are finite.
* With random effects, that evaluation leaves the runtime's inner state
  (`env$last.par`, random part) at the inner optimum for the starting fixed
  parameters. Here the start is far from the optimum (objective 67,371), so
  those random effects are extreme. The next `fn(opt$par)` starts its inner
  Newton from them, gets a non-finite inner gradient ("Newton dropout") and
  returns NaN.
* So whether a random-effect fit can be attached, re-checked
  (`opal_check()` also builds a fresh runtime) or rebuilt depends on the
  runtime's evaluation history, not only on the optimum.

## Suggested fix direction

One of:

* Reset the random part of `env$last.par` (and `last.par.best`) to the
  configured start, or to the stored fit's random effects, after the
  finiteness check in `.opal_obj_make_runtime()`. Alternatively, skip that
  check-time evaluation when the object will be evaluated at a known point
  next.
* In `opal_attach_fit()`, evaluate the supplied optimum on a runtime whose
  inner start is the optimiser object's `last.par` random effects (they are
  available in `.opal_optimise()`), or pass those random effects through.
* On a NaN from a fresh Laplace evaluation, retry once from the configured
  random-effect start before stopping. Report the inner-optimisation failure
  rather than "does not reproduce".

A test: the reproduction above (or a smaller random-effect model with a poor
start) should fit, and `opal_check()` and `opal_read(rebuild = TRUE)` on the
result should succeed.
