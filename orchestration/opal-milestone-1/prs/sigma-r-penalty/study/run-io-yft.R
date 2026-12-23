# Part 1, Indian Ocean yellowfin (penalised methods only).
# Rscript run-io-yft.R truth | <from> <to> <worker> <workers>
source("lib.R"); options(study.fd = TRUE); arg <- commandArgs(TRUE); sigma <- 0.6
out <- "/home/user/runs/io-yft"; dir.create(out, FALSE, TRUE)
data(io_yft_data, io_yft_parameters, io_yft_map, package = "opal", envir = environment())
m <- list(data = io_yft_data, par = io_yft_parameters, map = io_yft_map)
m$par$log_sigma_r <- log(sigma)
osim <- make_obj(m, m$data, m$par)
bd <- get_bounds(osim, m$par); m$bounds <- lapply(bd[c("lower", "upper")], setNames, bd$parameter) # opal's defaults
ti <- tape_info(m, osim); nd <- length(ti$dev)
if (arg[1] == "truth") { # the fitted model that the simulations start from, b as in the data
  f <- fit_pen(osim, ti, full_par(m, osim, m$par, m$data$bias_adj_y), m$data$bias_adj_y, sigma = sigma)
  cat("ok", f$ok, "gradient", f$grad, "held", f$held, "\n"); p <- par_list(m, ti, f$par); q <- quantities(osim, f$par, m$data); print(q)
  saveRDS(p, file.path(out, "truth.rds")); quit("no") }
m$par <- readRDS(file.path(out, "truth.rds")); st <- m$par; st$rdev_y[] <- 0; dg <- make_depl(m)
a <- as.integer(arg); reps <- a[1]:a[2]; reps <- reps[reps %% a[4] == a[3] %% a[4]]
for (r in reps) { s <- simulate_rep(m, osim, sigma, 1, seed = 9e6 + r); obj <- make_obj(m, s$data, m$par)
  x0 <- full_par(m, obj, s$par); tq <- quantities(obj, x0, s$data); j <- which(ti$nm == "log_B0"); f0 <- NULL; fF <- NULL
  for (k in c("start", "A", "C", "D", "B", "F")) { file <- file.path(out, sprintf("r%04d_%s.csv", r, k)); if (file.exists(file)) next
    if (is.null(f0)) f0 <- fit_pen(obj, ti, full_par(m, obj, st), rep(1, nd), sigma = sigma)
    if (k == "start") next
    t <- system.time(f <- tryCatch(if (k == "A") fit_pen(obj, ti, f0$par, rep(1, nd)) else iterate(k, obj, ti, f0, sigma, max_refits = 40), error = function(e) e))[3]
    if (inherits(f, "error")) { cat(r, k, conditionMessage(f), "\n"); next }
    q <- if (is.null(f$V)) c(B0 = NA, depl = NA, msy = NA, pen = NA) else quantities(obj, f$par, s$data)
    write.csv(data.frame(sigma_true = sigma, info = 1, rep = r, method = k, sigma = f$sigma, B0 = q[["B0"]], depl = q[["depl"]], msy = q[["msy"]],
      se_ls = if (k %in% c("D", "F")) NA else f$se[ti$js], se_lB0 = f$se[j], se_ld = if (is.null(f$V)) NA else se_ldepl(dg, f), ok = f$ok, at_low = f$at_low,
      settled = f$settled %||% NA, why = f$why %||% "", n01 = f$n01 %||% NA, n_refits = f$n_refits %||% 0, sigma_1 = if (is.null(f$path)) NA else f$path[2],
      sumb = f$sumb %||% NA, pen = q[["pen"]], alt = NA, from_F = NA, nshift = f$nshift %||% 0, sec = t, B0_true = tq[["B0"]], depl_true = tq[["depl"]], msy_true = tq[["msy"]],
      sd_dev = sd(x0[ti$dev]), infeasible = s$infeasible), file, row.names = FALSE); cat(r, k, f$ok, f$sigma, t, "s\n") } }
