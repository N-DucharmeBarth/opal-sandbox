# oneStepPredict(method = "oneStepGeneric"): a NaN objective ends the integration early, without a warning

Thank you for TMB and RTMB. We use `oneStepPredict()` in a stock assessment package.

With `method = "oneStepGeneric"` and the default `splineApprox = TRUE`, `oneStepPredict()` uses `tmbprofile(slice = TRUE)` to find the range to integrate over. If the objective is `NaN` at one point of that search, for example because the Laplace approximation failed there, the search ends, and the integral leaves out everything beyond that point. The residual is finite but wrong, and nothing tells the user.

### Example

The failure is forced here, so that the right answer is known. Two binomial counts, each out of 20, share one random effect. With `fail = TRUE` the objective is `NaN` when the second count is 8 or less, and practically unchanged otherwise.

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

The first line is right: numerical integration over the random effect gives -0.0938556. The last line, `NaN`, is the answer we would hope for when the objective fails.

We have also seen an early stop in a small model without forcing it, but it seems to be rare.

The example uses RTMB. As far as we can see, RTMB takes its version from `TMB::oneStepPredict()` when it is built, so the same applies to both packages.

### Where it comes from

`evalAlongLine()` in `tmbprofile()` adds the `NaN` to the slice and stops:

```r
if( is.na(ynext) ) {
    if (trace>1) cat("y is NA: break\n")
    break
}
```

`oneStepGeneric()` in `oneStepPredict()` then fits a spline to the slice:

```r
spline <- splinefun(slice[[1]], slice[[2]], ties=mean)
spline.range <- range(slice[[1]])
```

`splinefun()` drops the `NaN` point, while `range()` still includes it. So the integral extrapolates up to the point where the walk stopped and omits what lies beyond. In the example the walk steps from 9 to 7 and stops there, and the counts 0 to 6 are missing.

### A possible fix

Would you consider a warning in this case? One way would be to add it before the `splinefun()` line, for a stop inside `range`:

```r
bad <- is.na(slice[[2]]) & slice[[1]] > range[1] & slice[[1]] < range[2]
if (any(bad))
    warning("Observation ", index, ": integration stopped at ",
            paste(slice[[1]][bad], collapse = " and "),
            ", where the objective is not finite.", call. = FALSE)
```

In a copy of the function it warns in the example and changes no residual. The end points of `range` are left out because the objective can legitimately be `NaN` there, for instance at 0 for gamma observations with `range = c(0, Inf)`. If `range` is wider than the support of the data, the warning can appear as well, and then it is a useful hint to set `range`.

RTMB would then get the change with its next build.

Checked with TMB 1.9.25 and RTMB 2.0, and with TMB 1.9.27 and RTMB 3.0, on R 4.6.2.

You will know better than we do whether a warning is the right remedy. We are glad to give more detail. Thanks again for both packages.
