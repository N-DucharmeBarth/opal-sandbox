# Prototype 3 (Baranov under MCMC): shared set-up for the four tests.
# Engine: engine.R and common.R copied unchanged from sandbox branch
# claude/opal-milestone-1-timing-prototype at f66a1132 (timing-catch/).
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
# negative log likelihood plus the rec_dev penalty).

local({
  here <- if (!is.null(sys.frame(1)$ofile)) dirname(normalizePath(sys.frame(1)$ofile)) else getwd()
  assign("proto_dir", here, envir = globalenv())
})
source(file.path(proto_dir, "common.R"))

SHARK_P <- 2L
est_names <- c("log_R0", "rec_dev", "sel_a50", "sel_log_slope", "log_q")

shark_cfg <- function(catch = "baranov", k = 3L, npulse = 1L)
  make_catch_config("shark", SHARK_P, catch, npulse, k, "catchwt", "scalar")

method_cfgs <- list(
  baranov_k2 = function() shark_cfg("baranov", 2L),
  baranov_k3 = function() shark_cfg("baranov", 3L),
  baranov_k6 = function() shark_cfg("baranov", 6L),
  baranov_k25 = function() shark_cfg("baranov", 25L),
  pope_1 = function() shark_cfg("pope", 3L, 1L),
  pope_4 = function() shark_cfg("pope", 3L, 4L))

shark_data <- function() {
  f <- file.path(proto_dir, "cache", "shark-data.rds")
  if (file.exists(f)) return(readRDS(f))
  dir.create(dirname(f), showWarnings = FALSE)
  dat <- make_catch_data(shark_cfg())
  saveRDS(dat, f)
  dat
}

# map: fix everything not estimated
shark_map <- function(par) {
  m <- lapply(names(par), function(n) if (n %in% est_names) NULL else factor(rep(NA, length(par[[n]]))))
  names(m) <- names(par)
  m[!vapply(m, is.null, TRUE)]
}

shark_obj <- function(cfg, dat, par = make_par(cfg)) {
  f <- function(p) run_catch(p, dat, cfg)
  MakeADFun(f, par, map = shark_map(par), silent = TRUE)
}

# full parameter list from the estimated vector
relist_par <- function(x, par0 = make_par(shark_cfg())) {
  i <- 0L
  for (n in est_names) {
    len <- length(par0[[n]])
    par0[[n]] <- unname(x[i + seq_len(len)]); i <- i + len
  }
  par0
}

# Diagnostics at one point (plain R, no tape): objective, max |catch residual|,
# max F (Baranov), SSB terminal and depletion.
point_diag <- function(x, cfg, dat) {
  r <- tryCatch(suppressWarnings(run_catch(relist_par(x), dat, cfg, report = TRUE)),
                error = function(e) NULL)
  if (is.null(r)) return(c(nll = NA, cres = NA, fmax = NA, ssbT = NA, dep = NA))
  S0 <- biology(relist_par(x), cfg)$S0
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
