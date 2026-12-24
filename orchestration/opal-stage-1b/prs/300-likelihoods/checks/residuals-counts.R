# The range of the residual of every sample of 1, 2 and 3 fish in 3 bins, after a first sample
# of 3 fish, with one random effect: oneStepPredict() against numerical integration.
source("common.R")
theta <- 5
first <- c(2, 1, 0)
bin_density <- list(
  multinomial = function(x, left, a, b) dbinom(x, left, a / (a + b)),
  dm = function(x, left, a, b) {
    exp(lchoose(left, x) + lbeta(x + theta * a, left - x + theta * b) - lbeta(theta * a, theta * b))
  })

# Density of bins 1 to `upto` of a sample, given u.
sample_density <- function(d, x, u, upto) {
  p <- shares(u)
  left <- sum(x)
  value <- 1
  for (i in seq_len(upto)) {
    value <- value * d(x[i], left, p[, i], rowSums(p[, (i + 1):3, drop = FALSE]))
    left <- left - x[i]
  }
  value
}

exact_ranges <- function(d, x) {
  n <- sum(x)
  t(sapply(1:2, function(i) {
    left <- n - if (i == 2) x[1] else 0
    w <- sapply(0:left, function(v) {
      z <- if (i == 1) c(v, 0, n - v) else c(x[1], v, n - x[1] - v)
      over_u(function(u) sample_density(d, first, u, 2) * sample_density(d, z, u, i))
    })
    w <- w / sum(w)
    c(sum(w[seq_len(x[i])]), sum(w[seq_len(x[i] + 1)]))
  }))
}

rtmb_ranges <- function(kind, x, walk) {
  y <- c(first, x)
  sizes <- c(sum(first), sum(x))
  obj <- MakeADFun(function(par) {
    u <- par$u
    nll <- -dnorm(u, 0, 1, log = TRUE)
    y <- OBS(y)
    p <- exp(c(0.3 + u, 0, -0.5 * u))
    p <- p / sum(p)
    for (s in 1:2) {
      k <- 3 * (s - 1) + 1:3
      nll <- nll - if (kind == "dm") osa$.opal_ddirmult(y[k], sizes[s], theta * p, log = TRUE) else
        osa$.opal_dmultinom(y[k], p, log = TRUE, size = sizes[s])
    }
    nll
  }, list(u = 0), random = "u", silent = TRUE)
  obj$fn()
  support <- if (walk) list(range = c(0, sum(x) + 1), adaptive = FALSE, ytol = 25) else
    list(discreteSupport = 0:sum(x))
  r <- do.call(oneStepPredict, c(list(obj, "y", method = "oneStepGeneric", discrete = TRUE,
    conditional = 1:2, subset = 4:5, trace = FALSE), support))
  cbind(r$Fx - r$px, r$Fx)
}

for (kind in names(bin_density)) for (walk in c(FALSE, TRUE)) {
  error <- NULL
  for (n in 1:3) for (a in 0:n) for (b in 0:(n - a)) {
    x <- c(a, b, n - a - b)
    error <- c(error, max(abs(rtmb_ranges(kind, x, walk) - exact_ranges(bin_density[[kind]], x))))
  }
  cat(sprintf("%-12s %-20s %d samples, largest error of a range end %.2g\n", kind,
              if (walk) "walk outward" else "sum over all counts", length(error), max(error)))
}
