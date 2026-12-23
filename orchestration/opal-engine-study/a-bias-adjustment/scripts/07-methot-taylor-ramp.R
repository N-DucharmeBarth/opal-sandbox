# Task 4: helper sketch (design only; not for opal as written). Source after library(opal).
# methot_taylor_ramp(fit): from a penalised opal fit (recruitment deviations as parameters, sigma_R fixed or estimated) returns
#   b_y   the Methot and Taylor (2011) adjustment 1 - SE(rdev_y)^2 / sigma_R^2 truncated to [0, 1], SE from the inverse joint Hessian;
#   ramp  SS3's five-parameter ramp fitted to b_y by least squares (last_early_yr, first_full_yr, last_full_yr, first_recent_yr, max_bias_adj);
#   ramp_b  the ramp evaluated at the steps (what to put in data$bias_adj_y).
# `bias_adj_y` of the model that produced the fit is what the fit used; the helper does not refit. One refit with the new vector is usually enough
# (measured: max change of b_y after one refit 0.01-0.02 for io-yft and opaka); `iterate = n` does the refits.
methot_taylor_ramp <- function(fit, use = c("ramp", "b_y"), iterate = 0L, tol = 0.02) {
  use <- match.arg(use)
  ss3_ramp <- function(y, p) ifelse(y <= p[1], 0, ifelse(y < p[2], p[5] * (y - p[1]) / (p[2] - p[1]), ifelse(y <= p[3], p[5], ifelse(y < p[4], p[5] * (p[4] - y) / (p[4] - p[3]), 0))))
  one <- function(fit) {
    obj <- opal_rtmb(fit, fresh = TRUE); if (length(fit$random)) stop("fit has random effects: the adjustment is b = 1 there (see mode rule)")
    par <- obj$env$last.par.best; H <- obj$he(par); H <- (H + t(H)) / 2
    if (min(eigen(H, symmetric = TRUE, only.values = TRUE)$values) <= 0) stop("Hessian not positive definite: no valid SE(rdev_y)")
    i <- which(names(obj$par) == "rdev_y"); se <- sqrt(diag(solve(H))[i]); sg <- exp(obj$env$parList(par = par)$log_sigma_r)[1]
    # steps whose deviation is fixed by the map (no SE) get b from the neighbouring estimated ones: not handled here (all deviations free in the cases tested)
    b <- pmin(pmax(1 - se^2 / sg^2, 0), 1); y <- seq_along(b); n <- length(b)
    loss <- function(p) if (!(p[1] < p[2] && p[2] <= p[3] && p[3] < p[4]) || p[5] < 0 || p[5] > 1) 1e6 else sum((b - ss3_ramp(y, p))^2)
    best <- NULL; for (s in list(c(1, .1 * n, .9 * n, n, max(b)), c(.05 * n, .3 * n, .8 * n, .95 * n, max(b)), c(.1 * n, .4 * n, .7 * n, n, mean(b)), c(0, .2 * n, .6 * n, .9 * n, unname(quantile(b, .9))))) {
      o <- optim(s, loss, method = "Nelder-Mead", control = list(maxit = 20000, reltol = 1e-14)); o <- optim(o$par, loss, method = "Nelder-Mead", control = list(maxit = 20000, reltol = 1e-14)); if (is.null(best) || o$value < best$value) best <- o }
    names(best$par) <- c("last_early_yr", "first_full_yr", "last_full_yr", "first_recent_yr", "max_bias_adj")
    list(b_y = b, se_rdev = se, sigma_r = sg, ramp = best$par, ramp_b = ss3_ramp(y, best$par), rmse = sqrt(best$value / n), mean_b_used = mean(fit$data$bias_adj_y))
  }
  out <- one(fit); out$use <- use; out
}
# Where the rule goes (design notes in results.md): a function of the estimation mode, not of the model:
#   rdev penalised (random = FALSE)          -> bias_adj_y = methot_taylor_ramp(fit)$ramp_b (after a first fit with b = 1 or the model's ramp)
#   rdev integrated (Laplace) or sampled     -> bias_adj_y = 1
