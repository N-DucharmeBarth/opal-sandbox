# Laplace driver and summaries for worker A. Sources 00-common.R.
# Driver = engine-validation's variant (b): nlminb in coordinates scaled by the penalised fit's covariance, TMB's own inner solver,
# warm start from the penalised optimum (fixed effects and rdev_y as the inner start), box bounds by clamping.
source("/home/user/wt-a/orchestration/opal-engine-study/a-bias-adjustment/scripts/00-common.R")
MSY_WINDOW <- c("io-yft" = 40, "io-yft-c2" = 40, "epo-bet" = 40, "opaka" = 10, "npo-swo" = 10)  # steps whose catch share gives the fleet weights (10 years)

re_bounds <- function(m, obj) {
  nm <- opal:::.opal_expand_parameter_names(names(obj$par)); lo <- rep(-Inf, length(nm)); up <- rep(Inf, length(nm))
  b <- m$bounds; i <- match(nm, names(b$lower)); lo[!is.na(i)] <- b$lower[i[!is.na(i)]]; up[!is.na(i)] <- b$upper[i[!is.na(i)]]
  s <- which(names(obj$par) == "log_sigma_r"); lo[s] <- log(0.1); up[s] <- log(2)
  list(lower = lo, upper = up)
}
proj <- function(th, b) pmin(pmax(th, b$lower), b$upper)

# lower-triangular L with L L' = covariance of (fixed effects of the RE objective): fixed block of the penalised inverse Hessian, sigma_R SD 0.1
scale_matrix <- function(m, obj_re) {
  po <- pen_obj(m); H <- po$he(po$par); H <- (H + t(H)) / 2
  ev <- eigen(H, symmetric = TRUE); if (min(ev$values) <= 1e-8 * max(ev$values)) { ev$values <- pmax(ev$values, 1e-8 * max(ev$values)); H <- ev$vectors %*% (ev$values * t(ev$vectors)) }
  V <- solve(H); fixj <- which(names(po$par) != "rdev_y"); th0 <- obj_re$par
  ix <- which(names(th0) != "log_sigma_r"); if (!length(setdiff(seq_along(th0), ix))) { }; stopifnot(length(ix) == length(fixj), identical(names(th0)[ix], names(po$par)[fixj]))
  S <- diag(0.1^2, length(th0)); S[ix, ix] <- V[fixj, fixj]; t(chol(S))
}

fit_laplace <- function(m, data = m$data, cap = 3600, maxgr = 500, tag = "", fix_sigma = FALSE) {
  obj <- re_obj(m, data = data, fix_sigma = fix_sigma); b <- re_bounds(m, obj); th0 <- obj$par; L <- scale_matrix(m, obj); t0 <- now(); nf <- 0L; ng <- 0L; tr <- NULL
  chk <- function() if (now() - t0 > cap) stop("cap")
  fn <- function(z) { chk(); nf <<- nf + 1L; tryCatch(as.numeric(obj$fn(proj(th0 + as.numeric(L %*% z), b))), error = function(e) if (conditionMessage(e) == "cap") stop("cap") else NaN) }
  gr <- function(z) { chk(); ng <<- ng + 1L; th0z <- th0 + as.numeric(L %*% z); th <- proj(th0z, b); g <- as.numeric(obj$gr(th)); g[th0z < b$lower | th0z > b$upper] <- 0
    tr <<- rbind(tr, c(ng = ng, nf = nf, sec = now() - t0, best = obj$env$value.best, maxgr = max(abs(g))))
    cat(sprintf("%s gr %d fn %d %.0fs best %.6f maxgr %.3g\n", tag, ng, nf, now() - t0, obj$env$value.best, max(abs(g)))); flush.console()
    if (ng >= maxgr) stop("budget"); as.numeric(t(L) %*% g) }
  o <- tryCatch(nlminb(rep(0, length(th0)), fn, gr, control = list(iter.max = 300, eval.max = 600)), error = function(e) conditionMessage(e))
  fin <- is.list(o); sec <- now() - t0
  # final point: the best seen
  obj$fn(obj$env$last.par.best[-obj$env$random]); full <- obj$env$last.par.best
  list(finished = fin, sec = sec, iter = if (fin) o$iterations else NA, nf = nf, ng = ng, conv = if (fin) o$convergence else NA, msg = if (fin) o$message else o,
       objective = obj$env$value.best, par = full[-obj$env$random], full = full, names = names(obj$par), trace = tr, maxgr_final = if (!is.null(tr)) tr[nrow(tr), "maxgr"] else NA)
}

# quantities from a parameter vector of an objective (pen or RE) whose data are `data`
qty <- function(obj, par, data, name) {
  rep <- obj$report(par); pl <- obj$env$parList(par = par); n <- data$n_year
  w <- apply(data$catch_obs_ysf[(n - MSY_WINDOW[[name]] + 1):n, , , drop = FALSE], 3, sum, na.rm = TRUE); fw <- w / sum(w)
  sel <- matrix(rep$sel_fya[, n, ], data$n_fishery, data$n_age); wt <- matrix(rep$weight_fya_mod[, n, ], data$n_fishery, data$n_age)
  eq <- function(u) opal:::.opal_equilibrium(u, fw, sel, wt, rep$M_a, rep$spawning_potential_a, rep$alpha, rep$beta, data$n_season)
  grid <- seq(0, 1, length.out = 201); y <- vapply(grid, function(u) eq(u)$yield, numeric(1))
  pk <- which(y > 0 & y >= c(-Inf, head(y, -1)) & y >= c(tail(y, -1), -Inf))
  cand <- c(0, 1, vapply(pk, function(j) optimise(function(u) -eq(u)$yield, c(grid[max(1, j - 1)], grid[min(201, j + 1)]), tol = 1e-9)$minimum, numeric(1)))
  u <- cand[which.max(vapply(cand, function(u) eq(u)$yield, numeric(1)))]; s <- eq(u)
  rec <- rep$number_ysa[2:(n + 1), 1, 1]
  c(B0 = rep$B0, R0 = rep$R0, sigma_r = rep$sigma_r, depl_term = tail(rep$static_depletion_y, 1), dyn_depl_term = tail(rep$dynamic_depletion_y, 1),
    msy = s$yield, b_msy = s$spawning, u_msy = u, term_b_bmsy = tail(rep$spawning_biomass_y, 1) / s$spawning,
    mean_rec = mean(rec), mean_rec_over_R0 = mean(rec) / rep$R0, rdev_mean = mean(pl$rdev_y), rdev_sd = sd(pl$rdev_y))
}
