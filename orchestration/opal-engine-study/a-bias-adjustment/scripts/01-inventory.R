# Task 1: bias_adj_y and sigma_R used by each model
source("/home/user/wt-a/orchestration/opal-engine-study/a-bias-adjustment/scripts/00-common.R")
rows <- list(); keep <- list()
for (nm in c("io-yft", "io-yft-c2", "opaka", "npo-swo", "epo-bet")) {
  m <- model_inputs(nm); b <- m$data$bias_adj_y
  sr <- m$parameters$log_sigma_r; est <- !("log_sigma_r" %in% names(m$map)) || !all(is.na(m$map$log_sigma_r))
  rdv <- m$parameters$rdev_y
  rows[[nm]] <- data.frame(model = nm, n_rdev = length(rdv), n_bias = length(b), min = if (length(b)) min(b) else NA, mean = if (length(b)) mean(b) else NA,
    max = if (length(b)) max(b) else NA, n_below1 = if (length(b)) sum(b < 1 - 1e-9) else NA, sigma_r = exp(sr)[1], sigma_r_estimated_in_map = est,
    rdev_in_map = !("rdev_y" %in% names(m$map)) || any(!is.na(m$map$rdev_y)), n_par = length(pen_obj(m)$par))
  keep[[nm]] <- b
  cat(nm, "\n"); print(rows[[nm]]); print(round(head(b, 3), 3)); print(names(m$map))
}
inv <- do.call(rbind, rows); print(inv); saveRDS(list(table = inv, bias = keep), file.path(OUT, "01-inventory.rds"))
