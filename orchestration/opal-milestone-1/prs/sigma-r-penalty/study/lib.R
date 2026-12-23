# Study for opal #377: methods A-F for estimating sigma_R in penalised fits.
# opal itself is not changed: the model is opal::opal_model(), taped once per
# replicate with sigma_R and the bias adjustment vectors as free inputs, and
# the methods are wrappers round that tape.
suppressMessages({library(opal); library(RTMB)}); options(warn = 1)
sfile <- function(...) file.path(Sys.getenv("STUDY_DIR", "."), ...)

# Opakapaka, the stored quickstart fit ------------------------------------------------
load_opaka <- function() {
  a <- suppressWarnings(opal_read(system.file("extdata", "opaka_quickstart_fit.rds", package = "opal")))
  list(data = a$data, par = lapply(a$fit$parameters, as.numeric) |>
         (\(p) {p$par_sel <- matrix(p$par_sel, a$data$n_fishery); p})(), map = a$map, bounds = a$bounds)
}

# One tape: every parameter that a method estimates, sigma_R, and b (as inputs).
# prior indices are positions in names(parameters), so b goes last.
make_obj <- function(m, data, par, random = NULL, b_input = is.null(random), adreport = FALSE) {
  data$bias_adj_y <- NULL; data$init_bias_adj_a <- NULL
  par$bias_adj_y <- rep(1, length(par$rdev_y)); par$init_bias_adj_a <- rep(1, length(par$init_rdev_a))
  map <- m$map; map$log_sigma_r <- NULL
  if (!b_input) { map$bias_adj_y <- factor(rep(NA, length(par$rdev_y)))
                  map$init_bias_adj_a <- factor(rep(NA, length(par$init_rdev_a))) }
  # Initial deviations that the map fixes at 0 are known: b = 0.
  if (all(is.na(m$map$init_rdev_a)) && !is.null(m$map$init_rdev_a)) {
    par$init_bias_adj_a[] <- 0; map$init_bias_adj_a <- factor(rep(NA, length(par$init_rdev_a))) }
  f <- function(p) opal_model(p, data)
  environment(f) <- list2env(list(data = data, opal_model = opal_model), parent = asNamespace("RTMB"))
  MakeADFun(f, par, map = map, random = random, silent = TRUE, ADreport = adreport)
}

# Simulation: deviations N(0, sigma_R), b = 1; catches as observed; CPUE log
# normal and compositions multinomial, as in the likelihood. A replicate whose
# truth cannot take the observed catch (the harvest penalty is active) is
# redrawn and counted.
simulate_rep <- function(m, obj, sigma, info, seed, max_try = 200) {
  set.seed(seed)
  d <- m$data; ny <- length(m$par$rdev_y); na <- length(m$par$init_rdev_a)
  infeasible <- 0L; sd_bad <- numeric()
  repeat {
    p <- m$par; p$log_sigma_r <- log(sigma)
    p$rdev_y <- rnorm(ny, 0, sigma)
    if (is.null(m$map$init_rdev_a) || !all(is.na(m$map$init_rdev_a))) p$init_rdev_a <- rnorm(na, 0, sigma)
    r <- obj$report(full_par(m, obj, p))
    if (r$lp_penalty == 0) break
    infeasible <- infeasible + 1L; sd_bad <- c(sd_bad, sd(p$rdev_y))
    if (infeasible > max_try) stop("infeasible")
  }
  d$cpue_data$value <- exp(rnorm(nrow(d$cpue_data), log(r$cpue_pred), r$cpue_sigma))
  n <- pmax(1, round(d$lf_n * info))
  cts <- lapply(seq_along(n), function(i) as.numeric(rmultinom(1, n[i], r$lf_pred_row[[i]])))
  flat <- unlist(cts)
  d$lf_obs_flat <- flat; d$lf_obs_ints <- as.integer(flat)
  d$lf_obs_prop <- unlist(lapply(cts, function(x) x / sum(x)))
  d$lf_n <- n; d$lf_n_int <- as.integer(n)
  d$lf_n_fi <- split(n, d$lf_fishery); d$lf_n_int_fi <- split(as.integer(n), d$lf_fishery)
  list(data = d, par = p, report = r, infeasible = infeasible, sd_bad = sd_bad)
}

# The tape's parameter vector for a parameter list.
full_par <- function(m, obj, p, b = NULL) {
  v <- obj$par; nm <- names(v)
  for (k in unique(nm)) {
    if (k %in% c("bias_adj_y", "init_bias_adj_a")) next
    mp <- m$map[[k]]; if (k == "log_sigma_r") mp <- NULL
    x <- as.numeric(p[[k]])
    v[nm == k] <- if (is.null(mp)) x else x[match(levels(mp), as.character(mp))]
  }
  isb <- nm %in% c("bias_adj_y", "init_bias_adj_a")
  if (any(isb)) v[isb] <- if (is.null(b)) 1 else b
  v
}

# Penalised fits ----------------------------------------------------------------------
LOW <- log(0.02); UPP <- log(3)
tape_info <- function(m, obj) {
  nm <- names(obj$par); isb <- nm %in% c("bias_adj_y", "init_bias_adj_a")
  lo <- rep(-Inf, length(nm)); up <- rep(Inf, length(nm))
  key <- sub("\\[.*", "", names(m$bounds$lower))
  for (k in setdiff(unique(key), "log_sigma_r")) if (sum(nm == k) == sum(key == k)) {
    lo[nm == k] <- m$bounds$lower[key == k]; up[nm == k] <- m$bounds$upper[key == k] }
  lo[nm == "log_sigma_r"] <- LOW; up[nm == "log_sigma_r"] <- UPP
  list(nm = nm, isb = isb, js = which(nm == "log_sigma_r"),
       dev = c(which(nm == "rdev_y"), which(nm == "init_rdev_a")), # order of b
       lo = lo, up = up)
}

# Fits with b given. count: how many log(sigma_R) are counted (Inf: the number
# of deviations, as opal; a number: sum(b), as SS3). sigma: fixed value or NULL.
fit_pen <- function(obj, ti, start, b, count = Inf, sigma = NULL, max_newton = 15) {
  nd <- length(ti$dev); w <- if (is.finite(count)) nd - count else 0
  v <- start; v[ti$isb] <- b; if (!is.null(sigma)) v[ti$js] <- log(sigma)
  # A larger b at a high sigma_R can remove the stock at the start (recruitment
  # is multiplied by exp(-b sigma_R^2 / 2)): then keep recruitment, not the
  # deviations, of the previous fit. Only the start changes.
  usable <- function(x) is.finite(obj$fn(x)) && all(is.finite(obj$gr(x)))
  shifted <- FALSE
  if (!usable(v)) { shifted <- TRUE
    v[ti$dev] <- v[ti$dev] + (v[ti$isb] * exp(2 * v[ti$js]) - start[ti$isb] * exp(2 * start[ti$js])) / 2
    if (!usable(v)) return(list(par = v, se = rep(NA_real_, length(v)), V = NULL, free = NULL,
      ok = FALSE, grad = NA, obj = NA, held = character(), sigma = unname(exp(v[ti$js])), at_low = FALSE, at_up = FALSE, shifted = TRUE)) }
  free <- !ti$isb; if (!is.null(sigma)) free[ti$js] <- FALSE; free <- which(free)
  js <- if (is.null(sigma)) match(ti$js, free) else NA
  fn <- function(p) { x <- v; x[free] <- p; f <- obj$fn(x) - if (w != 0) w * x[ti$js] else 0
    if (is.finite(f) && all(is.finite(obj$gr(x)))) f else 1e10 }  # nlminb() stops at a NaN gradient
  gr <- function(p) { x <- v; x[free] <- p; g <- as.vector(obj$gr(x)); if (w != 0) g[ti$js] <- g[ti$js] - w; g[free] }
  lo <- ti$lo[free]; up <- ti$up[free]
  op <- nlminb(v[free], fn, gr, lower = lo, upper = up, control = list(eval.max = 3000, iter.max = 3000))
  p <- op$par; H <- NULL; ok <- FALSE
  hess <- function(p) { x <- v; x[free] <- p; he_sub(obj, x, free) }
  for (k in 0:max_newton) {
    g <- gr(p); held <- (p <= lo + 1e-8 & g > 0) | (p >= up - 1e-8 & g < 0)
    H <- hess(p); a <- which(!held)
    R <- tryCatch(chol(H[a, a]), error = function(e) NULL)
    if (max(abs(g[a])) < 1e-6) { ok <- !is.null(R); break }
    if (is.null(R)) break
    st <- numeric(length(p)); st[a] <- -backsolve(R, forwardsolve(t(R), g[a]))
    al <- 1; f0 <- fn(p); repeat { q <- pmin(pmax(p + al * st, lo), up); if (fn(q) <= f0 + 1e-9 || al < 1e-3) break; al <- al / 2 }
    p <- q
  }
  V <- matrix(0, length(p), length(p)); if (!is.null(R)) V[a, a] <- chol2inv(R)
  x <- v; x[free] <- p; se <- rep(NA_real_, length(v)); se[free] <- sqrt(diag(V))
  list(par = x, se = se, V = V, free = free, ok = ok, grad = max(abs(gr(p)[a])), obj = fn(p),
       held = ti$nm[free][held], sigma = unname(exp(x[ti$js])),
       at_low = !is.na(js) && x[ti$js] <= LOW + 1e-6, at_up = !is.na(js) && x[ti$js] >= UPP - 1e-6, shifted = shifted)
}
# Hessian of the free block. The wrapper's extra term is linear: no effect.
he_sub <- function(obj, x, free) {
  if (isTRUE(getOption("study.fd"))) { # central differences of the exact gradient: faster on a large model
    H <- vapply(free, function(i) { h <- 1e-4; u <- l <- x; u[i] <- u[i] + h; l[i] <- l[i] - h
      (as.vector(obj$gr(u))[free] - as.vector(obj$gr(l))[free]) / (2 * h) }, numeric(length(free)))
    return((H + t(H)) / 2) }
  H <- as.matrix(obj$he(x))[free, free]; (H + t(H)) / 2 }

b_mt <- function(f, ti) { # Methot and Taylor (2011): b = 1 - SE^2 / sigma_R^2
  b <- 1 - (f$se[ti$dev] / f$sigma)^2; pmin(pmax(b, 0), 1) }

# Refits until b (and sigma) move less than tol. type: B, C, D, F.
iterate <- function(type, obj, ti, f0, sigma_true = NULL, tol = 1e-3, max_refits = 60) {
  nd <- length(ti$dev)
  f <- if (type == "D") fit_pen(obj, ti, f0$par, rep(1, nd), sigma = sigma_true) else f0
  b <- b_mt(f, ti); path <- f$sigma; ch <- NA; n01 <- NA; settled <- FALSE; nshift <- 0L; why <- ""; sig <- f$sigma
  for (k in seq_len(max_refits)) {
    if (type == "F") { v <- f$par[ti$dev]; sig <- sqrt(var(v) + mean(f$se[ti$dev]^2)) }
    old <- f
    f <- switch(type,
      B = fit_pen(obj, ti, f$par, b), C = fit_pen(obj, ti, f$par, b, count = sum(b)),
      D = fit_pen(obj, ti, f$par, b, sigma = sigma_true), F = fit_pen(obj, ti, f$par, b, sigma = sig))
    path <- c(path, f$sigma); nshift <- nshift + f$shifted
    if (!f$ok) { why <- "fit failed"; break }
    if (f$at_low) { why <- "sigma at lower limit"; break }
    if (f$at_up) { why <- "sigma at upper limit"; break }
    b1 <- b_mt(f, ti); ds <- abs(log(f$sigma / old$sigma))
    if (type == "F") ds <- abs(log(sqrt(var(f$par[ti$dev]) + mean(f$se[ti$dev]^2)) / f$sigma))
    ch <- max(abs(b1 - b), ds)
    if (is.na(n01) && ch <= 0.01) n01 <- k
    if (ch <= tol) { settled <- TRUE; b <- b1; break }
    b <- b1
  }
  c(f, list(n_refits = k, n01 = n01, settled = settled, why = why, path = path, change = ch, sumb = sum(b), nshift = nshift))
}

# Quantities ----------------------------------------------------------------------------
msy_of <- function(d, r) { # opal's equilibrium calculation, last year's catch shares
  y <- d$n_year; w <- apply(r$catch_pred_ysf[y, , , drop = FALSE], 3, sum)
  # shares of harvest intensity, as opal_msy(fleet_weights = )
  h <- vapply(seq_len(d$n_fishery), function(f) max(r$hrate_ysfa[y, , f, ]) / max(r$sel_fya[f, y, ]), 0)
  w <- h / sum(h)
  sel <- matrix(r$sel_fya[, y, ], d$n_fishery); wt <- matrix(r$weight_fya_mod[, y, ], d$n_fishery)
  g <- function(u) opal:::.opal_equilibrium(u, w, sel, wt, r$M_a, r$spawning_potential_a, r$alpha, r$beta, d$n_season)$yield
  optimise(g, c(0, 1), maximum = TRUE, tol = 1e-6)$objective
}
quantities <- function(obj, x, d) { r <- obj$report(x)
  c(B0 = r$B0, depl = tail(r$static_depletion_y, 1), msy = msy_of(d, r), pen = r$lp_penalty) }

# Gradient of log(final depletion) in the tape's inputs, from one tape of the
# model's ADREPORTs. Catches are conditioned on, so one tape serves all replicates.
make_depl <- function(m) {
  o <- make_obj(m, m$data, m$par, adreport = TRUE)
  v <- o$fn(o$par); i <- tail(which(names(v) == "static_depletion_y"), 1); w <- replace(numeric(length(v)), i, 1)
  function(x) { val <- unname(o$fn(x)[i]); as.vector(o$env$f(x, order = 1, rangeweight = w)) / val }
}
# Delta-method SE of log depletion with the method's own Hessian (b is given).
se_ldepl <- function(dg, f) { g <- dg(f$par)[f$free]; sqrt(drop(t(g) %*% f$V %*% g)) }

# E: Laplace, deviations random, b = 1, sigma_R by marginal likelihood.
fit_laplace <- function(m, data, start_par, sigma0 = 0.6) {
  p <- start_par; p$log_sigma_r <- log(sigma0)
  o <- make_obj(m, data, p, random = c("rdev_y", "init_rdev_a"))
  lo <- rep(-Inf, length(o$par)); up <- -lo; js <- which(names(o$par) == "log_sigma_r")
  key <- sub("\\[.*", "", names(m$bounds$lower))
  for (k in setdiff(unique(names(o$par)), "log_sigma_r")) { lo[names(o$par) == k] <- m$bounds$lower[key == k]
    up[names(o$par) == k] <- m$bounds$upper[key == k] }
  lo[js] <- LOW; up[js] <- UPP
  op <- nlminb(o$par, o$fn, o$gr, lower = lo, upper = up, control = list(eval.max = 1000, iter.max = 1000))
  if (max(abs(o$gr(op$par))) > 1e-2) op <- nlminb(op$par, o$fn, o$gr, lower = lo, upper = up)
  g <- as.vector(o$gr(op$par)); s <- sdreport(o, par.fixed = op$par, getReportCovariance = FALSE)
  rep <- summary(s, "report"); d <- rep[rownames(rep) == "static_depletion_y", ]
  sef <- sqrt(diag(s$cov.fixed)); r <- o$report(o$env$last.par.best)
  list(ok = isTRUE(s$pdHess) && max(abs(g)) < 1e-2, grad = max(abs(g)), sigma = unname(exp(op$par[js])),
       at_low = op$par[js] <= LOW + 1e-6, se_ls = sef[js], se_lB0 = sef[names(op$par) == "log_B0"],
       se_ld = unname(tail(d[, 2] / d[, 1], 1)),
       q = c(B0 = r$B0, depl = tail(r$static_depletion_y, 1), msy = msy_of(data, r), pen = r$lp_penalty))
}

# Parameter list from a penalised fit (start of E).
par_list <- function(m, ti, x) {
  p <- m$par
  for (k in unique(ti$nm[!ti$isb])) {
    mp <- if (k == "log_sigma_r") NULL else m$map[[k]]; v <- unname(x[ti$nm == k])
    if (is.null(mp)) p[[k]][] <- v else { i <- !is.na(mp); p[[k]][i] <- v[as.integer(mp)[i]] }
  }
  p
}
