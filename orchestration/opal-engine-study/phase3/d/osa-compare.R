# Worker D: OSA residuals and the refit of the simulated data, recommended combination against options off.
D <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d/output"
a <- readRDS(file.path(D, "osa-sim-trunc32-off.rds")); b <- readRDS(file.path(D, "osa-sim-trunc32-rec.rds"))
ra <- a$osa$derived$osa$result$residuals; rb <- b$osa$derived$osa$result$residuals
cat("rows", nrow(ra), nrow(rb), "; finite", sum(is.finite(ra$residual)), sum(is.finite(rb$residual)), "\n")
ok <- is.finite(ra$residual) & is.finite(rb$residual)
cat("max |residual difference|", max(abs(ra$residual[ok] - rb$residual[ok])), "; same NA pattern", identical(is.na(ra$residual), is.na(rb$residual)), "\n")
print(a$osa$derived$osa$result$summary); print(b$osa$derived$osa$result$summary)
cat("simulated cpue identical:", identical(a$sim$cpue_log_obs, b$sim$cpue_log_obs), " lf max diff:", max(abs(a$sim$lf_obs_flat - b$sim$lf_obs_flat)), "\n")
print(rbind(off = unlist(a$res[c("fit_objective", "fit_iter", "fit_maxgrad", "fit_s", "B0", "dep", "osa_s", "osa_load", "refit_objective", "refit_iter", "refit_maxgrad", "refit_B0", "refit_dep")]),
            rec = unlist(b$res[c("fit_objective", "fit_iter", "fit_maxgrad", "fit_s", "B0", "dep", "osa_s", "osa_load", "refit_objective", "refit_iter", "refit_maxgrad", "refit_B0", "refit_dep")])))
cat("runtime proto (rec):", b$res$runtime_proto, "\n")
