# Prototype 3 (Baranov under MCMC): shared set-up for the tests.
# Engine: engine.R and common.R copied unchanged from sandbox branch
# claude/opal-milestone-1-timing-prototype at f66a1132 (timing-catch/).
# estf.R adds estimated F (brief section 5); the Pope variant without the
# harvest-rate cap and the rescaled parametrisation are defined below.
#
# Shark-like configuration, P = 2 (two sexes, one area), flat form F, state
# only (S0). Data: simulated once from converged Baranov (k = 25), catch-
# weighted compositions (make_catch_data()), so every catch method is fitted
# to the same data.
#
# Estimated: log_R0, rec_dev (50, with their N(0, 0.6) penalty), sel_a50 (6),
# sel_log_slope (6), log_q (6) = 69 parameters; growth, M, the female
# selectivity offset and the (unused) movement parameters are fixed at their
# true values. Flat priors on the estimated parameters (the objective is the
# negative log likelihood plus the rec_dev penalty). Estimated F adds
# log_Fbar (6), F_dev (50 x 6) and log_sigma_F: 376 parameters.

local({
  here <- if (!is.null(sys.frame(1)$ofile)) dirname(normalizePath(sys.frame(1)$ofile)) else getwd()
  assign("proto_dir", here, envir = globalenv())
})
source(file.path(proto_dir, "common.R"))
SHARK_P <- 2L
source(file.path(proto_dir, "estf.R"))

base_est <- c("log_R0", "rec_dev", "sel_a50", "sel_log_slope", "log_q")
est_names <- base_est
cfg_est <- function(cfg) if (identical(cfg$catch, "estf")) c(base_est, "log_Fbar", "F_dev", "log_sigma_F") else base_est

shark_cfg <- function(catch = "baranov", k = 3L, npulse = 1L)
  make_catch_config("shark", SHARK_P, catch, npulse, k, "catchwt", "scalar")
with_flag <- function(cfg, ...) { a <- list(...); for (n in names(a)) cfg[[n]] <- a[[n]]; cfg }

method_cfgs <- list(
  baranov_k2 = function() shark_cfg("baranov", 2L),
  baranov_k3 = function() shark_cfg("baranov", 3L),
  baranov_k6 = function() shark_cfg("baranov", 6L),
  baranov_k25 = function() shark_cfg("baranov", 25L),
  pope_1 = function() shark_cfg("pope", 3L, 1L),
  pope_4 = function() shark_cfg("pope", 3L, 4L),
  # Pope without the smooth harvest-rate cap (plain u = C / VB, N (1 - u s))
  pope_1_nocap = function() with_flag(shark_cfg("pope", 3L, 1L), nocap = TRUE),
  estf05_c = function() make_estf_config(0.05, FALSE),
  estf05_nc = function() make_estf_config(0.05, TRUE),
  estf01_c = function() make_estf_config(0.01, FALSE),
  estf01_nc = function() make_estf_config(0.01, TRUE),
  # rescaled: every estimated parameter x = mode + sd * u, u of order 1
  # (mode and sd from the Baranov k = 3 mode and inverse Hessian)
  baranov_k3_scaled = function() with_flag(shark_cfg("baranov", 3L), scaled = TRUE))

shark_data <- function() {
  f <- file.path(proto_dir, "cache", "shark-data.rds")
  if (file.exists(f)) return(readRDS(f))
  dir.create(dirname(f), showWarnings = FALSE)
  dat <- make_catch_data(shark_cfg())
  saveRDS(dat, f)
  dat
}

# ---- Pope without the cap -----------------------------------------------------
ops_F_nocap <- function(bio, cfg) {
  o <- ops_F(bio, cfg)
  sx <- cfg$ptab$sex
  o$pulse <- function(N, fl, Ct, comp, vlo, vhi, w, want_pc = FALSE) {
    ADoverload("[<-")
    sel <- lapply(fl, function(f) bio$sel[[1]][[f]][, sx, drop = FALSE])
    selw <- lapply(fl, function(f) bio$selw[[1]][[f]][, sx, drop = FALSE])
    VB <- do.call(c, lapply(seq_along(fl), function(i) sum(N * selw[[i]])))
    u <- Ct / VB
    H <- Reduce(`+`, lapply(seq_along(fl), function(i) u[i] * sel[[i]]))
    cna <- lapply(seq_along(fl), function(i)
      if (comp[i]) (u[i] * N * sel[[i]]) %*% cfg$fleet_agg[[fl[i]]])
    list(N = N * (1 - H), VB = VB, cna = cna, pc = if (want_pc) Ct)
  }
  o
}
run_catch_nocap <- local({
  f <- run_catch
  e <- new.env(parent = globalenv()); e$ops_F <- ops_F_nocap
  environment(f) <- e
  f
})

runner_for <- function(cfg) {
  if (identical(cfg$catch, "estf")) run_estf
  else if (isTRUE(cfg$nocap)) run_catch_nocap else run_catch
}

# ---- parameters -----------------------------------------------------------------
true_F <- function() {
  f <- file.path(proto_dir, "cache", "true-F.rds")
  if (file.exists(f)) return(readRDS(f))
  Fm <- f_path_catch(make_par(shark_cfg()), shark_cfg("baranov", 25L), shark_data())$F
  saveRDS(Fm, f); Fm
}
par0_for <- function(cfg) if (identical(cfg$catch, "estf")) estf_par(cfg, true_F()) else make_par(cfg)

# map: fix everything not estimated
shark_map <- function(par, est) {
  m <- lapply(names(par), function(n) if (n %in% est) NULL else factor(rep(NA, length(par[[n]]))))
  names(m) <- names(par)
  m[!vapply(m, is.null, TRUE)]
}

# scaling for the rescaled variant: list(m = , s = ) by parameter name
scale_info <- function() {
  md <- readRDS(file.path(proto_dir, "cache", "mode-baranov_k3.rds"))
  s <- sqrt(diag(solve(md$H)))
  split_est <- function(v) { p <- relist_par(v, make_par(shark_cfg()), base_est); p[base_est] }
  list(m = split_est(md$par), s = split_est(s))
}
unscale <- function(pu, sc) { for (n in names(sc$m)) pu[[n]] <- sc$m[[n]] + sc$s[[n]] * pu[[n]]; pu }

shark_obj <- function(cfg, dat, par = par0_for(cfg)) {
  run <- runner_for(cfg); est <- cfg_est(cfg)
  if (isTRUE(cfg$scaled)) {
    sc <- scale_info()
    for (n in names(sc$m)) par[[n]] <- (par[[n]] - sc$m[[n]]) / sc$s[[n]]
    f <- function(p) run(unscale(p, sc), dat, cfg)
  } else f <- function(p) run(p, dat, cfg)
  MakeADFun(f, par, map = shark_map(par, est), silent = TRUE)
}

# full parameter list from the estimated vector (model scale: unscaled)
relist_par <- function(x, par0 = make_par(shark_cfg()), est = base_est) {
  est <- names(par0)[names(par0) %in% est]      # TMB's order: that of par0
  i <- 0L
  for (n in est) {
    len <- length(par0[[n]])
    v <- unname(x[i + seq_len(len)])
    if (!is.null(dim(par0[[n]]))) dim(v) <- dim(par0[[n]])
    par0[[n]] <- v; i <- i + len
  }
  par0
}
# sampler vector -> model parameter list
to_par <- function(x, cfg) {
  p <- relist_par(x, par0_for(cfg), cfg_est(cfg))
  if (isTRUE(cfg$scaled)) p <- unscale(p, scale_info_cached())
  p
}
scale_info_cached <- local({ v <- NULL; function() { if (is.null(v)) v <<- scale_info(); v } })

# Diagnostics at one point (plain R, no tape): objective, max |catch residual|
# (Newton residual for Baranov; catch taken / catch - 1 for Pope; fitted
# catch / observed - 1 for estimated F), max F at age, SSB terminal, depletion.
point_diag <- function(x, cfg, dat) {
  p <- to_par(x, cfg)
  r <- tryCatch(suppressWarnings(runner_for(cfg)(p, dat, cfg, report = TRUE)),
                error = function(e) NULL)
  if (is.null(r)) return(c(nll = NA, cres = NA, fmax = NA, ssbT = NA, dep = NA))
  S0 <- biology(p, cfg)$S0
  c(nll = r$nll, cres = max(abs(r$cerr)), fmax = max(r$fmax),
    ssbT = r$ssb[cfg$nT], dep = r$ssb[cfg$nT] / S0)
}

# Stress catches (test 1): feasible catches from scaled fishing mortality.
# The true F path F[t, f] is that of converged Baranov at the data's catch;
# the stressed catch is the Baranov catch taken by mult * F[t, f] from the
# population that F path produces (so it can always be taken).
f_path_catch <- function(par, cfg, dat, mult = 1, Fmat = NULL) {
  bio <- biology(par, cfg); ops <- ops_F(bio, cfg)
  nA <- cfg$nA; nF <- cfg$nF; sx <- cfg$ptab$sex
  Mv <- rep(bio$M[sx], each = nA)
  S <- lapply(seq_len(nF), function(f) as.vector(bio$sel[[1]][[f]][, sx, drop = FALSE]))
  SW <- lapply(seq_len(nF), function(f) as.vector(bio$selw[[1]][[f]][, sx, drop = FALSE]))
  N <- ops$init(); S_prev <- bio$S0
  Fo <- C <- matrix(0, cfg$nT, nF); ssb <- numeric(cfg$nT)
  for (t in seq_len(cfg$nT)) {
    N <- ops$settle(N, recruits(bio, cfg, S_prev, par$rec_dev[t]))
    S_prev <- ops$spawn(N); ssb[t] <- S_prev
    Fv <- if (is.null(Fmat)) baranov_solve(N, bio, cfg, dat$catch[t, ], 25L)$F else mult * Fmat[t, ]
    n0 <- as.vector(N)
    Z <- Mv + Reduce(`+`, Map(`*`, S, Fv))
    Gz <- (1 - exp(-Z)) / Z
    C[t, ] <- vapply(seq_len(nF), function(f) Fv[f] * sum(SW[[f]] * n0 * Gz), 0)
    Fo[t, ] <- Fv
    N <- ops$age(N * exp(-Z))
  }
  list(F = Fo, catch = C, dep = ssb / bio$S0)
}
