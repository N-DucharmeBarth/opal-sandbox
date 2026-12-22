# #320 npo-swo, step 3 (continued): the verb-built B7 refit (03b) against the stored O2/O2b refit.
.libPaths(c(Sys.getenv("OPAL_LIB", "/opt/opal-320-lib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
root = "/home/user/opal-sandbox"; tabs = file.path(root, "orchestration/opal-milestone-1/replication/npo-swo/tables")
fit = suppressWarnings(readRDS(Sys.getenv("HR_FIT", "/tmp/hr320/npo-swo-fit.rds")))
old = readRDS(file.path(root, "case-studies/npo-swo/vignettes/data/npo-swo-opal-fits.rds"))
one = function(id, o) { o = opal_check(o); r = opal_report(o); v = o$fit$opt
  data.table(model = id, objective = v$objective, n_par = length(v$par), max_gradient = max(abs(opal_rtmb(o, fresh = TRUE)$gr(v$par))),
             B0 = r$B0, ssb_first = r$spawning_biomass_y[1], ssb_last = r$spawning_biomass_y[47], dep_last = r$static_depletion_y[47],
             lp_cpue = sum(r$lp_cpue), lp_lf = sum(r$lp_lf), lp_rec = sum(r$lp_rec), check_passes = isTRUE(o$validation$fit$passes)) }
tab = rbind(one("verb-built B7", fit), one("stored O2", old$O2), one("stored O2b", old$O2b))
print(tab); fwrite(tab, file.path(tabs, "03-verb-refit.csv"))
