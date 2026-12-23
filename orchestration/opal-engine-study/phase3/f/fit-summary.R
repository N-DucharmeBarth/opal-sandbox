# F: trace summary of the two io-yft Laplace fits (objective against gradient calls and wall time)
d <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/f/output"
for (nm in c("fit-pope_cap_scalar", "fit-baranov_lean-warm")) {
  x <- readRDS(file.path(d, sprintf("fit-ioyft-%s.rds", nm))); tr <- x$trace; r <- x$res
  cat("==", nm, ": gradient calls", nrow(tr), " last t", round(tail(tr[, "t"], 1)), "s, objective", format(tail(tr[, "f"], 1), nsmall = 3), " max grad", signif(tail(tr[, "maxg"], 1), 3), "\n")
  i <- unique(c(1, seq(5, nrow(tr), by = 5), nrow(tr)))
  print(data.frame(call = i, t_s = round(tr[i, "t"]), objective = round(tr[i, "f"], 4), maxgrad = signif(tr[i, "maxg"], 3), load = tr[i, "load"]), row.names = FALSE)
  if (!is.null(r)) print(unlist(r[c("pen_objective", "lap_s", "lap_objective", "lap_iter", "lap_msg", "lap_fn_calls", "lap_gr_calls", "final_objective", "final_maxgrad", "B0", "depletion_final", "sigma_r", "total_s")]))
}
