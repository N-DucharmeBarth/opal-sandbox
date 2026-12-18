# Task 3 (io-yft): penalised fits with bias_adj_y = 1, a Methot-Taylor b_y (iterated) and SS3's five-parameter ramp fitted to it, at sigma_R 0.6 and 0.456.
# Saves output/03-io-yft-mt.rds. Compare with the run's Laplace and NUTS in 04-compare-io-yft.R.
source("/home/user/wt-a/orchestration/opal-engine-study/a-bias-adjustment/scripts/03-lib.R")
m <- model_inputs("io-yft"); d0 <- m$data; n <- d0$n_year; res <- list()
for (sg in c(0.6, 0.456)) {
  key <- sprintf("s%.3f", sg); r <- list()
  f0 <- pen_fit(m, d0, log_sigma_r = log(sg)); cat(key, "b=1: obj", f0$objective, "maxgr", f0$maxgr, "\n")
  r$one <- list(fit_summary = c(obj = f0$objective, maxgr = f0$maxgr), qty = qty(f0$obj, f0$par, d0, "io-yft"), rdev = f0$parameters$rdev_y)
  mt <- mt_bias(f0); b_prev <- mt$b; r$mt0 <- list(b = mt$b, se = mt$se, pd = mt$pd)
  # Methot-Taylor, iterated (b from the previous fit's inverse Hessian) up to 4 times or until max |change| < 0.02
  f <- f0; it <- 0; fm <- NULL
  repeat { it <- it + 1; d <- d0; d$bias_adj_y <- b_prev; f <- pen_fit(m, d, start = f$parameters, log_sigma_r = log(sg)); mt <- mt_bias(f); dchg <- max(abs(mt$b - b_prev))
    cat(key, "MT iter", it, "obj", f$objective, "maxgr", f$maxgr, "max |db|", round(dchg, 4), " mean b", round(mean(b_prev), 3), "\n")
    fm <- list(it = it, b_used = b_prev, b_next = mt$b, max_change = dchg, fit_summary = c(obj = f$objective, maxgr = f$maxgr), qty = qty(f$obj, f$par, d, "io-yft"), rdev = f$parameters$rdev_y)
    r[[sprintf("mt_iter%d", it)]] <- fm; if (dchg < 0.02 || it >= 4) break; b_prev <- mt$b }
  # SS3 ramp fitted to the final b used in the last MT iteration (b_next is the b the final fit implies)
  rp <- fit_ss3_ramp(fm$b_next); cat(key, "ramp", round(rp$par, 1), "rmse", round(rp$rmse, 3), "\n")
  fr <- f; ramp_b <- rp$ramp; it2 <- 0; ramp_iters <- list()
  repeat { it2 <- it2 + 1; d <- d0; d$bias_adj_y <- ramp_b; fr <- pen_fit(m, d, start = fr$parameters, log_sigma_r = log(sg)); mtr <- mt_bias(fr); rp2 <- fit_ss3_ramp(mtr$b); dchg <- max(abs(rp2$ramp - ramp_b))
    cat(key, "ramp iter", it2, "obj", fr$objective, "maxgr", fr$maxgr, "max |dramp|", round(dchg, 4), "\n")
    ramp_iters[[it2]] <- list(ramp_used = ramp_b, ramp_par_used = rp$par, mt_b_at_fit = mtr$b, ramp_next = rp2$ramp, ramp_par_next = rp2$par, max_change = dchg, fit_summary = c(obj = fr$objective, maxgr = fr$maxgr), qty = qty(fr$obj, fr$par, d, "io-yft"), rdev = fr$parameters$rdev_y)
    if (dchg < 0.02 || it2 >= 3) break; ramp_b <- rp2$ramp; rp <- rp2 }
  r$ramp_iters <- ramp_iters; res[[key]] <- r
  saveRDS(res, file.path(OUT, "03-io-yft-mt.rds"))
}
cat("DONE\n")
