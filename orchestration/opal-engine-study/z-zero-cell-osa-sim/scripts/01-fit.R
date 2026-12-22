# Fit the three cases once with the unpatched library; cache the optima (named par vector, objective).
source("/home/user/wt-z/orchestration/opal-engine-study/z-zero-cell-osa-sim/scripts/00-common.R")
res <- list()
for (cs in CASES) {
  cf <- file.path(CACHE, paste0("opt-", cs, ".rds")); if (file.exists(cf)) next
  t <- system.time(fit <- suppressWarnings(opal_fit(build_x(cs), newton_steps = 0L)))
  o <- fit$fit$opt; saveRDS(list(par = o$par, objective = o$objective, convergence = o$convergence, sec = t[["elapsed"]]), cf)
  cat(cs, "objective", o$objective, "conv", o$convergence, "sec", t[["elapsed"]], "\n"); flush.console()
}
