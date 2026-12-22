# Handover review, part 1. NPO swordfish: diagnostics of the build of script 01,
# comparison with the sandbox's converted fit (O2b), OSA residuals, simulation.
.libPaths(c("/opt/opal-dev-lib", .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table); library(ggplot2)})
out_dir = Sys.getenv("HR_OUT", "/tmp/hr")
s = readRDS(file.path(out_dir, "npo-swo-step1.rds")); fit = readRDS(file.path(out_dir, "npo-swo-fit.rds")); cfg = s$cfg
old = readRDS("/home/user/opal-sandbox/case-studies/npo-swo/vignettes/data/npo-swo-opal-fits.rds")
rep = opal_report(fit)
cmp = function(o) { r = tryCatch(opal_report(o), error = function(e) NULL)
  if (is.null(r)) return(NULL)
  c(objective = o$fit$opt$objective, n_par = length(o$fit$opt$par), B0 = r$B0, ssb_first = r$spawning_biomass_y[1],
    ssb_last = r$spawning_biomass_y[47], dep_last = r$static_depletion_y[47], lp_cpue = sum(r$lp_cpue), lp_lf = sum(r$lp_lf),
    lp_rec = sum(r$lp_rec), lp_init_rec = sum(r$lp_init_rec), lp_prior = sum(r$lp_prior)) }
tab = rbind(build = cmp(fit), O2 = cmp(old$O2), O2b = cmp(old$O2b), O1 = cmp(old$O1))
print(signif(tab, 6))
r_old = opal_report(old$O2b)
print(summary(rep$spawning_biomass_y[1:47] / r_old$spawning_biomass_y[1:47] - 1))
print(opal_catchability(fit))

# plots a user would look at first
png(file.path(out_dir, "swo-cpue.png"), 1400, 900, res = 110); print(plot_cpue(fit)); dev.off()
p = tryCatch(plot_composition(fit, type = "lf", fishery = 1), error = function(e) {cat("plot_composition:", conditionMessage(e), "\n"); NULL})
if (!is.null(p)) { png(file.path(out_dir, "swo-lf.png"), 1400, 900, res = 110); print(p); dev.off() }
png(file.path(out_dir, "swo-ssb.png"), 1000, 600, res = 110); print(plot_biomass_spawning(fit)); dev.off()

# OSA
t0 = proc.time()[["elapsed"]]
fit_osa = tryCatch(opal_osa(fit), error = function(e) {cat("opal_osa:", conditionMessage(e), "\n"); NULL})
cat("osa seconds", proc.time()[["elapsed"]] - t0, "\n")
if (!is.null(fit_osa)) {
  o = opal_derived(fit_osa, "osa"); print(names(o)); str(o, max.level = 1)
  print(o$summary %||% o$datasets)
  png(file.path(out_dir, "swo-osa.png"), 1400, 900, res = 110); print(plot_osa_residuals(fit_osa)); dev.off()
  png(file.path(out_dir, "swo-sdnr.png"), 1000, 700, res = 110); print(plot_osa_sdnr(fit_osa)); dev.off()
}

# simulation: the tape simulates; what comes back is the engine's layout
obj = opal_rtmb(fit, fresh = TRUE)
set.seed(1); sim = tryCatch(obj$simulate(), error = function(e) {cat("simulate:", conditionMessage(e), "\n"); NULL})
str(sim, max.level = 1)
saveRDS(list(tab = tab, sim = sim), file.path(out_dir, "swo-diag.rds"))
