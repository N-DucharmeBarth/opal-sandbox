# Claim 2: independent re-implementation of the penalised Methot-Taylor fits of io-yft (one MT update, as the study found the
# second update moves b by < 0.002), at sigma_R 0.6 and 0.456; then the comparisons with the stored Laplace and NUTS results.
source("00-common.R")
m <- io_pen()
fitp <- function(data, par, lsr) {
  par$log_sigma_r[] <- lsr
  obj <- RTMB::MakeADFun(func = cmb(opal_model, data), parameters = par, map = m$map, silent = TRUE)
  b <- bounds_for(obj, m$bounds)
  o <- nlminb(obj$par, obj$fn, obj$gr, lower = b$lower, upper = b$upper, control = list(iter.max = 1000, eval.max = 2000, rel.tol = 1e-12))
  for (i in 1:3) { g <- as.vector(obj$gr(o$par)); H <- obj$he(o$par); q <- o$par - as.vector(solve(H, g)); if (all(q >= b$lower & q <= b$upper) && obj$fn(q) <= obj$fn(o$par)) o$par <- q }
  f <- obj$fn(o$par); rep <- obj$report(o$par); H <- obj$he(o$par); V <- solve((H + t(H)) / 2)
  ir <- names(obj$par) == "rdev_y"
  list(obj = f, maxgr = max(abs(obj$gr(o$par))), B0 = exp(o$par[["log_B0"]]), depl = tail(rep$static_depletion_y, 1),
       se_rdev = sqrt(diag(V)[ir]), par = obj$env$parList(o$par), minEig = min(eigen(H, TRUE, only.values = TRUE)$values))
}
res <- list()
for (sg in c(0.6, 0.456)) {
  d1 <- m$data; d1$bias_adj_y[] <- 1
  f1 <- fitp(d1, m$parameters, log(sg))
  b <- pmin(pmax(1 - f1$se_rdev^2 / sg^2, 0), 1)
  dmt <- m$data; dmt$bias_adj_y <- b
  fm <- fitp(dmt, f1$par, log(sg))
  b2 <- pmin(pmax(1 - fm$se_rdev^2 / sg^2, 0), 1)
  res[[as.character(sg)]] <- list(b1 = f1, mt = fm, b = b, b2 = b2)
  cat(sprintf("sigma_R %.3f: b=1 obj %.4f maxgr %.1e B0 %.4e depl %.4f | MT (mean b %.3f, %d at 0) obj %.4f maxgr %.1e B0 %.4e depl %.4f | max|b2-b| %.4f\n",
    sg, f1$obj, f1$maxgr, f1$B0, f1$depl, mean(b), sum(b == 0), fm$obj, fm$maxgr, fm$B0, fm$depl, max(abs(b2 - b))))
}
saveRDS(res, file.path(ROUT, "s02a-io-yft-mt.rds"))
rs <- readRDS(file.path(IO, "02-summary-random.rds")); nf <- readRDS(file.path(IO, "03-mcmc-fixed-dense-analysis.rds"))
nr <- readRDS(file.path(IO, "03-mcmc-random-dense-analysis.rds"))
lap <- rs$point[["B0"]]; nuts06 <- mean(nf$Qall[, 1]); pct <- function(a, b) sprintf("%+.2f%%", 100 * (a / b - 1))
cat("Laplace B0 (run)", format(lap, digits = 5), " NUTS fixed-sigma mean B0", format(nuts06, digits = 5), " median", format(median(nf$Qall[, 1]), digits = 5), "\n")
cat("MT 0.6 vs NUTS fixed mean:", pct(res[["0.6"]]$mt$B0, nuts06), "  MT 0.456 vs Laplace:", pct(res[["0.456"]]$mt$B0, lap), "\n")
pen06 <- res[["0.6"]]$b1$B0; p456 <- res[["0.456"]]$b1$B0; mt456 <- res[["0.456"]]$mt$B0; mt06 <- res[["0.6"]]$mt$B0
cat(sprintf("gap pen(0.6,b=1) -> Laplace: %.2f%% of pen; sigma first: sigma %.2f%%, ramp %.2f%%; ramp first: ramp %.2f%%, sigma %.2f%%; residual MT(0.456) vs Laplace %s\n",
  100 * (1 - lap / pen06), 100 * (1 - p456 / pen06), 100 * (p456 - mt456) / pen06, 100 * (1 - mt06 / pen06), 100 * (mt06 - mt456) / pen06, pct(mt456, lap)))
