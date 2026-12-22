# Laplace-fit drivers (a), (b), (c), written generically from the engine review's t8-scaled-outer.R and t5-fast-laplace.R
# (sandbox branch claude/opal-milestone-1-engine-review). Sources 00-common.R.
source(file.path(Sys.getenv("EV_ROOT", "/home/user/opal-sandbox"), "orchestration/opal-milestone-1/prototypes/engine-validation/scripts/00-common.R"))

# scaling matrix: fixed-effect block of the inverse joint Hessian of the penalised fit (sigma_R's SD 0.1), as in t8
scale_matrix <- function(m, obj_re) {
  po <- pen_obj(m); H <- po$he(po$par); H <- (H + t(H)) / 2
  ev <- eigen(H, symmetric = TRUE); if (min(ev$values) <= 1e-8 * max(ev$values)) { ev$values <- pmax(ev$values, 1e-8 * max(ev$values)); H <- ev$vectors %*% (ev$values * t(ev$vectors)) }
  V <- solve(H); fixj <- which(names(po$par) != "rdev_y"); th0 <- obj_re$par
  ix <- which(names(th0) != "log_sigma_r"); stopifnot(length(ix) == length(fixj), identical(names(th0)[ix], names(po$par)[fixj]))
  S <- diag(0.1^2, length(th0)); S[ix, ix] <- V[fixj, fixj]; t(chol(S))
}

# Bounds in the scaled coordinates: the objective is evaluated at the point clamped to the box; the gradient of components
# whose unclamped value is beyond a bound is zero (the clamped objective is constant in them). Outside the review's scripts, which had no bounds.
proj <- function(th, b) pmin(pmax(th, b$lower), b$upper)

# (a) TMB's default: nlminb on obj$fn / obj$gr from the penalised optimum, with box bounds, wall-clock cap
fit_a <- function(m, cap = 5400) {
  obj <- re_obj(m); b <- re_bounds(m, obj); t0 <- now(); ng <- 0L; nf <- 0L; tr <- NULL; capped <- FALSE
  chk <- function() if (now() - t0 > cap) { capped <<- TRUE; stop("cap") }
  fn <- function(p) { chk(); nf <<- nf + 1L; obj$fn(p) }
  gr <- function(p) { chk(); ng <<- ng + 1L; g <- obj$gr(p); tr <<- rbind(tr, c(ng = ng, nf = nf, sec = now() - t0, best = obj$env$value.best, maxgr = max(abs(g)))); cat(sprintf("a gr %d fn %d %.0fs best %.6f maxgr %.3g\n", ng, nf, now() - t0, obj$env$value.best, max(abs(g)))); flush.console(); g }
  o <- tryCatch(nlminb(obj$par, fn, gr, lower = b$lower, upper = b$upper, control = list(iter.max = 500, eval.max = 1000)), error = function(e) conditionMessage(e))
  fin <- is.list(o); sec <- now() - t0
  par <- if (fin) o$par else obj$env$last.par.best[-obj$env$random]
  list(variant = "a", finished = fin, capped = capped, sec = sec, iter = if (fin) o$iterations else NA, nf = nf, ng = ng, conv = if (fin) o$convergence else NA, msg = if (fin) o$message else o,
       objective = if (fin) o$objective else obj$env$value.best, par = par, full = obj$env$last.par.best, trace = tr, load = load1(), names = names(obj$par), bounds = b)
}

# (b) outer scaling only: nlminb in coordinates scaled by the penalised fit's covariance, public obj$fn/obj$gr (box bounds by clamping)
fit_b <- function(m, maxgr = as.numeric(Sys.getenv("EV_MAXGR", 400))) {
  obj <- re_obj(m); b <- re_bounds(m, obj); th0 <- obj$par; L <- scale_matrix(m, obj); t0 <- now(); nf <- 0L; ng <- 0L; tr <- NULL
  fn <- function(z) { nf <<- nf + 1L; tryCatch(as.numeric(obj$fn(proj(th0 + as.numeric(L %*% z), b))), error = function(e) NaN) }
  gr <- function(z) { ng <<- ng + 1L; th0z <- th0 + as.numeric(L %*% z); th <- proj(th0z, b); g <- as.numeric(obj$gr(th)); g[th0z < b$lower | th0z > b$upper] <- 0; tr <<- rbind(tr, c(ng = ng, nf = nf, sec = now() - t0, best = obj$env$value.best, maxgr = max(abs(g))))
    cat(sprintf("b gr %d fn %d %.0fs best %.6f maxgr %.3g\n", ng, nf, now() - t0, obj$env$value.best, max(abs(g)))); flush.console()
    if (ng >= maxgr) stop("budget"); as.numeric(t(L) %*% g) }
  o <- tryCatch(nlminb(rep(0, length(th0)), fn, gr, control = list(iter.max = 300, eval.max = 600)), error = function(e) conditionMessage(e))
  fin <- is.list(o); sec <- now() - t0; par <- obj$env$last.par.best[-obj$env$random]
  list(variant = "b", finished = fin, sec = sec, iter = if (fin) o$iterations else NA, nf = nf, ng = ng, conv = if (fin) o$convergence else NA, msg = if (fin) o$message else o,
       objective = obj$env$value.best, par = par, full = obj$env$last.par.best, trace = tr, load = load1(), names = names(obj$par), bounds = b,
       outside_bounds = which(par < b$lower - 1e-8 | par > b$upper + 1e-8))
}

# (c) (b) plus the reused-factor inner solve (chord Newton on the cached Cholesky factor)
fit_c <- function(m, maxgr = as.numeric(Sys.getenv("EV_MAXGR", 400))) {
  obj <- re_obj(m); b <- re_bounds(m, obj); env <- obj$env; r <- env$random; n <- length(r); th0 <- obj$par; L <- scale_matrix(m, obj)
  st <- new.env(); st$p <- env$last.par; st$p[-r] <- th0; st$R <- NULL; st$nH <- 0; st$nf <- 0; st$ng <- 0; st$trace <- NULL; st$best <- Inf; st$pbest <- NULL; t0 <- now()
  Hfun <- function(p) { st$nH <- st$nH + 1; as.matrix(forceSymmetric(env$spHess(p, random = TRUE), "L")) }
  pdchol <- function(H) { lam <- 0; repeat { R <- tryCatch(chol(H + diag(lam, nrow(H))), error = function(e) NULL); if (!is.null(R)) return(R); lam <- if (lam == 0) 1e-2 * mean(diag(H)) else 10 * lam } }
  lap <- function(th) { p <- st$pbest %||% st$p; p[-r] <- th
    if (is.null(st$R)) st$R <- pdchol(Hfun(p))
    R <- st$R; since <- 0; stall <- 0L; fresh <- FALSE; fc <- as.numeric(env$f(p, order = 0)); if (!is.finite(fc)) return(NaN)
    for (it in 1:500) { g <- env$f(p, order = 1)[r]; mg <- max(abs(g)); if (!is.finite(mg)) return(NaN); if (mg < 1e-8) break
      d <- -backsolve(R, forwardsolve(t(R), g)); t <- 1; ok <- FALSE
      while (t > 1e-3) { q <- p; q[r] <- p[r] + t * d; fq <- as.numeric(env$f(q, order = 0)); if (is.finite(fq) && fq <= fc + 1e-4 * t * sum(g * d)) { ok <- TRUE; break }; t <- t / 2 }
      if (ok) { stall <- if (fc - fq < 1e-14 * abs(fc)) stall + 1L else 0L; p <- q; fc <- fq; since <- since + 1 }   # stall: added after the wcpo-bet run (see results.md): rounding-limited steps
      if (ok && stall >= 3L) break
      if (!ok && (fresh || mg < 1e-6)) break
      fresh <- FALSE
      if (!ok || t < 1 || since >= 12) { R <- pdchol(Hfun(p)); since <- 0; fresh <- TRUE }
    }
    st$it <- it; Rn <- tryCatch(chol(Hfun(p)), error = function(e) NULL); if (is.null(Rn)) return(NaN)
    g <- env$f(p, order = 1)[r]; q <- p; q[r] <- p[r] - backsolve(Rn, forwardsolve(t(Rn), g)); if (isTRUE(as.numeric(env$f(q, order = 0)) <= fc)) p <- q
    v <- as.numeric(env$f(p, order = 0)) + sum(log(diag(Rn))) - 0.5 * n * log(2 * pi)
    st$plast <- p; st$Rlast <- Rn; if (is.finite(v) && v < st$best) { st$best <- v; st$pbest <- p; st$R <- Rn }
    v }
  fn <- function(z) { st$nf <- st$nf + 1; lap(proj(th0 + as.numeric(L %*% z), b)) }
  gr <- function(z) { th0z <- th0 + as.numeric(L %*% z); th <- proj(th0z, b); st$ng <- st$ng + 1
    if (is.null(st$plast) || any(st$plast[-r] != th)) lap(th)
    env$last.par.best[] <- st$plast; env$last.par[] <- st$plast; env$value.best <- Inf
    g <- as.numeric(obj$gr(th)); g[th0z < b$lower | th0z > b$upper] <- 0; el <- now() - t0
    st$trace <- rbind(st$trace, c(ng = st$ng, nf = st$nf, nH = st$nH, sec = el, best = st$best, maxgr = max(abs(g))))
    cat(sprintf("c gr %d fn %d H %d %.0fs best %.6f maxgr %.3g (inner its %s)\n", st$ng, st$nf, st$nH, el, st$best, max(abs(g)), st$it)); flush.console()
    if (st$ng >= maxgr) stop("budget"); as.numeric(t(L) %*% g) }
  o <- tryCatch(nlminb(rep(0, length(th0)), fn, gr, control = list(iter.max = 300, eval.max = 600)), error = function(e) conditionMessage(e))
  fin <- is.list(o); sec <- now() - t0; par <- st$pbest[-r]
  list(variant = "c", finished = fin, sec = sec, iter = if (fin) o$iterations else NA, nf = st$nf, ng = st$ng, nH = st$nH, conv = if (fin) o$convergence else NA, msg = if (fin) o$message else o,
       objective = st$best, par = par, full = st$pbest, trace = st$trace, load = load1(), names = names(obj$par), bounds = b,
       outside_bounds = which(par < b$lower - 1e-8 | par > b$upper + 1e-8))
}

# SE of the fixed effects from the Schur complement of the joint Hessian at a fit's full parameter vector (review's t7), for the comparison in SE units
schur_se <- function(m, full) {
  r <- re_inputs(m); objr <- re_obj(m); pl <- objr$env$parList(par = full)
  objj <- RTMB::MakeADFun(func = cmb(opal_model, r$data), parameters = pl, map = r$map, random = NULL, silent = TRUE)
  pj <- objj$par; H <- objj$he(pj); H <- (H + t(H)) / 2; u <- which(names(pj) == "rdev_y")
  S <- H[-u, -u] - H[-u, u] %*% solve(H[u, u], H[u, -u]); S <- (S + t(S)) / 2
  ev <- eigen(S, symmetric = TRUE); keep <- ev$values > 1e-9 * max(ev$values); V <- ev$vectors[, keep, drop = FALSE] %*% (t(ev$vectors[, keep, drop = FALSE]) / ev$values[keep])
  null_share <- rowSums(ev$vectors[, !keep, drop = FALSE]^2); se <- sqrt(pmax(diag(V), 0)); se[null_share > 0.01] <- NA   # NA: parameter not identified (zero curvature)
  attr(se, "n_unidentified") <- sum(null_share > 0.01); se
}

# (d) requested by the engine-study orchestrator: warm start at the penalised fixed effects with the penalised deviations as the inner start,
# nlminb(scale = 1/SE) with SE = sqrt(diag) of the penalised fit's inverse Hessian (sigma_R: 0.1), exact box bounds, TMB's own inner solver.
fit_d <- function(m, cap = 5400) {
  obj <- re_obj(m); b <- re_bounds(m, obj); th0 <- obj$par
  po <- pen_obj(m); H <- po$he(po$par); H <- (H + t(H)) / 2; ev <- eigen(H, symmetric = TRUE); ev$values <- pmax(ev$values, 1e-8 * max(ev$values)); V <- ev$vectors %*% (t(ev$vectors) / ev$values)
  fixj <- which(names(po$par) != "rdev_y"); ix <- which(names(th0) != "log_sigma_r"); se <- rep(0.1, length(th0)); se[ix] <- sqrt(diag(V)[fixj])
  t0 <- now(); ng <- 0L; nf <- 0L; tr <- NULL; capped <- FALSE; chk <- function() if (now() - t0 > cap) { capped <<- TRUE; stop("cap") }
  fn <- function(p) { chk(); nf <<- nf + 1L; obj$fn(p) }
  gr <- function(p) { chk(); ng <<- ng + 1L; g <- obj$gr(p); tr <<- rbind(tr, c(ng = ng, nf = nf, sec = now() - t0, best = obj$env$value.best, maxgr = max(abs(g)))); cat(sprintf("d gr %d fn %d %.0fs best %.6f maxgr %.3g\n", ng, nf, now() - t0, obj$env$value.best, max(abs(g)))); flush.console(); g }
  o <- tryCatch(nlminb(th0, fn, gr, lower = b$lower, upper = b$upper, scale = 1 / se, control = list(iter.max = 500, eval.max = 1000)), error = function(e) conditionMessage(e))
  fin <- is.list(o); par <- if (fin) o$par else obj$env$last.par.best[-obj$env$random]
  list(variant = "d", finished = fin, capped = capped, sec = now() - t0, iter = if (fin) o$iterations else NA, nf = nf, ng = ng, conv = if (fin) o$convergence else NA, msg = if (fin) o$message else o,
       objective = if (fin) o$objective else obj$env$value.best, par = par, full = obj$env$last.par.best, trace = tr, load = load1(), names = names(obj$par), bounds = b)
}
