OUT <- "/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/output"
runs <- list(c("1: 8 terminal rdev = 0", "(d)", "W engine", "31-stage1-d"), c("2: + par_sel[16],[19] fixed", "(e) quasi-Newton", "reduced", "31-stage2-e"), c("3: + sigma_R = 0.6", "(e) quasi-Newton", "reduced", "31-stage3-e"),
  c("2: + par_sel[16],[19] fixed", "(d)", "reduced", "31-stage2-d"), c("3: + sigma_R = 0.6", "(d)", "reduced", "31-stage3-d"), c("3: + sigma_R = 0.6", "default (unscaled)", "reduced", "31-stage3-default"))
for (r in runs) { f <- file.path(OUT, paste0(r[4], "-trajectory.csv")); if (!file.exists(f)) next; x <- read.csv(f); n <- nrow(x); l <- x[n, ]; b <- x[which.min(x$objective_best), ]
  cat(sprintf("| %s | %s | %s | %d / %d | %.0f s | %.1f-%.1f | %.3f | %.3g | %.3f |\n", r[1], r[2], r[3], l$ng, l$nf, l$sec, min(x$load), max(x$load), min(x$objective_best), l$maxgr, exp(l$log_sigma_r))) }
