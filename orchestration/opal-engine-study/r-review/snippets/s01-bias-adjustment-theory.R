# Claim 1: statistics of the bias adjustment, on a toy model with a known answer, and where opal applies bias_adj_y.
# Truth: R_t = R0 exp(r_t - sigma^2/2), r_t ~ N(0, sigma^2), so E[R_t] = R0 (the mean parameterisation opal uses with b = 1).
# Data: a log-scale recruitment index for the first half of the years (informative), and one natural-scale aggregate
# (the sum of all recruits, CV 5%, like a biomass) that also depends on the uninformed second half.
# Fits of log R0 with sigma fixed at the truth: penalised b = 1, penalised Methot-Taylor b_t = 1 - SE_t^2 / sigma^2 (SE from
# the joint inverse Hessian of the b = 1 fit, one update), Laplace b = 1 (RTMB). Bias of log R0 over replicates.
suppressPackageStartupMessages(library(RTMB))
set.seed(20261218); n <- 50; inf <- 1:25; sg <- 0.6; tau <- 0.2; cv <- 0.05; R0 <- 1000; nrep <- 300
fit_one <- function(dat, b, random) {
  f <- function(p) { getAll(p); lR <- lR0 + r - b * sg^2 / 2
    -sum(dnorm(dat$logI, lR[inf], tau, log = TRUE)) - dnorm(dat$logS, log(sum(exp(lR))), cv, log = TRUE) - sum(dnorm(r, 0, sg, log = TRUE)) }
  obj <- MakeADFun(f, list(lR0 = log(500), r = numeric(n)), random = if (random) "r", silent = TRUE)
  o <- nlminb(obj$par, obj$fn, obj$gr); list(lR0 = o$par[["lR0"]], obj = obj, par = obj$env$last.par.best)
}
res <- t(replicate(nrep, {
  r <- rnorm(n, 0, sg); lR <- log(R0) + r - sg^2 / 2
  dat <- list(logI = lR[inf] + rnorm(length(inf), 0, tau), logS = log(sum(exp(lR))) + rnorm(1, 0, cv))
  p1 <- fit_one(dat, rep(1, n), FALSE)
  H <- p1$obj$he(p1$par); se <- sqrt(diag(solve(H)))[-1]; bmt <- pmin(pmax(1 - se^2 / sg^2, 0), 1)
  pm <- fit_one(dat, bmt, FALSE); la <- fit_one(dat, rep(1, n), TRUE)
  c(pen_b1 = p1$lR0, pen_mt = pm$lR0, laplace_b1 = la$lR0, mean_b_inf = mean(bmt[inf]), mean_b_uninf = mean(bmt[-inf]))
}))
est <- res[, 1:3] - log(R0)
cat(sprintf("replicates %d, sigma %.2f, informed years %d of %d\n", nrep, sg, length(inf), n))
cat(sprintf("%-11s bias of log R0 %+.4f (MC se %.4f); RMSE %.4f\n", colnames(est), colMeans(est), apply(est, 2, sd) / sqrt(nrep), sqrt(colMeans(est^2))), sep = "")
cat(sprintf("mean Methot-Taylor b: informed years %.3f, uninformed years %.3f (theory: tau^2/(...) -> %.3f and 0)\n",
            mean(res[, 4]), mean(res[, 5]), sg^2 / (sg^2 + tau^2)))
cat(sprintf("expected bias of penalised b = 1 if uninformed years' recruits are under-predicted by exp(-sigma^2/2): about +%.3f * share of the aggregate from those years\n", sg^2 / 2))

# Variant: only the log-scale index (no natural-scale aggregate). Here the model is linear-Gaussian in (log R0, r), the joint
# mode equals the marginal MLE, and the Methot-Taylor b_t < 1 is not a correction but a bias.
fit_two <- function(dat, b, random) {
  f <- function(p) { getAll(p); lR <- lR0 + r - b * sg^2 / 2
    -sum(dnorm(dat$logI, lR[inf], tau, log = TRUE)) - sum(dnorm(r, 0, sg, log = TRUE)) }
  obj <- MakeADFun(f, list(lR0 = log(500), r = numeric(n)), random = if (random) "r", silent = TRUE)
  o <- nlminb(obj$par, obj$fn, obj$gr); list(lR0 = o$par[["lR0"]], obj = obj, par = obj$env$last.par.best)
}
set.seed(7); res2 <- t(replicate(200, {
  r <- rnorm(n, 0, sg); lR <- log(R0) + r - sg^2 / 2; dat <- list(logI = lR[inf] + rnorm(length(inf), 0, tau))
  p1 <- fit_two(dat, rep(1, n), FALSE); H <- p1$obj$he(p1$par); se <- sqrt(diag(solve(H)))[-1]; bmt <- pmin(pmax(1 - se^2 / sg^2, 0), 1)
  c(pen_b1 = p1$lR0, pen_mt = fit_two(dat, bmt, FALSE)$lR0, laplace_b1 = fit_two(dat, rep(1, n), TRUE)$lR0) }))
e2 <- res2 - log(R0)
cat("\nlog-index-only variant (200 replicates):\n"); cat(sprintf("%-11s bias of log R0 %+.4f (MC se %.4f)\n", colnames(e2), colMeans(e2), apply(e2, 2, sd) / sqrt(200)), sep = "")
