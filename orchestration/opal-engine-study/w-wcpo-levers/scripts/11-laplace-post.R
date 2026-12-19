# Step 2/4 post-processing of the (d) Laplace fit (or its checkpoint if the cap stopped it): final gradient check (+ polish by an nlminb restart if
# the projected max gradient > 1e-3), pdHess of the Schur-complement fixed-effect Hessian, random-effect Hessian condition at the mode, B0, depletion, MSY, sigma_R.
source("/home/user/wt-w/orchestration/opal-engine-study/w-wcpo-levers/scripts/11-common.R")
TAG <- Sys.getenv("W_TAG", "11-laplace-d")
res <- if (file.exists(file.path(OUT, paste0(TAG, ".rds")))) readRDS(file.path(OUT, paste0(TAG, ".rds"))) else { ck <- readRDS(file.path(OUT, paste0(TAG, "-checkpoint.rds"))); list(finished = FALSE, par = ck$par, full = ck$full, sec = NA) }
pen <- readRDS(file.path(OUT, "11-pen-summary.rds"))
obj0 <- re_obj(pen$parameters); b <- re_bounds(obj0); th <- res$par; stopifnot(length(th) == length(obj0$par)); names(th) <- names(obj0$par)
# rebuild at the end point with the stored conditional modes as the inner start
pl <- obj0$env$parList(par = res$full); r0 <- obj0$env$random; pl$rdev_y <- res$full[r0]
obj <- re_obj(pl); th <- pmin(pmax(th, b$lower), b$upper)
t0 <- now(); f <- obj$fn(th); cat(sprintf("objective at end point %.6f (first call %.0f s)\n", f, now() - t0))
t0 <- now(); g <- obj$gr(th); gp <- proj_grad(g, th, b); cat(sprintf("gradient %.0f s; max|g| %.3g, projected %.3g\n", now() - t0, max(abs(g)), max(abs(gp))))
out <- list(objective_end = f, maxgr_end = max(abs(g)), maxgr_proj_end = max(abs(gp)), grad_end = g, at_bound = names(th)[th <= b$lower + 1e-8 | th >= b$upper - 1e-8], polish = "none")
names(out$grad_end) <- opal:::.opal_expand_parameter_names(names(th)); cat("largest |gradient| components:\n"); print(head(sort(abs(out$grad_end), decreasing = TRUE), 6))
if (max(abs(gp)) > 1e-3 && isTRUE(res$finished)) {
  cat("projected max gradient > 1e-3: restarting nlminb from the end point (polish)\n"); se <- res$se_scale %||% scale_se(pen$parameters, obj0)
  o <- nlminb(th, function(p) obj$fn(p), function(p) { gg <- obj$gr(p); cat(sprintf("polish gr: proj %.3g\n", max(abs(proj_grad(gg, p, b))))); flush.console(); gg }, lower = b$lower, upper = b$upper, scale = 1 / se, control = list(iter.max = 50, eval.max = 100))
  th <- o$par; f <- o$objective; g <- obj$gr(th); gp <- proj_grad(g, th, b)
  out$polish <- "nlminb restart from the end point"; out$polish_opt <- o[c("objective", "convergence", "iterations", "evaluations", "message")]
  out$objective_final <- f; out$maxgr_final <- max(abs(g)); out$maxgr_proj_final <- max(abs(gp)); cat(sprintf("after polish: obj %.6f max|g| %.3g projected %.3g\n", f, max(abs(g)), max(abs(gp))))
} else { out$polish <- if (isTRUE(res$finished)) "none needed" else "none: the fit was stopped at its time cap (not converged)"; out$objective_final <- f; out$maxgr_final <- max(abs(g)); out$maxgr_proj_final <- max(abs(gp)) }
# finite-difference check of the Laplace gradient on its largest component (central difference, h = 1e-3 in that parameter), to tell a driver problem from a gradient problem
k <- which.max(abs(g)); h <- 1e-3; tp <- th; tm <- th; tp[k] <- tp[k] + h; tm[k] <- tm[k] - h; t0 <- now(); fp <- obj$fn(tp); fm <- obj$fn(tm); fd <- (fp - fm) / (2 * h)
out$fd_check <- list(parameter = names(out$grad_end)[k], analytic = g[k], central_difference = fd, h = h, sec = now() - t0); cat(sprintf("FD check on %s: analytic %.4f, central difference %.4f (%.0f s)\n", names(out$grad_end)[k], g[k], fd, now() - t0))
obj$fn(th)  # restore the inner modes at th
out$par <- th; out$bounds <- b
full <- obj$env$last.par.best; r <- obj$env$random
# random-effect Hessian at the mode
Hr <- as.matrix(forceSymmetric(obj$env$spHess(full, random = TRUE), "L")); ev <- eigen(Hr, symmetric = TRUE, only.values = TRUE)$values
out$re_hessian <- list(min = min(ev), max = max(ev), cond = max(ev) / min(ev), n = length(ev)); cat(sprintf("RE Hessian eig %.4g .. %.4g, condition %.4g\n", min(ev), max(ev), max(ev) / min(ev)))
# fixed-effect Hessian: Schur complement of the joint Hessian at the Laplace mode
pj <- obj$env$parList(par = full); oj <- RTMB::MakeADFun(func = cmb(opal_model, D0), parameters = pj, map = re_map(), random = NULL, silent = TRUE)
Hj <- oj$he(oj$par); Hj <- (Hj + t(Hj)) / 2; u <- which(names(oj$par) == "rdev_y"); S <- Hj[-u, -u] - Hj[-u, u] %*% solve(Hj[u, u], Hj[u, -u]); S <- (S + t(S)) / 2
nmf <- names(oj$par)[-u]; es <- eigen(S, symmetric = TRUE); free <- !(th <= b$lower + 1e-8 | th >= b$upper - 1e-8); Sf <- S[free, free]; esf <- eigen(Sf, symmetric = TRUE)$values
out$schur <- list(eig = es$values, cond = max(es$values) / min(es$values), pd_all = all(es$values > 0), n_free = sum(free), eig_free = esf, pd_free = all(esf > 0), cond_free = max(esf) / min(esf), n_at_bound = sum(!free), names = nmf)
cat(sprintf("Schur Hessian (27 fixed effects): eig %.3g .. %.3g, condition %.3g, positive definite: %s; excluding %d at bounds: eig %.3g .. %.3g, pd %s\n", min(es$values), max(es$values), out$schur$cond, out$schur$pd_all, sum(!free), min(esf), max(esf), all(esf > 0)))
se <- sqrt(pmax(diag(tryCatch(solve(Sf), error = function(e) matrix(NA, sum(free), sum(free)))), 0)); names(se) <- nmf[free]; out$se_free <- se
# quantities
rep <- obj$report(full); ssb <- rep$spawning_biomass_y; B0 <- rep$B0; sg <- rep$sigma_r
out$quant <- list(B0 = B0, sigma_R = exp(th[names(th) == "log_sigma_r"]), sigma_R_report = sg, terminal_ssb = tail(ssb, 1), depletion_terminal = tail(ssb, 1) / B0, ssb = ssb, h = exp(pj$log_h), R0 = rep$R0, rdev_sd = sd(full[r]), rdev_rms = sqrt(mean(full[r]^2)))
cat(sprintf("B0 %.5g, terminal SSB %.5g, terminal depletion %.4f, sigma_R %.4f (report %.4f), sd(rdev) %.4f\n", B0, tail(ssb, 1), tail(ssb, 1) / B0, exp(th[names(th) == "log_sigma_r"]), sg, sd(full[r])))
out$msy <- tryCatch({ d <- D0; year <- d$n_year; catch <- apply(d$catch_obs_ysf, 3, sum, na.rm = TRUE); fw <- catch / sum(catch)
  sel <- matrix(rep$sel_fya[, year, ], d$n_fishery, d$n_age); weight <- matrix(rep$weight_fya_mod[, year, ], d$n_fishery, d$n_age)
  eq <- function(u) opal:::.opal_equilibrium(u, fw, sel, weight, rep$M_a, rep$spawning_potential_a, rep$alpha, rep$beta, d$n_season)
  grid <- seq(0, 1, length.out = 201); y <- vapply(grid, function(u) eq(u)$yield, numeric(1)); k <- which.max(y)
  um <- optimise(function(u) -eq(u)$yield, grid[c(max(1, k - 1), min(201, k + 1))], tol = 1e-9)$minimum; s <- eq(um)
  list(msy = s$yield, b_msy = s$spawning, u_msy = um, terminal_b_bmsy = tail(ssb, 1) / s$spawning, depletion_msy = s$spawning / B0, fleet_weights = fw, note = "equilibrium from the report, opal:::.opal_equilibrium, fleet weights = share of total observed catch weight, last-year selectivity") }, error = function(e) conditionMessage(e))
str(out$msy[c("msy", "b_msy", "u_msy", "terminal_b_bmsy")]); out$full <- full; out$load_end <- load1()
saveRDS(out, file.path(OUT, paste0(TAG, "-post.rds")))
