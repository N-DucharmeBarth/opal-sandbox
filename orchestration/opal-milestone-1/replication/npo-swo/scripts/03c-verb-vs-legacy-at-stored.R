# #320 npo-swo, step 3: the verb-built B7 configuration (03b) evaluated at the
# stored O2 / O2b estimates, which are copied into its parameter table by name
# (legacy fleet_k -> the verb fleet, index_k -> the verb index; S6's peak shifts
# by one age class because the verb build's first age class is age 1).
# Needs /tmp/hr320/npo-swo-step1.rds from 03b. Run: R --no-init-file -f 03c-...R
.libPaths(c(Sys.getenv("OPAL_LIB", "/opt/opal-320-lib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
root = "/home/user/opal-sandbox"; tabs = file.path(root, "orchestration/opal-milestone-1/replication/npo-swo/tables")
s = readRDS(Sys.getenv("HR_STEP1", "/tmp/hr320/npo-swo-step1.rds"))
quiet = function(e) suppressMessages(suppressWarnings(e))
fits = readRDS(file.path(root, "case-studies/npo-swo/vignettes/data/npo-swo-opal-fits.rds"))
fleet_map = c(setNames(s$short[seq_along(s$fisheries)], sprintf("fleet_%02d", seq_along(s$fisheries))), fleet_30 = "S6")
index_map = setNames(s$idx_names, paste0("index_", seq_along(s$idx_names)))
rows = list()
for (id in c("O2", "O2b")) {
  f = fits[[id]]
  cfgl = quiet(opal_from_legacy(f$data, list(first_year = 1975, dt = 1), f$fit$parameters, f$map, bounds = f$bounds))
  pl = as.data.table(cfgl$parameters); pv = as.data.table(s$cfg$parameters)
  rn = function(x, m) ifelse(x %in% names(m), m[x], x)
  pl2 = copy(pl); pl2[, `:=`(version = rn(version, c(fleet_map, index_map)), target = rn(target, c(fleet_map, index_map)))]
  pl2[quantity == "selectivity_age" & parameter == "selectivity" & index == 1, init := init + 1]
  key = c("quantity", "parameter", "version", "target", "group", "index")
  pl2[, k := do.call(paste, c(.SD, sep = "|")), .SDcols = key]; pv[, k := do.call(paste, c(.SD, sep = "|")), .SDcols = key]
  m = match(pv$k, pl2$k)
  new = copy(pv); hit = !is.na(m) & new$estimate | (!is.na(m) & !new$estimate & new$quantity == "recruitment_deviation")
  # only copy rows that exist in both and are estimated parameters or the fixed deviations
  hit = !is.na(m) & !(new$quantity %in% c("natural_mortality","maturity","fecundity","weight","spawning_potential","length_weight"))
  new[hit, `:=`(init = pl2$init[m[hit]], lower = pmin(lower, pl2$lower[m[hit]]), upper = pmax(upper, pl2$upper[m[hit]]))]  # the legacy bounds widen the verb defaults
  unmatched = pv[is.na(m) & estimate == TRUE, .(quantity, parameter, version, target, index)]
  cfg2 = s$cfg; cfg2$parameters = as.data.frame(new[, k := NULL]); 
  setup = quiet(opal_setup(cfg2)); ob = opal_obj(setup)
  rt = opal_rtmb(opal_build(ob), fresh = TRUE)
  leg = opal_rtmb(opal_build(opal_obj(f$data, f$fit$parameters, f$map, bounds = f$bounds)), fresh = TRUE)
  rows[[id]] = data.table(fit = id, obj_verb_at_stored = rt$fn(rt$par), obj_legacy_at_stored = leg$fn(leg$par),
                          obj_diff = rt$fn(rt$par) - leg$fn(leg$par), max_gr_verb = max(abs(rt$gr(rt$par))), n_copied = sum(hit), n_estimated_unmatched = nrow(unmatched))
  print(rows[[id]]); if (nrow(unmatched)) print(unmatched)
}
fwrite(rbindlist(rows), file.path(tabs, "03-verb-vs-legacy-at-stored.csv"))
