# #320 npo-swo, step 1: legacy round trip for every stored fit.
# opal_from_legacy() -> opal_setup() -> opal_obj(); compare with the legacy
# opal_obj() at the stored estimates. Run: R --no-init-file -f 01-legacy-roundtrip.R
.libPaths(c(Sys.getenv("OPAL_LIB", "/opt/opal-320-lib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
root = "/home/user/opal-sandbox"
source(file.path(root, "shared/ss3-to-opal/opal-contract.R"))
out = file.path(root, "orchestration/opal-milestone-1/replication/npo-swo/tables"); dir.create(out, FALSE, TRUE)
rows = list(); keep = list()
for (sfx in c("", "-sexavg")) {
  fits = readRDS(file.path(root, sprintf("case-studies/npo-swo/vignettes/data/npo-swo-opal-fits%s.rds", sfx)))
  for (n in names(fits)) {
    id = paste0(n, sfx); f = fits[[n]]; r = list(fit = id, n_season = f$data$n_season, min_age = f$data$min_age)
    r$contract = tryCatch({check_opal_contract(f); "v6"}, error = function(e) "not v6")
    if (f$data$n_season > 1) { r$status = "gap: n_season > 1 (out of scope)"; rows[[id]] = r; next }
    msgs = character()
    res = withCallingHandlers(tryCatch({
      cal = list(first_year = 1975, dt = 1)
      cfg = opal_from_legacy(f$data, cal, f$fit$parameters, f$map, bounds = f$bounds, random = f$random, phases = f$phases)
      setup = opal_setup(cfg); ao = opal_obj(setup)
      lo = opal_obj(f$data, f$fit$parameters, f$map, bounds = f$bounds, random = f$random)
      obj = opal_rtmb(opal_build(ao), fresh = TRUE); leg = opal_rtmb(opal_build(lo), fresh = TRUE)
      p = leg$par; 
      r$obj_legacy = leg$fn(p); r$obj_new = obj$fn(obj$par)
      r$par_identical = isTRUE(all.equal(unname(p), unname(obj$par), tolerance = 0))
      r$obj_diff = r$obj_new - r$obj_legacy
      gl = leg$gr(p); gn = obj$gr(obj$par)
      r$gr_maxdiff = max(abs(gl - gn)); r$gr_max = max(abs(gn))
      r$data_identical = identical(ao$data, f$data)
      r$params_identical = identical(ao$parameters, f$fit$parameters)
      r$map_identical = identical(ao$map, f$map)
      r$data_diff = paste(setdiff(names(f$data), names(ao$data)), collapse = ",")
      r$data_neq = paste(Filter(function(k) !identical(ao$data[[k]], f$data[[k]]), intersect(names(f$data), names(ao$data))), collapse = ",")
      r$status = "ok"; keep[[id]] = list(cfg = cfg, setup = setup)
      r
    }, error = function(e) { r$status = paste("error:", conditionMessage(e)); r }),
    message = function(m) { msgs <<- c(msgs, trimws(conditionMessage(m))); invokeRestart("muffleMessage") })
    res$messages = paste(unique(msgs), collapse = " | "); rows[[id]] = res
    str(res)
  }
}
tab = rbindlist(rows, fill = TRUE); fwrite(tab, file.path(out, "01-legacy-roundtrip.csv")); print(tab)
