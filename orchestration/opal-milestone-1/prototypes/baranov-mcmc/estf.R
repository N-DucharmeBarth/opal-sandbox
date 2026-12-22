# Estimated F (SS3 F_method 2 style), added for the orchestrator's section 5.
# F by fleet and step are parameters; catch enters through a lognormal
# likelihood (CV cfg$catch_cv); the Baranov catch equation is evaluated at
# the given F, with no iterative solve. Same schedule as run_catch()'s
# Baranov branch (settlement and spawning at 0, catch over the step, index
# and catch-weighted compositions, ageing at 1).
#
# Parametrisation (cfg$f_nc):
#   centred:     F_dev[t, f] = log F[t, f],  prior N(log_Fbar[f], sigma_F)
#   non-centred: F_dev[t, f] = z[t, f],      prior N(0, 1),
#                log F[t, f] = log_Fbar[f] + sigma_F * z[t, f]
# sigma_F estimated (log_sigma_F, prior N(log 0.5, 0.5)), log_Fbar flat; the
# two forms have the same posterior for log F, the funnel in (F_dev,
# sigma_F) only in the centred form.

make_estf_config <- function(cv = 0.05, nc = FALSE) {
  b <- make_catch_config("shark", SHARK_P, "baranov", 1L, 0L, "catchwt", "scalar")
  b$catch <- "estf"; b$catch_cv <- cv; b$f_nc <- nc
  b$args$catch <- "estf"
  b
}

estf_par <- function(cfg, Ftrue) {
  par <- make_par(cfg)
  lF <- log(Ftrue)
  par$log_Fbar <- colMeans(lF)
  par$log_sigma_F <- log(0.5)
  par$F_dev <- if (cfg$f_nc) sweep(lF, 2, par$log_Fbar) / 0.5 else lF
  par
}

estf_logF <- function(par, cfg) {
  if (cfg$f_nc) {
    sweep_ad(par$F_dev * exp(par$log_sigma_F), par$log_Fbar)
  } else par$F_dev
}
# add a per-column vector (AD-safe)
sweep_ad <- function(m, v) m + matrix(rep(v, each = nrow(m)), nrow(m))

run_estf <- function(par, dat, cfg, report = FALSE) {
  ADoverload("[<-")
  bio <- biology(par, cfg)
  ops <- ops_F(bio, cfg)
  nA <- cfg$nA; P <- cfg$P; nF <- cfg$nF; sx <- cfg$ptab$sex
  fl <- seq_len(nF)
  sigF <- exp(par$log_sigma_F)
  lF <- estf_logF(par, cfg)
  nll <- -sum(dnorm(par$rec_dev, 0, cfg$sigR, log = TRUE))
  nll <- nll - dnorm(par$log_sigma_F, log(0.5), 0.5, log = TRUE)
  if (cfg$f_nc) nll <- nll - sum(dnorm(par$F_dev, 0, 1, log = TRUE))
  else nll <- nll - sum(dnorm(par$F_dev, sweep_ad(par$F_dev * 0, par$log_Fbar), sigF, log = TRUE))
  sdC <- sqrt(log(1 + cfg$catch_cv^2))
  Mv <- rep(bio$M[sx], each = nA)
  S <- lapply(fl, function(f) as.vector(bio$sel[[1]][[f]][, sx, drop = FALSE]))
  SW <- lapply(fl, function(f) as.vector(bio$selw[[1]][[f]][, sx, drop = FALSE]))
  Smat <- acbind(S)
  N <- ops$init()
  S_prev <- bio$S0
  if (report) { predI <- matrix(0, cfg$nT, nF); predC <- list(); ssb <- numeric(cfg$nT)
                cerr <- matrix(0, cfg$nT, nF); fmax <- numeric(cfg$nT) }
  agg <- function(x, f) mat(x, nA, P) %*% cfg$fleet_agg[[f]]
  for (t in seq_len(cfg$nT)) {
    ci <- cfg$comp_idx[t]
    N <- ops$settle(N, recruits(bio, cfg, S_prev, par$rec_dev[t]))
    S_prev <- ops$spawn(N)
    if (report) ssb[t] <- S_prev
    Fv <- exp(lF[t, ])
    n0 <- as.vector(N)
    Z <- Mv + as.vector(Smat %*% mat(Fv, nF, 1L))
    Gz <- (1 - exp(-Z)) / Z
    pc <- do.call(c, lapply(fl, function(f) Fv[f] * sum(SW[[f]] * n0 * Gz)))
    nll <- nll - sum(dnorm(log(dat$catch[t, ]), log(pc), sdC, log = TRUE))
    Nmid <- n0 * exp(-0.5 * Z)
    VB <- do.call(c, lapply(fl, function(f) sum(SW[[f]] * Nmid)))
    cna <- vector("list", nF)
    if (ci > 0) for (f in fl) cna[[f]] <- agg(Fv[f] * S[[f]] * n0 * Gz, f)
    N <- N * exp(-Z)
    if (report) { cerr[t, ] <- pc / dat$catch[t, ] - 1; fmax[t] <- max(Z - Mv) }
    predI_t <- bio$q * VB
    nll <- nll - sum(dnorm(log(dat$index[t, ]), log(predI_t), cfg$sdI, log = TRUE))
    if (report) predI[t, ] <- predI_t
    if (ci > 0) {
      vs <- comp_products(bio, cfg, cna, fl, 1L, 1L, 0)
      for (f in fl) {
        cl <- comp_nll(dat$comp[[f]][ci, ], vs[[f]])
        nll <- nll + cl$nll
        if (report) predC[[paste(f, ci)]] <- cl$p
      }
    }
    N <- ops$age(N)
  }
  if (!report) return(nll)
  list(nll = nll, predI = predI, predC = predC, ssb = ssb, cerr = cerr, fmax = fmax, N = N)
}
