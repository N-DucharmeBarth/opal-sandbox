# Claims 2 and 4: Laplace against the NUTS marginal of the same RE model (joint NUTS of rdev and theta: its theta-marginal is the
# exact posterior of the model the Laplace fit approximates, same priors). Compares location and scale on the log scale, and
# asks whether the depletion gap is "mode against mean": marginal mode vs mean vs median of the NUTS draws.
source("00-common.R")
rs <- readRDS(file.path(IO, "02-summary-random.rds")); sd <- readRDS(file.path(IO, "02b-re-warm-sd.rds"))$sd
x <- readRDS(file.path(IO, "03-mcmc-random-dense.rds"))$res; nw <- x$warmup; S <- x$samples[-seq_len(nw), , , drop = FALSE]
get <- function(v) as.vector(S[, , match(v, dimnames(S)[[3]])])
mode_kde <- function(v) { d <- density(v, n = 4096, adjust = 1.2); d$x[which.max(d$y)] }
skew <- function(v) mean((v - mean(v))^3) / sd(v)^3
lse <- sqrt(diag(sd$cov.fixed)); names(lse) <- names(sd$par.fixed)
for (v in c("log_B0", "log_sigma_r")) { d <- get(v)
  cat(sprintf("%-11s Laplace %.4f (SE %.4f) | NUTS mean %.4f median %.4f KDE mode %.4f sd %.4f skew %.2f | (Laplace - mode)/sd %+.2f\n", v,
    sd$par.fixed[[v]], lse[[v]], mean(d), median(d), mode_kde(d), sd(d), skew(d), (sd$par.fixed[[v]] - mode_kde(d)) / sd(d))) }
for (tag in c("random", "fixed")) { Q <- readRDS(file.path(IO, sprintf("03-mcmc-%s-dense-analysis.rds", tag)))$Qall
  for (k in 1:2) { d <- Q[, k]; cat(sprintf("NUTS %-6s %-9s mean %.5g median %.5g KDE mode %.5g sd %.3g skew %.2f\n", tag, colnames(Q)[k] %||% c("B0", "depl")[k], mean(d), median(d), mode_kde(d), sd(d), skew(d))) } }
cat(sprintf("Laplace point: B0 %.5g, terminal depletion %.4f (plug-in at the conditional modes)\n", rs$point[["B0"]], rs$point[["depl_term"]]))
## Is the depletion plug-in shrunk? terminal depletion depends on the last ~years of deviations whose conditional modes are shrunk to 0.
rd <- rs$rdev; rse <- rs$rdev_se_all; n <- length(rd)
cat(sprintf("last 12 deviations: Laplace modes mean %.3f, SE mean %.3f (sigma_R %.3f); NUTS means of the same:", mean(tail(rd, 12)), mean(tail(rse, 12)), exp(sd$par.fixed[["log_sigma_r"]])))
nm <- sprintf("rdev_y[%d]", (n - 11):n); cat(sprintf(" %.3f\n", mean(sapply(nm, function(v) mean(get(v))))))
## posterior mean of exp(rdev) for poorly-informed recent years vs exp(mode): the Jensen gap the plug-in misses
e <- sapply(nm, function(v) mean(exp(get(v)))); cat(sprintf("mean over last 12 steps of E[exp(rdev)] %.3f vs exp(mode) %.3f\n", mean(e), mean(exp(tail(rd, 12)))))
