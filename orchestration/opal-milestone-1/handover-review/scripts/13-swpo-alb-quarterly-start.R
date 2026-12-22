# Handover review, part 1. SWPO albacore with quarterly steps (HR_ALB_DT=0.25 in
# script 11): the default start is not finite, because three of four quarterly
# recruitments are switched off and the data-derived B0 then cannot supply the
# catch. Raise the B0 start and fit.
.libPaths(c("/opt/opal-dev-lib", .libPaths())); suppressPackageStartupMessages({library(opal); library(data.table)})
out_dir = Sys.getenv("HR_OUT", "/tmp/hr")
s = readRDS(file.path(out_dir, "swpo-alb-step1-dt0.25.rds")); cfg = s$cfg
b0 = cfg$parameters$init[cfg$parameters$parameter == "B0"]
for (mult in c(4, 16)) {
  cfg2 = parameter_values(cfg, "B0", init = b0 * mult, upper = b0 * 1000)
  setup = suppressMessages(opal_setup(cfg2))
  fit = tryCatch(opal_fit(opal_obj(setup), newton_steps = 5L), error = function(e) conditionMessage(e))
  if (is.character(fit)) { cat("B0 start x", mult, ":", fit, "\n"); next }
  r = opal_report(fit); n = length(r$spawning_biomass_y) - 1L
  cat("B0 start x", mult, ": objective", fit$fit$opt$objective, " B0", r$B0, " depletion last", r$static_depletion_y[n],
      " passes", isTRUE(fit$validation$fit$passes), "\n")
  saveRDS(list(cfg = cfg2, setup = setup), file.path(out_dir, "swpo-alb-step1-dt0.25.rds"))
  saveRDS(fit, file.path(out_dir, "swpo-alb-fit-dt0.25.rds")); break
}
