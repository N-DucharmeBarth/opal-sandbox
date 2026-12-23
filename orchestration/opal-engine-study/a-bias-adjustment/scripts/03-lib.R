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

# The io-yft procedure (03-io-yft-mt.R) as a function, for other models. d0$bias_adj_y of the model is replaced by 1 for the "b=1" fit;
# the model's own ramp is fitted too ("own"). Returns a list of fits' quantities.
mt_study <- function(m, name, sg, tol = 0.02) {
  d0 <- m$data; own <- d0$bias_adj_y; d1 <- d0; d1$bias_adj_y <- rep(1, length(own)); r <- list()
  fo <- pen_fit(m, d0, log_sigma_r = log(sg)); r$own <- list(fit_summary = c(obj = fo$objective, maxgr = fo$maxgr), qty = qty(fo$obj, fo$par, d0, name), b = own)
  f0 <- pen_fit(m, d1, start = fo$parameters, log_sigma_r = log(sg)); r$one <- list(fit_summary = c(obj = f0$objective, maxgr = f0$maxgr), qty = qty(f0$obj, f0$par, d1, name))
  mt <- mt_bias(f0); b_prev <- mt$b; r$mt0 <- list(b = mt$b, se = mt$se); f <- f0; it <- 0
  repeat { it <- it + 1; d <- d0; d$bias_adj_y <- b_prev; f <- pen_fit(m, d, start = f$parameters, log_sigma_r = log(sg)); mt <- mt_bias(f); dchg <- max(abs(mt$b - b_prev))
    fm <- list(it = it, b_used = b_prev, b_next = mt$b, max_change = dchg, fit_summary = c(obj = f$objective, maxgr = f$maxgr), qty = qty(f$obj, f$par, d, name))
    r[[sprintf("mt_iter%d", it)]] <- fm; cat(name, sg, "MT iter", it, "obj", f$objective, "max |db|", round(dchg, 4), "\n"); if (dchg < tol || it >= 4) break; b_prev <- mt$b }
  rp <- fit_ss3_ramp(fm$b_next); fr <- f; ramp_b <- rp$ramp; it2 <- 0; ri <- list()
  repeat { it2 <- it2 + 1; d <- d0; d$bias_adj_y <- ramp_b; fr <- pen_fit(m, d, start = fr$parameters, log_sigma_r = log(sg)); mtr <- mt_bias(fr); rp2 <- fit_ss3_ramp(mtr$b); dchg <- max(abs(rp2$ramp - ramp_b))
    ri[[it2]] <- list(ramp_par_used = rp$par, ramp_used = ramp_b, ramp_par_next = rp2$par, max_change = dchg, fit_summary = c(obj = fr$objective, maxgr = fr$maxgr), qty = qty(fr$obj, fr$par, d, name))
    cat(name, sg, "ramp iter", it2, "obj", fr$objective, "max |dramp|", round(dchg, 4), "\n"); if (dchg < tol || it2 >= 3) break; ramp_b <- rp2$ramp; rp <- rp2 }
  r$ramp_iters <- ri; r
}
