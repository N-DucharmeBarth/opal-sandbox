# Residuals of one log index y ~ N(g(u), sd), u ~ N(0, 1), by method of oneStepPredict(). The
# exact residual comes from numerical integration. 100 is added to y and g: RTMB also
# integrates the mean, which fails near 0.
source("common.R")
forms <- list(linear = function(u) u, curved = function(u) 0.6 * log(1 + exp(2 * u)))
methods <- c("oneStepGeneric", "oneStepGaussianOffMode", "cdf")
cat("effect   sd    exact ", methods, "\n")
for (form in names(forms)) for (sd in c(0.02, 0.2, 0.5, 2)) for (z in c(0.5, 3)) {
  g <- forms[[form]]
  below <- function(y) integrate(function(u) pnorm(y, g(u), sd) * dnorm(u), -9, 9,
                                 rel.tol = 1e-10, subdivisions = 5000)$value
  y <- 100 + uniroot(function(y) below(y) - pnorm(z), c(-3, 30), tol = 1e-11)$root
  obj <- MakeADFun(function(par) {
    nll <- -dnorm(par$u, 0, 1, log = TRUE)
    y <- OBS(y)
    nll - dnorm(y, 100 + g(par$u), sd, log = TRUE)
  }, list(u = 0.1), random = "u", silent = TRUE)
  obj$fn()
  r <- sapply(methods, function(m) {
    oneStepPredict(obj, "y", method = m, discrete = FALSE, trace = FALSE)$residual
  })
  cat(sprintf("%-8s %-5g %-5g", form, sd, z), sprintf("%7.3f", r), "\n")
}
