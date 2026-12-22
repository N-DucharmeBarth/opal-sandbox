# Timing and catch prototype (milestone 1, prototype 2): event fractions,
# catch pulses, movement and atomic products.
#
# Starts from the partition-axis prototype (../partition-axis/engine.R), flat
# form F (N[age, p] over the rows of a partition table), state only (S0).
# Adds, all resolved in R before taping (fixed tape structure):
#
#   * per-step, per-fishery catch fractions (cfg$pf[t, f]) and an event
#     schedule built from them (settlement, records, catch, transitions;
#     ties ordered as in issue draft 03 point 7);
#   * biology versions, one per distinct fraction (exact), or fractions
#     snapped to a grid of 1/24 year (grid), or the products linearly
#     interpolated between the two grid versions around each fraction (interp);
#   * age-length-key (K) products with base `%*%` ("scalar") or opal's
#     .opal_matmul() ("atomic"), batched per version and sex;
#   * movement forms (part M);
#   * a catch engine (part P3, run_catch()): Pope pulses or continuous F
#     (Baranov) solved by a fixed number of coupled Newton steps, with
#     snapshot or catch-weighted fishery compositions.

suppressPackageStartupMessages(library(RTMB))
# "scalar" products tape every multiply-add; make that explicit.
invisible(RTMB::TapeConfig(list(matmul = "plain")))

# opal's R/utils.R (02a0ad2)
.opal_matmul <- function(a, b) {
  if (!isTRUE(getOption("opal.atomic_matmul", TRUE))) return(a %*% b)
  prev <- RTMB::TapeConfig(list(matmul = "NA"))$matmul
  RTMB::TapeConfig(list(matmul = "atomic"))
  on.exit(RTMB::TapeConfig(list(matmul = prev)), add = TRUE)
  a %*% b
}
kmul <- function(a, b, atomic) if (atomic) .opal_matmul(a, b) else a %*% b
# AD-safe helpers: reshape, and bind vectors as columns
mat <- function(x, nr, nc) { dim(x) <- c(nr, nc); x }
acbind <- function(xs) {
  ADoverload("[<-")
  m <- matrix(0, length(xs[[1]]), length(xs))
  for (i in seq_along(xs)) m[, i] <- xs[[i]]
  m
}

# ---- configuration -----------------------------------------------------------

# frac_mode: fixed1 | fixed4 | fixed12 | jitter (catch-weighted months drawn
#   per year and fishery around each fishery's season)
# frac_method: exact | grid | interp
# kprod: scalar | atomic        (age-length-key products)
# move: none | scalar | atomic | dense | dense_scalar | age_scalar | age_atomic
make_config <- function(name = c("shark", "tuna"), P = 2L, frac_mode = "fixed1",
                        frac_method = "exact", kprod = "scalar", move = NULL,
                        seed = 7L) {
  name <- match.arg(name)
  args <- list(name = name, P = P, frac_mode = frac_mode, frac_method = frac_method,
               kprod = kprod, move = move, seed = seed)
  b <- switch(name,
    shark = list(nA = 31L, nT = 50L, nF = 6L, dt = 1,
                 Linf = c(220, 250), k = c(0.12, 0.10), t0 = -1.5,
                 M = c(0.10, 0.09), lbins = seq(0, 300, by = 10),
                 R0 = 1000, h_tot = 0.03, comp_from = 11L, comp_every = 1L),
    tuna  = list(nA = 41L, nT = 280L, nF = 15L, dt = 0.25,
                 Linf = c(160, 150), k = c(0.40, 0.42), t0 = -0.3,
                 M = c(0.40, 0.45), lbins = seq(10, 190, by = 6),
                 R0 = 1e4, h_tot = 0.10, comp_from = 121L, comp_every = 4L))
  lay <- switch(as.character(P), "1" = c(1L, 1L), "2" = c(2L, 1L),
                "4" = c(2L, 2L), "8" = c(2L, 4L))
  b$args <- args; b$name <- name
  b$nsex <- lay[1]; b$narea <- lay[2]; b$P <- as.integer(P)
  b$move <- if (is.null(move)) (if (b$narea > 1) "scalar" else "none") else move
  if (b$narea == 1L) b$move <- "none"
  b$kprod <- kprod; b$atomic <- kprod == "atomic"
  b$frac_mode <- frac_mode; b$frac_method <- frac_method
  b$ptab <- expand.grid(sex = seq_len(b$nsex), area = seq_len(b$narea))
  b$nL <- length(b$lbins) - 1L
  b$fleet_area <- ((seq_len(b$nF) - 1L) %% b$narea) + 1L
  b$fleet_cells <- lapply(b$fleet_area, function(r) which(b$ptab$area == r))
  b$fleet_agg <- lapply(b$fleet_cells, function(j) {
    m <- matrix(0, length(j), b$nsex); m[cbind(seq_along(j), b$ptab$sex[j])] <- 1; m
  })
  b$sex_cols <- lapply(seq_len(b$nsex), function(s) which(b$ptab$sex == s))
  b$fleet_sexed <- seq_len(b$nF) == 1L & b$nsex == 2L
  b$comp_steps <- seq(b$comp_from, b$nT, by = b$comp_every)
  b$comp_idx <- match(seq_len(b$nT), b$comp_steps, nomatch = 0L)
  b$shift <- c(1L, seq_len(b$nA - 1L))
  b$niter <- 3L
  b$steepness <- 0.8; b$sigR <- 0.6; b$sdI <- 0.2; b$cv_len <- 0.1
  b$sexfrac <- if (b$nsex == 1L) 1 else c(0.5, 0.5)
  b$female <- if (b$nsex == 1L) 0.5 else c(0, 1)
  b$G <- as.integer(round(24 * b$dt))          # grid points per step (1/24 year)

  # Catch fractions pf[t, f] (exact, as derived from catch-weighted months)
  nT <- b$nT; nF <- b$nF
  fixed <- function(k) {
    fr <- (2 * seq_len(k) - 1) / (2 * k)
    id <- outer(seq_len(nT) - 1L, seq_len(nF) - 1L, "+") %% k + 1L
    matrix(fr[id], nT, nF)
  }
  pf <- switch(frac_mode,
    fixed1 = matrix(0.5, nT, nF),
    fixed4 = fixed(4L),
    fixed12 = fixed(12L),
    jitter = {
      set.seed(seed)
      yr <- ceiling(seq_len(nT) * b$dt - 1e-9)
      ny <- max(yr)
      base <- (seq_len(nF) - 0.5) / nF
      d <- matrix(rnorm(ny * nF, 0, 0.08), ny, nF)
      x <- sweep(d, 2, base, "+")
      x <- pmin(pmax(x, 0.02), 0.98)
      x[yr, , drop = FALSE]
    })
  b$pf_exact <- pf
  G <- b$G
  # Version fractions per (t, f): lo, hi and interpolation weight
  if (frac_method == "exact") {
    ev_f <- pf; lo <- pf; hi <- pf; w <- pf * 0
  } else if (frac_method == "grid") {
    ev_f <- pmin(round(pf * G), G - 1) / G
    lo <- ev_f; hi <- ev_f; w <- pf * 0
  } else if (frac_method == "interp") {
    ev_f <- pf
    k <- floor(pf * G)
    w <- pf * G - k
    w[w < 1e-12] <- 0
    lo <- k / G; hi <- ifelse(w == 0, lo, (k + 1) / G)
  } else stop("frac_method")
  b$pf <- ev_f
  b$vers <- sort(unique(c(lo, hi)))
  vlo <- matrix(match(lo, b$vers), nT, nF); vhi <- matrix(match(hi, b$vers), nT, nF)
  # fleets that need selectivity at each version
  b$fv <- lapply(seq_along(b$vers), function(v)
    sort(unique(c(col(vlo)[vlo == v], col(vhi)[vhi == v]))))
  # Event schedule per step: settle 0, pulses (grouped by identical fraction;
  # a group shares versions), spawn 0.5, move 0.9 (> 1 area), age 1.
  # Ties: settlement, records, catch, transitions.
  pri <- c(settle = 0, spawn = 1, pulse = 2, move = 3, age = 4)
  b$sched <- lapply(seq_len(nT), function(t) {
    fr <- ev_f[t, ]
    uf <- sort(unique(fr))
    groups <- lapply(uf, function(x) {
      fl <- which(fr == x)
      list(fl = fl, vlo = vlo[t, fl[1]], vhi = vhi[t, fl[1]], w = w[t, fl[1]])
    })
    ev <- data.frame(frac = c(0, uf, 0.5, if (b$narea > 1) 0.9, 1),
                     type = c("settle", rep("pulse", length(uf)), "spawn",
                              if (b$narea > 1) "move", "age"),
                     g = c(NA, seq_along(uf), NA, if (b$narea > 1) NA, NA))
    ev <- ev[order(ev$frac, pri[ev$type]), ]
    ev$gap <- c(ev$frac[1], diff(ev$frac))
    list(ev = ev, groups = groups)
  })
  b$n_versions <- length(b$vers)
  b
}

make_par <- function(cfg) {
  nF <- cfg$nF
  list(log_R0 = log(cfg$R0),
       rec_dev = rep(0, cfg$nT),
       log_M = log(cfg$M),
       log_Linf = log(cfg$Linf), log_k = log(cfg$k),
       sel_a50 = seq(0.45, 0.7, length.out = nF) * cfg$Linf[1],
       sel_log_slope = rep(log(0.15), nF),
       sel_female_offset = 5,
       log_q = rep(log(1e-3), nF),
       move_logit_stay = c(1.5, 2.0),
       move_age_slope = c(0, 0),      # age-varying movement only
       area_eta = c(0.3, -0.2, 0.1))
}

# ---- biology: one version per distinct fraction -----------------------------

biology <- function(par, cfg, vers = cfg$vers, fv = cfg$fv) {
  ADoverload("[<-")
  nA <- cfg$nA; nL <- cfg$nL; nsex <- cfg$nsex; lb <- cfg$lbins; nF <- cfg$nF
  age0 <- (seq_len(nA) - 1) * cfg$dt
  M <- exp(par$log_M[seq_len(nsex)]) * cfg$dt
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
  wt <- function(L) 1e-8 * L^3
  # length selectivity per sex, nL x nF
  SL <- list()
  for (s in seq_len(nsex)) {
    m <- matrix(0, nL, nF)
    for (f in seq_len(nF)) {
      a50 <- par$sel_a50[f] + (s == 2) * par$sel_female_offset
      m[, f] <- 1 / (1 + exp(-exp(par$sel_log_slope[f]) * (mids - a50)))
    }
    SL[[s]] <- m
  }
  # versions: ALK, ALK', weight; selectivity at age by one K product per
  # (version, sex) over the fleets that use the version
  ALKt <- sel <- selw <- list()
  for (v in seq_along(vers)) {
    ALKt[[v]] <- list()
    sel[[v]] <- selw[[v]] <- vector("list", nF)
    fl <- fv[[v]]
    SA <- SW <- list()
    for (s in seq_len(nsex)) {
      L <- mlen(s, vers[v])
      A <- alk(L)
      ALKt[[v]][[s]] <- t(A)
      if (length(fl)) {
        SA[[s]] <- kmul(A, SL[[s]][, fl, drop = FALSE], cfg$atomic)   # nA x |fl|
        SW[[s]] <- SA[[s]] * wt(L)
      }
    }
    for (i in seq_along(fl)) {
      sf <- swf <- matrix(0, nA, nsex)
      for (s in seq_len(nsex)) { sf[, s] <- SA[[s]][, i]; swf[, s] <- SW[[s]][, i] }
      sel[[v]][[fl[i]]] <- sf; selw[[v]][[fl[i]]] <- swf
    }
  }
  # spawning weights at 0.5 (from mean length; no ALK needed)
  Wm <- matrix(0, nA, nsex)
  for (s in seq_len(nsex)) {
    L <- mlen(s, 0.5)
    mat <- 1 / (1 + exp(-0.1 * (L - 0.6 * cfg$Linf[2])))
    Wm[, s] <- cfg$female[s] * mat * wt(L)
  }
  # settlement shares and movement
  ea <- exp(c(0, par$area_eta)[seq_len(cfg$narea)])
  ashare <- ea / sum(ea)
  share <- matrix(0, nsex, cfg$narea)
  for (r in seq_len(cfg$narea)) share[, r] <- cfg$sexfrac * ashare[r]
  Mov <- MovA <- list()
  na <- cfg$narea
  if (na > 1) for (s in seq_len(nsex)) {
    stay <- 1 / (1 + exp(-par$move_logit_stay[s]))
    mv <- matrix(0, na, na)
    for (r in seq_len(na)) {
      mv[r, ] <- (1 - stay) / (na - 1) * rep(1, na)
      mv[r, r] <- stay
    }
    Mov[[s]] <- mv                                       # row: from, col: to
    if (startsWith(cfg$move, "age")) {
      # one area x area matrix per age: MovA[[s]][[from]][[to]] is a vector over age
      xa <- (seq_len(nA) - 1) / (nA - 1) - 0.5
      stay_a <- 1 / (1 + exp(-(par$move_logit_stay[s] + par$move_age_slope[s] * xa)))
      off_a <- (1 - stay_a) / (na - 1)
      MovA[[s]] <- lapply(seq_len(na), function(k) lapply(seq_len(na), function(r)
        if (k == r) stay_a else off_a))
    }
  }
  R0 <- exp(par$log_R0)
  lx <- matrix(0, nA, nsex)
  for (s in seq_len(nsex)) {
    v <- exp(-M[s] * (seq_len(nA) - 1))
    v[nA] <- v[nA] / (1 - exp(-M[s]))
    v[1] <- 0
    lx[, s] <- v
  }
  phi0 <- 0
  for (s in seq_len(nsex)) {
    ls <- exp(-M[s] * (seq_len(nA) - 1 + 0.5))
    ls[nA] <- ls[nA] / (1 - exp(-M[s]))
    phi0 <- phi0 + cfg$sexfrac[s] * sum(ls * Wm[, s])
  }
  list(M = M, ALKt = ALKt, sel = sel, selw = selw, W = Wm, share = share,
       Mov = Mov, MovA = MovA, R0 = R0, S0 = R0 * phi0, lx = lx, q = exp(par$log_q))
}

# ---- state operators (form F) ------------------------------------------------

ops_F <- function(bio, cfg) {
  nA <- cfg$nA; P <- cfg$P; sx <- cfg$ptab$sex; cells <- cfg$fleet_cells
  W <- bio$W[, sx, drop = FALSE]
  share <- bio$share[sx + cfg$nsex * (cfg$ptab$area - 1L)]
  na <- cfg$narea
  # fleet f's selectivity at version v on its cells, interpolated if w > 0
  csel <- function(L, f, vlo, vhi, w) {
    X <- L[[vlo]][[f]]
    if (w > 0) X <- (1 - w) * X + w * L[[vhi]][[f]]
    X[, sx[cells[[f]]], drop = FALSE]
  }
  move <- switch(cfg$move,
    none = function(N) N,
    scalar = function(N) {
      ADoverload("[<-")
      for (s in seq_len(cfg$nsex)) {
        j <- cfg$sex_cols[[s]]
        N[, j] <- N[, j, drop = FALSE] %*% bio$Mov[[s]]
      }
      N
    },
    atomic = function(N) {
      ADoverload("[<-")
      for (s in seq_len(cfg$nsex)) {
        j <- cfg$sex_cols[[s]]
        N[, j] <- .opal_matmul(N[, j, drop = FALSE], bio$Mov[[s]])
      }
      N
    },
    dense = , dense_scalar = {
      Mbig <- local({
        ADoverload("[<-")
        m <- matrix(0, P, P)
        for (s in seq_len(cfg$nsex)) { j <- cfg$sex_cols[[s]]; m[j, j] <- bio$Mov[[s]] }
        m
      })
      if (cfg$move == "dense") function(N) .opal_matmul(N, Mbig) else function(N) N %*% Mbig
    },
    age_scalar = function(N) {
      ADoverload("[<-")
      N2 <- N
      for (s in seq_len(cfg$nsex)) {
        j <- cfg$sex_cols[[s]]; A <- bio$MovA[[s]]
        for (r in seq_len(na)) {
          acc <- N[, j[1]] * A[[1]][[r]]
          for (k in 2:na) acc <- acc + N[, j[k]] * A[[k]][[r]]
          N2[, j[r]] <- acc
        }
      }
      N2
    },
    age_atomic = function(N) {
      ADoverload("[<-")
      N2 <- N
      for (s in seq_len(cfg$nsex)) {
        j <- cfg$sex_cols[[s]]; A <- bio$MovA[[s]]
        for (a in seq_len(nA)) {
          m <- matrix(0, na, na)
          for (k in seq_len(na)) for (r in seq_len(na)) m[k, r] <- A[[k]][[r]][a]
          N2[a, j] <- .opal_matmul(N[a, j, drop = FALSE], m)
        }
      }
      N2
    })
  list(
    share = share,
    init = function() {
      ADoverload("[<-")
      N <- matrix(0, nA, P)
      for (p in seq_len(P)) N[, p] <- bio$R0 * share[p] * bio$lx[, sx[p]]
      N
    },
    settle = function(N, R) {
      ADoverload("[<-")
      N[1, ] <- N[1, ] + R * share
      N
    },
    survive = function(N, gap) N * rep(exp(-bio$M * gap)[sx], each = nA),
    spawn = function(N) sum(N * W),
    # Pope pulse of the fleets fl (simultaneous), smooth harvest-rate cap,
    # fixed iterations. Returns N after, VB before, catch at age by sex.
    pulse = function(N, fl, Ct, comp, vlo, vhi, w, want_pc = FALSE) {
      ADoverload("[<-")
      sel <- lapply(fl, function(f) csel(bio$sel, f, vlo, vhi, w))
      selw <- lapply(fl, function(f) csel(bio$selw, f, vlo, vhi, w))
      Nc <- lapply(fl, function(f) N[, cells[[f]], drop = FALSE])
      VB <- do.call(c, lapply(seq_along(fl), function(i) sum(Nc[[i]] * selw[[i]])))
      u <- Ct / VB
      for (it in seq_len(cfg$niter + 1L)) {
        H <- matrix(0, nA, P)
        for (i in seq_along(fl)) {
          j <- cells[[fl[i]]]
          H[, j] <- H[, j] + u[i] * sel[[i]]
        }
        r <- 1 / (1 + H / 0.95)
        if (it > cfg$niter) break
        pc <- do.call(c, lapply(seq_along(fl), function(i)
          u[i] * sum(Nc[[i]] * selw[[i]] * r[, cells[[fl[i]]], drop = FALSE])))
        u <- u * Ct / pc
      }
      cna <- lapply(seq_along(fl), function(i) {
        f <- fl[i]
        if (!comp[i]) return(NULL)
        (u[i] * Nc[[i]] * sel[[i]] * r[, cells[[f]], drop = FALSE]) %*% cfg$fleet_agg[[f]]
      })
      pc <- if (want_pc) do.call(c, lapply(seq_along(fl), function(i)
        u[i] * sum(Nc[[i]] * selw[[i]] * r[, cells[[fl[i]]], drop = FALSE])))
      list(N = N * (1 - H * r), VB = VB, cna = cna, pc = pc)
    },
    move = move,
    age = function(N) {
      ADoverload("[<-")
      N2 <- N[cfg$shift, , drop = FALSE]
      N2[nA, ] <- N2[nA, ] + N[nA, ]
      N2[1, ] <- 0
      N2
    })
}

# Length compositions of several fleets observed together (same versions):
# one K product per sex for the group; returns a list of predicted vectors.
comp_products <- function(bio, cfg, cnas, fls, vlo, vhi, w) {
  nsex <- cfg$nsex
  V <- lapply(seq_len(nsex), function(s) {
    CN <- acbind(lapply(cnas, function(x) x[, s]))
    out <- kmul(bio$ALKt[[vlo]][[s]], CN, cfg$atomic)
    if (w > 0) out <- (1 - w) * out + w * kmul(bio$ALKt[[vhi]][[s]], CN, cfg$atomic)
    out
  })
  lapply(seq_along(fls), function(i) {
    v <- lapply(V, function(x) x[, i])
    if (cfg$fleet_sexed[fls[i]]) do.call(c, v) else Reduce(`+`, v)
  })
}

comp_nll <- function(obs, v) {
  p <- v / sum(v)
  list(nll = -sum(obs * log(p)), p = p)
}

recruits <- function(bio, cfg, S_prev, dev) {
  h <- cfg$steepness
  4 * h * bio$R0 * S_prev / (bio$S0 * (1 - h) + (5 * h - 1) * S_prev) *
    exp(dev - 0.5 * cfg$sigR^2)
}

# ---- the event walk (parts M, K, P2) ----------------------------------------

# adrep (part U): 0 none; 1 opal's set (SSB, unfished SSB, static and dynamic
# depletion by step); 2 adds recruitment by partition; 3 adds numbers by
# partition summed over age; 4 adds N[step, age, p]. Dynamic depletion uses
# a parallel no-catch state with the same recruitment deviations.
# report = TRUE also returns the history N[step, age, p] (start of step,
# after settlement) built in plain R.
run_engine <- function(par, dat, cfg, report = FALSE, adrep = 0L) {
  "[<-" <- ADoverload("[<-")
  bio <- biology(par, cfg)
  ops <- ops_F(bio, cfg)
  N <- ops$init()
  S_prev <- bio$S0
  nll <- -sum(dnorm(par$rec_dev, 0, cfg$sigR, log = TRUE))
  nT <- cfg$nT; P <- cfg$P
  if (report) { predI <- matrix(0, cfg$nT, cfg$nF); predC <- list() }
  if (report || adrep >= 1) { ssb <- numeric(nT); ssb_d <- numeric(nT); Nd <- N; Sd_prev <- S_prev }
  if (adrep >= 2) rec_p <- matrix(0, nT, P)
  if (adrep >= 3) nsum <- matrix(0, nT, P)
  if (report || adrep >= 4) hist <- array(0, c(nT, cfg$nA, P))
  for (t in seq_len(cfg$nT)) {
    sc <- cfg$sched[[t]]; ev <- sc$ev
    ci <- cfg$comp_idx[t]
    for (e in seq_len(nrow(ev))) {
      if (ev$gap[e] > 0) N <- ops$survive(N, ev$gap[e])
      type <- ev$type[e]
      if (type == "settle") {
        R <- recruits(bio, cfg, S_prev, par$rec_dev[t])
        N <- ops$settle(N, R)
        if (adrep >= 2) rec_p[t, ] <- R * ops$share
        if (adrep >= 3) for (p in seq_len(P)) nsum[t, p] <- sum(N[, p])
        if (report || adrep >= 4) hist[t, , ] <- N
      } else if (type == "pulse") {
        g <- sc$groups[[ev$g[e]]]; fl <- g$fl
        comp <- rep(ci > 0, length(fl))
        out <- ops$pulse(N, fl, dat$catch[t, fl], comp, g$vlo, g$vhi, g$w)
        N <- out$N
        predI_t <- bio$q[fl] * out$VB
        nll <- nll - sum(dnorm(log(dat$index[t, fl]), log(predI_t), cfg$sdI, log = TRUE))
        if (report) predI[t, fl] <- predI_t
        if (ci > 0) {
          vs <- comp_products(bio, cfg, out$cna, fl, g$vlo, g$vhi, g$w)
          for (i in seq_along(fl)) {
            cl <- comp_nll(dat$comp[[fl[i]]][ci, ], vs[[i]])
            nll <- nll + cl$nll
            if (report) predC[[paste(fl[i], ci)]] <- cl$p
          }
        }
      } else if (type == "spawn") {
        S_prev <- ops$spawn(N)
        if (report || adrep >= 1) ssb[t] <- S_prev
      } else if (type == "move") {
        N <- ops$move(N)
      } else if (type == "age") {
        N <- ops$age(N)
      }
    }
    if (report || adrep >= 1) {          # no-catch state for dynamic depletion
      for (e in seq_len(nrow(ev))) {
        if (ev$gap[e] > 0) Nd <- ops$survive(Nd, ev$gap[e])
        type <- ev$type[e]
        if (type == "settle") Nd <- ops$settle(Nd, recruits(bio, cfg, Sd_prev, par$rec_dev[t]))
        else if (type == "spawn") { Sd_prev <- ops$spawn(Nd); ssb_d[t] <- Sd_prev }
        else if (type == "move") Nd <- ops$move(Nd)
        else if (type == "age") Nd <- ops$age(Nd)
      }
    }
  }
  if (adrep >= 1) {
    ADREPORT(ssb); ADREPORT(bio$S0)
    ADREPORT(ssb / bio$S0); ADREPORT(ssb / ssb_d)
  }
  if (adrep >= 2) ADREPORT(rec_p)
  if (adrep >= 3) ADREPORT(nsum)
  if (adrep >= 4) ADREPORT(hist)
  if (!report) return(nll)
  list(nll = nll, predI = predI, predC = predC, ssb = ssb, ssb_d = ssb_d, hist = hist)
}

# ---- the catch engine (part P3) ----------------------------------------------
# Schedule per step: settlement and spawning at 0 (records before catch),
# catch over the step, index and snapshot compositions at 0.5, ageing at 1.
# One biology version (0.5) for all catch, so the methods differ only in how
# catch is taken:
#   pope:     npulse pulses per fishery at (k - 0.5)/npulse, catch split
#             equally, all fisheries simultaneous at each pulse;
#   baranov:  constant F over the step, Z = M + sum_f F_f s_f, solved to the
#             catch with newton_k coupled Newton steps in log F from Pope's
#             mid-step approximation (as SS3's hybrid method).
# comp_type: snapshot (s_f N at 0.5) | catchwt (catch at age removed over
# the step); lengths at 0.5 in both.

make_catch_config <- function(name, P = 2L, catch = "pope", npulse = 1L,
                              newton_k = 3L, comp_type = "catchwt", kprod = "scalar") {
  b <- make_config(name, P, "fixed1", "exact", kprod)
  b$args <- list(name = name, P = P, catch = catch, npulse = npulse,
                 newton_k = newton_k, comp_type = comp_type, kprod = kprod)
  b$catch <- catch; b$npulse <- as.integer(npulse); b$newton_k <- as.integer(newton_k)
  b$comp_type <- comp_type
  b$pulse_fr <- (seq_len(b$npulse) - 0.5) / b$npulse
  b$vers <- 0.5; b$fv <- list(seq_len(b$nF))
  if (b$narea != 1) stop("part P3 uses one area")
  b
}

# Baranov catch for a step: returns F, catch by fleet, Z. The Jacobian and Z
# products use kprod (scalar or atomic), as do the composition products.
baranov_solve <- function(N0, bio, cfg, Ct, k) {
  nA <- cfg$nA; P <- cfg$P; sx <- cfg$ptab$sex; nF <- cfg$nF
  Mv <- rep(bio$M[sx], each = nA)
  S <- lapply(seq_len(nF), function(f) as.vector(bio$sel[[1]][[f]][, sx, drop = FALSE]))
  SW <- lapply(seq_len(nF), function(f) as.vector(bio$selw[[1]][[f]][, sx, drop = FALSE]))
  n0 <- as.vector(N0)
  Smat <- acbind(S)                             # (nA P) x nF
  # start: Pope's approximation at mid-step
  vb <- do.call(c, lapply(seq_len(nF), function(f) sum(SW[[f]] * n0 * exp(-0.5 * Mv))))
  x <- log(Ct / vb)
  lC <- log(Ct)
  for (it in seq_len(k)) {
    Fv <- exp(x)
    Z <- Mv + as.vector(kmul(Smat, mat(Fv, nF, 1L), cfg$atomic))
    eZ <- exp(-Z)
    Gz <- (1 - eZ) / Z
    Gp <- (eZ * (1 + Z) - 1) / Z^2
    B <- do.call(c, lapply(seq_len(nF), function(f) sum(SW[[f]] * n0 * Gz)))
    Q <- acbind(lapply(seq_len(nF), function(f) SW[[f]] * n0 * Gp))  # (nA P) x nF
    K <- kmul(t(Q), Smat, cfg$atomic)                                # nF x nF
    J <- diag(nF) + K * mat(rep(1 / B, nF) * rep(Fv, each = nF), nF, nF)
    r <- x + log(B) - lC
    x <- x - as.vector(solve(J, r))
  }
  Fv <- exp(x)
  Z <- Mv + as.vector(kmul(Smat, mat(Fv, nF, 1L), cfg$atomic))
  Gz <- (1 - exp(-Z)) / Z
  pc <- do.call(c, lapply(seq_len(nF), function(f) Fv[f] * sum(SW[[f]] * n0 * Gz)))
  list(F = Fv, Z = Z, Gz = Gz, pc = pc, S = S, SW = SW)
}

run_catch <- function(par, dat, cfg, report = FALSE) {
  ADoverload("[<-")
  bio <- biology(par, cfg)
  ops <- ops_F(bio, cfg)
  nA <- cfg$nA; P <- cfg$P; nF <- cfg$nF; sx <- cfg$ptab$sex
  fl <- seq_len(nF)
  N <- ops$init()
  S_prev <- bio$S0
  nll <- -sum(dnorm(par$rec_dev, 0, cfg$sigR, log = TRUE))
  if (report) { predI <- matrix(0, cfg$nT, nF); predC <- list(); ssb <- numeric(cfg$nT)
                cerr <- matrix(0, cfg$nT, nF); fmax <- numeric(cfg$nT) }
  agg <- function(x, f) mat(x, nA, P) %*% cfg$fleet_agg[[f]]
  for (t in seq_len(cfg$nT)) {
    ci <- cfg$comp_idx[t]
    N <- ops$settle(N, recruits(bio, cfg, S_prev, par$rec_dev[t]))
    S_prev <- ops$spawn(N)
    if (report) ssb[t] <- S_prev
    Ct <- dat$catch[t, ]
    cna <- vector("list", nF)
    if (cfg$catch == "baranov") {
      bs <- baranov_solve(N, bio, cfg, Ct, cfg$newton_k)
      n0 <- as.vector(N)
      Nmid <- n0 * exp(-0.5 * bs$Z)
      VB <- do.call(c, lapply(fl, function(f) sum(bs$SW[[f]] * Nmid)))
      if (ci > 0) for (f in fl) cna[[f]] <- if (cfg$comp_type == "catchwt")
        agg(bs$F[f] * bs$S[[f]] * n0 * bs$Gz, f) else agg(bs$S[[f]] * Nmid, f)
      N <- N * exp(-bs$Z)
      if (report) { cerr[t, ] <- bs$pc / Ct - 1; fmax[t] <- max(bs$Z - rep(bio$M[sx], each = nA)) }
    } else {
      # pulses and the record at 0.5 (records before catch at a tie)
      evf <- sort(unique(c(cfg$pulse_fr, 0.5)))
      prev <- 0; pcs <- 0
      for (x in evf) {
        if (x > prev) N <- ops$survive(N, x - prev)
        prev <- x
        if (x == 0.5) {
          VB <- do.call(c, lapply(fl, function(f) sum(N * bio$selw[[1]][[f]][, sx, drop = FALSE])))
          if (ci > 0 && cfg$comp_type == "snapshot") for (f in fl)
            cna[[f]] <- (N * bio$sel[[1]][[f]][, sx, drop = FALSE]) %*% cfg$fleet_agg[[f]]
        }
        if (x %in% cfg$pulse_fr) {
          out <- ops$pulse(N, fl, Ct / cfg$npulse,
                           rep(ci > 0 && cfg$comp_type == "catchwt", nF), 1L, 1L, 0,
                           want_pc = report)
          N <- out$N
          if (report) pcs <- pcs + out$pc
          if (ci > 0 && cfg$comp_type == "catchwt") for (f in fl)
            cna[[f]] <- if (is.null(cna[[f]])) out$cna[[f]] else cna[[f]] + out$cna[[f]]
        }
      }
      if (1 > prev) N <- ops$survive(N, 1 - prev)
      if (report) cerr[t, ] <- pcs / Ct - 1
    }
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

# ---- data (plain R, from the reference form) ---------------------------------

simulate_data <- function(cfg, runner, seed = 1L) {
  set.seed(seed)
  par <- make_par(cfg)
  nb <- ifelse(cfg$fleet_sexed, cfg$nsex * cfg$nL, cfg$nL)
  ncs <- length(cfg$comp_steps)
  dat <- list(catch = matrix(1e-6, cfg$nT, cfg$nF), index = matrix(1, cfg$nT, cfg$nF),
              comp = lapply(nb, function(n) matrix(1, ncs, n)))
  r1 <- runner(par, dat, cfg, report = TRUE)
  vb0 <- r1$predI[1, ] / exp(par$log_q)
  nfa <- tabulate(cfg$fleet_area, cfg$narea)[cfg$fleet_area]
  ramp <- seq(0.2, 1, length.out = cfg$nT)
  dat$catch <- outer(ramp, cfg$h_tot * cfg$dt / nfa * vb0)
  r2 <- runner(par, dat, cfg, report = TRUE)
  dat$index <- r2$predI * exp(rnorm(length(r2$predI), 0, cfg$sdI))
  for (f in seq_len(cfg$nF)) for (ci in seq_len(ncs))
    dat$comp[[f]][ci, ] <- as.vector(rmultinom(1, 100, r2$predC[[paste(f, ci)]]))
  dat
}

# Data for parts M, K, P2: exact fractions, scalar products, age-invariant
# movement (so grid/interp/atomic/movement variants share data).
make_data <- function(cfg) {
  a <- cfg$args
  ref <- make_config(a$name, a$P, a$frac_mode, "exact", "scalar", NULL, a$seed)
  simulate_data(ref, run_engine)
}
# Data for part P3: converged Baranov (25 Newton steps), catch-weighted comps.
make_catch_data <- function(cfg) {
  ref <- make_catch_config(cfg$args$name, cfg$args$P, "baranov", 1L, 25L, "catchwt", "atomic")
  simulate_data(ref, run_catch)
}

make_obj <- function(cfg, dat, par = make_par(cfg), runner = run_engine, adrep = 0L) {
  f <- if (adrep > 0) function(p) runner(p, dat, cfg, adrep = adrep) else function(p) runner(p, dat, cfg)
  MakeADFun(f, par, silent = TRUE)
}
