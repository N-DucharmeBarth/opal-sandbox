# Sampled deviations (#361): the posterior under a weight lambda, b = 1 or b = 1/lambda. Opakapaka, data
# simulated with the SD that the weighted density implies. Rscript mcmc.R <from> <to> <worker> <workers> <lambda,...>
# Selectivity is held at the penalised estimate: with flat priors its poorly determined
# parameters mix badly (R-hat to 1.8), and the question is about the deviations.
# SparseNUTS on the same tape as the penalised fits, without its inputs; 2 chains.
source("lib.R"); a <- commandArgs(TRUE); reps <- as.integer(a[1]):as.integer(a[2]); reps <- reps[reps %% as.integer(a[4]) == as.integer(a[3]) %% as.integer(a[4])]
m <- load_model("opaka"); sg <- .6; d <- list(col = 1:m$n, coli = 1:m$ni, copies = "once"); sim <- make_tape(m, d, sigma = sg)
file <- sprintf("%s/mcmc-%s.csv", Sys.getenv("OUTM", "/tmp"), a[3])
for (r in reps) for (lam in as.numeric(strsplit(a[5], ",")[[1]])) { v <- sg^2 / lam; set.seed(361000 + r)
  repeat { dat <- simulate_data(m, sim, rnorm(m$n) * sqrt(v), rnorm(m$ni) * sqrt(v), sg, v / 2, v / 2); if (dat$r$pen < 1e-8) break }
  tq <- quant(sim, dat$x); t0 <- make_tape(m, d, dat$index_obs, dat$comp_obs, sigma = sg); ti <- tape_info(m, t0); f0 <- fit_pen(t0, ti, t0$par, 1, 1, lam)
  for (b in unique(c(1, 1 / lam))) { f <- fit_pen(t0, ti, keep_recruits(t0, ti, f0$par, b, b, sg), b, b, lam)
    ms <- m; ms$map$par_sel <- factor(rep(NA, length(m$par$par_sel))); full <- m$par$par_sel; mp <- m$map$par_sel
    full[!is.na(mp)] <- f$par[ti$nm == "par_sel"][as.integer(mp)[!is.na(mp)]]; ms$par$par_sel <- full
    o <- make_tape(ms, d, dat$index_obs, dat$comp_obs, free_inputs = FALSE, b = b, bi = b, lambda = lam, sigma = sg)
    fr <- f$names != "par_sel"; st <- f$par[ti$free][fr]; Vc <- solve(f$H[fr, fr]); sec <- system.time(z <- quiet(SparseNUTS::sample_snuts(o, chains = 2, cores = 1, num_samples = 750, num_warmup = 250, init = list(st, st), skip_optimization = TRUE,
      metric = "dense", Qinv = Vc, seed = r, control = list(adapt_delta = .9), print = FALSE, refresh = 0, laplace = FALSE)))[[3]]
    dr <- as.matrix(SparseNUTS::extract_samples(z)); q <- t(apply(dr[seq(1, nrow(dr), 4), ], 1, function(p) quant(o, as.numeric(p))))
    mon <- z$monitor; row <- data.frame(rep = r, lambda = lam, b = b, sec = round(sec), rhat = max(mon$rhat, na.rm = TRUE), ess = min(mon$ess_bulk, na.rm = TRUE), rhat_log_B0 = mon$rhat[mon$variable == "log_B0"], ess_log_B0 = mon$ess_bulk[mon$variable == "log_B0"], worst = mon$variable[which.max(mon$rhat)],
      B0_true = tq[["B0"]], B0_mean = mean(q[, "B0"]), B0_median = median(q[, "B0"]), depl_true = tq[["depl"]], depl_median = median(q[, "depl"]), dyn_true = tq[["dyn"]], dyn_median = median(q[, "dyn"]),
      mult_true = tq[["mult"]], mult_mean = mean(q[, "mult"]), mult_end_mean = mean(q[, "mult_end"]))
    write.table(row, file, sep = ",", row.names = FALSE, append = file.exists(file), col.names = !file.exists(file)) } }
