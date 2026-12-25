# oneStepPredict(method = "oneStepGeneric"): is a finite residual expected when the objective is NaN inside the integration range?

Hello! I am developing a fisheries stock assessment model with RTMB, with the help of AI coding tools, and came across a possible issue with `oneStepPredict()`. The example below, the reading of the TMB code and the suggestion at the end all come from that AI-assisted work. The behavior described may be intended, or an inappropriate application of the function on my side, so this is a question more than a bug report.

The specific issue arises when `oneStepPredict` is used with `method = "oneStepGeneric"` and the default `splineApprox = TRUE`. If the objective becomes `NaN` at one point inside the integration range, the residual seems to be computed from only part of the range. It is finite, but there is no warning.

### Example

The following minimal reproducible example is designed to force a failure on purpose, in a case where the correct answer is known. Two binomial counts, each out of 20, share one random effect. With `fail = TRUE` the objective is `NaN` when the second count is 8 or less, and practically unchanged otherwise.

```r
library(RTMB)

osa <- function(fail, ...) {
  y <- c(10, 10)
  f <- function(p) {
    y <- OBS(y)
    nll <- -dnorm(p$u, 0, 1, log = TRUE) - sum(dbinom(y, 20, plogis(p$u), log = TRUE))
    if (fail && inherits(y, "osa")) nll <- nll + 1e-9 * sqrt(y@x[2] - 8.5)
    nll
  }
  obj <- MakeADFun(f, list(u = 0), random = "u", silent = TRUE)
  obj$fn()
  oneStepPredict(obj, "y", method = "oneStepGeneric", discrete = TRUE,
                 range = c(0, 20), trace = FALSE, ...)$residual[2]
}

osa(fail = FALSE)                       # -0.0938557
osa(fail = TRUE)                        # -0.2821266, no warning
osa(fail = TRUE, splineApprox = FALSE)  # NaN
```

The first case agrees with numerical integration over the random effect, which gives -0.0938556. The second case fails but returns a finite residual, and nothing tells the user that it is incorrect. The third case, `NaN`, is what I would have expected in the second case.

I have also seen this without forcing it, in one small artificial model, but it seems to be rare.

The numbers are the same on Linux and Windows with TMB 1.9.25 and RTMB 2.0, and on Windows with TMB 1.9.27 and RTMB 3.0. The example uses RTMB, but as far as I can tell RTMB takes `oneStepPredict()` from TMB when it is built, which is why I am asking here.

### Where it seems to come from

`evalAlongLine()` in `tmbprofile()` appears to stop its walk at the first `NA` value and to keep that point in the slice. `oneStepGeneric()` then fits `splinefun()` to the slice, which drops the `NaN` point, while `spline.range <- range(slice[[1]])` still includes it. If that reading is right, the integral ends where the walk stopped. In the example the walk steps from 9 to 7 and stops, so the counts 0 to 6 would be left out.

### Questions

Is this expected, or does it look like a problem to you? If it is a problem, would it be reasonable to have a warning when the slice contains a non-finite value inside `range`?

If a fix would be helpful, I'm happy to open a pull request with a suggestion. If this is intended, or I am using the function wrongly, please close the issue. Thank you for TMB and RTMB.
