# Handover review, part 1. SWPO albacore: diagnostics of the build of script 11
# and comparison with the sandbox's fit with opal's own selectivity (O2).
.libPaths(c("/opt/opal-dev-lib", .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table); library(ggplot2)})
out_dir = Sys.getenv("HR_OUT", "/tmp/hr"); dt = as.numeric(Sys.getenv("HR_ALB_DT", "1"))
s = readRDS(file.path(out_dir, sprintf("swpo-alb-step1-dt%s.rds", dt))); cfg = s$cfg
fit = readRDS(file.path(out_dir, sprintf("swpo-alb-fit-dt%s.rds", dt)))
old = readRDS("/home/user/opal-sandbox/case-studies/swpo-alb/vignettes/data/swpo-alb-opal-sel-fits.rds")$fits$O2
rep = opal_report(fit); n = length(rep$spawning_biomass_y) - 1L
print(fit$validation$fit$metrics[c("convergence", "max_gradient", "max_gradient_kkt", "positive_hessian")])
print(fit$validation$fit$metrics$at_bounds)
est = opal_estimates(fit, cfg); print(est[est$engine_name %in% fit$validation$fit$metrics$at_bounds$parameter, ])
print(opal_data_weights(fit, cfg))
cat("\nbuild: objective", fit$fit$opt$objective, " B0", rep$B0, " SSB first/last", rep$spawning_biomass_y[c(1, n)],
    " static depletion last", rep$static_depletion_y[n], "\n")
cat("build lp: cpue", sum(rep$lp_cpue), " lf", sum(rep$lp_lf), " rec", sum(rep$lp_rec), "\n")
cat("O2 (sandbox): objective", old$objective, " B0", exp(old$par[["log_B0"]]), " SSB first/last", old$sb[c(1, 69)],
    " SSB/SSB0 last", old$sb[69] / old$sb0[69], "\n"); print(old$lp)
if (dt == 1) print(summary(rep$spawning_biomass_y[1:69] / old$sb[1:69] - 1))
print(opal_catchability(fit))
png(file.path(out_dir, sprintf("alb-cpue-dt%s.png", dt)), 1200, 600, res = 110); print(plot_cpue(fit)); dev.off()
png(file.path(out_dir, sprintf("alb-ssb-dt%s.png", dt)), 1000, 600, res = 110); print(plot_biomass_spawning(fit)); dev.off()
fo = tryCatch(opal_osa(fit), error = function(e) {cat("opal_osa:", conditionMessage(e), "\n"); NULL})
if (!is.null(fo)) print(opal_derived(fo, "osa")$summary[, c("dataset", "family", "excluded", "n", "sdnr", "lower", "upper")])
obj = opal_rtmb(fit, fresh = TRUE); set.seed(3)
sim = tryCatch(obj$simulate(), error = function(e) {cat("simulate:", conditionMessage(e), "\n"); NULL})
if (!is.null(sim)) { cat("simulated: ", length(sim$cpue_log_obs), "index values,", length(sim$lf_obs_flat), "composition counts\n")
  d2 = fit$data; d2$cpue_data$value = exp(sim$cpue_log_obs); d2$lf_obs_flat = as.numeric(sim$lf_obs_flat); d2$lf_obs_ints = as.integer(sim$lf_obs_flat)
  r2 = tryCatch({ f2 = opal_fit(opal_update(fit, data = d2), newton_steps = 5L, check = FALSE); rr = opal_report(f2)
                  c(B0 = rr$B0 / rep$B0 - 1, dep = rr$static_depletion_y[n] / rep$static_depletion_y[n] - 1) }, error = function(e) conditionMessage(e))
  cat("refit to one simulated data set, relative error: "); print(r2) }
