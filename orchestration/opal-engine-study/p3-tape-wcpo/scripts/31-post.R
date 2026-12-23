# P3a diagnostics at the end point of a stage fit (S3_STAGE, S3_DRIVER; uses the checkpoint if the fit hit its cap):
# gradient, central-difference check, finite-difference Hessian of the Laplace gradient (pdHess), one Newton step from it (the "Newton polish"),
# inner Hessian eigenvalues, B0 / depletion / sigma_R. S3_FDH=0 skips the Hessian.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
STAGE <- as.integer(Sys.getenv("S3_STAGE", "3")); DRV <- Sys.getenv("S3_DRIVER", "e"); TAG <- Sys.getenv("S3_TAG", sprintf("31-stage%d-%s", STAGE, DRV)); FDH <- Sys.getenv("S3_FDH", "1") == "1"
st <- stage_setup(STAGE); { Mx <- st$M; if (st$sig_free) Mx$log_sigma_r <- NULL; p3_set_fixed(st$P, Mx) }
fin <- file.path(OUT, paste0(TAG, ".rds")); ck <- file.path(OUT, paste0(TAG, "-checkpoint.rds")); res <- if (file.exists(fin)) readRDS(fin) else readRDS(ck)
th <- res$par; full0 <- res$full
obj0 <- st_obj(st); b <- st_bounds(st, obj0); names(th) <- names(obj0$par)
pl <- obj0$env$parList(par = full0); obj <- st_obj(st, P = pl)   # inner start = stored modes
nmx <- opal:::.opal_expand_parameter_names(names(th)); out <- list(tag = TAG, th0 = th)
t0 <- now(); f <- obj$fn(th); g <- obj$gr(th); gp <- proj_grad(g, th, b); cat(sprintf("end point: objective %.6f, max|g| %.4g (projected %.4g) [%.0f s]\n", f, max(abs(g)), max(abs(gp)), now() - t0))
k <- which.max(abs(gp)); h <- 1e-3; tp <- th; tm <- th; tp[k] <- tp[k] + h; tm[k] <- tm[k] - h; fd <- (obj$fn(tp) - obj$fn(tm)) / (2 * h)
cat(sprintf("central difference on %s: analytic %.5f, difference %.5f\n", nmx[k], g[k], fd)); out$fd_check <- list(par = nmx[k], analytic = g[k], fd = fd)
obj$fn(th)
if (FDH) {
  n <- length(th); H <- matrix(NA_real_, n, n); hh <- pmax(1e-4, 1e-4 * abs(th)); t0 <- now()
  for (i in seq_len(n)) { tp <- th; tp[i] <- tp[i] + hh[i]; obj$fn(tp); gi <- obj$gr(tp); H[, i] <- (gi - g) / hh[i]; cat(sprintf("  H column %d/%d [%.0f s]\n", i, n, now() - t0)); flush.console() }
  H <- (H + t(H)) / 2; ev <- eigen(H, symmetric = TRUE); out$H <- H; out$H_eig <- ev$values
  free <- !((th <= b$lower + 1e-8 & g > 0) | (th >= b$upper - 1e-8 & g < 0)); ev2 <- eigen(H[free, free], symmetric = TRUE)$values; out$H_eig_free <- ev2
  cat(sprintf("outer Hessian (finite difference of the Laplace gradient): eig %.4g .. %.4g, positive definite on the %d free parameters: %s, condition %.3g\n", min(ev2), max(ev2), sum(free), all(ev2 > 0), max(ev2) / min(ev2)))
  p <- numeric(n); p[free] <- -solve(H[free, free] + diag(pmax(0, 1e-8 - min(ev2)) , sum(free)), g[free]); thn <- pmin(pmax(th + p, b$lower), b$upper)
  fn1 <- obj$fn(thn); g1 <- obj$gr(thn); gp1 <- proj_grad(g1, thn, b); cat(sprintf("after one Newton step: objective %.6f (%.2e), max|g| %.4g, step max %.3g\n", fn1, fn1 - f, max(abs(gp1)), max(abs(thn - th))))
  out$newton <- list(objective = fn1, maxgr = max(abs(gp1)), par = thn, step = thn - th, g = g1); out$H_free <- free
  if (fn1 < f) { th <- thn; f <- fn1; g <- g1; gp <- gp1 }
}
obj$fn(th); full <- obj$env$last.par.best; r <- obj$env$random
Hr <- as.matrix(forceSymmetric(obj$env$spHess(full, random = TRUE), "L")); e <- eigen(Hr, symmetric = TRUE); n <- length(e$values)
out$inner <- list(min = min(e$values), max = max(e$values), cond = max(e$values) / min(e$values), eig5 = rev(e$values)[1:5])
cat(sprintf("inner Hessian at the end point: eig %.4g .. %.4g, condition %.3g\n", min(e$values), max(e$values), max(e$values) / min(e$values)))
ti <- setdiff(seq_len(D0$n_year), st$term); for (j in n:(n - 2)) { v <- rep(0, D0$n_year); v[ti] <- e$vectors[, j]; cat(sprintf("  eig %.4g : %s\n", e$values[j], blocks(v))) }
# Schur complement of the joint Hessian at the Laplace mode (W's pdHess construction), fixed effects other than sigma_R
{ pj <- obj$env$parList(par = full); oj <- st_pen_obj(st, P = pj); Hj <- oj$he(oj$par); Hj <- (Hj + t(Hj)) / 2; u <- which(names(oj$par) == "rdev_y")
  S <- Hj[-u, -u] - Hj[-u, u] %*% solve(Hj[u, u], Hj[u, -u]); S <- (S + t(S)) / 2; ix <- which(names(th) != "log_sigma_r"); stopifnot(length(ix) == nrow(S))
  atb <- (th[ix] <= b$lower[ix] + 1e-8) | (th[ix] >= b$upper[ix] - 1e-8); fr <- !atb; es <- eigen(S[fr, fr], symmetric = TRUE)$values
  out$schur <- list(eig_all = eigen(S, symmetric = TRUE)$values, eig_free = es, n_at_bound = sum(atb), at_bound = nmx[ix][atb])
  cat(sprintf("Schur Hessian (%d fixed effects; %d at a bound excluded: %s): eig %.4g .. %.4g, positive definite: %s, condition %.3g\n", nrow(S), sum(atb), paste(nmx[ix][atb], collapse = ","), min(es), max(es), all(es > 0), max(es) / min(es))) }
rep <- obj$report(full); ssb <- rep$spawning_biomass_y; B0 <- rep$B0
out$quant <- list(objective = f, B0 = B0, sigma_R = exp(if (st$sig_free) th[names(th) == "log_sigma_r"] else log(0.6)), terminal_ssb = tail(ssb, 1), depletion_terminal = tail(ssb, 1) / B0, rdev_sd = sd(full[r]), maxgr = max(abs(gp)), par = th, nm = nmx)
cat(sprintf("B0 %.5g, terminal SSB %.5g, depletion %.4f, sigma_R %.4f, sd(rdev) %.4f\n", B0, tail(ssb, 1), tail(ssb, 1) / B0, out$quant$sigma_R, sd(full[r])))
saveRDS(out, file.path(OUT, paste0(TAG, "-post.rds")))
