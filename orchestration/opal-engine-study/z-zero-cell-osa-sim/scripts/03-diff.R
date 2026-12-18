# Task 1 results: differences between the settings written by 02-compare.R.
OUT <- "/home/user/wt-z/orchestration/opal-engine-study/z-zero-cell-osa-sim/output"
base <- readRDS(file.path(OUT, "02-compare-base.rds")); off <- readRDS(file.path(OUT, "02-compare-patched-off.rds")); on <- readRDS(file.path(OUT, "02-compare-patched-on.rds"))
rel <- function(a, b) abs(a - b) / max(abs(a), 1e-300)
rows <- list()
for (cs in c("DM", "MN", "MN0")) for (cmp in list(c("base", "patched-on"), c("base", "patched-off"), c("patched-off", "patched-on"))) {
  A <- list(base = base, "patched-off" = off, "patched-on" = on)[[cmp[1]]][[cs]]; B <- list(base = base, "patched-off" = off, "patched-on" = on)[[cmp[2]]][[cs]]
  osa_d <- max(abs(A$osa$residual - B$osa$residual), na.rm = TRUE)
  sim_same <- identical(A$sim, B$sim); sim_d <- max(unlist(Map(function(a, b) max(abs(a - b)), A$sim, B$sim)))
  rows[[length(rows) + 1]] <- data.frame(case = cs, a = cmp[1], b = cmp[2], fn_rel_opt = rel(A$fn_p, B$fn_p), fn_rel_pert = rel(A$fn_q, B$fn_q),
    gr_rel_opt = max(abs(A$gr_p - B$gr_p)) / max(abs(A$gr_p)), gr_rel_pert = max(abs(A$gr_q - B$gr_q)) / max(abs(A$gr_q)), gr_max_abs_opt = max(abs(A$gr_p)),
    osa_maxabs = osa_d, osa_n = sum(is.finite(A$osa$residual)), sim_identical = sim_same, sim_maxabs = sim_d)
}
d <- do.call(rbind, rows); write.csv(d, file.path(OUT, "03-diff.csv"), row.names = FALSE); options(width = 200); print(d, digits = 4)
for (cs in c("DM", "MN", "MN0")) { cat("\n", cs, "obj names simulated:", paste(on[[cs]]$sim_names, collapse = ","), "\n"); print(on[[cs]]$osa_summary[, c("dataset", "family", "source", "excluded", "failures")][1:3, ]); cat("osa messages:", on[[cs]]$osa_msg, "\n") }
