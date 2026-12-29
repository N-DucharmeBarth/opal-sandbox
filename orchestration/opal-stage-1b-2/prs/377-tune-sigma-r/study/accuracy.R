# How far the answers are from the exact ones: the first data sets of each case
# again with a tolerance 100 times smaller. Rscript accuracy.R <reps> <worker> <workers>;
# $STUDY_DIR as in run-package.R, $STUDY_OUT its csv files.
source(file.path(Sys.getenv("STUDY_DIR"), "lib.R")); a <- as.integer(commandArgs(TRUE))
jobs <- expand.grid(info = c(1, .1), sigma = c(.3, .6, .9), rep = seq_len(a[1])); jobs <- jobs[seq_len(nrow(jobs)) %% a[3] == a[2] %% a[3], ]
quiet <- function(x) suppressWarnings(suppressMessages(x)); m <- load_opaka(); osim <- make_obj(m, m$data, m$par)
for (i in seq_len(nrow(jobs))) { j <- jobs[i, ]
  s <- simulate_rep(m, osim, j$sigma, j$info, seed = 1e5 * j$sigma * 10 + j$rep)
  usual <- read.csv(file.path(Sys.getenv("STUDY_OUT"), sprintf("s%g_i%g_r%03d.csv", j$sigma, j$info, j$rep)))
  d <- s$data; d$bias_adj_y <- rep(1, d$n_year); d$init_bias_adj_a <- rep(1, d$n_age)
  p <- m$par; p$rdev_y[] <- 0; p$init_rdev_a[] <- 0; p$log_sigma_r <- log(.6)
  first <- quiet(opal_fit(opal_obj(d, p, m$map), newton_steps = 5L, check = FALSE))
  for (method in c("update", "ss3")) { u <- usual$sigma[usual$method == method]
    z <- tryCatch(quiet(opal_tune_sigma_r(first, method, start = min(max(u * 1.1, .05), 3), tolerance = 1e-5, max_refits = 60, check = FALSE)), error = identity)
    x <- if (inherits(z, "opal_obj")) z$fit$diagnostics$sigma_r_tuning$sigma_r else NA
    cat(j$sigma, j$info, j$rep, method, u, x, signif(log(u / x), 2), "\n"); flush(stdout()) } }
