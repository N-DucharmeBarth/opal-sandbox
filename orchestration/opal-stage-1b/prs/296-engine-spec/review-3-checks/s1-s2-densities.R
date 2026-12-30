# Usage: Rscript --no-init-file <this file>
# Review 3, S1 and S2: densities as written in section 6; flat vector marked once; zero cells.
suppressMessages({library(RTMB); library(RTMBdist)})
set.seed(3); K <- 12
mult <- function(x, p, cells = seq_along(x)) lgamma(sum(x) + 1) - sum(lgamma(x + 1)) + sum(x[cells] * log(p[cells]))
dm <- function(x, p, th, cells = seq_along(x)) { n <- sum(x); lgamma(n + 1) - sum(lgamma(x + 1)) + lgamma(th) - lgamma(n + th) + sum(lgamma(x[cells] + th * p[cells]) - lgamma(th * p[cells])) }
ss3 <- function(x, p, th) { n <- sum(x); o <- x / n; lgamma(n + 1) - sum(lgamma(n * o + 1)) + lgamma(th * sum(p)) - lgamma(n + th * sum(p)) + sum(lgamma(n * o + th * p) - lgamma(th * p)) }
e <- c(0, 0, 0, 0)
for (r in 1:300) { p <- rgamma(K, 1); p <- p / sum(p); th <- exp(runif(1, -2, 8)); x <- c(rmultinom(1, 40, p)); f <- x * runif(1, .01, 1); k <- which(x > 0)
  e <- pmax(e, abs(c(mult(x, p) - RTMB::dmultinom(x, prob = p, log = TRUE), dm(x, p, th) - RTMBdist::ddirmult(x, sum(x), th * p, log = TRUE), dm(f, p, th) - ss3(f, p, th), dm(f, p, th, k) - dm(f, p, th)))) }
cat("largest difference: multinomial / ddirmult whole / SS3 form fractions / zero cells skipped\n", e, "\n")
cnt <- matrix(rmultinom(5, 30, exp(-(1:K - 6)^2 / 4)), K); fr <- cnt * .173
g <- function(skip) function(q) { nll <- 0; p <- exp(-(1:K - q$m)^2 / exp(q$s)) + 1e-6; p <- p / sum(p); for (i in 1:5) { k <- if (skip) which(fr[, i] > 0) else 1:K; nll <- nll - dm(fr[, i], p, exp(q$t), k) }; nll }
o <- lapply(c(FALSE, TRUE), function(s) MakeADFun(g(s), list(m = 5, s = 1, t = 2), silent = TRUE))
cat("zero cells skipped on the tape: value", o[[1]]$fn() - o[[2]]$fn(), " gradient", max(abs(o[[1]]$gr() - o[[2]]$gr())), "\n")
# own density in three branches on a flat vector marked once
own <- function(x, p, th, n, cells) { if (inherits(x, "simref")) { q <- rgamma(length(p), th * p); x[] <- rmultinom(1, floor(n + .5), q / sum(q)); return(0) }; k <- if (inherits(x, "osa")) seq_along(p) else cells
  dm(x, p, th, k) }
cat("class seen for a slice of the marked vector in fn / simulate / oneStepPredict:\n")
seen <- NULL; obs <- c(cnt); rec <- split(seq_along(obs), rep(1:5, each = K))
h <- function(q) { obs <- OBS(obs); nll <- -sum(dnorm(q$z, 0, .3, log = TRUE)); for (i in 1:5) { x <- obs[rec[[i]]]; seen <<- unique(c(seen, class(x)[1])); p <- exp(-(1:K - q$m - q$z[i])^2 / 4) + 1e-6; p <- p / sum(p); nll <- nll - RTMB::dmultinom(x, prob = p, size = 30, log = TRUE) }; nll }
o <- MakeADFun(h, list(m = 5, z = numeric(5)), random = "z", silent = TRUE); s0 <- seen; seen <- NULL; s <- o$simulate(); s1 <- seen; seen <- NULL
op <- try(oneStepPredict(o, observation.name = "obs", method = "oneStepGeneric", discrete = TRUE, subset = 1:11, range = c(0, Inf), trace = FALSE), silent = TRUE)
cat("  ", s0, "/", s1, "/", seen, " simulated totals", tapply(s$obs, rep(1:5, each = K), sum), "residuals finite", if (inherits(op, "try-error")) op else sum(is.finite(op$residual)), "of 11\n")
