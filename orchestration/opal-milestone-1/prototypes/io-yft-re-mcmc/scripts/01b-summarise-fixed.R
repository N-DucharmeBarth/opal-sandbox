source("/home/user/work/s/00-setup.R"); source("/home/user/work/s/common.R")
r <- readRDS(file.path(OUT, "01-fit-fixed.rds")); fit <- r$fit
obj <- opal_rtmb(fit, fresh = TRUE); par <- obj$env$last.par.best
tsd <- system.time(sd <- RTMB::sdreport(obj))[[3]]
fw <- fleet_weights(fit)
pt <- quantities(fit, obj, par); ms <- msy_at(fit, obj, par, fw)
# SEs: delta method via sdreport for depletion; parameters for rdev; log_B0
est <- summary(sd, "fixed"); pf <- summary(sd, "report")
nm <- rownames(est); se <- function(n, i = NULL) est[nm == n, 2][i]
rs <- pf[grep("^static_depletion_y", rownames(pf)), , drop = FALSE]
# MSY uncertainty from joint-normal draws on the full parameter vector (same as derived-uncertainty prototype)
Sg <- sd$cov.fixed; set.seed(1); nd <- 300; Sg <- (Sg + t(Sg)) / 2
L <- t(chol(Sg)); draws <- t(sd$par.fixed + L %*% matrix(rnorm(nrow(Sg) * nd), nrow(Sg)))
dq <- t(apply(draws, 1, function(p) { pf2 <- p; c(quantities(fit, obj, pf2)[c("B0","depl_term","rdev_mean")], msy_at(fit, obj, pf2, fw)) }))
res <- list(sec_fit = r$sec, objective = fit$fit$opt$objective, max_grad = max(abs(obj$gr(par))), pdHess = sd$pdHess,
  sdreport_sec = tsd, point = pt, msy = ms, depl_se = tail(rs[, 2], 1), fw = fw,
  log_B0_se = est[nm == "log_B0", 2], rdev_se = est[nm == "rdev_y", 2][rdev_idx],
  draws = dq, hess_eig = range(eigen(solve(Sg), only.values = TRUE)$values))
saveRDS(res, file.path(OUT, "01-summary-fixed.rds")); str(res, 1)
print(apply(dq, 2, qs))
