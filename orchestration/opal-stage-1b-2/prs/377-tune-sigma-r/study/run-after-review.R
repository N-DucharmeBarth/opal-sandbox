# opal_tune_sigma_r() on the study's Opakapaka data sets (#377).
# Rscript run-package.R <from> <to> <worker> <workers>, with lib.R of the study in
# $STUDY_DIR; one file per data set in $STUDY_OUT, so a stopped run continues.
source(file.path(Sys.getenv("STUDY_DIR"), "lib.R")); a <- as.integer(commandArgs(TRUE))
out <- Sys.getenv("STUDY_OUT"); dir.create(out, FALSE, TRUE)
jobs <- expand.grid(info = c(1, .1), sigma = c(.3, .6, .9), rep = a[1]:a[2])
jobs <- jobs[(jobs$sigma == .3 & jobs$info == .1) | jobs$rep <= 2, ]
jobs <- jobs[seq_len(nrow(jobs)) %% a[4] == a[3] %% a[4], ]
quiet <- function(x) suppressWarnings(suppressMessages(x))
m <- load_opaka(); osim <- make_obj(m, m$data, m$par)
for (i in seq_len(nrow(jobs))) {
  j <- jobs[i, ]; file <- file.path(out, sprintf("s%g_i%g_r%03d.csv", j$sigma, j$info, j$rep))
  if (file.exists(file)) next
  s <- simulate_rep(m, osim, j$sigma, j$info, seed = 1e5 * j$sigma * 10 + j$rep)
  truth <- osim$report(full_par(m, osim, s$par))
  # The study's start: b = 1, deviations at 0, sigma_r fixed at 0.6.
  d <- s$data; d$bias_adj_y <- rep(1, d$n_year); d$init_bias_adj_a <- rep(1, d$n_age)
  p <- m$par; p$rdev_y[] <- 0; p$init_rdev_a[] <- 0; p$log_sigma_r <- log(.6)
  first <- quiet(opal_fit(opal_obj(d, p, m$map), newton_steps = 5L, check = FALSE))
  one <- function(method) {
    sec <- system.time(z <- tryCatch(quiet(opal_tune_sigma_r(first, method, max_refits = 60, check = FALSE)),
                                     error = identity))[[3]]
    ok <- inherits(z, "opal_obj")
    r <- if (ok) z$fit$diagnostics$sigma_r_tuning else list(path = z$path)
    q <- if (ok) opal_report(z)
    data.frame(sigma_true = j$sigma, info = j$info, rep = j$rep, method = method,
      outcome = if (ok) "settled" else class(z)[1], sigma = if (ok) r$sigma_r else NA,
      last = tail(r$path$sigma_r, 1),
      approximate_se = if (ok) r$approximate_se else NA, se_ls = if (ok) r$se_log_sigma_r else NA, n_refits = NROW(r$path),
      B0 = if (ok) q$B0 else NA, depl = if (ok) tail(q$static_depletion_y, 1) else NA,
      B0_true = truth$B0, depl_true = tail(truth$static_depletion_y, 1), sec = sec,
      several = if (ok) r$several else NA, why = if (ok) "" else conditionMessage(z)) }
  x <- rbind(one("update"), one("ss3")); write.csv(x, file, row.names = FALSE)
  cat(basename(file), x$outcome, signif(x$last, 3), x$n_refits, round(x$sec), "\n"); gc(FALSE)
}
