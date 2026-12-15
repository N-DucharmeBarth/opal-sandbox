# P1 event-walk prototype (opal stage 1b planning, decision B1).
#
# p1_events(data): the event list, built in plain R from opal 0.2.0's legacy
#   data list. One data.frame of events per step (kind, fraction, operator,
#   ref), plus side tables the events point to (pulses, index records,
#   composition accumulators and the observations they serve).
# p1_model(parameters, data): an RTMB objective that keeps the state as
#   N[age, p] (p = 1, no time dimension) and walks the events, dispatching
#   by operator type (inflow, survival, record, transition).
#   data$p1_events holds the event list; data$p1_comp_mode is "batched" (all
#   compositions after the walk, through opal's own get_length_like() /
#   get_weight_like()) or "event" (each composition's likelihood computed at
#   its record-close event).
#
# Biology, selectivity, initial numbers, priors, recruitment, posfun and the
# likelihood kernels are opal's own functions; only the loop structure and
# what is stored differ from opal_model().

suppressPackageStartupMessages({
  library(RTMB)
  library(opal)
})
.op <- function(name) get(name, envir = asNamespace("opal"))

# ---------------------------------------------------------------------------
# Event list (plain R; no AD)
# ---------------------------------------------------------------------------
p1_events <- function(data) {
  n_year <- data$n_year; n_season <- data$n_season; n_fishery <- data$n_fishery
  fy <- data$first_yr_catch - data$first_yr + 1
  catch <- data$catch_obs_ysf
  total_catch_f <- vapply(seq_len(n_fishery), function(f) sum(catch[, , f]), 0)

  # Composition observations in opal's fishery-grouped order (lf, then wf).
  obs <- NULL
  add_obs <- function(type, n_f, fishery_f, year_fi) {
    if (is.null(n_f) || length(n_f) == 0L) return(NULL)
    do.call(rbind, lapply(seq_along(n_f), function(j) {
      if (n_f[j] == 0) return(NULL)
      data.frame(type = type, j = j, i = seq_len(n_f[j]), fishery = fishery_f[j],
                 year = year_fi[[j]])
    }))
  }
  if (isTRUE(data$lf_switch > 0) && isTRUE(data$n_lf > 0)) {
    year_fi <- if (!is.null(data$lf_year_fi)) data$lf_year_fi else split(data$lf_year, data$lf_fishery)
    o <- add_obs("lf", data$lf_n_f, data$lf_fishery_f, year_fi)
    o$idx <- seq_len(nrow(o)); obs <- rbind(obs, o)
  }
  if (isTRUE(data$wf_switch > 0) && isTRUE(data$n_wf > 0)) {
    year_fi <- if (!is.null(data$wf_year_fi)) data$wf_year_fi else split(data$wf_year, data$wf_fishery)
    o <- add_obs("wf", data$wf_n_f, data$wf_fishery_f, year_fi)
    o$idx <- seq_len(nrow(o)); obs <- rbind(obs, o)
  }
  # Accumulators: one per distinct (fishery, year) that a composition needs.
  # 0.2.0 semantics: catch-weighted over the year's pulses (close at the end
  # of the year's last step) for fleets with catch; snapshot N * sel at the
  # start of the year for fleets with no catch at all.
  acc <- if (is.null(obs)) data.frame(fishery = integer(), year = integer()) else
    unique(obs[, c("fishery", "year")])
  acc$slot <- seq_len(nrow(acc))
  acc$form <- ifelse(total_catch_f[acc$fishery] > 0, "catch_weighted", "snapshot")
  if (!is.null(obs)) obs$slot <- acc$slot[match(paste(obs$fishery, obs$year),
                                                 paste(acc$fishery, acc$year))]

  cpue <- data$cpue_data
  has_cpue <- isTRUE(data$cpue_switch > 0)

  pulses <- list()
  steps <- vector("list", n_year * n_season)
  t <- 0L
  for (y in seq_len(n_year)) for (s in seq_len(n_season)) {
    t <- t + 1L
    ev <- list()
    add <- function(kind, fraction, op, ref = NA_integer_)
      ev[[length(ev) + 1L]] <<- data.frame(kind = kind, fraction = fraction, op = op, ref = ref)
    # f = 0: records (index observations, snapshot compositions), then catch.
    if (has_cpue) for (i in which(cpue$ts == t)) add("index", 0, "record", i)
    if (s == 1L) for (k in acc$slot[acc$form == "snapshot" & acc$year == y])
      add("comp_snapshot", 0, "record", k)
    if (y >= fy) {
      fl <- which(catch[y, s, ] > 0)
      # Accumulator slot per fleet (0 = no composition for this fleet-year).
      sl <- acc$slot[match(paste(fl, y), paste(acc$fishery, acc$year))]
      sl[is.na(sl)] <- 0L
      pulses[[length(pulses) + 1L]] <- list(
        fleets = fl, catch = catch[y, s, fl], weight = data$catch_units_f[fl] == 1,
        slot = sl)
      add("pulse", 0, "survival", length(pulses))
    }
    add("mortality", 0, "survival")           # M over the gap [0, 1)
    if (s == n_season) {
      for (k in acc$slot[acc$form == "catch_weighted" & acc$year == y])
        add("comp_close", 1, "record", k)
      add("ageing", 1, "transition")
      add("spawning", 1, "record")
      add("settlement", 1, "inflow", y)       # rdev index
    }
    steps[[t]] <- do.call(rbind, ev)
  }
  list(steps = steps, pulses = pulses, acc = acc, obs = obs, n_slot = nrow(acc))
}

# ---------------------------------------------------------------------------
# Biology prelude: opal_model()'s growth / PLA / biology / selectivity code,
# kept time-invariant (no [fishery, year, age] replication).
# ---------------------------------------------------------------------------
p1_biology <- function(data, parameters) {
  "[<-" <- ADoverload("[<-"); "c" <- ADoverload("c")
  getAll(data, parameters, warn = FALSE)
  if (!exists("sex_ratio", inherits = FALSE)) sex_ratio <- rep(1.0, n_age)
  growth_model <- if (exists("growth_model", inherits = FALSE)) growth_model else "vonB"
  if (identical(growth_model, "cessation")) {
    mu_a <- get_growth(n_age, A1, A2, growth_model = "cessation",
      L0 = exp(log_L0), log_rmax = log_rmax, log_k_gc = log_k_gc, t50 = t50_gc,
      age_offset = if (exists("growth_age_offset", inherits = FALSE)) growth_age_offset else 0)
    L_ref1 <- mu_a[A1]; L_ref2 <- mu_a[A2]
  } else {
    L1 <- exp(log_L1); L2 <- exp(log_L2)
    mu_a <- get_growth(n_age, A1, A2, L1, L2, log_k,
      log_k_mult = if (exists("log_k_mult", inherits = FALSE)) log_k_mult else NULL,
      k_mult_ages = if (exists("k_mult_ages", inherits = FALSE)) k_mult_ages else NULL,
      plus_group_adjust = if (exists("growth_plus_group_adjust", inherits = FALSE)) growth_plus_group_adjust else FALSE,
      growth_model = growth_model,
      b = if (identical(growth_model, "richards")) richards_b else NULL)
    L_ref1 <- L1; L_ref2 <- L2
  }
  growth_sd_model <- if (exists("growth_sd_model", inherits = FALSE)) growth_sd_model else "cv"
  sd_a <- if (identical(growth_sd_model, "sd")) {
    get_sd_at_age(mu_a, L_ref1, L_ref2, sd_model = "sd",
                  log_SD1 = log_SD1, log_SD2 = log_SD2, A1 = A1, A2 = A2)
  } else get_sd_at_age(mu_a, L_ref1, L_ref2, log_CV1, log_CV2)
  pla <- get_pla(len_lower, len_upper, mu_a, sd_a)
  rbv <- .op("resolve_bio_vector")
  weight_a <- if (exists("weight", inherits = FALSE)) rbv(weight, n_age, n_len, pla, "weight") else
    c(t(pla) %*% get_weight_at_length(len_mid, lw_a, lw_b))
  maturity_a <- rbv(maturity, n_age, n_len, pla, "maturity")
  M_a <- rbv(M, n_age, n_len, pla, "M")
  fecundity_a <- rbv(fecundity, n_age, n_len, pla, "fecundity")
  sex_ratio_a <- rbv(sex_ratio, n_age, n_len, pla, "sex_ratio")
  sp_a <- if (exists("spawning_potential", inherits = FALSE))
    rbv(spawning_potential, n_age, n_len, pla, "spawning_potential") else
    sex_ratio_a * maturity_a * fecundity_a
  # Selectivity [fishery, age]: opal's get_selectivity() on a one-year copy.
  if (exists("sel_fa_external", inherits = FALSE) && !is.null(sel_fa_external)) {
    stopifnot(length(dim(sel_fa_external)) == 2L)
    sel_fa <- sel_fa_external
  } else {
    d1 <- data; d1$n_year <- 1L
    sel_min_age <- if (exists("min_age", inherits = FALSE)) min_age else 1L
    s3 <- get_selectivity(d1, par_sel, pla, len_mid,
                          age_a = seq(sel_min_age, by = 1, length.out = n_age))
    sel_fa <- s3[, 1, , drop = TRUE]
    if (n_fishery == 1L) sel_fa <- matrix(sel_fa, 1L)
  }
  list(pla = pla, weight_a = weight_a, M_a = M_a, sp_a = sp_a, sel_fa = sel_fa)
}

# ---------------------------------------------------------------------------
# Composition likelihood of one observation (per-event mode). Mirrors the
# inner loop of opal's get_length_like() / get_weight_like().
# ---------------------------------------------------------------------------
p1_comp_setup <- function(data, obs) {
  # Precompute per-observation offsets, bins, sample sizes and inclusion.
  if (is.null(obs)) return(NULL)
  info <- vector("list", nrow(obs))
  for (type in c("lf", "wf")) {
    rows <- which(obs$type == type); if (!length(rows)) next
    g <- function(nm) data[[paste0(type, "_", nm)]]
    n_fi <- if (!is.null(g("n_fi"))) g("n_fi") else split(g("n"), g("fishery"))
    n_int_fi <- g("n_int_fi")
    use_schemes <- !is.null(g("rebin_s")) && !is.null(g("scheme")) && !is.null(g("nbins_i"))
    sw <- data[[paste0(type, "_switch")]]
    n_bin_all <- if (type == "lf") data$n_len else data$n_wt
    off <- 0L
    for (r in rows) {
      f <- obs$fishery[r]; j <- obs$j[r]; i <- obs$i[r]; idx <- obs$idx[r]
      if (use_schemes) { nb <- g("nbins_i")[idx]; bmin <- NA; bmax <- NA } else {
        bmin <- g("minbin")[f]; bmax <- g("maxbin")[f]; nb <- bmax - bmin + 1L }
      n_i <- n_fi[[j]][i]
      n_int_i <- if (is.null(n_int_fi)) as.integer(floor(n_i + 0.5)) else n_int_fi[[j]][i]
      include <- data$removal_switch_f[f] == 0 & if (sw == 3) n_int_i > 0 else n_i > 0
      info[[r]] <- list(type = type, f = f, idx = idx, bmin = bmin, bmax = bmax, nb = nb,
        rows = (off + 1L):(off + nb), n_i = n_i, n_int_i = n_int_i, include = include,
        scheme = if (use_schemes) g("scheme")[idx] else NA, sw = sw, n_bin_all = n_bin_all)
      off <- off + nb
    }
  }
  info
}

p1_comp_lp <- function(catch_a, k, cx) {
  "[<-" <- ADoverload("[<-"); "c" <- ADoverload("c")
  type <- k$type
  if (type == "lf") {
    pred <- c(.op(".opal_matmul")(t(catch_a), cx$t_pla))
    if (!is.na(k$scheme)) pred <- c(cx$lf_rebin_s[[k$scheme]] %*% pred)
    addc <- cx$lf_addtocomp; tau <- cx$log_lf_tau; ob <- cx$lf_obs
  } else {
    if (!is.na(k$scheme)) {
      pred <- c(.op(".opal_matmul")(t(catch_a), cx$t_pla))
      pred <- c(cx$wf_rebin_s[[k$scheme]] %*% pred)
    } else pred <- c(.op(".opal_matmul")(t(catch_a), cx$t_rebin_pla))
    addc <- cx$wf_addtocomp; tau <- cx$log_wf_tau; ob <- cx$wf_obs
  }
  if (is.na(k$scheme)) {
    bmin <- k$bmin; bmax <- k$bmax; n_all <- k$n_bin_all
    if (bmin > 1) pred[bmin] <- sum(pred[1:bmin])
    if (bmax < n_all) pred[bmax] <- sum(pred[bmax:n_all])
    pred <- pred[bmin:bmax]
  }
  pred <- pred + addc
  pred <- pred / sum(pred)
  if (!k$include) return(0)
  obs_i <- ob[k$rows]
  if (k$sw == 1) return(-.op(".opal_dmultinom")(x = obs_i, prob = pred, log = TRUE))
  if (k$sw == 2) return(-RTMBdist::ddirichlet(x = obs_i, alpha = pred * k$n_i * exp(tau[k$f]), log = TRUE))
  -.op(".opal_ddirmult")(x = obs_i, size = k$n_int_i, alpha = pred * exp(tau[k$f]), log = TRUE)
}

# ---------------------------------------------------------------------------
# The model
# ---------------------------------------------------------------------------
p1_model <- function(parameters, data) {
  "[<-" <- ADoverload("[<-"); "c" <- ADoverload("c")
  getAll(data, parameters, warn = FALSE)
  ev <- p1_events_list  # built in R before taping (data$p1_events_list)
  mode <- if (exists("p1_comp_mode", inherits = FALSE)) p1_comp_mode else "batched"
  lam <- get_lambdas(data)
  has_init_rdev_a <- exists("init_rdev_a", inherits = FALSE) && !is.null(init_rdev_a)
  if (!has_init_rdev_a) init_rdev_a <- NULL
  if (!exists("init_bias_adj_a", inherits = FALSE)) init_bias_adj_a <- NULL
  if (!exists("log_init_F_f", inherits = FALSE)) log_init_F_f <- rep(log(1e-8), n_fishery)
  if (!exists("bias_adj_y", inherits = FALSE)) bias_adj_y <- rep(1.0, n_year)
  if (!exists("cpue_switch", inherits = FALSE)) cpue_switch <- 0L
  if (!exists("lf_switch", inherits = FALSE)) lf_switch <- 0L
  if (!exists("n_lf", inherits = FALSE)) n_lf <- 0L
  if (!exists("wf_switch", inherits = FALSE)) wf_switch <- 0L
  if (!exists("n_wf", inherits = FALSE)) n_wf <- 0L
  if (!exists("lf_addtocomp", inherits = FALSE)) lf_addtocomp <- 1e-08
  if (!exists("wf_addtocomp", inherits = FALSE)) wf_addtocomp <- 1e-08

  bio <- p1_biology(data, parameters)
  pla <- bio$pla; sel_fa <- bio$sel_fa; weight_a <- bio$weight_a
  sp_a <- bio$sp_a; M_a <- bio$M_a

  B0 <- exp(log_B0); h <- exp(log_h); sigma_r <- exp(log_sigma_r)
  init <- get_initial_numbers(B0 = B0, h = h, M_a = M_a, spawning_potential_a = sp_a,
    init_F_f = exp(log_init_F_f), sel_fa = sel_fa, n_season = n_season,
    init_rdev_a = init_rdev_a, sigma_r = sigma_r, init_bias_adj_a = init_bias_adj_a)
  alpha <- init$alpha; beta <- init$beta

  # State: N[age] (p = 1). No time dimension.
  N <- init$Ninit
  S_a <- exp(-M_a / n_season)
  n_age1 <- n_age - 1L
  H_a <- numeric(n_age)            # total harvest fraction of the current step
  lp_dyn <- 0
  eps_denom <- 1e-6

  # Record stores: only what the likelihood needs.
  n_cpue <- if (cpue_switch > 0) nrow(cpue_data) else 0L
  sum_n <- numeric(n_cpue)
  acc <- vector("list", ev$n_slot)
  for (k in seq_len(ev$n_slot)) acc[[k]] <- numeric(n_age)
  ssb_last <- 0

  if (mode == "event") {
    cx <- list(t_pla = t(pla), lf_addtocomp = lf_addtocomp, wf_addtocomp = wf_addtocomp,
               log_lf_tau = if (exists("log_lf_tau", inherits = FALSE)) log_lf_tau else NULL,
               log_wf_tau = if (exists("log_wf_tau", inherits = FALSE)) log_wf_tau else NULL,
               lf_rebin_s = if (exists("lf_rebin_s", inherits = FALSE)) lf_rebin_s else NULL,
               wf_rebin_s = if (exists("wf_rebin_s", inherits = FALSE)) wf_rebin_s else NULL)
    if (lf_switch > 0 && n_lf > 0)
      cx$lf_obs <- OBS(switch(lf_switch, lf_obs_flat, lf_obs_prop, lf_obs_ints))
    if (wf_switch > 0 && n_wf > 0) {
      cx$wf_obs <- OBS(switch(wf_switch, wf_obs_flat, wf_obs_prop, wf_obs_ints))
      if (is.null(cx$wf_rebin_s)) cx$t_rebin_pla <- t(wf_rebin_matrix %*% pla)
    }
    lp_lf_e <- numeric(n_lf); lp_wf_e <- numeric(n_wf)
    obs_of_slot <- split(seq_len(nrow(ev$obs)), factor(ev$obs$slot, levels = seq_len(ev$n_slot)))
  }

  for (t in seq_along(ev$steps)) {
    st <- ev$steps[[t]]
    for (e in seq_len(nrow(st))) {
      kind <- st$kind[e]; ref <- st$ref[e]
      if (kind == "index") {                         # record
        f <- cpue_data$fishery[ref]
        cn <- N * sel_fa[f, ]
        if (cpue_data$units[ref] == 1) cn <- cn * weight_a
        sum_n[ref] <- sum(cn) + 1e-6
      } else if (kind == "comp_snapshot") {          # record
        f <- ev$acc$fishery[ref]
        acc[[ref]] <- N * sel_fa[f, ]
        if (mode == "event") for (r in obs_of_slot[[ref]]) {
          ki <- p1_comp_info[[r]]
          if (ki$type == "lf") lp_lf_e[ki$idx] <- p1_comp_lp(acc[[ref]], ki, cx) else
            lp_wf_e[ki$idx] <- p1_comp_lp(acc[[ref]], ki, cx)
        }
      } else if (kind == "pulse") {                  # survival (Pope pulse)
        p <- ev$pulses[[ref]]
        sum_F <- 0
        hr <- vector("list", length(p$fleets))
        # Same fleet order as 0.2.0: weight-unit fleets first, then numbers.
        ord <- c(which(p$weight), which(!p$weight))
        F_f <- numeric(n_fishery)
        for (q in ord) {
          f <- p$fleets[q]
          sel_N <- N * sel_fa[f, ]
          Nsum <- if (p$weight[q]) sum(sel_N * weight_a) + eps_denom else sum(sel_N) + eps_denom
          F_f[f] <- p$catch[q] / Nsum
          hr[[q]] <- F_f[f] * sel_fa[f, ]
        }
        tmp <- posfun(x = 1 - sum(F_f), eps = 0.001)
        lp_dyn <- lp_dyn + tmp$penalty
        h_rate_fa <- array(0, dim = c(n_fishery, n_age))
        for (q in seq_along(p$fleets)) h_rate_fa[p$fleets[q], ] <- hr[[q]]
        H_a <- colSums(h_rate_fa)
        for (q in ord) if (p$slot[q] > 0) {
          k <- p$slot[q]
          acc[[k]] <- acc[[k]] + hr[[q]] * N
        }
        N <- N * (1 - H_a)
        H_a <- numeric(n_age)
      } else if (kind == "mortality") {              # survival
        N <- N * S_a
      } else if (kind == "comp_close") {             # record
        if (mode == "event") for (r in obs_of_slot[[ref]]) {
          ki <- p1_comp_info[[r]]
          if (ki$type == "lf") lp_lf_e[ki$idx] <- p1_comp_lp(acc[[ref]], ki, cx) else
            lp_wf_e[ki$idx] <- p1_comp_lp(acc[[ref]], ki, cx)
        }
      } else if (kind == "ageing") {                 # transition
        Nn <- N
        Nn[1] <- 0
        Nn[2:n_age] <- N[1:n_age1]
        Nn[n_age] <- Nn[n_age] + N[n_age]
        N <- Nn
      } else if (kind == "spawning") {               # record
        ssb_last <- sum(N * sp_a)
      } else if (kind == "settlement") {             # inflow
        N[1] <- get_recruitment(sbio = ssb_last, rdev = rdev_y[ref], B0 = B0,
          alpha = alpha, beta = beta, sigma_r = sigma_r, bias_adj = bias_adj_y[ref])
      }
    }
  }
  lp_penalty <- lp_dyn + init$lp_penalty

  # Index likelihood from the records (get_cpue_like() after its sums).
  lp_cpue <- 0
  if (cpue_switch > 0) {
    if (!("index" %in% names(cpue_data))) cpue_data$index <- rep(1L, n_cpue)
    if (!exists("cpue_creep", inherits = FALSE)) cpue_creep <- NULL
    n_index <- max(cpue_data$index, length(log_cpue_q), length(log_cpue_tau),
                   length(log_cpue_omega), if (is.null(cpue_creep)) 1L else length(cpue_creep),
                   if (exists("n_index", inherits = FALSE)) n_index else 1L)
    if (is.null(cpue_creep)) cpue_creep <- rep(0, n_index)
    if (length(log_cpue_q) == 1L && n_index > 1L) log_cpue_q <- rep(log_cpue_q, n_index)
    if (length(log_cpue_tau) == 1L && n_index > 1L) log_cpue_tau <- rep(log_cpue_tau, n_index)
    if (length(log_cpue_omega) == 1L && n_index > 1L) log_cpue_omega <- rep(log_cpue_omega, n_index)
    if (length(cpue_creep) == 1L && n_index > 1L) cpue_creep <- rep(cpue_creep, n_index)
    cpue_adjust <- numeric(n_cpue); cpue_log_pred <- numeric(n_cpue); cpue_sigma <- numeric(n_cpue)
    for (idx in seq_len(n_index)) {
      rows <- which(cpue_data$index == idx); if (!length(rows)) next
      cpue_adjust[rows[1]] <- 1
      if (length(rows) > 1) for (j in 2:length(rows))
        cpue_adjust[rows[j]] <- cpue_adjust[rows[j - 1]] + cpue_creep[idx]
    }
    for (i in seq_len(n_cpue))
      cpue_log_pred[i] <- log(cpue_adjust[i]) + exp(log_cpue_omega[cpue_data$index[i]]) * log(sum_n[i])
    for (idx in seq_len(n_index)) {
      rows <- which(cpue_data$index == idx); if (!length(rows)) next
      centre <- log(mean(exp(cpue_log_pred[rows])))
      cpue_log_pred[rows] <- cpue_log_pred[rows] - centre + log_cpue_q[idx]
      cpue_sigma[rows] <- sqrt(cpue_data$se[rows]^2 + exp(log_cpue_tau[idx])^2)
    }
    lp_cpue <- numeric(n_cpue)
    lp_cpue[] <- -dnorm(x = OBS(log(cpue_data$value)), mean = cpue_log_pred, sd = cpue_sigma, log = TRUE)
  }

  # Compositions.
  lp_lf <- 0; lp_wf <- 0
  if (mode == "event") {
    if (lf_switch > 0 && n_lf > 0) lp_lf <- lp_lf_e
    if (wf_switch > 0 && n_wf > 0) lp_wf <- lp_wf_e
  } else if (ev$n_slot > 0) {
    # Batched: a [fishery, year, age] array filled only at recorded slots,
    # handed to opal's own likelihood functions.
    cp <- array(0, dim = c(n_fishery, n_year, n_age))
    for (k in seq_len(ev$n_slot)) cp[ev$acc$fishery[k], ev$acc$year[k], ] <- acc[[k]]
    if (lf_switch > 0 && n_lf > 0) {
      lp_lf <- get_length_like(lf_obs_flat = lf_obs_flat, lf_obs_ints = lf_obs_ints,
        lf_obs_prop = lf_obs_prop, catch_pred_fya = cp, pla = pla, lf_n_f = lf_n_f,
        lf_fishery_f = lf_fishery_f,
        lf_year_fi = if (exists("lf_year_fi", inherits = FALSE)) lf_year_fi else split(lf_year, lf_fishery),
        lf_n_fi = if (exists("lf_n_fi", inherits = FALSE)) lf_n_fi else split(lf_n, lf_fishery),
        lf_minbin = lf_minbin, lf_maxbin = lf_maxbin, removal_switch_f = removal_switch_f,
        lf_switch = lf_switch, n_len = n_len, n_lf = n_lf, log_lf_tau = log_lf_tau,
        lf_addtocomp = lf_addtocomp,
        lf_n_int_fi = if (exists("lf_n_int_fi", inherits = FALSE)) lf_n_int_fi else NULL,
        lf_rebin_s = if (exists("lf_rebin_s", inherits = FALSE)) lf_rebin_s else NULL,
        lf_scheme = if (exists("lf_scheme", inherits = FALSE)) lf_scheme else NULL,
        lf_nbins_i = if (exists("lf_nbins_i", inherits = FALSE)) lf_nbins_i else NULL)
    }
    if (wf_switch > 0 && n_wf > 0) {
      lp_wf <- get_weight_like(wf_obs_flat = wf_obs_flat, wf_obs_ints = wf_obs_ints,
        wf_obs_prop = wf_obs_prop, catch_pred_fya = cp, pla = pla,
        wf_rebin_matrix = wf_rebin_matrix, wf_n_f = wf_n_f, wf_fishery_f = wf_fishery_f,
        wf_year_fi = if (exists("wf_year_fi", inherits = FALSE)) wf_year_fi else split(wf_year, wf_fishery),
        wf_n_fi = if (exists("wf_n_fi", inherits = FALSE)) wf_n_fi else split(wf_n, wf_fishery),
        wf_minbin = wf_minbin, wf_maxbin = wf_maxbin, removal_switch_f = removal_switch_f,
        wf_switch = wf_switch, n_wt = n_wt, n_wf = n_wf, log_wf_tau = log_wf_tau,
        wf_addtocomp = wf_addtocomp,
        wf_n_int_fi = if (exists("wf_n_int_fi", inherits = FALSE)) wf_n_int_fi else NULL,
        wf_rebin_s = if (exists("wf_rebin_s", inherits = FALSE)) wf_rebin_s else NULL,
        wf_scheme = if (exists("wf_scheme", inherits = FALSE)) wf_scheme else NULL,
        wf_nbins_i = if (exists("wf_nbins_i", inherits = FALSE)) wf_nbins_i else NULL)
    }
  }

  lp_rec <- get_recruitment_prior(rdev_y, sigma_r)
  lp_init_rec <- if (has_init_rdev_a) get_recruitment_prior(init_rdev_a, sigma_r) else 0
  lp_prior <- if (exists("priors", inherits = FALSE) && !is.null(priors) && length(priors) > 0)
    evaluate_priors(parameters, priors) else 0
  w <- .op(".opal_weight_likelihood")
  lp_cpue_w <- lp_cpue
  if (cpue_switch > 0) lp_cpue_w <- w(lp_cpue, lam$cpue[if ("index" %in% names(cpue_data)) cpue_data$index else rep(1L, n_cpue)])
  lp_lf_w <- lp_lf
  if (lf_switch > 0 && n_lf > 0) lp_lf_w <- w(lp_lf, lam$lf[rep(lf_fishery_f, lf_n_f)])
  lp_wf_w <- lp_wf
  if (wf_switch > 0 && n_wf > 0) lp_wf_w <- w(lp_wf, lam$wf[rep(wf_fishery_f, wf_n_f)])
  nll <- w(lp_prior, lam$prior) + w(lp_penalty, lam$penalty) + w(lp_rec, lam$rec) +
    w(lp_init_rec, lam$init_rec) + sum(lp_cpue_w) + sum(lp_lf_w) + sum(lp_wf_w)
  REPORT(lp_cpue); REPORT(lp_lf); REPORT(lp_wf); REPORT(lp_penalty)
  nll
}

# Attach the event list and per-observation info to the data list.
p1_data <- function(data, comp_mode = "batched") {
  ev <- p1_events(data)
  data$p1_events_list <- ev
  data$p1_comp_info <- p1_comp_setup(data, ev$obs)
  data$p1_comp_mode <- comp_mode
  data
}

# ---------------------------------------------------------------------------
# Models used by the run scripts
# ---------------------------------------------------------------------------
p1_inputs <- function(model) {
  if (model == "opaka") return(opal::opaka_quickstart_inputs())
  if (model == "io_yft") {
    e <- new.env()
    utils::data(list = c("io_yft_data", "io_yft_parameters", "io_yft_map"),
                package = "opal", envir = e)
    return(list(data = e$io_yft_data, parameters = e$io_yft_parameters, map = e$io_yft_map))
  }
  if (model == "bet") {
    e <- new.env()
    utils::data(list = c("opal_baseline_data", "opal_baseline_parameters", "opal_baseline_map"),
                package = "opal", envir = e)
    return(list(data = e$opal_baseline_data, parameters = e$opal_baseline_parameters,
                map = e$opal_baseline_map))
  }
  stop("unknown model ", model)
}

p1_obj <- function(inp, engine = c("opal", "p1_batched", "p1_event")) {
  engine <- match.arg(engine)
  if (engine == "opal") {
    f <- opal::cmb(opal::opal_model, inp$data)
  } else {
    d <- p1_data(inp$data, comp_mode = sub("p1_", "", engine))
    f <- opal::cmb(p1_model, d)
  }
  suppressWarnings(RTMB::MakeADFun(f, inp$parameters, map = inp$map, silent = TRUE))
}
