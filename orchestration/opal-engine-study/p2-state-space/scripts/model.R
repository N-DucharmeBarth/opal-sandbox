# Minimal SAM-like quarterly age-structured prototype in RTMB (state-space "ss" and current-formulation "cur").
suppressMessages(library(RTMB))
A <- 12L; NF <- 3L                       # ages 0..11 quarters (11 = plus group); 3 aggregated fleets
M <- 0.05                                # quarterly natural mortality
age <- 0:(A - 1)
wt  <- 0.01 * (1 - exp(-0.25 * (age + 2)))^3 * 1e3; wt <- wt / max(wt)   # weight at age (relative)
mat <- plogis((age - 5) / 1.0)                                          # maturity at age
steep <- 0.75
true_par <- list(logR0 = log(1e3), log_sigR = log(0.5), log_sigN = log(0.1),
                 sel_a50 = c(4, 6, 3), sel_slope = c(1, 1.2, 0.8), log_q = log(c(1e-3, 8e-4)), log_sigI = log(0.2))
sel_fun <- function(a50, sl) outer(age, seq_along(a50), function(a, f) plogis((a - a50[f]) / sl[f]))
isel <- plogis((age - 4) / 1.2)          # index selectivity (fixed)
sigC <- 0.05; sigF <- 0.1; N_ESS <- 50
phi0_fun <- function() { s <- exp(-M * age); s[A] <- s[A] / (1 - exp(-M)); sum(wt * mat * s) }
eqmean <- function(logR0) { m <- logR0 - M * age; m[A] <- logR0 - M * (A - 1) - log(1 - exp(-M)); m }

# ---- simulation (plain R) -------------------------------------------------
simulate_data <- function(T, seed = 1, par = true_par) {
  set.seed(seed)
  sel <- sel_fun(par$sel_a50, par$sel_slope); R0 <- exp(par$logR0); S0 <- R0 * phi0_fun()
  sigR <- exp(par$log_sigR); sigN <- exp(par$log_sigN); q <- exp(par$log_q); sigI <- exp(par$log_sigI)
  # F: AR(1) on log scale around fleet-specific means with a mild trend so the stock is moderately fished
  mu <- log(c(0.05, 0.04, 0.03)); logF <- matrix(0, NF, T)
  for (f in 1:NF) { x <- mu[f]; for (t in 1:T) { x <- mu[f] + 0.97 * (x - mu[f]) + rnorm(1, 0, 0.12); logF[f, t] <- x } }
  Fm <- exp(logF); logN <- matrix(0, A, T); logN[, 1] <- eqmean(par$logR0) + rnorm(A, 0, 0.3)
  Z <- matrix(0, A, T); epsT <- numeric(T)
  bh <- function(S) 4 * steep * R0 * S / (S0 * (1 - steep) + S * (5 * steep - 1))
  for (t in 1:T) {
    Z[, t] <- M + as.vector(sel %*% Fm[, t])
    if (t < T) { N <- exp(logN[, t]); S <- sum(N * wt * mat)
      nx <- numeric(A); nx[1] <- log(bh(S)) + rnorm(1, 0, sigR)
      nx[2:(A - 1)] <- logN[1:(A - 2), t] - Z[1:(A - 2), t] + rnorm(A - 2, 0, sigN)
      nx[A] <- log(exp(logN[A - 1, t] - Z[A - 1, t]) + exp(logN[A, t] - Z[A, t])) + rnorm(1, 0, sigN)
      logN[, t + 1] <- nx; epsT[t + 1] <- nx[1] - log(bh(S)) } }
  N <- exp(logN); Cat <- array(0, c(A, T, NF)); catch <- matrix(0, NF, T)
  for (f in 1:NF) { Cat[, , f] <- N * (sel[, f] * matrix(Fm[f, ], A, T, byrow = TRUE)) / Z * (1 - exp(-Z)); catch[f, ] <- colSums(wt * Cat[, , f]) }
  obsC <- catch * exp(rnorm(NF * T, 0, sigC))
  # indices: index 1 every step; index 2 every second step after step T/4
  idx <- list(i = rep(1:2, c(T, length(seq(max(2, T %/% 4), T, 2)))), t = c(1:T, seq(max(2, T %/% 4), T, 2)))
  bio <- colSums(isel * wt * N); obsI <- q[idx$i] * bio[idx$t] * exp(rnorm(length(idx$t), 0, sigI))
  # compositions: fleets 1 and 2 in ~60% of steps, fleet 3 in ~25%
  cf <- c(); ct <- c()
  for (f in 1:NF) { pr <- c(0.6, 0.6, 0.25)[f]; tt <- which(runif(T) < pr); cf <- c(cf, rep(f, length(tt))); ct <- c(ct, tt) }
  counts <- sapply(seq_along(cf), function(j) { p <- Cat[, ct[j], cf[j]]; rmultinom(1, N_ESS, p / sum(p)) })
  list(T = T, obsC = obsC, idx_i = idx$i, idx_t = idx$t, obsI = obsI, comp_f = cf, comp_t = ct, counts = counts,
       truth = list(logN = logN, logF = logF, eps = epsT, catch = catch, ssb = colSums(N * wt * mat)))
}
# prefix of a long simulated data set (keeps per-step density)
subset_data <- function(D, T) {
  ii <- D$idx_t <= T; cc <- D$comp_t <= T
  list(T = T, obsC = D$obsC[, 1:T, drop = FALSE], idx_i = D$idx_i[ii], idx_t = D$idx_t[ii], obsI = D$obsI[ii],
       comp_f = D$comp_f[cc], comp_t = D$comp_t[cc], counts = D$counts[, cc, drop = FALSE],
       truth = list(logN = D$truth$logN[, 1:T], logF = D$truth$logF[, 1:T], eps = D$truth$eps[1:T]))
}

# ---- negative log-likelihood of the observations given N (A x T), F (NF x T) --------
obs_nll <- function(N, Fm, Z, sel, q, sigI, dat) {
  T <- dat$T; nll <- 0
  Ssel <- sel
  Cat_f <- function(f) { Fb <- matrix(rep(Fm[f, ], each = A), A, T); (Ssel[, f] * Fb) * N / Z * (1 - exp(-Z)) }
  for (f in 1:NF) {
    Cf <- Cat_f(f); pred <- colSums(wt * Cf)
    nll <- nll - sum(dnorm(log(dat$obsC[f, ]), log(pred) - sigC^2 / 2 * 0, sigC, log = TRUE))
    jj <- which(dat$comp_f == f)
    if (length(jj)) { tt <- dat$comp_t[jj]; Cm <- Cf[, tt, drop = FALSE]
      p <- Cm / matrix(rep(colSums(Cm), each = A), A)
      nll <- nll - sum(dat$counts[, jj] * log(p + 1e-12)) }
  }
  bio <- colSums(isel * wt * N)
  nll <- nll - sum(dnorm(log(dat$obsI), log(q[dat$idx_i]) + log(bio[dat$idx_t]), sigI, log = TRUE))
  nll
}

# ---- the two formulations ------------------------------------------------------------
# mode: "ss"  : logN (A x T) random, process error on every age; logF random walk (if Frand)
#       "cur" : eps_R (T) random, N deterministic from eps_R and F; logF random walk (if Frand)
make_nll <- function(dat, form, Frand = TRUE, Ffix = NULL) {
  force(dat); force(form)
  function(p) {
    getAll(p, warn = FALSE); T <- dat$T
    sel <- sel_fun_ad(sel_a50, sel_slope); q <- exp(log_q); sigI <- exp(log_sigI)
    sigR <- exp(log_sigR); sigN <- exp(log_sigN); R0 <- exp(logR0); S0 <- R0 * phi0_fun()
    Fm <- if (Frand) exp(logF) else Ffix
    Z <- M + sel %*% Fm
    nll <- 0
    if (Frand) { nll <- nll - sum(dnorm(logF[, 2:T], logF[, 1:(T - 1)], sigF, log = TRUE)) - sum(dnorm(logF[, 1], log(0.04), 1, log = TRUE)) }
    bh <- function(S) 4 * steep * R0 * S / (S0 * (1 - steep) + S * (5 * steep - 1))
    if (form == "ss") {
      N <- exp(logN)
      nll <- nll - sum(dnorm(logN[, 1], eqmean(logR0), 0.5, log = TRUE))
      S <- colSums(N * wt * mat)
      nll <- nll - sum(dnorm(logN[1, 2:T], log(bh(S[1:(T - 1)])), sigR, log = TRUE))
      nll <- nll - sum(dnorm(logN[2:(A - 1), 2:T], logN[1:(A - 2), 1:(T - 1)] - Z[1:(A - 2), 1:(T - 1)], sigN, log = TRUE))
      pg <- log(exp(logN[A - 1, 1:(T - 1)] - Z[A - 1, 1:(T - 1)]) + exp(logN[A, 1:(T - 1)] - Z[A, 1:(T - 1)]))
      nll <- nll - sum(dnorm(logN[A, 2:T], pg, sigN, log = TRUE))
    } else {
      cols <- vector("list", T); n0 <- exp(eqmean(logR0)); n <- c(n0[1] * exp(eps[1]), n0[2:A]); cols[[1]] <- n
      nll <- nll - sum(dnorm(eps, 0, sigR, log = TRUE))
      for (t in 2:T) { Zp <- Z[, t - 1]; sv <- n * exp(-Zp); S <- sum(n * wt * mat)
        n <- c(bh(S) * exp(eps[t]), sv[1:(A - 2)], sv[A - 1] + sv[A]); cols[[t]] <- n }
      N <- do.call(cbind, cols)
    }
    nll + obs_nll(N, Fm, Z, sel, q, sigI, dat)
  }
}
sel_fun_ad <- function(a50, sl) { f <- length(a50); do.call(cbind, lapply(1:f, function(j) plogis((age - a50[j]) / sl[j]))) }

init_par <- function(dat, form, Frand = TRUE, truth = FALSE) {
  p <- true_par; T <- dat$T
  if (Frand) p$logF <- if (truth) dat$truth$logF else matrix(log(0.04), NF, T)
  if (form == "ss") p$logN <- if (truth) dat$truth$logN else matrix(eqmean(true_par$logR0), A, T)
  else p$eps <- if (truth) dat$truth$eps else numeric(T)
  p
}
random_names <- function(form, Frand = TRUE) c(if (form == "ss") "logN" else "eps", if (Frand) "logF")
