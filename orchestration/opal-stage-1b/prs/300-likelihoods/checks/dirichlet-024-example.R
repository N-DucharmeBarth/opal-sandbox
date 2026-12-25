# RTMB alone, with the density and the call that opal 0.2.4 uses for a Dirichlet bin of a fit
# with random effects: the logit of the bin's share, whose share is beta. The random effect
# does not act on it, so the exact residual is known.
library(RTMB)
residual <- function(theta, p, z) {
  a <- theta * p
  b <- theta * (1 - p)
  y <- qlogis(p) + z / sqrt(theta * p * (1 - p))        # z SDs from its mean
  density <- function(y) {
    lgamma(a + b) - lgamma(a) - lgamma(b) - a * logspace_add(0, -y) - b * logspace_add(0, y)
  }
  obj <- MakeADFun(function(par) {
    y <- OBS(y)
    value <- if (inherits(y, "osa")) y@keep[1, 1] * density(y@x[1]) else density(y)
    -value - dnorm(par$u, 0, 1, log = TRUE)
  }, list(u = 0), random = "u", silent = TRUE)
  obj$fn()
  r <- suppressWarnings(oneStepPredict(obj, "y", method = "oneStepGeneric", discrete = FALSE,
                                       range = c(-Inf, Inf), splineApprox = FALSE, trace = FALSE))
  c(theta = theta, exact = qnorm(pbeta(plogis(y), a, b)),
    shown = qnorm(plogis(r$nlcdf.upper - r$nlcdf.lower)))
}
print(round(rbind(residual(1e4, 0.3, 3), residual(1e6, 0.3, -5), residual(1e7, 0.3, -3)), 2))
