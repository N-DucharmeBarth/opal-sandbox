# Opakapaka quickstart: a second, lower minimum (objective 1831.669 vs 1832.412)

## Context

While writing `opal_multistart()` (#194), fitting the Opakapaka quickstart
model from the timing benchmark's eight starts (`obj$par` and seven uniform
±0.1 jitters, seed 174, clipped to the bounds;
`benchmark_fit_starts()` in `tests/testthat/helper-benchmark.R`) gave two
distinct minima. The bundled fit, `inst/extdata/opaka_quickstart_fit.rds`,
and the default `opal_fit()` both end at the higher one.

## What was found

On `dev` (`f5698b4`), two `nlminb()` passes from each start
(`eval.max = iter.max = 10000`), with and without five Newton steps
(`newton_steps = 5L`, #178), then `opal_attach_fit()` with
`opal_check()`:

| Start | Objective | `log_B0` | Max gradient, 2 passes | Max gradient, + Newton | `opal_check()`, + Newton |
| --- | --- | --- | --- | --- | --- |
| `start` (`obj$par`) | 1832.412128 | 8.411625 | 5.8e-03 | 9.0e-12 | passes |
| jitter 1 | **1831.669016** | 8.419435 | 4.3e-03 | 1.5e-11 | passes |
| jitter 2 | **1831.669016** | 8.419435 | 6.8e-03 | 1.7e-11 | passes |
| jitters 3-7 | 1832.412128 | 8.411625 | 1.1e-03 to 5.7e-03 | 3e-12 to 1.2e-11 | passes |

* The lower minimum is **0.743** below the higher, in negative log
  likelihood units.
* Without Newton steps, every start fails `opal_check()` on the gradient
  tolerance (max gradient 1.1e-03 to 6.8e-03 > 1e-3), as known from #178.
  With them, both minima pass every check (convergence, gradient
  ~1e-11, positive-definite Hessian, bounds, biology). Both are proper
  local minima, not stopping artefacts.
* The minima differ mainly in the first selectivity parameter:
  `par_sel[1]` is -2.759 at the lower minimum and -2.178 at the higher
  one. The other parameters move by at most 0.061 (`rdev_y[48]`); `log_B0`
  moves from 8.4116 to 8.4194, and `log_cpue_q` by 1e-4.
* Derived quantities barely move: final spawning biomass over `exp(log_B0)`
  is 0.6837 at the lower minimum and 0.6816 at the higher one.
* The bundled fit is at the higher minimum (objective 1832.41212838,
  `log_B0` 8.411625).

## Reproduce (against `dev`)

```r
library(opal)
inputs <- opaka_quickstart_inputs()
x <- opal_build(opal_obj(inputs$data, inputs$parameters, inputs$map))
obj <- opal_rtmb(x, fresh = TRUE)
lower <- x$bounds$lower
upper <- x$bounds$upper
# The timing benchmark's starts (helper-benchmark.R, benchmark_fit_starts()).
set.seed(174L)
starts <- c(list(obj$par), lapply(1:7, function(i) {
  pmin(pmax(obj$par + runif(length(obj$par), -0.1, 0.1), lower), upper)
}))
fit_from <- function(start) {
  o <- opal_rtmb(x, fresh = TRUE)
  control <- list(eval.max = 10000L, iter.max = 10000L)
  opt <- nlminb(start, o$fn, o$gr, lower = lower, upper = upper, control = control)
  opt <- nlminb(opt$par, o$fn, o$gr, lower = lower, upper = upper, control = control)
  polish <- opal:::.opal_newton_polish(o, opt$par, lower, upper, max_steps = 5L)
  opt$par <- polish$par
  opt$objective <- polish$objective
  opal_attach_fit(x, opt)
}
fits <- lapply(starts, fit_from)
data.frame(start = 0:7,
           objective = sapply(fits, function(f) f$fit$opt$objective),
           log_B0 = sapply(fits, function(f) f$fit$opt$par[["log_B0"]]),
           max_gradient = sapply(fits, function(f) f$validation$fit$metrics$max_gradient),
           check = sapply(fits, function(f) f$validation$fit$passes))
```

Starts 1 and 2 (jitters 1 and 2) end at 1831.669; the others at 1832.412.
About 2 s per fit. Once #193 and #194 are merged, this is
`opal_multistart(x, opal_jitter(x, n = 7L, seed = 174L), newton_steps = 5L)`.

## What it affects

* **Bundled fit** `inst/extdata/opaka_quickstart_fit.rds`
  (`data-raw/generate-opaka-quickstart-fit.R`): at the higher minimum. It is
  used by the vignettes (`projections`, `assessment-tools`,
  `opakapaka-fit-review`, `seasonal-cpue-impact`), by examples, and by the
  bundled-fit tests.
* **Golden reference** `tests/testthat/_reference/opaka-quickstart.rds`
  (`data-raw/make-test-references.R`): its `mle` point is the higher
  minimum. The golden tests evaluate the objective and report at that
  stored point, so they pass either way. Moving it would be a choice, not a
  fix.
* **Vignettes and articles** that print or plot the quickstart fit:
  selectivity of the first fleet changes visibly, and the other outputs
  change slightly (depletion 0.6816 → 0.6837).
* **Benchmark:** the `timing-ab` Opakapaka gate already fits from these
  eight starts and compares where each ends, BASE against HEAD, per start.
  Two starts reaching the other minimum is part of both sides, so nothing
  changes there unless a change in the code moves a start from one minimum
  to the other (the gate's "ends better or worse" check would then report
  it). The committed baseline stores counts, not the bundled fit, so it
  would need no refresh for a change of the bundled fit alone. That still
  needs checking when the PR is made.

## Question

Should the bundled fit and the golden reference's `mle` point move to the
lower minimum (1831.669)? If so, I suggest a separate PR after the fit
roadmap (#181-#195), as for #134, so the stored fits are regenerated once.
It would also need:

* a check of whether the lower minimum is plausible for the fleet's
  selectivity (`par_sel[1]` -2.76 against -2.18), or a sign that the
  parameter is weakly identified;
* the default fit from `obj$par` still ends at the higher minimum.
  Should the bundled fit then come from a multi-start
  (`opal_multistart()`), with that documented in
  `data-raw/generate-opaka-quickstart-fit.R`?
* regenerated vignette outputs, and a NEWS entry.

Alternatively, keep the higher minimum as the reference and document that a
lower one exists (e.g. in the `opakapaka-fit-review` article), as an example
of what `opal_multistart()` is for.

---
_Generated by [Claude Code](https://claude.ai/code)_
