# opal_tune_sigma_r() on the study's Indian Ocean yellowfin data sets (#377).
# Rscript run-yft.R <from> <to> <worker> <workers>; $STUDY_DIR and $STUDY_OUT as in
# run-package.R, $STUDY_TRUTH the truth.rds that `run-io-yft.R truth` writes.
source(file.path(Sys.getenv("STUDY_DIR"), "lib.R")); a <- as.integer(commandArgs(TRUE))
out <- Sys.getenv("STUDY_OUT"); dir.create(out, FALSE, TRUE); sigma <- 0.6
quiet <- function(x) suppressWarnings(suppressMessages(x))
data(io_yft_data, io_yft_parameters, io_yft_map, package = "opal", envir = environment())
m <- list(data = io_yft_data, par = readRDS(Sys.getenv("STUDY_TRUTH")), map = io_yft_map)
osim <- make_obj(m, m$data, m$par)
reps <- a[1]:a[2]; for (r in reps[reps %% a[4] == a[3] %% a[4]]) {
  s <- simulate_rep(m, osim, sigma, 1, seed = 9e6 + r); truth <- osim$report(full_par(m, osim, s$par))
  # Start: b = 1 for the estimated deviations, deviations at 0, sigma_r at 0.6.
  d <- s$data; d$bias_adj_y <- rep(1, d$n_year); p <- m$par; p$rdev_y[] <- 0; p$log_sigma_r <- log(sigma)
  sec1 <- system.time(first <- quiet(opal_fit(opal_obj(d, p, m$map), newton_steps = 3L, check = FALSE)))[[3]]
  cat(r, "first fit", round(sec1), "s, convergence", first$fit$opt$convergence, "\n")
  for (method in c("update", "ss3")) { file <- file.path(out, sprintf("r%03d_%s.csv", r, method)); if (file.exists(file)) next
    sec <- system.time(z <- tryCatch(quiet(opal_tune_sigma_r(first, method, max_refits = 40, check = FALSE)), error = identity))[[3]]
    ok <- inherits(z, "opal_obj"); g <- if (ok) z$fit$diagnostics$sigma_r_tuning else list(path = z$path); q <- if (ok) opal_report(z)
    x <- data.frame(sigma_true = sigma, rep = r, method = method, outcome = if (ok) "settled" else class(z)[1], sigma = if (ok) g$sigma_r else NA,
      last = c(tail(g$path$sigma_r, 1), NA)[1], se_ls = if (ok) g$se_log_sigma_r else NA, n_refits = NROW(g$path), n_all = if (ok) g$n_refits else NA, approximate_se = if (ok) g$approximate_se else NA, B0 = if (ok) q$B0 else NA,
      depl = if (ok) tail(q$static_depletion_y, 1) else NA, B0_true = truth$B0, depl_true = tail(truth$static_depletion_y, 1),
      sec = sec, sec_first = sec1, several = if (ok) g$several else NA, why = if (ok) "" else conditionMessage(z))
    write.csv(x, file, row.names = FALSE); cat(r, method, x$outcome, signif(x$last, 4), x$n_refits, round(sec), "s", x$why, "\n") } }
