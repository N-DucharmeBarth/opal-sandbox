# Usage: Rscript 03-cost-synth.R <m> <basis ar5|ar9|spl> <r>   -- S's mirror-tiled model, k = 256 m, cost at fixed parameters
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p1-reduced-rank/scripts/00-common.R")
Sys.setenv(OPAL_LIB = "/home/user/p1-lib")
S <- "/home/user/opal-sandbox/orchestration/opal-engine-study/s-scaling/scripts/00-build.R"
invisible(capture.output(suppressMessages(source(S))))
a <- commandArgs(TRUE); m <- as.integer(a[1]); type <- a[2]; r <- as.integer(a[3]); set.seed(1)
cf <- sprintf("/tmp/claude-0/s/779657093568/scratchpad/syn-x-%d.rds", m)   # cache of the simulated model inputs (simulation needs a full-rank build)
x <- if (file.exists(cf)) readRDS(cf) else { y <- simulate_obs(build_tiled(m)); saveRDS(y, cf); y }; k <- 256L * m; stopifnot(length(x$parameters$rdev_y) == k)
B <- make_basis(type, k, r); x <- with_basis(x, B, project(B, x$parameters$rdev_y))
cost_measure(x, sprintf("syn-%04d-%s-%03d", k, type, r), reps_outer = 2L)
