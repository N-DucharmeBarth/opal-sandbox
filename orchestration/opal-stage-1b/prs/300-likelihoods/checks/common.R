# Shared by the checks: RTMB, and the residual densities of #393 in `osa`.
suppressMessages(library(RTMB))
osa <- new.env(parent = asNamespace("RTMB"))
sys.source("osa-distributions.R", osa)

# Shares of three bins that depend on one random effect u ~ N(0, 1).
shares <- function(u) {
  e <- exp(cbind(0.3 + u, 0, -0.5 * u))
  e / rowSums(e)
}
over_u <- function(f) {
  integrate(function(u) f(u) * dnorm(u), -12, 12, rel.tol = 1e-11, subdivisions = 2000)$value
}
