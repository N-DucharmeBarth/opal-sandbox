# Study for opal #361: bias adjustment of shared and weighted recruitment deviations.
# The population model, its data and its likelihoods are those of opal's new engine
# ("event_walk", opal dev a04317d4), called from here and not changed. Only the deviations
# are made here: rdev = M z and init_rdev = Mi zi, with a density on z and zi,
#   sum_k lambda * copies_k * (z_k^2 / (2 sigma^2) + log(sigma)).
# copies = 1 is the default preset (a shared deviation counts once), copies = the number of
# steps that use it is the legacy preset. The implied prior variance of z_k is therefore
#   v_k = sigma^2 / (lambda * copies_k).
suppressMessages({library(opal); library(RTMB)}); options(warn = 1)
TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB") # as opal does for its new engine
quiet <- function(x) suppressWarnings(suppressMessages(x))
`%||%` <- function(a, b) if (is.null(a)) b else a
eng <- asNamespace("opal")

# Models -------------------------------------------------------------------------------
load_model <- function(name) {
  if (name == "opaka") {
    a <- quiet(opal_read(system.file("extdata", "opaka_quickstart_fit.rds", package = "opal")))
    par <- lapply(a$fit$parameters, as.numeric)
    par$par_sel <- matrix(par$par_sel, a$data$n_fishery)
    cfg <- quiet(opal_from_legacy(a$data, list(first_year = 1949, dt = 1), par, a$map))
  } else if (name == "io_yft") {
    cfg <- quiet(opal_from_legacy(io_yft_data, list(first_year = 1, dt = .25), io_yft_parameters, io_yft_map))
  } else stop("model")
  i <- quiet(opal_setup(cfg, engine = "event_walk"))$engine_inputs
  bounds <- eng$.opal_optimiser_bounds(i)
  list(name = name, inputs = i, par = i$parameters, map = i$map, bounds = bounds,
       n = length(i$parameters$rdev_y), ni = length(i$parameters$init_rdev_a),
       init_free = !all(is.na(i$map$init_rdev_a)) || is.null(i$map$init_rdev_a))
}

# A sharing pattern: the column of each step or age. M is an indicator matrix.
indicator <- function(col) { col <- match(col, unique(col))
  M <- matrix(0, length(col), max(col)); M[cbind(seq_along(col), col)] <- 1; M }
identity_map <- function(n) seq_len(n)
per_year <- function(n, m = 4) (seq_len(n) - 1) %/% m + 1
tie_end <- function(n, m) c(seq_len(n - m), rep(n - m + 1, m))

# Tape ---------------------------------------------------------------------------------
# d: list(col, coli, copies = "once" | "steps"). b, bi and lambda are inputs of the tape, so one tape
# serves all methods for one data set.
make_tape <- function(m, d, index_obs = NULL, comp_obs = NULL, random = NULL,
                      b = NULL, bi = NULL, lambda = 1, free_inputs = is.null(random), par = m$par,
                      sigma = exp(m$par$log_sigma_r)) {
  inp <- m$inputs
  if (!is.null(index_obs)) inp$index_obs <- index_obs
  if (!is.null(comp_obs)) inp$comp_obs <- comp_obs
  inp$options$lambda_recruitment <- inp$options$lambda_initial_recruitment <- 0
  inp$settlement$bias_adjustment[] <- 0; inp$initial_ages$bias_adjustment[] <- 0
  M <- indicator(d$col); Mi <- indicator(d$coli)
  w <- if (d$copies == "steps") colSums(M) else rep(1, ncol(M))
  wi <- if (d$copies == "steps") colSums(Mi) else rep(1, ncol(Mi))
  col <- as.vector(M %*% seq_len(ncol(M))); coli <- as.vector(Mi %*% seq_len(ncol(Mi)))
  p <- par[setdiff(names(par), c("rdev_y", "init_rdev_a"))]; p$log_sigma_r <- log(sigma)
  p <- c(list(z = rep(0, ncol(M)), zi = rep(0, ncol(Mi))), p,
         list(b = rep_len(b %||% 1, m$n), bi = rep_len(bi %||% as.numeric(m$init_free), m$ni), loglam = log(lambda)))
  map <- m$map[setdiff(names(m$map), c("rdev_y", "init_rdev_a"))]; map$log_sigma_r <- factor(NA)
  if (!m$init_free) map$zi <- factor(rep(NA, ncol(Mi)))
  map$loglam <- factor(NA)
  if (!free_inputs) { map$b <- factor(rep(NA, m$n)); map$bi <- factor(rep(NA, m$ni)) }
  if (free_inputs) map$loglam <- NULL
  if (free_inputs && !m$init_free) map$bi <- factor(rep(NA, m$ni))
  names_engine <- names(par); init_free <- m$init_free; order_par <- names(m$par)
  f <- function(p) {
    s2 <- exp(2 * p$log_sigma_r)
    q <- p[setdiff(names(p), c("z", "zi", "b", "bi", "loglam"))]
    q$rdev_y <- p$z[col] - 0.5 * s2 * p$b
    q$init_rdev_a <- p$zi[coli] - 0.5 * s2 * p$bi
    dens <- function(z, w) sum(w * (z^2 / (2 * s2) + p$log_sigma_r))
    lam <- exp(p$loglam)
    nll <- lam * dens(p$z, w)
    if (init_free) nll <- nll + lam * dens(p$zi, wi)
    walk <- opal:::.opal_engine(q, inp)
    mult <- exp(q$rdev_y); B0 <- walk$B0; ssb <- walk$spawning_output; ssb0 <- walk$spawning_output_unfished
    multi <- exp(q$init_rdev_a); REPORT(multi)
    REPORT(mult); REPORT(B0); REPORT(ssb); REPORT(ssb0)
    t <- opal:::.opal_engine_terms(q, inp, walk)
    pen <- walk$penalty; REPORT(pen)
    ldepl <- log(ssb[length(ssb)] / ssb0[length(ssb0)]); ADREPORT(ldepl)
    nll + Reduce(`+`, t)
  }
  o <- MakeADFun(f, p, map = map, random = random, silent = TRUE)
  o$V0 <- c(1 / w[col], 1 / wi[coli])          # implied prior variance / sigma^2, times lambda
  o$col <- col; o$coli <- coli; o$K <- ncol(M); o$Ki <- ncol(Mi)
  o
}

# Penalised fit with given b and lambda -------------------------------------------------
tape_info <- function(m, o) {
  nm <- names(o$par); isin <- nm %in% c("b", "bi", "loglam")
  lo <- rep(-Inf, length(nm)); up <- -lo
  key <- sub("\\[.*", "", names(m$bounds$lower))
  for (k in unique(key)) if (sum(nm == k) == sum(key == k)) {
    lo[nm == k] <- m$bounds$lower[key == k]; up[nm == k] <- m$bounds$upper[key == k] }
  list(nm = nm, free = which(!isin), lo = lo, up = up, z = which(nm == "z"), zi = which(nm == "zi"))
}
hess <- function(o, x, free) { h <- 1e-4 # central differences of the exact gradient
  H <- vapply(free, function(i) { u <- l <- x; u[i] <- u[i] + h; l[i] <- l[i] - h
    (as.vector(o$gr(u))[free] - as.vector(o$gr(l))[free]) / (2 * h) }, numeric(length(free)))
  (H + t(H)) / 2 }
fit_pen <- function(o, ti, x, b, bi, lambda, max_newton = 12) {
  x[ti$nm == "b"] <- b; if (any(ti$nm == "bi")) x[ti$nm == "bi"] <- bi; x[ti$nm == "loglam"] <- log(lambda)
  a <- ti$free; lo <- ti$lo[a]; up <- ti$up[a]
  full <- function(p) { x[a] <- p; x }
  fn <- function(p) { v <- o$fn(full(p)); if (is.finite(v)) v else 1e10 }
  gr <- function(p) { g <- as.vector(o$gr(full(p)))[a]; g[!is.finite(g)] <- 0; g }
  op <- nlminb(x[a], fn, gr, lower = lo, upper = up, control = list(eval.max = 3000, iter.max = 3000))
  p <- op$par; ok <- FALSE; R <- NULL; k <- seq_along(p)
  for (it in 0:max_newton) {
    g <- gr(p); held <- (p <= lo + 1e-8 & g > 0) | (p >= up - 1e-8 & g < 0); k <- which(!held)
    if (it == 0 || max(abs(g[k])) >= 1e-5) { H <- hess(o, full(p), a); R <- tryCatch(chol(H[k, k]), error = function(e) NULL) }
    if (is.null(R)) break
    if (max(abs(g[k])) < 1e-5) { ok <- TRUE; break }
    st <- numeric(length(p)); st[k] <- -backsolve(R, forwardsolve(t(R), g[k])); al <- 1; f0 <- fn(p)
    repeat { q <- pmin(pmax(p + al * st, lo), up); if (fn(q) <= f0 + 1e-9 || al < 1e-3) break; al <- al / 2 }
    p <- q
  }
  se <- rep(NA_real_, length(x)); if (!is.null(R)) se[a[k]] <- sqrt(diag(chol2inv(R)))
  V <- matrix(0, length(p), length(p)); if (!is.null(R)) V[k, k] <- chol2inv(R)
  list(par = full(p), se = se, ok = ok, grad = max(abs(gr(p)[k])), V = V, names = ti$nm[a], H = H, held = replace(logical(length(x)), a[-k], length(k) < length(a)))
}
# b = [implied prior variance - posterior variance] / sigma^2 (the formula under test),
# per step and age. `v0` overrides the prior variance (1: the formula with diag(M M')).
b_formula <- function(o, ti, f, lambda, sigma, v0 = o$V0 / lambda) {
  s <- c(f$se[ti$z][o$col], if (length(ti$zi)) f$se[ti$zi][o$coli] else rep(NA, length(o$coli)))^2 / sigma^2
  b <- pmin(pmax(v0 - s, 0), v0); b[is.na(b)] <- 0
  list(b = b[seq_along(o$col)], bi = b[-seq_along(o$col)], s = s)
}
# The start of a refit with another b: the deviations move so that every recruitment stays.
keep_recruits <- function(o, ti, x, b, bi, sigma) {
  up <- function(j, k, at, new) if (length(j) && any(ti$nm == at)) x[j] <<- pmin(pmax(x[j] + ((rep_len(new, length(k)) - x[ti$nm == at]) * sigma^2 / 2)[match(seq_along(j), k)], ti$lo[j]), ti$up[j])
  up(ti$z, o$col, "b", b); up(ti$zi, o$coli, "bi", bi); x }
fit_iterate <- function(o, ti, x, lambda, sigma, v0 = o$V0 / lambda, rule = NULL, tol = 1e-3, max_refits = 15) {
  rule <- rule %||% function(f) b_formula(o, ti, f, lambda, sigma, v0)
  n <- length(o$col); v0 <- rep_len(v0, n + length(o$coli))
  b0 <- pmin(v0, 1); f <- fit_pen(o, ti, keep_recruits(o, ti, x, b0[1:n], b0[-(1:n)], sigma), b0[1:n], b0[-(1:n)], lambda); b <- rule(f); ch <- NA
  for (k in seq_len(max_refits)) {
    f <- fit_pen(o, ti, keep_recruits(o, ti, f$par, b$b, b$bi, sigma), b$b, b$bi, lambda); if (!f$ok) break
    n1 <- rule(f); ch <- max(abs(unlist(n1[1:2]) - unlist(b[1:2]))); if (ch <= tol) break
    # As in opal_tune_sigma_r(): half steps once a b goes to and fro.
    b <- if (k < 6) n1 else Map(function(p, q) (p + q) / 2, n1[1:2], b[1:2])
  }
  c(f, list(b = b, change = ch, settled = isTRUE(ch <= tol), refits = k))
}
quant <- function(o, x) { r <- o$report(x)
  c(B0 = r$B0, dyn = tail(r$ssb, 1) / tail(r$ssb0, 1), depl = tail(r$ssb, 1) / r$B0, mult = mean(r$mult),
    mult_end = tail(r$mult, 1), multi = mean(r$multi), multi_end = tail(r$multi, 1), pen = r$pen) }

# Simulation: deviations with the SD given, exp(dev - b_true sd^2 / 2) so that the mean of the
# true recruitment is on the curve; data drawn by the engine's own likelihoods. `sim` is a tape
# with the identity map.
simulate_data <- function(m, sim, dev, devi, sigma, off, offi, scale_n = 1) {
  x <- sim$par; nm <- names(x)
  # rdev as used: dev - off. The tape subtracts b sigma^2 / 2.
  x[nm == "z"] <- dev; x[nm == "b"] <- 2 * off / sigma^2
  if (m$init_free) { x[nm == "zi"] <- devi; x[nm == "bi"] <- 2 * offi / sigma^2 }
  r <- sim$report(x); s <- sim$simulate(x)
  list(x = x, r = r, index_obs = s$index_obs, comp_obs = s$comp_obs)
}

fit_laplace <- function(m, d, dat, b, bi, lambda, sigma, start_fit) {
  start <- start_fit$par
  o <- make_tape(m, d, dat$index_obs, dat$comp_obs, random = if (m$init_free) c("z", "zi") else "z",
                 b = b, bi = bi, lambda = lambda, sigma = sigma)
  x <- o$par; for (k in unique(names(x))) x[names(x) == k] <- start[names(start) == k]
  zs <- c(start[names(start) == "z"], if (m$init_free) start[names(start) == "zi"])
  o$env$last.par[o$env$random] <- zs; o$env$last.par.best <- o$env$last.par
  # Search in units of the penalised fit's covariance of these parameters, without bounds; a fit
  # that ends outside its bounds does not count.
  key <- sub("\\[.*", "", names(m$bounds$lower)); lo <- rep(-Inf, length(x)); up <- -lo
  for (k in unique(names(x))) if (sum(key == k) == sum(names(x) == k)) { lo[names(x) == k] <- m$bounds$lower[key == k]; up[names(x) == k] <- m$bounds$upper[key == k] }
  i <- which(!start_fit$names %in% c("z", "zi")); L <- t(chol(start_fit$V[i, i])); full <- function(u) x + as.vector(L %*% u)
  op <- nlminb(rep(0, length(x)), function(u) { v <- o$fn(full(u)); if (is.finite(v)) v else 1e10 },
               function(u) { g <- as.vector(t(L) %*% as.vector(o$gr(full(u)))); g[!is.finite(g)] <- 0; g }, control = list(rel.tol = 1e-9, eval.max = 25, iter.max = 15))
  th <- full(op$par); g <- as.vector(t(L) %*% as.vector(o$gr(th))); o$fn(th)
  # The gradient is in units of standard errors: 0.01 is a hundredth of one.
  list(ok = max(abs(g)) < 1e-2 && all(th >= lo & th <= up), grad = max(abs(g)), par = o$env$last.par.best, o = o, evals = op$evaluations)
}
# Fewer or more composition data: sample sizes times `scale`.
scale_info <- function(m, scale) { n <- m$inputs$composition_records$n
  if (scale != 1) m$inputs$composition_records$n <- pmax(1, round(n * scale)); m }
