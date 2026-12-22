# #320 npo-swo: why does the verb-built B7 refit end 1.6 units above the stored O2?
# Variants: C verb default start and bounds; B verb default start, stored-fit bounds;
# A stored estimates as start, stored-fit bounds. Needs /tmp/hr320/npo-swo-step1.rds (03b).
.libPaths(c(Sys.getenv("OPAL_LIB", "/opt/opal-320-lib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
root = "/home/user/opal-sandbox"; tabs = file.path(root, "orchestration/opal-milestone-1/replication/npo-swo/tables")
s = readRDS("/tmp/hr320/npo-swo-step1.rds"); quiet = function(e) suppressMessages(suppressWarnings(e))
f = readRDS(file.path(root, "case-studies/npo-swo/vignettes/data/npo-swo-opal-fits.rds"))$O2
fleet_map = c(setNames(s$short[seq_along(s$fisheries)], sprintf("fleet_%02d", seq_along(s$fisheries))), fleet_30 = "S6")
index_map = setNames(s$idx_names, paste0("index_", seq_along(s$idx_names)))
pl = as.data.table(quiet(opal_from_legacy(f$data, list(first_year = 1975, dt = 1), f$fit$parameters, f$map, bounds = f$bounds))$parameters)
rn = function(x, m) ifelse(x %in% names(m), m[x], x)
pl[, `:=`(version = rn(version, c(fleet_map, index_map)), target = rn(target, c(fleet_map, index_map)))]
pl[quantity == "selectivity_age" & index == 1, init := init + 1]
key = c("quantity", "parameter", "version", "target", "group", "index")
pl[, k := do.call(paste, c(.SD, sep = "|")), .SDcols = key]
variant = function(use_init, use_bounds) {
  pv = as.data.table(s$cfg$parameters); pv[, k := do.call(paste, c(.SD, sep = "|")), .SDcols = key]
  m = match(pv$k, pl$k); hit = !is.na(m) & !(pv$quantity %in% c("natural_mortality","maturity","fecundity","weight","spawning_potential","length_weight"))
  if (use_init) pv[hit, init := pl$init[m[hit]]]
  if (use_bounds) pv[hit, `:=`(lower = pl$lower[m[hit]], upper = pl$upper[m[hit]])]
  pv[, k := NULL]; cfg = s$cfg; cfg$parameters = as.data.frame(pv)
  ob = opal_obj(quiet(opal_setup(cfg)))
  t = system.time(fit <- quiet(opal_fit(ob, newton_steps = 5L, check = TRUE)))[["elapsed"]]
  v = fit$validation$fit; o = fit$fit$opt
  data.table(objective = o$objective, max_gradient = max(abs(opal_rtmb(fit, fresh = TRUE)$gr(o$par))), n_at_bounds = length(v$metrics$at_bounds$parameter %||% 0L),
             check_passes = isTRUE(v$passes), seconds = t, B0 = opal_report(fit)$B0)
}
res = rbind(cbind(variant = "C verb default start, verb default bounds", variant(FALSE, FALSE)),
            cbind(variant = "B verb default start, stored-fit bounds", variant(FALSE, TRUE)),
            cbind(variant = "A stored estimates as start, stored-fit bounds", variant(TRUE, TRUE)))
print(res); fwrite(res, file.path(tabs, "03-verb-refit-diagnosis.csv"))
# bounds: verb defaults against the stored fit's, estimated selectivity rows that differ
pv = as.data.table(s$cfg$parameters); pv[, k := do.call(paste, c(.SD, sep = "|")), .SDcols = key]
m = match(pv$k, pl$k); d = pv[!is.na(m) & estimate == TRUE, .(quantity, version, parameter, index, lower_verb = lower, upper_verb = upper,
  lower_stored = pl$lower[m[!is.na(m) & pv$estimate == TRUE]], upper_stored = pl$upper[m[!is.na(m) & pv$estimate == TRUE]],
  start_verb = init, start_stored = pl$init[m[!is.na(m) & pv$estimate == TRUE]])]
dd = d[abs(lower_verb - lower_stored) > 1e-6 * pmax(1, abs(lower_stored)) | abs(upper_verb - upper_stored) > 1e-6 * pmax(1, abs(upper_stored))]
cat("estimated rows:", nrow(d), " with different bounds:", nrow(dd), "\n"); print(dd[, .N, by = .(quantity, parameter)])
fwrite(dd, file.path(tabs, "03-verb-vs-stored-bounds.csv"))
