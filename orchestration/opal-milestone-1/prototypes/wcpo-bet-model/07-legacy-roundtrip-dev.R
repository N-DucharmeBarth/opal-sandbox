# On opal dev: do the SC22 bigeye fits go through #242's legacy preset unchanged
# (adapter identity, objective at the stored estimates)?
suppressPackageStartupMessages(library(opal))
cat("opal", as.character(packageVersion("opal")), "\n")
cache <- "/home/user/opal-documentation/assets/cached/bet"
cands <- list(
  retained15 = readRDS(file.path(cache, "bet_reweight_directional_moderate", "wf_index_results.rds"))[[1]],
  agg6_dw0p1 = readRDS(file.path(cache, "agg6_dw0p1", "agg6_result.rds"))$result)
for (nm in names(cands)) {
  r <- cands[[nm]]; f <- r$fit
  cat("\n==", nm, "\n")
  # The SC22 lists carry two extra elements (the raw long LF/WF tables); drop them.
  extra <- intersect(c("wcpo_bet_lf", "wcpo_bet_wf"), names(f$data)); d <- f$data[setdiff(names(f$data), extra)]
  cat("dropped extra data elements:", extra, "\n")
  cfg <- tryCatch(opal_from_legacy(d, list(first_year = 1952, dt = 0.25), r$par_list, f$map), error = function(e) e)
  if (inherits(cfg, "error")) { cat("opal_from_legacy ERROR:", conditionMessage(cfg), "\n"); next }
  out <- tryCatch(opal:::.opal_adapter(cfg), error = function(e) e)
  if (inherits(out, "error")) { cat("adapter ERROR:", conditionMessage(out), "\n"); next }
  cat("adapter identical data/parameters/map:", identical(out$data, d), identical(out$parameters, r$par_list), identical(out$map, f$map), "\n")
  if (!identical(out$data, d)) { k <- names(d)[!mapply(identical, d[names(d)], out$data[names(d)])]; cat("  differing data:", k, "\n") }
  o <- opal_obj(data = out$data, parameters = out$parameters, map = out$map); ob <- opal_rtmb(o, fresh = TRUE)
  cat("objective at stored estimates via legacy preset:", format(ob$fn(ob$par), digits = 12), " stored", format(r$opt$objective, digits = 12), "\n")
}
