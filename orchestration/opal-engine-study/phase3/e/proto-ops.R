# PROTOTYPE (engine study phase 3, worker E): the operator walk,
# opal.proto.dyn = "ops" (DESIGN 5.1-5.3, 5.8). Owner: worker E; the only lines
# outside this file are the hooks in R/proto-options.R (option and value list)
# and R/proto-dynamics.R (one dispatch line in .opal_proto_walk()).
#
# The model's year is a list of EVENTS, built in plain R before taping
# (.opal_ops_schedule()), and the walk applies one OPERATOR per event to the
# working state, one numbers-at-age vector N[age] (the partition axis has
# length one; N0 is the dynamic unfished state, the same walk without removal).
#
#   operator     event   what it does
#   -----------  ------  ------------------------------------------------------
#   survival     (gap)   N <- N * exp(-M * gap / n_season) over the time since
#                        the previous event of the step (M is applied only
#                        through gaps: the removal operator never applies M)
#   record       record  write N where an observation reads the numbers
#   removal      removal catch module hook (slot 9) with S = 1: N <- N (1 - h)
#   state        state   state hook (slots 11-12)
#   transition   trans.  ageing and plus group
#   record_sbio  sbio    spawning output after ageing
#   inflow       inflow  recruitment hook (slot 10) into the first age
#
# Default schedule (0.2.0): record and removal at fraction 0 of the step (so
# the survival gap after removal is the whole step), transition, spawning
# output and inflow at the end of the last step of the year, the state hook at
# every step boundary. schedule = "mid": the removal at fraction 0.5, M split
# around it. No time-indexed numbers array is needed by the walk: `record`
# fills number_ysa only in the cells an observation reads (CPUE steps, the
# first season of fisheries without catch) while taping.

# Values (the option `ops_schedule` is only read when dyn = "ops").
.opal_proto_values_ops <- function() {
  list(dyn = "ops", ops_schedule = c("default", "mid"))
}

# ---- schedule: plain R, before taping ---------------------------------------
# One row per event: step index k, year y, season s, fraction of the step `t`,
# the operator `op`, `what` (state hook mode), `gap` (fraction of the step
# since the previous event of the step: the survival applied before the
# event). Events are in order within a step.
.opal_ops_schedule <- function(data, schedule = "default") {
  n_year <- data$n_year; n_season <- data$n_season
  fy <- data$first_yr_catch - data$first_yr + 1
  catch_t <- switch(schedule, default = 0, mid = 0.5,
                    stop("unknown opal.proto.ops_schedule: ", schedule, call. = FALSE))
  k <- 0L; rows <- list()
  add <- function(y, s, t, op, what = "") {
    rows[[length(rows) + 1L]] <<- data.frame(k = k, y = y, s = s, t = t, op = op, what = what,
                                             stringsAsFactors = FALSE)
  }
  for (y in seq_len(n_year)) for (s in seq_len(n_season)) {
    k <- k + 1L
    add(y, s, 0, "record")
    if (y >= fy) add(y, s, catch_t, "removal")
    if (s < n_season) {
      add(y, s, 1, "state", "step")
    } else {
      add(y, s, 1, "transition")
      add(y, s, 1, "record_sbio")
      add(y, s, 1, "inflow")
      add(y, s, 1, "state", "year")
    }
  }
  ev <- do.call(rbind, rows)
  ev <- ev[order(ev$k, ev$t, seq_len(nrow(ev))), ]   # stable: order within a step as added
  ev$gap <- ave(ev$t, ev$k, FUN = function(t) diff(c(0, t)))
  rownames(ev) <- NULL
  ev
}

# Cells (y, s) whose numbers an observation reads (taping only): CPUE steps
# and, for fisheries without catch, the first season of every year (model.R:
# comp_pred_fya). All cells when not taping (reports).
.opal_ops_need_numbers <- function(data, taping, full) {
  need <- matrix(!taping || full, data$n_year, data$n_season)
  if (!need[1, 1]) {
    cd <- data$cpue_data
    if (is.list(cd) && !is.data.frame(cd) && !is.null(cd$cpue_data)) cd <- cd$cpue_data
    if (isTRUE(data$cpue_switch > 0) && !is.null(cd)) {
      for (ts in cd$ts) need[(ts - 1L) %/% data$n_season + 1L, (ts - 1L) %% data$n_season + 1L] <- TRUE
    }
    for (f in seq_len(data$n_fishery)) if (sum(data$catch_obs_ysf[, , f]) <= 0) need[, 1] <- TRUE
  }
  need
}

# ---- operators ---------------------------------------------------------------
# State `st` (environment): N (the fished numbers), N0 (unfished), sbio, sbio0,
# lp_state, lp_penalty. Records `rc` (environment): the arrays the observations
# and reports read.

# survival over a gap: N <- N * exp(-M gap / n_season)
.opal_ops_survival <- function(st, S_gap) {
  st$N <- st$N * S_gap
  if (!is.null(st$N0)) st$N0 <- st$N0 * S_gap
}

# removal: the catch module (slot 9, B) with the step's M left to the survival
# operator (S = 1), and the records of what was caught
.opal_ops_removal <- function(ctx, st, rc, y, s) {
  "[<-" <- ADoverload("[<-")
  sel_fa <- .opal_proto_sel_step(ctx, y, s)                       # slot 6 (C)
  cm <- .opal_proto_catch(ctx, st$N, y, s, sel_fa, ctx$ones_a)    # slot 9 (B)
  st$lp_penalty <- st$lp_penalty + cm$penalty
  st$N <- cm$n_end_a
  cpf <- rc$catch_pred_fya
  for (f in cm$rows) cpf[f, y, ] <- cpf[f, y, ] + cm$catch_fa[f, ]
  rc$catch_pred_fya <- cpf
  if (!ctx$taping) {                       # reports only (same values as walk)
    hy <- rc$hrate_ysa; hy[y, s, ] <- cm$hrate_a; rc$hrate_ysa <- hy
    hf <- rc$hrate_ysfa; hf[y, s, , ] <- cm$h_fa; rc$hrate_ysfa <- hf
    cp <- rc$catch_pred_ysf; cp[y, s, ] <- cm$catch_f; rc$catch_pred_ysf <- cp
  }
}

# state: the state hook at a step boundary (slot 11)
.opal_ops_state <- function(ctx, st, y, s, what) {
  r <- .opal_proto_state(ctx, y, s, st$N, what)
  st$N <- r$N_a
  st$lp_state <- st$lp_state + r$nll
}

# transition: ageing and the plus group (N0 the same)
.opal_ops_transition <- function(ctx, st) {
  "[<-" <- ADoverload("[<-")
  n_age <- ctx$n_age; n_age1 <- n_age - 1
  age <- function(N) {
    N_next <- numeric(n_age)
    N_next[2:n_age] <- N[1:n_age1]
    N_next[n_age] <- N_next[n_age] + N[n_age]
    N_next
  }
  st$N <- age(st$N)
  if (!is.null(st$N0)) st$N0 <- age(st$N0)
}

# spawning output after ageing (before inflow) of year y + 1
.opal_ops_record_sbio <- function(ctx, st, rc, y, spawning_potential_a) {
  "[<-" <- ADoverload("[<-")
  sb <- rc$sbio; sb[y + 1] <- sum(st$N * spawning_potential_a); rc$sbio <- sb
  if (!is.null(st$N0)) {
    sb0 <- rc$sbio0; sb0[y + 1] <- sum(st$N0 * spawning_potential_a); rc$sbio0 <- sb0
  }
}

# inflow: recruitment into the first age from the spawning output (slot 10, A)
.opal_ops_inflow <- function(ctx, st, rc, y) {
  "[<-" <- ADoverload("[<-")
  N <- st$N
  N[1] <- .opal_proto_recruit(ctx, rc$sbio[y + 1], y)
  st$N <- N
  if (!is.null(st$N0)) {
    N0 <- st$N0
    N0[1] <- .opal_proto_recruit(ctx, rc$sbio0[y + 1], y, unfished = TRUE)
    st$N0 <- N0
  }
}

# record: numbers at (y, s) where an observation reads them
.opal_ops_record <- function(st, rc, y, s) {
  "[<-" <- ADoverload("[<-")
  na <- rc$number_ysa; na[y, s, ] <- st$N; rc$number_ysa <- na
  if (!is.null(rc$number0_ysa)) {
    n0 <- rc$number0_ysa; n0[y, s, ] <- st$N0; rc$number0_ysa <- n0
  }
}

# ---- the walk -----------------------------------------------------------------
.opal_proto_ops_walk <- function(data, parameters, B0, R0, alpha, beta, h, sigma_r,
                                 M_a, spawning_potential_a, weight_fya,
                                 init_number_a, init_number0_a, sel_fya,
                                 bias_adj_y, proto) {
  "[<-" <- ADoverload("[<-")
  "c" <- ADoverload("c")
  ctx <- .opal_proto_ctx(data, parameters, proto, sel_fya, weight_fya, M_a,
                         B0, alpha, beta, sigma_r, bias_adj_y)
  n_year <- ctx$n_year; n_season <- ctx$n_season; n_age <- ctx$n_age
  n_fishery <- ctx$n_fishery
  ctx$ones_a <- rep(1, n_age)       # the catch hook applies no M: survival does
  skip0 <- isTRUE(proto$dyn_skip0) && ctx$taping

  # plain R before taping: the schedule, the survival of each distinct gap
  ev <- .opal_ops_schedule(data, proto$ops_schedule)
  steps <- split(ev, ev$k)
  S_gap <- list()
  for (g in unique(ev$gap[ev$gap > 0])) S_gap[[format(g, digits = 15)]] <- exp(-M_a * g / n_season)
  need <- .opal_ops_need_numbers(data, ctx$taping, identical(proto$purpose, "full"))

  # state and records
  st <- new.env(parent = emptyenv())
  rc <- new.env(parent = emptyenv())
  st$lp_state <- 0; st$lp_penalty <- 0
  rc$sbio <- numeric(n_year + 1)
  rc$number_ysa <- array(0, dim = c(n_year + 1, n_season, n_age))
  rc$catch_pred_fya <- array(0, dim = c(n_fishery, n_year, n_age))
  rc$hrate_ysa <- array(0, dim = c(n_year + 1, n_season, n_age))
  rc$hrate_ysfa <- array(0, dim = c(n_year + 1, n_season, n_fishery, n_age))
  rc$catch_pred_ysf <- array(0, dim = c(n_year, n_season, n_fishery))
  r0 <- .opal_proto_state(ctx, 1L, 1L, init_number_a, "init")        # slot 12 (A)
  st$N <- r0$N_a; st$lp_state <- r0$nll
  rc$sbio[1] <- sum(st$N * spawning_potential_a)
  if (!skip0) {
    st$N0 <- init_number0_a
    rc$sbio0 <- numeric(n_year + 1)
    rc$sbio0[1] <- sum(st$N0 * spawning_potential_a)
    if (!ctx$taping) rc$number0_ysa <- array(0, dim = c(n_year + 1, n_season, n_age))
  }

  for (ev_k in steps) {
    y <- ev_k$y[1]; s <- ev_k$s[1]
    for (i in seq_len(nrow(ev_k))) {
      if (ev_k$gap[i] > 0) .opal_ops_survival(st, S_gap[[format(ev_k$gap[i], digits = 15)]])
      switch(ev_k$op[i],
        record      = if (need[y, s]) .opal_ops_record(st, rc, y, s),
        removal     = .opal_ops_removal(ctx, st, rc, y, s),
        state       = .opal_ops_state(ctx, st, y + (ev_k$what[i] == "year"),
                                      if (ev_k$what[i] == "year") 1L else s + 1L, ev_k$what[i]),
        transition  = .opal_ops_transition(ctx, st),
        record_sbio = .opal_ops_record_sbio(ctx, st, rc, y, spawning_potential_a),
        inflow      = .opal_ops_inflow(ctx, st, rc, y))
    }
  }

  spawning_biomass_y <- rc$sbio
  ADREPORT(spawning_biomass_y)
  spawning_biomass0_y <- NULL; static_depletion_y <- NULL; dynamic_depletion_y <- NULL
  if (!skip0) {
    spawning_biomass0_y <- rc$sbio0
    static_depletion_y <- spawning_biomass_y / B0
    dynamic_depletion_y <- spawning_biomass_y / spawning_biomass0_y
    ADREPORT(spawning_biomass0_y)
    ADREPORT(static_depletion_y)
    ADREPORT(dynamic_depletion_y)
  }
  number_ysa <- rc$number_ysa; number0_ysa <- rc$number0_ysa
  catch_pred_ysf <- rc$catch_pred_ysf; catch_pred_fya <- rc$catch_pred_fya
  hrate_ysa <- rc$hrate_ysa; hrate_ysfa <- rc$hrate_ysfa; lp_state <- st$lp_state
  if (!ctx$taping) {
    REPORT(catch_pred_ysf); REPORT(catch_pred_fya); REPORT(hrate_ysa); REPORT(hrate_ysfa)
    REPORT(number0_ysa); REPORT(spawning_biomass_y); REPORT(spawning_biomass0_y)
    REPORT(static_depletion_y); REPORT(dynamic_depletion_y); REPORT(lp_state)
  }
  list(number_ysa = number_ysa, number0_ysa = number0_ysa,
       lp_penalty = st$lp_penalty, catch_pred_fya = catch_pred_fya,
       hrate_ysfa = hrate_ysfa, hrate_ysa = hrate_ysa, catch_pred_ysf = catch_pred_ysf,
       spawning_biomass_y = spawning_biomass_y, spawning_biomass0_y = spawning_biomass0_y,
       static_depletion_y = static_depletion_y, dynamic_depletion_y = dynamic_depletion_y,
       lp_state = lp_state)
}

.opal_proto_globals_ops <- function() {
  list(.opal_ops_survival = .opal_ops_survival, .opal_ops_removal = .opal_ops_removal,
       .opal_ops_state = .opal_ops_state, .opal_ops_transition = .opal_ops_transition,
       .opal_ops_record_sbio = .opal_ops_record_sbio, .opal_ops_inflow = .opal_ops_inflow,
       .opal_ops_record = .opal_ops_record, .opal_ops_schedule = .opal_ops_schedule,
       .opal_ops_need_numbers = .opal_ops_need_numbers,
       .opal_proto_ops_walk = .opal_proto_ops_walk)
}
