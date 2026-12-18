# Penalised-fit and Methot-Taylor helpers (tasks 3 and 4). Sources 02-lib.R.
source("/home/user/wt-a/orchestration/opal-engine-study/a-bias-adjustment/scripts/02-lib.R")

# penalised fit (rdev_y as parameters, sigma_R fixed at exp(log_sigma_r)) from a start; box bounds from m$bounds
pen_fit <- function(m, data, start = m$parameters, log_sigma_r = NULL) {
  p <- start; if (!is.null(log_sigma_r)) p$log_sigma_r[] <- log_sigma_r
  obj <- pen_obj(m, data = data, parameters = p); nm <- opal:::.opal_expand_parameter_names(names(obj$par))
  lo <- m$bounds$lower[nm]; up <- m$bounds$upper[nm]; lo[is.na(lo)] <- -Inf; up[is.na(up)] <- Inf
  o <- nlminb(obj$par, obj$fn, obj$gr, lower = lo, upper = up, control = list(iter.max = 500, eval.max = 1000, rel.tol = 1e-12, x.tol = 1e-12))
  for (i in 1:3) { g <- obj$gr(o$par); H <- obj$he(o$par); st <- tryCatch(solve(H, g), error = function(e) NULL)   # Newton polish, accepted if it lowers fn
    if (is.null(st)) break; q <- pmin(pmax(o$par - st, lo), up); if (obj$fn(q) <= obj$fn(o$par)) { o$par <- q; o$objective <- obj$fn(q) } else break }
  obj$fn(o$par); par <- obj$env$last.par.best
  list(obj = obj, par = par, opt = o, objective = obj$fn(par), maxgr = max(abs(obj$gr(par))), parameters = obj$env$parList(par = par))
}
# Methot and Taylor (2011): b_y = 1 - SE(rdev_y)^2 / sigma_R^2 from the joint penalised Hessian, truncated to [0, 1]
mt_bias <- function(fit) {
  H <- fit$obj$he(fit$par); H <- (H + t(H)) / 2; V <- solve(H); i <- which(names(fit$obj$par) == "rdev_y")
  se <- sqrt(diag(V)[i]); sg <- exp(fit$parameters$log_sigma_r)[1]
  list(b = pmin(pmax(1 - se^2 / sg^2, 0), 1), se = se, sigma_r = sg, pd = min(eigen(H, only.values = TRUE)$values) > 0)
}
# SS3's five-parameter ramp: 0 up to y1, linear up to bmax at y2, bmax to y3, linear down to 0 at y4, 0 after; least squares to b
ss3_ramp <- function(y, p) { y1 <- p[1]; y2 <- p[2]; y3 <- p[3]; y4 <- p[4]; bm <- p[5]
  ifelse(y <= y1, 0, ifelse(y < y2, bm * (y - y1) / (y2 - y1), ifelse(y <= y3, bm, ifelse(y < y4, bm * (y4 - y) / (y4 - y3), 0)))) }
fit_ss3_ramp <- function(b) {
  y <- seq_along(b); n <- length(b); best <- NULL
  loss <- function(p) { if (!(p[1] < p[2] && p[2] <= p[3] && p[3] < p[4]) || p[5] < 0 || p[5] > 1) return(1e6); sum((b - ss3_ramp(y, p))^2) }
  starts <- list(c(1, .1 * n, .9 * n, n, max(b)), c(.05 * n, .3 * n, .8 * n, .95 * n, max(b)), c(.1 * n, .4 * n, .7 * n, n, mean(b)), c(0, .2 * n, .6 * n, .9 * n, quantile(b, .9)))
  for (s in starts) { s <- unname(s); o <- optim(s, loss, method = "Nelder-Mead", control = list(maxit = 20000, reltol = 1e-14)); o <- optim(o$par, loss, method = "Nelder-Mead", control = list(maxit = 20000, reltol = 1e-14))
    if (is.null(best) || o$value < best$value) best <- o }
  names(best$par) <- c("last_early_yr", "first_full_yr", "last_full_yr", "first_recent_yr", "max_bias_adj")
  list(par = best$par, ramp = ss3_ramp(y, best$par), rmse = sqrt(best$value / n))
}
