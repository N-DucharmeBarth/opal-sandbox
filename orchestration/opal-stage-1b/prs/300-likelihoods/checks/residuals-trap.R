# RTMB::oneStepPredict() with a `data.term.indicator`, as in TMB's help: wrong, no error.
source("common.R")
y <- c(100.6, 101)
obj <- MakeADFun(function(par) {
  nll <- -dnorm(par$u, 0, 1, log = TRUE)
  y <- OBS(y)
  nll - sum(dnorm(y, 100 + par$u, 0.5, log = TRUE))
}, list(u = 0.1), random = "u", silent = TRUE)
invisible(obj$fn())
given <- function(...) oneStepPredict(obj, "y", ..., method = "cdf", discrete = FALSE,
                                      trace = FALSE)$residual
cat("index, without the indicator:", given(), "\n")
cat("index, with it:              ", given("keep"), "\n")

y <- c(2, 1, 0)
obj <- MakeADFun(function(par) {
  u <- par$u
  nll <- -dnorm(u, 0, 1, log = TRUE)
  y <- OBS(y)
  p <- exp(c(0.3 + u, 0, -0.5 * u))
  nll - osa$.opal_dmultinom(y, p / sum(p), log = TRUE, size = 3)
}, list(u = 0), random = "u", silent = TRUE)
invisible(obj$fn())
upper <- function(...) oneStepPredict(obj, "y", ..., method = "oneStepGeneric", discrete = TRUE,
                                      discreteSupport = 0:3, subset = 1:2, trace = FALSE)$Fx
cat("counts, upper ends of the ranges without it:", upper(), "\n")
cat("counts, with it:                            ", upper("keep"), "\n")
