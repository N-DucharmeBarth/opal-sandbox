# Partition-axis prototype: a minimal event-walk engine (DESIGN.md §5.2-5.4)
# in three forms of the population state.
#
#   A: age only, N[age]                       (baseline; one partition)
#   F: flat partition axis, N[age, p]         (partition table built in R)
#   D: separate dimensions, N[age, sex, area]
#
# and three ways of holding time (forms A and F):
#
#   S0: state only; N carried from step to step, records taken as events happen
#   S1: S0 plus a stored history hist[step, age, p] (a copy of N each step)
#   S2: time in the state, as opal 0.2.0's number_ysa: Nall[step, age, p]
#       read and written in place by every operator
#
# Biology (growth, M, selectivity, weight, maturity, spawning weights W,
# settlement shares L, movement) is computed per sex once per evaluation,
# shared by all forms; the forms differ only in how the state is laid out and
# how the operators act on it. No parameter-dependent branching: every choice
# (events, fleets, cells, comps) is resolved in R before taping, and the Pope
# catch solve uses a fixed iteration count.

suppressPackageStartupMessages(library(RTMB))

# ---- configuration (all of it data, built in R) ------------------------------

make_config <- function(name = c("shark", "tuna"), P = 1L) {
  name <- match.arg(name)
  b <- switch(name,
    shark = list(nA = 31L, nT = 50L, nF = 6L, dt = 1,
                 Linf = c(220, 250), k = c(0.12, 0.10), t0 = -1.5,
                 M = c(0.10, 0.09), lbins = seq(0, 300, by = 10),
                 R0 = 1000, h_tot = 0.08, comp_from = 11L, comp_every = 1L),
    tuna  = list(nA = 41L, nT = 280L, nF = 15L, dt = 0.25,
                 Linf = c(160, 150), k = c(0.40, 0.42), t0 = -0.3,
                 M = c(0.40, 0.45), lbins = seq(10, 190, by = 6),
                 R0 = 1e4, h_tot = 0.10, comp_from = 121L, comp_every = 4L))
  lay <- switch(as.character(P), "1" = c(1L, 1L), "2" = c(2L, 1L),
                "4" = c(2L, 2L), "8" = c(2L, 4L))
  if (is.null(lay)) stop("P must be 1, 2, 4 or 8")
  b$name <- name
  b$nsex <- lay[1]; b$narea <- lay[2]; b$P <- as.integer(P)
  # Partition table; sex varies fastest, so the flat index p equals the
  # column-major position of (sex, area) in D's N[age, sex, area].
  b$ptab <- expand.grid(sex = seq_len(b$nsex), area = seq_len(b$narea))
  b$nL <- length(b$lbins) - 1L
  b$fleet_frac <- ifelse(seq_len(b$nF) %% 2 == 1, 0.3, 0.7)
  b$fleet_area <- ((seq_len(b$nF) - 1L) %% b$narea) + 1L
  b$fleet_cells <- lapply(b$fleet_area, function(r) which(b$ptab$area == r))
  # cells x sex aggregation (constant) for F's composition predictions
  b$fleet_agg <- lapply(b$fleet_cells, function(j) {
    m <- matrix(0, length(j), b$nsex); m[cbind(seq_along(j), b$ptab$sex[j])] <- 1; m
  })
  b$sex_cols <- lapply(seq_len(b$nsex), function(s) which(b$ptab$sex == s))
  b$fleet_sexed <- seq_len(b$nF) == 1L & b$nsex == 2L  # sex-by-length comp
  # Event schedule within a step (fractions); movement only with > 1 area.
  ev <- data.frame(frac = c(0, 0.3, 0.5, 0.7, 0.9, 1.0),
                   type = c("settle", "pulse", "spawn", "pulse", "move", "age"))
  if (b$narea == 1L) ev <- ev[ev$type != "move", ]
  ev$gap <- c(0, diff(ev$frac))          # M over the gap before each event
  b$events <- ev
  b$gaps <- sort(unique(ev$gap[ev$gap > 0]))
  b$ev_gap <- match(ev$gap, b$gaps)      # NA for gap 0
  b$pulse_fleets <- split(seq_len(b$nF), b$fleet_frac)
  b$bio_fracs <- c(0.3, 0.5, 0.7)        # fractions at which biology is needed
  b$fleet_fi <- match(b$fleet_frac, b$bio_fracs)
  b$comp_steps <- seq(b$comp_from, b$nT, by = b$comp_every)
  b$comp_idx <- match(seq_len(b$nT), b$comp_steps, nomatch = 0L)
  b$shift <- c(1L, seq_len(b$nA - 1L))   # ageing index shift
  b$niter <- 3L                          # Pope solve iterations (fixed)
  b$steepness <- 0.8; b$sigR <- 0.6; b$sdI <- 0.2; b$cv_len <- 0.1
  b$sexfrac <- if (b$nsex == 1L) 1 else c(0.5, 0.5)
  b$female <- if (b$nsex == 1L) 0.5 else c(0, 1)   # sex 2 is female
  b
}

make_par <- function(cfg) {
  nF <- cfg$nF
  list(log_R0 = log(cfg$R0),
       rec_dev = rep(0, cfg$nT),
       log_M = log(cfg$M),                        # by sex
       log_Linf = log(cfg$Linf), log_k = log(cfg$k),
       sel_a50 = seq(0.45, 0.7, length.out = nF) * cfg$Linf[1],
       sel_log_slope = rep(log(0.15), nF),
       sel_female_offset = 5,                      # female a50 offset (cm)
       log_q = rep(log(1e-3), nF),
       move_logit_stay = c(1.5, 2.0),              # by sex
       area_eta = c(0.3, -0.2, 0.1))               # settlement shares (narea-1 used)
}

# ---- biology per sex (common to all forms) -----------------------------------

biology <- function(par, cfg) {
  ADoverload("[<-")
  nA <- cfg$nA; nL <- cfg$nL; nsex <- cfg$nsex; lb <- cfg$lbins
  age0 <- (seq_len(nA) - 1) * cfg$dt
  M <- exp(par$log_M[seq_len(nsex)]) * cfg$dt            # per step
  mlen <- function(s, f) exp(par$log_Linf[s]) *
    (1 - exp(-exp(par$log_k[s]) * (age0 + f * cfg$dt - cfg$t0)))
  alk <- function(L) {                                   # nA x nL
    sd <- cfg$cv_len * L
    cdf <- lapply(lb[2:nL], function(x) pnorm(x, L, sd))
    out <- matrix(0, nA, nL)
    out[, 1] <- cdf[[1]]
    for (l in 2:(nL - 1)) out[, l] <- cdf[[l]] - cdf[[l - 1]]
    out[, nL] <- 1 - cdf[[nL - 1]]
    out
  }
  mids <- 0.5 * (lb[-1] + lb[-length(lb)])
  wt <- function(L) 1e-8 * L^3                           # tonnes
  ALKt <- W <- surv <- list()
  wl <- list()
  for (s in seq_len(nsex)) {
    ALKt[[s]] <- wl[[s]] <- list()
    for (i in seq_along(cfg$bio_fracs)) {
      L <- mlen(s, cfg$bio_fracs[i])
      ALKt[[s]][[i]] <- t(alk(L))                        # nL x nA
      wl[[s]][[i]] <- wt(L)
    }
  }
  # Spawning weights W[age, sex]: mature female weight at the spawning fraction
  Wm <- matrix(0, nA, nsex)
  for (s in seq_len(nsex)) {
    L <- mlen(s, 0.5)
    mat <- 1 / (1 + exp(-0.1 * (L - 0.6 * cfg$Linf[2])))
    Wm[, s] <- cfg$female[s] * mat * wl[[s]][[2]]
  }
  # survival over each distinct gap, [age, sex]
  for (g in seq_along(cfg$gaps)) {
    sm <- matrix(0, nA, nsex)
    for (s in seq_len(nsex)) sm[, s] <- exp(-M[s] * cfg$gaps[g]) * rep(1, nA)
    surv[[g]] <- sm
  }
  # Selectivity per fleet [age, sex] at the fleet's fraction (length-based
  # logistic, female a50 = male a50 + offset), and selectivity x weight.
  sel <- selw <- list()
  for (f in seq_len(cfg$nF)) {
    fi <- cfg$fleet_fi[f]
    sf <- swf <- matrix(0, nA, nsex)
    for (s in seq_len(nsex)) {
      a50 <- par$sel_a50[f] + (s == 2) * par$sel_female_offset
      sl <- 1 / (1 + exp(-exp(par$sel_log_slope[f]) * (mids - a50)))
      sa <- as.vector(t(ALKt[[s]][[fi]]) %*% sl)
      sf[, s] <- sa
      swf[, s] <- sa * wl[[s]][[fi]]
    }
    sel[[f]] <- sf; selw[[f]] <- swf
  }
  # Settlement shares L[sex, area] and movement matrices by sex
  ea <- exp(c(0, par$area_eta)[seq_len(cfg$narea)])
  ashare <- ea / sum(ea)
  share <- matrix(0, nsex, cfg$narea)
  for (r in seq_len(cfg$narea)) share[, r] <- cfg$sexfrac * ashare[r]
  Mov <- list()
  if (cfg$narea > 1) for (s in seq_len(nsex)) {
    stay <- 1 / (1 + exp(-par$move_logit_stay[s]))
    mv <- matrix(0, cfg$narea, cfg$narea)
    for (r in seq_len(cfg$narea)) {
      mv[r, ] <- (1 - stay) / (cfg$narea - 1) * rep(1, cfg$narea)
      mv[r, r] <- stay
    }
    Mov[[s]] <- mv                                       # row: from, col: to
  }
  # Unfished spawning output per recruit (movement does not change it: W
  # varies by sex only) and initial numbers per recruit [age, sex].
  R0 <- exp(par$log_R0)
  lx <- matrix(0, nA, nsex)
  for (s in seq_len(nsex)) {
    v <- exp(-M[s] * (seq_len(nA) - 1))
    v[nA] <- v[nA] / (1 - exp(-M[s]))
    v[1] <- 0                                            # filled by settlement
    lx[, s] <- v
  }
  phi0 <- 0
  for (s in seq_len(nsex)) {
    ls <- exp(-M[s] * (seq_len(nA) - 1 + 0.5))
    ls[nA] <- ls[nA] / (1 - exp(-M[s]))
    phi0 <- phi0 + cfg$sexfrac[s] * sum(ls * Wm[, s])
  }
  list(ALKt = ALKt, W = Wm, surv = surv, sel = sel, selw = selw,
       share = share, Mov = Mov, R0 = R0, S0 = R0 * phi0, lx = lx,
       q = exp(par$log_q))
}

# ---- form A: N[age] ----------------------------------------------------------

ops_A <- function(bio, cfg) {
  nA <- cfg$nA
  list(
    init = function() bio$R0 * bio$share[1, 1] * bio$lx[, 1],
    settle = function(N, R) {
      N[1] <- N[1] + R * bio$share[1, 1]
      N
    },
    survive = function(N, g) N * bio$surv[[g]][, 1],
    spawn = function(N) sum(N * bio$W[, 1]),
    pulse = function(N, fl, Ct, comp) {
      ADoverload("[<-")
      sel <- lapply(fl, function(f) bio$sel[[f]][, 1])
      selw <- lapply(fl, function(f) bio$selw[[f]][, 1])
      VB <- do.call(c, lapply(seq_along(fl), function(i) sum(N * selw[[i]])))
      u <- Ct / VB
      for (it in seq_len(cfg$niter + 1L)) {
        H <- 0
        for (i in seq_along(fl)) H <- H + u[i] * sel[[i]]
        r <- 1 / (1 + H / 0.95)
        if (it > cfg$niter) break
        pc <- do.call(c, lapply(seq_along(fl), function(i) u[i] * sum(N * selw[[i]] * r)))
        u <- u * Ct / pc
      }
      cna <- lapply(seq_along(fl), function(i)
        if (comp[i]) matrix(u[i] * N * sel[[i]] * r, nA, 1) else NULL)
      list(N = N * (1 - H * r), VB = VB, cna = cna)
    },
    move = function(N) N,
    age = function(N) {
      N2 <- N[cfg$shift]
      N2[nA] <- N2[nA] + N[nA]
      N2[1] <- 0
      N2
    },
    hist_dim = nA
  )
}

# ---- form F: N[age, p] over the rows of a partition table --------------------

ops_F <- function(bio, cfg) {
  nA <- cfg$nA; P <- cfg$P; sx <- cfg$ptab$sex; cells <- cfg$fleet_cells
  ex <- function(X) X[, sx, drop = FALSE]          # [age, sex] -> [age, p]
  surv <- lapply(bio$surv, ex)
  W <- ex(bio$W)
  share <- bio$share[sx + cfg$nsex * (cfg$ptab$area - 1L)]
  sel <- lapply(seq_len(cfg$nF), function(f) bio$sel[[f]][, sx[cells[[f]]], drop = FALSE])
  selw <- lapply(seq_len(cfg$nF), function(f) bio$selw[[f]][, sx[cells[[f]]], drop = FALSE])
  list(
    init = function() {
      ADoverload("[<-")
      N <- matrix(0, nA, P)
      for (p in seq_len(P)) N[, p] <- bio$R0 * share[p] * bio$lx[, sx[p]]
      N
    },
    settle = function(N, R) {
      N[1, ] <- N[1, ] + R * share
      N
    },
    survive = function(N, g) N * surv[[g]],
    spawn = function(N) sum(N * W),
    pulse = function(N, fl, Ct, comp) {
      ADoverload("[<-")
      Nc <- lapply(fl, function(f) N[, cells[[f]], drop = FALSE])
      VB <- do.call(c, lapply(seq_along(fl), function(i) sum(Nc[[i]] * selw[[fl[i]]])))
      u <- Ct / VB
      for (it in seq_len(cfg$niter + 1L)) {
        H <- matrix(0, nA, P)
        for (i in seq_along(fl)) {
          j <- cells[[fl[i]]]
          H[, j] <- H[, j] + u[i] * sel[[fl[i]]]
        }
        r <- 1 / (1 + H / 0.95)
        if (it > cfg$niter) break
        pc <- do.call(c, lapply(seq_along(fl), function(i)
          u[i] * sum(Nc[[i]] * selw[[fl[i]]] * r[, cells[[fl[i]]], drop = FALSE])))
        u <- u * Ct / pc
      }
      cna <- lapply(seq_along(fl), function(i) {
        f <- fl[i]
        if (!comp[i]) return(NULL)
        (u[i] * Nc[[i]] * sel[[f]] * r[, cells[[f]], drop = FALSE]) %*% cfg$fleet_agg[[f]]
      })
      list(N = N * (1 - H * r), VB = VB, cna = cna)
    },
    move = function(N) {
      ADoverload("[<-")
      for (s in seq_len(cfg$nsex)) {
        j <- cfg$sex_cols[[s]]
        N[, j] <- N[, j, drop = FALSE] %*% bio$Mov[[s]]
      }
      N
    },
    age = function(N) {
      N2 <- N[cfg$shift, , drop = FALSE]
      N2[nA, ] <- N2[nA, ] + N[nA, ]
      N2[1, ] <- 0
      N2
    },
    hist_dim = c(nA, P)
  )
}

# ---- form D: N[age, sex, area] -----------------------------------------------

ops_D <- function(bio, cfg) {
  nA <- cfg$nA; ns <- cfg$nsex; na <- cfg$narea; dims <- c(nA, ns, na)
  ex <- function(X) { Y <- X[, rep(seq_len(ns), na), drop = FALSE]; dim(Y) <- dims; Y }
  slab <- function(X, r) { Y <- X[, , r, drop = FALSE]; dim(Y) <- c(nA, ns); Y }
  surv <- lapply(bio$surv, ex)
  W <- ex(bio$W)
  list(
    init = function() {
      ADoverload("[<-")
      N <- array(0, dims)
      for (r in seq_len(na)) for (s in seq_len(ns))
        N[, s, r] <- bio$R0 * bio$share[s, r] * bio$lx[, s]
      N
    },
    settle = function(N, R) {
      N[1, , ] <- N[1, , ] + R * bio$share
      N
    },
    survive = function(N, g) N * surv[[g]],
    spawn = function(N) sum(N * W),
    pulse = function(N, fl, Ct, comp) {
      ADoverload("[<-")
      ar <- cfg$fleet_area[fl]
      Nc <- lapply(ar, function(r) slab(N, r))
      VB <- do.call(c, lapply(seq_along(fl), function(i) sum(Nc[[i]] * bio$selw[[fl[i]]])))
      u <- Ct / VB
      for (it in seq_len(cfg$niter + 1L)) {
        H <- array(0, dims)
        for (i in seq_along(fl))
          H[, , ar[i]] <- H[, , ar[i]] + u[i] * bio$sel[[fl[i]]]
        r <- 1 / (1 + H / 0.95)
        if (it > cfg$niter) break
        pc <- do.call(c, lapply(seq_along(fl), function(i)
          u[i] * sum(Nc[[i]] * bio$selw[[fl[i]]] * slab(r, ar[i]))))
        u <- u * Ct / pc
      }
      cna <- lapply(seq_along(fl), function(i)
        if (comp[i]) u[i] * Nc[[i]] * bio$sel[[fl[i]]] * slab(r, ar[i]) else NULL)
      list(N = N * (1 - H * r), VB = VB, cna = cna)
    },
    move = function(N) {
      ADoverload("[<-")
      for (s in seq_len(ns)) {
        X <- N[, s, , drop = FALSE]; dim(X) <- c(nA, na)
        N[, s, ] <- X %*% bio$Mov[[s]]
      }
      N
    },
    age = function(N) {
      N2 <- N[cfg$shift, , , drop = FALSE]
      N2[nA, , ] <- N2[nA, , ] + N[nA, , ]
      N2[1, , ] <- 0
      N2
    },
    hist_dim = dims
  )
}

# ---- the generic event walk --------------------------------------------------

# State holders for the three ways of holding time. get()/set() are what
# every operator call goes through; S2 reads and writes Nall[t, ...] in place.
state_holder <- function(variant, hd, nT, N0) {
  ADoverload("[<-")
  e <- new.env()
  k <- length(hd)
  idx <- function(t) c(list(t), rep(list(quote(expr = )), k))
  if (variant == "S2") {
    e$Nall <- array(0, c(nT + 1L, hd))
    e$t <- 1L
    setT <- function(t, x) {
      ADoverload("[<-")
      e$Nall <- do.call(`[<-`, c(list(e$Nall), idx(t), list(value = x)))
    }
    getT <- function(t) {
      x <- do.call(`[`, c(list(e$Nall), idx(t), list(drop = FALSE)))
      dim(x) <- if (k == 1) NULL else hd
      x
    }
    setT(1L, N0)
    list(get = function() getT(e$t), set = function(x) setT(e$t, x),
         advance = function(x) { force(x); e$t <- e$t + 1L; setT(e$t, x) },
         start = function(t) NULL, history = function() e$Nall)
  } else {
    e$N <- N0
    if (variant == "S1") e$hist <- array(0, c(nT, hd))
    list(get = function() e$N, set = function(x) e$N <- x,
         advance = function(x) e$N <- x,
         start = function(t) if (variant == "S1") {
           ADoverload("[<-")
           e$hist <- do.call(`[<-`, c(list(e$hist), idx(t), list(value = e$N)))
         },
         history = function() e$hist)
  }
}

# Run the engine. Returns the negative log likelihood (and, with
# report = TRUE, predictions for data generation and the history).
run_engine <- function(par, dat, cfg, form = c("A", "F", "D"),
                       variant = c("S0", "S1", "S2"), report = FALSE) {
  ADoverload("[<-")
  form <- match.arg(form); variant <- match.arg(variant)
  bio <- biology(par, cfg)
  ops <- switch(form, A = ops_A, F = ops_F, D = ops_D)(bio, cfg)
  st <- state_holder(variant, ops$hist_dim, cfg$nT, ops$init())
  ev <- cfg$events
  h <- cfg$steepness; S_prev <- bio$S0
  nll <- -sum(dnorm(par$rec_dev, 0, cfg$sigR, log = TRUE))
  if (report) { predI <- matrix(0, cfg$nT, cfg$nF); predC <- list() }
  for (t in seq_len(cfg$nT)) {
    st$start(t)
    ci <- cfg$comp_idx[t]
    for (e in seq_len(nrow(ev))) {
      if (!is.na(cfg$ev_gap[e])) st$set(ops$survive(st$get(), cfg$ev_gap[e]))
      type <- ev$type[e]
      if (type == "settle") {
        R <- 4 * h * bio$R0 * S_prev / (bio$S0 * (1 - h) + (5 * h - 1) * S_prev) *
          exp(par$rec_dev[t] - 0.5 * cfg$sigR^2)
        st$set(ops$settle(st$get(), R))
      } else if (type == "pulse") {
        fl <- cfg$pulse_fleets[[as.character(ev$frac[e])]]
        comp <- rep(ci > 0, length(fl))
        out <- ops$pulse(st$get(), fl, dat$catch[t, fl], comp)
        st$set(out$N)
        predI_t <- bio$q[fl] * out$VB                  # index record
        nll <- nll - sum(dnorm(log(dat$index[t, fl]), log(predI_t), cfg$sdI, log = TRUE))
        if (report) predI[t, fl] <- predI_t
        if (ci > 0) for (i in seq_along(fl)) {         # length composition record
          f <- fl[i]; cna <- out$cna[[i]]; fi <- cfg$fleet_fi[f]
          v <- lapply(seq_len(cfg$nsex), function(s) bio$ALKt[[s]][[fi]] %*% cna[, s])
          v <- if (cfg$fleet_sexed[f]) do.call(c, lapply(v, as.vector)) else as.vector(Reduce(`+`, v))
          p <- v / sum(v)
          nll <- nll - sum(dat$comp[[f]][ci, ] * log(p))
          if (report) predC[[paste(f, ci)]] <- p
        }
      } else if (type == "spawn") {
        S_prev <- ops$spawn(st$get())                  # spawning record (W)
      } else if (type == "move") {
        st$set(ops$move(st$get()))
      } else if (type == "age") {
        st$advance(ops$age(st$get()))
      }
    }
  }
  if (!report) return(nll)
  list(nll = nll, predI = predI, predC = predC, history = st$history())
}

# ---- data generation (deterministic, plain R numerics, form F / S0) ----------

make_data <- function(cfg, seed = 1L) {
  set.seed(seed)
  par <- make_par(cfg)
  nb <- ifelse(cfg$fleet_sexed, cfg$nsex * cfg$nL, cfg$nL)
  ncs <- length(cfg$comp_steps)
  dat <- list(catch = matrix(1e-9, cfg$nT, cfg$nF), index = matrix(1, cfg$nT, cfg$nF),
              comp = lapply(nb, function(n) matrix(1, ncs, n)))
  # pass 1: (near) unfished vulnerable biomass by fleet, sets the catch scale
  r1 <- run_engine(par, dat, cfg, "F", "S0", report = TRUE)
  vb0 <- r1$predI[1, ] / exp(par$log_q)
  nfa <- tabulate(cfg$fleet_area, cfg$narea)[cfg$fleet_area]
  ramp <- seq(0.2, 1, length.out = cfg$nT)
  dat$catch <- outer(ramp, cfg$h_tot * cfg$dt / nfa * vb0)
  # pass 2: predictions with catch, then noisy observations
  r2 <- run_engine(par, dat, cfg, "F", "S0", report = TRUE)
  dat$index <- r2$predI * exp(rnorm(length(r2$predI), 0, cfg$sdI))
  for (f in seq_len(cfg$nF)) for (ci in seq_len(ncs))
    dat$comp[[f]][ci, ] <- as.vector(rmultinom(1, 100, r2$predC[[paste(f, ci)]]))
  dat
}

# ---- objective ---------------------------------------------------------------

make_obj <- function(cfg, dat, form, variant = "S0", par = make_par(cfg)) {
  f <- function(p) run_engine(p, dat, cfg, form, variant)
  MakeADFun(f, par, silent = TRUE)
}
