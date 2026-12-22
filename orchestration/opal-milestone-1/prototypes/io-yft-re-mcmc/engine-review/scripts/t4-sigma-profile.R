# sigma_R profile: penalised (joint) fit at each fixed sigma_R, then the Laplace marginal evaluated there
# (joint value + 0.5 logdet of the rdev block of the joint Hessian). No Laplace object is built.
.libPaths(c("/home/user/work/lib", .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB)})
fit <- readRDS("/home/user/work/s/out/01-fit-fixed.rds")$fit; d <- fit$data
x0 <- opal_rtmb(fit, fresh = TRUE); pl <- x0$env$parList(par = x0$env$last.par.best); rm(x0)
lo <- fit$bounds$lower; up <- fit$bounds$upper
res <- NULL; start <- NULL
for (s in c(0.6, 0.5, 0.456, 0.4, 0.35, 0.7)) {
  pl$log_sigma_r <- log(s)
  obj <- RTMB::MakeADFun(func = cmb(opal_model, d), parameters = pl, map = fit$map, silent = TRUE)
  p0 <- if (is.null(start)) obj$par else start
  t <- system.time({ o <- nlminb(p0, obj$fn, obj$gr, lower = lo, upper = up, control = list(iter.max = 2000, eval.max = 4000))
    for (k in 1:3) { g <- obj$gr(o$par); H <- obj$he(o$par); o$par <- o$par - solve(H, as.numeric(g)) }   # Newton polish
    H <- obj$he(o$par); H <- (H + t(H)) / 2; ir <- which(names(o$par) == "rdev_y"); ld <- as.numeric(determinant(H[ir, ir])$modulus) })[[3]]
  f <- obj$fn(o$par); rp <- obj$report(o$par); start <- o$par
  r <- c(sigma = s, joint = f, logdet = ld, laplace_at_joint_mode = f + 0.5 * ld - 0.5 * length(ir) * log(2 * pi), B0 = rp$B0, depl = tail(rp$static_depletion_y, 1), iter = o$iterations, maxgr = max(abs(obj$gr(o$par))), sec = t)
  print(signif(r, 8)); res <- rbind(res, r); rm(obj); gc(FALSE)
}
saveRDS(res, "/home/user/work/out/t4-sigma-profile.rds")
