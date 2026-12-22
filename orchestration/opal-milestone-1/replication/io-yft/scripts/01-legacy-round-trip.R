# Step 1: legacy round trip for each stored fit.
# opal_from_legacy() -> opal_setup() -> opal_obj(setup), against opal_obj() on the
# stored data/parameters/map (the 0.2.0 path): identical data, parameters, map,
# objective and gradient at the stored estimates.
source(file.path(this.path::this.dir(), "00-common.R"))
res = list()
for (id in names(stored_fits)) {
  x = load_stored(id)
  est = x$fit$parameters                     # stored estimates, as a parameter list
  cat("\n==", id, "\n")
  direct = suppressWarnings(opal_obj(x$data, est, x$map, random = x$random, bounds = x$bounds,
                                     control = x$control, phases = x$phases))
  cfg = opal_from_legacy(x$data, calendar, est, x$map, bounds = x$bounds, random = x$random,
                         phases = x$phases)
  setup = opal_setup(cfg)
  viasetup = suppressWarnings(opal_obj(setup, control = x$control))
  # inputs
  inp = function(o) list(data = o$data, parameters = o$parameters, map = o$map)
  a = inp(direct); b = inp(viasetup)
  # engine objects
  ra = suppressWarnings(opal_rtmb(direct)); rb = suppressWarnings(opal_rtmb(viasetup))
  pa = ra$par; pb = rb$par
  ga = fn_gr(ra, pa); gb = fn_gr(rb, pb)
  # at the stored optimum from the fit
  res[[id]] = data.table(fit = id,
    data_identical = identical(a$data, b$data), parameters_identical = identical(a$parameters, b$parameters),
    map_identical = identical(a$map, b$map), par_identical = identical(pa, pb),
    fn_direct = ga$fn, fn_setup = gb$fn, fn_identical = identical(ga$fn, gb$fn),
    max_abs_gr_direct = max(abs(ga$gr)), max_abs_gr_diff = max(abs(ga$gr - gb$gr)),
    gr_identical = identical(ga$gr, gb$gr), stored_objective = x$fit$opt$objective,
    fn_vs_stored = ga$fn - x$fit$opt$objective, n_par = length(pa))
  print(res[[id]])
  for (n in c("data","parameters","map")) if (!identical(a[[n]], b[[n]])) {
    cat("  not identical:", n, "\n"); print(all.equal(a[[n]], b[[n]]))
  }
}
res = rbindlist(res); fwrite(res, file.path(out_dir, "01-legacy-round-trip.csv"))
