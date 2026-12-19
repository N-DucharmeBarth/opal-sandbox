# Common helpers for P1 (reduced-rank recruitment). Engine: opal b69f483b + dm-zero-cell.patch + p1-basis.patch in /home/user/p1-lib
.libPaths(c("/home/user/p1-lib", .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB)})
P1 <- Sys.getenv("P1_DIR", "/home/user/opal-sandbox/orchestration/opal-engine-study/p1-reduced-rank")
TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")
options(opal.skip_zero_cells = TRUE)
hwm <- function() as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", grep("VmHWM", readLines("/proc/self/status"), value = TRUE))) / 1024 / 1024
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
tm <- function(e) system.time(e)[[3]]

# ---- bases ------------------------------------------------------------------------------------------------
# Basis 1: leading r eigenvectors of the AR(1) correlation, scaled by sqrt(eigenvalue). z ~ N(0, sigma_R^2 I).
basis_ar1 <- function(k, r, rho) {
  C <- rho^abs(outer(seq_len(k), seq_len(k), "-")); e <- eigen(C, symmetric = TRUE)
  B <- e$vectors[, seq_len(r), drop = FALSE] %*% diag(sqrt(e$values[seq_len(r)]), r)
  structure(B, share = sum(e$values[seq_len(r)]) / k)
}
# Basis 2: cubic B-spline (r evenly spaced basis functions) with a first-difference random-walk prior on the
# coefficients c: precision Q = D'D + eps I (eps = 1e-2 proper), c = L z with L L' = Q^-1, z ~ N(0, sigma_R^2 I).
# The covariance is scaled so that the average marginal variance of B_s c equals 1 (sigma_R = average marginal SD).
basis_spline <- function(k, r, eps = 1e-2) {
  Bs <- splines::bs(seq_len(k), df = r, degree = 3, intercept = TRUE); Bs <- matrix(Bs, k, r)
  D <- diff(diag(r)); Q <- crossprod(D) + eps * diag(r); S <- solve(Q)
  S <- S / mean(diag(Bs %*% S %*% t(Bs))); L <- t(chol(S))
  structure(Bs %*% L, share = NA_real_)
}
# Basis 3: orthonormalised Legendre polynomials in step (as MULTIFAN-CL: variable scaled to [-1,1], Gram-Schmidt), degree r-1,
# columns scaled by sqrt(k/r) so that the average marginal variance of B z is sigma_R^2 when z ~ N(0, sigma_R^2 I).
legendre <- function(x, n) { P <- matrix(1, length(x), n); if (n > 1) P[, 2] <- x; if (n > 2) for (j in 2:(n - 1)) P[, j + 1] <- ((2 * j - 1) * x * P[, j] - (j - 1) * P[, j - 1]) / j; P }
basis_poly <- function(k, r) { Q <- qr.Q(qr(legendre(seq(-1, 1, length.out = k), r))); structure(Q * sqrt(k / r), share = NA_real_) }
# Basis 4: year polynomial (degree d, d + 1 = r / 4) x season (4 quarters, orthonormal Helmert contrasts), tensor product, orthonormalised
basis_poly_season <- function(k, r) { nd <- r %/% 4; stopifnot(nd * 4 == r); yr <- ceiling(seq_len(k) / 4); Py <- legendre(seq(-1, 1, length.out = max(yr))[yr], nd)
  S <- qr.Q(qr(cbind(1, contr.helmert(4))))[(seq_len(k) - 1) %% 4 + 1, ]; T <- do.call(cbind, lapply(seq_len(nd), function(i) Py[, i] * S))
  structure(qr.Q(qr(T)) * sqrt(k / r), share = NA_real_) }
# Basis 5: one deviation per model year (indicator matrix; every quarter of a year gets that year'"'"'s deviation; quarter 1 of the series = first quarter of a year)
basis_year <- function(k) { yr <- ceiling(seq_len(k) / 4); B <- matrix(0, k, max(yr)); B[cbind(seq_len(k), yr)] <- 1; structure(B, share = NA_real_) }
make_basis <- function(type, k, r) switch(type, yr = basis_year(k), ar5 = basis_ar1(k, r, 0.5), ar9 = basis_ar1(k, r, 0.9), spl = basis_spline(k, r), pol = basis_poly(k, r), pty = basis_poly_season(k, r))
# least-squares projection of full-rank deviations onto B
project <- function(B, d) as.vector(qr.solve(B, d))

# attach a basis to opal_obj output x: data$rdev_basis, parameters$rdev_z replaces rdev_y
with_basis <- function(x, B, z0 = NULL) {
  k <- length(x$parameters$rdev_y); stopifnot(nrow(B) == k)
  x$data$rdev_basis <- unclass(B)[, , drop = FALSE]; attr(x$data$rdev_basis, "share") <- NULL
  z <- if (is.null(z0)) rep(0, ncol(B)) else z0
  names(x$parameters)[names(x$parameters) == "rdev_y"] <- "rdev_z"; x$parameters$rdev_z <- z  # same position: priors index parameters by position
  x$random <- "rdev_z"; x$map$rdev_y <- NULL
  x
}
tape_lines <- function(obj) { tp <- tempfile(); sink(tp); RTMB::GetTape(obj)$print(); sink(); n <- length(readLines(tp)) - 1L; unlink(tp); n }

# bounds of the fixed effects (x$bounds is positional, in the order of obj$par)
bounds_for <- function(obj, x) { stopifnot(nrow(x$bounds) == length(obj$par)); list(lower = x$bounds$lower, upper = x$bounds$upper) }
mk_obj <- function(x, random = x$random, silent = TRUE) RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = random, silent = silent)

# cost at fixed parameters (S's 01-measure.R template): build, tape, first/steady RE Hessian, inner solve, Laplace fn + gr
cost_measure <- function(x, lab, outdir = file.path(P1, "output"), reps_outer = 2L) {
  lg <- function(...) { cat(sprintf("[%s %.0fs hwm %.2fGB load %.1f] ", lab, proc.time()[[3]], hwm(), load1()), sprintf(...), "\n", sep = ""); flush.console() }
  R <- list(label = lab, load_start = load1())
  R$build <- tm(obj <- mk_obj(x)); R$hwm_build <- hwm(); r <- obj$env$random; k <- length(r); R$k_re <- k; R$n_fixed <- length(obj$par)
  R$tape_lines <- tape_lines(obj); lg("built %.1fs k_re=%d fixed=%d tape %d", R$build, k, R$n_fixed, R$tape_lines)
  theta <- obj$par; p0 <- obj$env$last.par
  R$hess_first <- tm(H <- obj$env$spHess(p0, random = TRUE)); R$hwm_hess <- hwm(); R$nnz_lower <- length(H@x)
  R$re_hess_density <- Matrix::nnzero(Matrix::forceSymmetric(H, "L")) / k^2; lg("first Hessian %.2fs density %.3f", R$hess_first, R$re_hess_density)
  nh <- if (R$hess_first < 60) 3L else if (R$hess_first < 400) 2L else 1L
  R$hess_steady <- median(sapply(seq_len(nh), function(i) { p <- p0; p[r] <- p[r] + rnorm(k, 0, 1e-4); tm(obj$env$spHess(p, random = TRUE)) })); lg("steady Hessian %.2fs", R$hess_steady)
  f_t <- g_t <- c()
  for (i in seq_len(reps_outer)) { th <- theta + rnorm(length(theta), 0, 1e-3); ft <- tm(obj$fn(th)); gt <- tm(g <- obj$gr(th)); f_t <- c(f_t, ft); g_t <- c(g_t, gt); lg("outer %d: fn %.1fs gr %.1fs", i, ft, gt); if (ft + gt > 400) break }
  R$fn_median <- median(f_t); R$gr_median <- median(g_t); R$outer_median <- median(f_t + g_t); R$hwm_end <- hwm(); R$load_end <- load1()
  saveRDS(R, file.path(outdir, paste0("cost-", lab, ".rds"))); lg("done"); invisible(R)
}

# Laplace fit: nlminb from the warm start, exact bounds, wall cap; keeps the best point seen if the cap hits
laplace_fit <- function(obj, lo, up, cap = 2700, scale = NULL, iter.max = 300, log_every = 5, lab = "") {
  t0 <- Sys.time(); ng <- 0; nf <- 0; best <- list(f = Inf, p = obj$par); capped <- FALSE
  el <- function() as.numeric(difftime(Sys.time(), t0, units = "secs"))
  fn <- function(p) { nf <<- nf + 1; v <- obj$fn(p); if (is.finite(v) && v < best$f) best <<- list(f = v, p = p); v }
  gr <- function(p) { if (el() > cap) { capped <<- TRUE; stop("wall cap") }; ng <<- ng + 1; g <- obj$gr(p)
    if (ng %% log_every == 1) { cat(sprintf("[%s %.0fs] gr %d fn %d best %.4f maxgr %.3g\n", lab, el(), ng, nf, best$f, max(abs(g)))); flush.console() }; g }
  ctl <- list(iter.max = iter.max, eval.max = 2 * iter.max, trace = 0); if (!is.null(scale)) ctl$scale <- scale
  o <- tryCatch(nlminb(obj$par, fn, gr, lower = lo, upper = up, control = ctl), error = function(e) list(par = best$p, objective = best$f, convergence = 99L, message = conditionMessage(e), iterations = NA, evaluations = c(nf, ng)))
  list(opt = o, sec = el(), nf = nf, ng = ng, capped = capped, best = best, load = load1())
}
# projected-gradient check at a bound-constrained point: max |g| over free coordinates
max_free_grad <- function(g, p, lo, up, tol = 1e-8) { free <- p > lo + tol & p < up - tol; if (any(free)) max(abs(g[free])) else 0 }

# ---- io-yft model -----------------------------------------------------------------------------------------
# as scripts/00-setup.R of the io-yft-re-mcmc prototype (branch claude/opal-milestone-1-io-yft-re-mcmc)
bio_yft <- function() biology(natural_mortality = 0.6,
  growth = c(L1 = 22, L2 = 144, k = 0.5, A1 = 0.25, A2 = 7), growth_cv = 0.1,
  maturity = c(length_50 = 75, length_95 = 100), length_weight = c(a = 2.459e-05, b = 2.9667), steepness = 0.8)
yft_x <- function(sigma_fixed = TRUE) {
  cfg <- opal_config(io_yft_obs, dt = 0.25, catch_method = "harvest_rate", biology = bio_yft())
  cfg$parameters$random[cfg$parameters$parameter == "recruitment_deviation"] <- TRUE
  cfg$parameters$estimate[cfg$parameters$parameter == "sigma_r"] <- !sigma_fixed
  x <- opal_obj(suppressWarnings(opal_setup(cfg)))
  fx <- readRDS(file.path(P1, "input", "01-fit-fixed.rds"))$fit
  objf <- opal_rtmb(fx, fresh = TRUE); pl <- objf$env$parList(par = objf$env$last.par.best)
  for (n in intersect(names(pl), names(x$parameters))) if (length(pl[[n]]) == length(x$parameters[[n]])) x$parameters[[n]] <- pl[[n]]
  x$parameters$log_sigma_r <- log(0.6); x$data$bias_adj_y[] <- 1
  x
}

# ---- WCPO bigeye (worker W's set-up: opal_baseline_*, SC22 bounds, penalised fit in input/) ---------------------
wcpo_x <- function(sigma_fixed = TRUE) {
  pen <- readRDS(file.path(P1, "input", "11-pen-summary.rds"))
  M <- opal_baseline_map; if (!sigma_fixed) M$log_sigma_r <- NULL
  b <- opal_baseline_bounds; keep <- names(b$lower) != "rdev_y"
  list(data = opal_baseline_data, parameters = pen$parameters, map = M, random = "rdev_y",
       bounds = data.frame(lower = unname(b$lower[keep]), upper = unname(b$upper[keep])), sigma_fixed = sigma_fixed, bnames = names(b$lower)[keep])
}
# bounds for the RE objective's active parameters (names of obj$par); sigma_R as in W: log 0.1 .. log 2
wcpo_bounds <- function(obj, x) {
  nm <- names(obj$par); s <- nm == "log_sigma_r"; L <- U <- numeric(length(nm))
  if (any(s)) { L[s] <- log(0.1); U[s] <- log(2) }
  stopifnot(identical(nm[!s], x$bnames)); L[!s] <- x$bounds$lower; U[!s] <- x$bounds$upper; list(lower = L, upper = U)
}
# quantities at the end of a fit (obj with random effects, after obj$fn(par))
quantities <- function(obj, par = obj$env$last.par.best) {
  rp <- obj$report(par); sb <- rp$spawning_biomass_y
  list(B0 = rp$B0, sigma_R = rp$sigma_r, depletion = tail(sb, 1) / rp$B0, ssb = sb,
       comp = c(lp_prior = rp$lp_prior_w, lp_penalty = rp$lp_penalty_w, lp_rec = rp$lp_rec_w, lp_init_rec = rp$lp_init_rec_w, lp_cpue = rp$lp_cpue_w, lp_lf = rp$lp_lf_w, lp_wf = rp$lp_wf_w))
}

# residual summaries from a report (io-yft): RMSE of log CPUE residuals; RMSE of composition proportions (all cells; rows weighted equally)
diag_resid <- function(rp, d) {
  rc <- log(d$cpue_data$value) - log(rp$cpue_pred)
  O <- d$lf_obs_prop; if (is.list(O) && !is.matrix(O)) O <- do.call(rbind, O); P <- do.call(rbind, rp$lf_pred_row)
  if (!all(dim(O) == dim(P))) return(list(cpue_rmse = sqrt(mean(rc^2)), cpue_resid = rc, lf_rmse = NA_real_, lf_dim = c(dim(O), dim(P))))
  list(cpue_rmse = sqrt(mean(rc^2)), cpue_resid = rc, lf_rmse = sqrt(mean((O - P)^2)), lf_row_rmse = sqrt(rowMeans((O - P)^2)))
}
