# One flat vector with multinomial and Dirichlet-multinomial samples and a random deviation
# each: what simulate() gives, and the residuals of a sample of each kind.
source("common.R")
n <- c(10, 7, 4)
y <- c(5, 3, 2, 4, 2, 1, 2, 1, 1)
obj <- MakeADFun(function(par) {
  u <- par$u
  nll <- -sum(dnorm(u, 0, 0.6, log = TRUE))
  y <- OBS(y)
  for (i in 1:3) {
    p <- exp(c(0, u[i], -1))
    p <- p / sum(p)
    x <- y[3 * (i - 1) + 1:3]
    nll <- nll - if (i == 2) RTMBdist::ddirmult(x, n[i], 5 * p, log = TRUE) else
      RTMB::dmultinom(x, n[i], p, log = TRUE)
  }
  nll
}, list(u = c(0, 0, 0)), random = "u", silent = TRUE)
set.seed(1)
s <- lapply(1:2000, function(i) obj$simulate())
Y <- t(sapply(s, `[[`, "y"))
U <- t(sapply(s, `[[`, "u"))
totals <- sapply(1:3, function(i) range(rowSums(Y[, 3 * (i - 1) + 1:3])))
cat("whole fish:", all(Y == round(Y)), "; smallest and largest totals for n = 10, 7, 4:",
    totals, "\n")
cat("SD of the simulated deviations (0.6):", round(apply(U, 2, sd), 3), "\n")
cat("correlation of deviation 1 with bin 2 of sample 1:", round(cor(U[, 1], Y[, 2]), 2), "\n")

# Bin 1 of a multinomial sample of 3 fish after a Dirichlet-multinomial one, in one vector.
theta <- 5
first <- c(2, 1, 0)
density_first <- function(u) {
  p <- shares(u)
  sapply(seq_along(u), function(i) RTMBdist::ddirmult(first, 3, theta * p[i, ]))
}
w <- sapply(0:3, function(k) over_u(function(u) density_first(u) * dbinom(k, 3, shares(u)[, 1])))
exact <- cumsum(w / sum(w))
error <- sapply(0:3, function(k) {
  y <- c(first, k, 3 - k, 0)
  obj <- MakeADFun(function(par) {
    u <- par$u
    nll <- -dnorm(u, 0, 1, log = TRUE)
    y <- OBS(y)
    p <- exp(c(0.3 + u, 0, -0.5 * u))
    p <- p / sum(p)
    nll - osa$.opal_ddirmult(y[1:3], 3, theta * p, log = TRUE) -
      osa$.opal_dmultinom(y[4:6], p, log = TRUE, size = 3)
  }, list(u = 0), random = "u", silent = TRUE)
  obj$fn()
  r <- oneStepPredict(obj, "y", method = "oneStepGeneric", discrete = TRUE,
                      discreteSupport = 0:3, conditional = 1:2, subset = 4, trace = FALSE)
  abs(r$Fx - exact[k + 1])
})
cat("residuals in a mixed vector: largest error in probability", signif(max(error), 2), "\n")
