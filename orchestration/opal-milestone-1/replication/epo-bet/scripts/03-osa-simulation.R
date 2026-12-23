# #320 epo-bet, step 4: OSA residuals on the setup refits and one simulated data set refitted.
# Needs $EPO320_TMP/fits.rds from 02-refit.R. Run: R --no-init-file -f 03-osa-simulation.R (about 5 min)
.libPaths(c(Sys.getenv("OPAL_LIB", "/opt/opal-320-lib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
root = "/home/user/opal-sandbox"; tmp = Sys.getenv("EPO320_TMP", "/tmp/epo320")
rep_dir = file.path(root, "orchestration/opal-milestone-1/replication/epo-bet"); tabs = file.path(rep_dir, "tables"); figs = file.path(rep_dir, "figures")
quiet = function(expr) suppressMessages(suppressWarnings(expr))
fits = readRDS(file.path(tmp, "fits.rds")); out = list(); simrows = list()
for (id in c("new_jit2", "new_default")) {
  fn = fits[[id]]; cat("==", id, "\n")
  osa = withCallingHandlers(opal_osa(fn), message = function(m) { cat("opal_osa message:", conditionMessage(m)); invokeRestart("muffleMessage") })
  o = opal_derived(osa, "osa"); print(names(o))
  s = as.data.table(o$summary %||% o$datasets); s[, fit := id]; out[[id]] = s; fwrite(s, file.path(tabs, sprintf("03-osa-%s.csv", id)))
  if (id == "new_jit2") { png(file.path(figs, "osa-sdnr-O2.png"), 1000, 700, res = 110); print(plot_osa_sdnr(osa)); dev.off() }
  # one simulated data set, put back through the engine route (internal level), refitted
  obj = opal_rtmb(fn, fresh = TRUE); set.seed(11); sim = obj$simulate(); d2 = fn$data
  cat("sim fields used:", paste(intersect(names(sim), c("cpue_log_obs", "lf_obs_flat")), collapse = ","), "\n")
  res = tryCatch({
    d2$cpue_data$value = exp(sim$cpue_log_obs)
    d2$lf_obs_flat = as.numeric(sim$lf_obs_flat); d2$lf_obs_ints = as.integer(round(sim$lf_obs_flat))
    f2 = quiet(opal_fit(opal_update(fn, data = d2), newton_steps = 5L, check = FALSE))
    r2 = opal_report(f2); r1 = opal_report(fn)
    data.table(fit = id, sim_objective = f2$fit$opt$objective, B0_rel = r2$B0 / r1$B0 - 1,
               dep_rel = tail(r2$static_depletion_y, 1) / tail(r1$static_depletion_y, 1) - 1, note = "")
  }, error = function(e) data.table(fit = id, sim_objective = NA, B0_rel = NA, dep_rel = NA, note = conditionMessage(e)))
  print(res); simrows[[id]] = res
}
fwrite(rbindlist(simrows), file.path(tabs, "03-simulation.csv"))
