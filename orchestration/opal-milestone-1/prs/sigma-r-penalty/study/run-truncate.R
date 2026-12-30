# Part 2 (#380). Rscript run-truncate.R <from> <to> <worker> <workers>
# Opakapaka, sigma_R fixed at the truth (0.52) and one b for all; only the
# treatment of the length compositions differs.
source("lib.R")
arg <- as.integer(commandArgs(TRUE)); reps <- arg[1]:arg[2]; reps <- reps[reps %% arg[4] == arg[3] %% arg[4]]
out <- "/home/user/runs/truncate"; dir.create(out, FALSE, TRUE)
m <- load_opaka(); sigma <- exp(m$par$log_sigma_r); osim <- make_obj(m, m$data, m$par); ti <- tape_info(m, osim); nd <- length(ti$dev)
b0 <- c(m$data$bias_adj_y, m$data$init_bias_adj_a)
fs <- fit_pen(osim, ti, full_par(m, osim, m$par, b0), b0, sigma = sigma)
b <- iterate("D", osim, ti, fs, sigma)$par[ti$isb]
# First and last length bin of fisheries 1 to 3 (2 has no compositions).
ranges <- list("5" = list(lo = c(6, 1, 3), hi = c(13, 17, 11)), "15" = list(lo = c(8, 1, 4), hi = c(13, 17, 11)),
               "30" = list(lo = c(8, 1, 5), hi = c(12, 17, 9)))
meta <- data.frame(fishery = m$data$lf_fishery, year = 1948 + m$data$lf_year, month = 1, ts = m$data$lf_year)
prep <- function(cts, rg, tails) {
  x <- cbind(meta, cts); names(x)[-(1:4)] <- m$data$len_lower
  d <- m$data; d <- d[!grepl("^lf_", names(d))]
  d <- suppressWarnings(prep_lf_data(d, x, lf_keep_fisheries = c(1, 3), lf_var_adjust = rep(1, d$n_fishery), lf_addtocomp = 1e-10,
    lf_minbin = as.integer(rg$lo), lf_maxbin = as.integer(rg$hi), lf_tails = tails))
  d$lf_switch <- 1L; d }
selL <- function(p) { x <- m$data$len_mid
  list(f1 = sel_length(x, p[1, ], "logistic"), f3 = sel_length(x, p[3, ], "double_normal")) }
for (r in reps) { file <- file.path(out, sprintf("r%04d.csv", r)); if (file.exists(file)) next
  s <- simulate_rep(m, osim, sigma, 1, seed = 7e6 + r); st <- s$par; res <- NULL; fit0 <- NULL
  cts <- matrix(s$data$lf_obs_flat, ncol = m$data$n_len, byrow = TRUE)
  add <- function(level, treat, d) { d$cpue_data <- s$data$cpue_data
    o <- make_obj(m, d, m$par); f <- fit_pen(o, ti, if (is.null(fit0)) full_par(m, o, m$par, b) else fit0$par, b, sigma = sigma)
    p <- par_list(m, ti, f$par); q <- quantities(o, f$par, d); L <- selL(p$par_sel); mu <- mean(m$data$len_mid); sd <- sd(m$data$len_mid)
    if (is.null(fit0)) fit0 <<- f
    n <- d$lf_n; full <- s$data$lf_n; i1 <- d$lf_fishery == 1
    res <<- rbind(res, data.frame(rep = r, level, treat, ok = f$ok, held = length(f$held), n1 = sum(n[i1]) / sum(full[i1]), n3 = sum(n[!i1]) / sum(full[!i1]),
      B0 = q[["B0"]], depl = q[["depl"]], msy = q[["msy"]], B0_true = s$report$B0, depl_true = tail(s$report$static_depletion_y, 1),
      msy_true = msy_of(s$data, s$report), L50_1 = mu + p$par_sel[1, 1] * sd, W_1 = exp(p$par_sel[1, 2]) * sd, peak_3 = mu + p$par_sel[3, 1] * sd,
      L50_1_true = mu + m$par$par_sel[1, 1] * sd, W_1_true = exp(m$par$par_sel[1, 2]) * sd, peak_3_true = mu + m$par$par_sel[3, 1] * sd,
      as.list(setNames(L$f1, paste0("s1_", m$data$len_mid))), as.list(setNames(L$f3, paste0("s3_", m$data$len_mid))))) }
  all <- list(lo = c(1, 1, 1), hi = c(17, 17, 17))
  add("0", "all bins", prep(cts, all, "accumulate"))
  for (l in names(ranges)) { rg <- ranges[[l]]
    inside <- cts; for (i in seq_len(nrow(cts))) { f <- meta$fishery[i]; inside[i, -(rg$lo[f]:rg$hi[f])] <- 0 }
    add(l, "accumulate", prep(cts, rg, "accumulate")); add(l, "truncate (today)", prep(cts, rg, "truncate"))
    add(l, "truncate both", prep(inside, rg, "truncate")) }
  write.csv(res, file, row.names = FALSE) }
