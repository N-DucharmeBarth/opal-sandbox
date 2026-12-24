<!-- Draft, not posted. Repository: kaskr/adcomp. Both functions are TMB's: tmbprofile() in
TMB/R/tmbprofile.R and oneStepPredict() in TMB/R/validation.R. RTMB 2.0 runs a copy that it makes
from TMB's oneStepPredict() (same text), so a repair in TMB should serve both.
Checked with TMB 1.9.25, RTMB 2.0, R 4.6.2; the lines quoted were also read in adcomp's master on
2026-12-24. No existing issue found by searching both repositories for "oneStepPredict" (titles,
and the text of adcomp #366 and RTMB #105, which are different problems). -->

**Title:** oneStepPredict(method = "oneStepGeneric"): a non-finite objective ends the integration early, without a warning

Thank you for TMB and RTMB; we use `oneStepPredict()` a lot.

With `method = "oneStepGeneric"` and the default `splineApprox = TRUE`, `oneStepPredict()` uses `tmbprofile(slice = TRUE)` to find the range to integrate over. If the objective is `NaN` at one point of that walk (for example because the inner problem failed there), the walk ends, and the integral covers only the part before it. The residual is finite but wrong, and nothing tells the user.

### Example

The failure is forced here, so that the right answer is known: two counts out of 20 share a random effect, and with `fail = TRUE` the objective is `NaN` when the second count is 8 or less.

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

The last line gives the answer we would hope for.

It can also happen without forcing. In this small model (chosen because its inner problem is awkward: two modes) the walk for the first observation stops at 9:

```r
y <- c(3, 3)
f <- function(p) {
  y <- OBS(y)
  -sum(dnorm(p$u, 0, 1, log = TRUE)) - sum(dpois(y, p$u^2, log = TRUE))
}
obj <- MakeADFun(f, list(u = c(1, 1)), random = "u", silent = TRUE)
obj$fn()
oneStepPredict(obj, "y", method = "oneStepGeneric", discrete = TRUE,
               range = c(0, Inf), trace = FALSE)$residual[1]  # 1.57183
```

The effect is small here: 1.547 with `range = c(0, 60), splineApprox = FALSE`. It seems to be rare. We tried 180 small state-space and mixed models (12 kinds) with ordinary inner problems; 162 gave residuals, and none of these stopped early where it mattered (within 6 log units of the starting value).

### Where it comes from

`evalAlongLine()` in `tmbprofile()` adds the `NaN` to the slice and stops:

```r
if( is.na(ynext) ) {
    if (trace>1) cat("y is NA: break\n")
    break
}
```

`oneStepGeneric()` in `oneStepPredict()` then makes a spline of the slice. `splinefun()` drops the missing value and extrapolates over it, so the point where the walk stopped is no longer visible:

```r
spline <- splinefun(slice[[1]], slice[[2]], ties=mean)
spline.range <- range(slice[[1]])
```

### A possible repair

A warning before the `splinefun()` line:

```r
if (anyNA(slice[[2]]))
    warning("Observation ", index, ": integration stopped at ",
            paste(slice[[1]][is.na(slice[[2]])], collapse = " and "),
            ", where the objective is not finite.")
```

We tried this line in a copy of the function. It warns in both examples above and in a continuous one (normal observations, `NaN` below a value), and changes no residual.

We suggest a warning and not `NaN` in the result, because the walk also ends this way when it correctly reaches the edge of the support: it warns for gamma observations with the default `range`, and for binomial counts with `range = c(0, Inf)`. There the user can set `range`, and the warning goes away.

Would you like a pull request?
