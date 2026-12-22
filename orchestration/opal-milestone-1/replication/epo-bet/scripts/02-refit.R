# #320 epo-bet, step 2: refit O2 through opal_setup() and through the legacy route from the
# SAME starts as the stored fit: (a) the converter's default start (stored end point:
# objective 6181, `o2_starts` row "start") and (b) its jitter_2 start (the stored O2, 6169.8).
# Needs $EPO320_TMP/prep.rds from 02a. Run: R --no-init-file -f 02-refit.R  (about 10 min)
.libPaths(c(Sys.getenv("OPAL_LIB", "/opt/opal-320-lib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
root = "/home/user/opal-sandbox"; tmp = Sys.getenv("EPO320_TMP", "/tmp/epo320")
rep_dir = file.path(root, "orchestration/opal-milestone-1/replication/epo-bet"); tabs = file.path(rep_dir, "tables")
invisible(sapply(list.files(file.path(root, "shared/ss3-to-opal"), "\\.[Rr]$", full.names = TRUE), source))
quiet = function(expr) suppressMessages(suppressWarnings(expr))
prep = readRDS(file.path(tmp, "prep.rds")); stored = readRDS(file.path(root, "case-studies/epo-bet/vignettes/data/epo-bet-opal-fits.rds"))$O2
cal = list(first_year = 1975, dt = 0.25)
# the converter's fit_opal(): opal_fit (3 passes) + Newton polish; same for both routes
fit_opal = function(x, start = NULL) {
  fit = opal_fit(x, n_passes = 3L, check = FALSE, start = start, control = list(eval.max = 1e5, iter.max = 1e5))
  obj = opal_rtmb(fit, fresh = TRUE); opt = fit$fit$opt
  pol = tryCatch(ss3_newton_polish(obj, opt$par), error = function(e) NULL); b = x$bounds
  if (is.null(pol) || !is.finite(pol$objective) || pol$objective > opt$objective + 1e-8 || any(pol$par < b$lower | pol$par > b$upper)) {
    g = obj$gr(opt$par); pol = list(par = opt$par, objective = opt$objective, max_gradient = max(abs(g)))
  }
  opt$par = setNames(pol$par, names(opt$par)); opt$objective = pol$objective
  fit = opal_attach_fit(fit, opt, check = TRUE, check_args = list(gradient_tolerance = 1e-4))
  attr(fit, "max_gradient") = pol$max_gradient; fit
}
leg0 = prep$o2   # legacy object at the default start (converter's bounds, map)
cfg = opal_from_legacy(prep$data, cal, prep$p_start, prep$map, bounds = prep$bounds, random = leg0$random, phases = leg0$phases) |> quiet()
new0 = opal_obj(opal_setup(cfg) |> quiet())
cat("start objective legacy / setup:", opal_rtmb(opal_build(leg0), fresh = TRUE)$fn(opal_rtmb(opal_build(leg0), fresh = TRUE)$par),
    opal_rtmb(opal_build(new0), fresh = TRUE)$fn(opal_rtmb(opal_build(new0), fresh = TRUE)$par), "\n")
t = function(expr) { s = proc.time()[["elapsed"]]; v = expr; attr(v, "sec") = proc.time()[["elapsed"]] - s; v }
fits_file = file.path(tmp, "fits.rds")
fits = if (file.exists(fits_file)) readRDS(fits_file) else list()
if (!length(fits)) {
fits$leg_default = t(quiet(fit_opal(leg0))); fits$new_default = t(quiet(fit_opal(new0)))
  jit = opal_jitter(fits$leg_default, n = 6, scale = 0.05, seed = 11, around = "fit", include_start = FALSE)
fits$leg_jit2 = t(quiet(fit_opal(leg0, start = jit["jitter_2"]))); fits$new_jit2 = t(quiet(fit_opal(new0, start = jit["jitter_2"])))
saveRDS(fits, fits_file)
}
summ = function(fit) {
  fit = opal_check(fit); r = opal_report(fit); v = fit$validation$fit; o = fit$fit$opt; g = opal_rtmb(fit, fresh = TRUE)$gr(o$par)
  c(objective = o$objective, max_gradient = max(abs(g)), n_par = length(o$par), B0 = r$B0,
    ssb_first = r$spawning_biomass_y[1], ssb_last = tail(r$spawning_biomass_y, 1), dep_last = tail(r$static_depletion_y, 1),
    max_hrate = max(r$hrate_ysa), check_passes = as.numeric(isTRUE(v$passes)),
    n_at_bounds = length(v$metrics$at_bounds$parameter %||% 0L), positive_hessian = as.numeric(isTRUE(v$metrics$positive_hessian)))
}
cat("report names:", paste(names(opal_report(stored)), collapse = ", "), "\n")
res = rbindlist(c(list(as.data.table(c(list(fit = "stored O2 (jitter_2)"), as.list(summ(stored))))),
  lapply(names(fits), function(n) as.data.table(c(list(fit = n), as.list(summ(fits[[n]])), list(seconds = attr(fits[[n]], "sec")))))), fill = TRUE)
fwrite(res, file.path(tabs, "02-refit.csv")); print(res, width = 200)
# trajectories and parameters
rp = function(f) { r = opal_report(f); list(ssb = r$spawning_biomass_y, dep = r$static_depletion_y, hr = r$hrate_ysa) }
cmp = function(a, b, nm) { x = rp(a); y = rp(b); pa = a$fit$opt$par; pb = b$fit$opt$par
  data.table(pair = nm, par_maxdiff = max(abs(unname(pa) - unname(pb))), ssb_maxreldiff = max(abs(x$ssb / y$ssb - 1)),
    dep_maxreldiff = max(abs(x$dep / y$dep - 1)), hrate_maxabsdiff = max(abs(x$hr - y$hr)), obj_diff = a$fit$opt$objective - b$fit$opt$objective) }
cmps = rbind(cmp(fits$new_default, fits$leg_default, "setup vs legacy, default start"), cmp(fits$new_jit2, fits$leg_jit2, "setup vs legacy, jitter_2 start"),
  cmp(fits$new_jit2, stored, "setup (jitter_2) vs stored O2"), cmp(fits$new_default, fits$new_jit2, "ridge: default-start end point vs jitter_2 end point (setup)"))
fwrite(cmps, file.path(tabs, "02-comparisons.csv")); print(cmps, width = 200)
cat("status line of the checks:\n"); for (n in names(fits)) { v = opal_check(fits[[n]])$validation$fit; cat(n, "passes:", isTRUE(v$passes), "\n"); str(v$metrics[c("at_bounds","positive_hessian")], max.level = 2) }
