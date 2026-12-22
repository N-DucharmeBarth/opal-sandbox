# Handover review, part 1. NPO swordfish: simulate from the fitted model and
# refit, to see what a simulation self-test needs with the stage 1a interface.
.libPaths(c("/opt/opal-dev-lib", .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
out_dir = Sys.getenv("HR_OUT", "/tmp/hr")
s = readRDS(file.path(out_dir, "npo-swo-step1.rds")); fit = readRDS(file.path(out_dir, "npo-swo-fit.rds")); cfg = s$cfg
p = fit$fit$parameters
cat("initial F of F6 (per year):", exp(p$log_init_F_f[6]), "\n")
obj = opal_rtmb(fit, fresh = TRUE); set.seed(11); sim = obj$simulate()

# (a) the user route: put the simulated observations back into the long tables.
# The simulated vectors are in the engine's row order; the configuration does
# not say which data row each element is, so this relies on the adapter's order
# (indices: cpue_data rows; compositions: fishery, then time, then bin).
d = fit$data
cat("engine index rows in the order of obs$indices? ",
    isTRUE(all.equal(d$cpue_data$value, s$obs$indices$value)), "\n")
obs2 = s$obs
ord = order(match(obs2$indices$index, unique(obs2$indices$index)))  # guess
cp = as.data.table(d$cpue_data); print(head(cp, 3)); print(names(d)[grepl("^lf_", names(d))])
# (b) the engine route: opal_update(data = ) on an object made from a setup
d2 = d; d2$cpue_data$value = exp(sim$cpue_log_obs)
r = tryCatch(opal_update(fit, data = d2), error = function(e) conditionMessage(e))
cat("opal_update(data=) on a configured object:", if (is.character(r)) r else "accepted", "\n")
if (!is.character(r)) {
  d2$lf_obs_flat = as.numeric(sim$lf_obs_flat); d2$lf_obs_ints = as.integer(sim$lf_obs_flat)
  r2 = tryCatch({ f2 = opal_fit(opal_update(fit, data = d2), newton_steps = 5L, check = FALSE)
                  rr = opal_report(f2); c(B0 = rr$B0 / opal_report(fit)$B0 - 1, dep = rr$static_depletion_y[47] / opal_report(fit)$static_depletion_y[47] - 1) },
                error = function(e) conditionMessage(e))
  print(r2)
}
