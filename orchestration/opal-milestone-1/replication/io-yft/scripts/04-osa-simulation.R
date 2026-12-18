# Step 4: OSA residuals on each refit; one simulated data set refitted.
# Usage: Rscript 04-osa-simulation.R <F1_C2|F2_AGESF>   (needs 02-refit.R output in WORK_DIR)
# Simulation is at the internal level (RTMB `$simulate()` of the fitted engine
# object; there is no exported simulation verb in stage 1a): the simulated
# CPUE and length compositions replace the observations in the legacy data lists,
# which then go through opal_from_legacy() -> opal_setup() -> opal_fit().
source(file.path(this.path::this.dir(), "00-common.R"))
source(file.path(root, "shared/ss3-to-opal/ss3-fit-tools.R"))
id = commandArgs(TRUE)[1]; stopifnot(id %in% names(stored_fits))
work = Sys.getenv("WORK_DIR", "/home/user/work320")
x = opal_read(file.path(work, paste0(id, "-refit.rds")))
stored = load_stored(id)

## ---- OSA ---------------------------------------------------------------
t0 = proc.time()[["elapsed"]]
xo = opal_osa(x, seed = 123L)
cat("OSA seconds", proc.time()[["elapsed"]] - t0, "\n")
dv = opal_derived(xo, "osa")
cat("names of derived:", names(dv), "\n")
saveRDS(dv, file.path(work, paste0(id, "-osa.rds")))
res = dv$residuals                       # residual table (one row per observation)
cat("residual columns:", names(res), "\n")
fwrite(as.data.table(dv$summary), file.path(out_dir, paste0("04-osa-summary-", id, ".csv")))
r = as.data.table(res)
fwrite(r[, .(n_rows = .N, n_included = sum(include), n_finite = sum(is.finite(residual)), n_exhausted_counts = sum(reason == "exhausted counts"),
             n_other_reason = sum(reason != "" & reason != "exhausted counts"),
             mean = mean(residual[include], na.rm = TRUE), sd = sd(residual[include], na.rm = TRUE)),
         by = .(group = sub(" .*", "", dataset))],
       file.path(out_dir, paste0("04-osa-groups-", id, ".csv")))
png(file.path(out_dir, paste0("04-osa-sdnr-", id, ".png")), width = 1400, height = 900, res = 150)
print(plot_osa_sdnr(xo)); dev.off()

## ---- simulation ----------------------------------------------------------
# One data set from the fitted model (the estimates are the truth), the same
# model refitted from the stored start values through opal_setup().
set.seed(20261218)
rt = opal_rtmb(x); par_true = x$fit$opt$par
sim = rt$simulate(par = par_true)
truth = rt$report(par_true)
d = stored$data
d$cpue_data$value = exp(as.numeric(sim$cpue_log_obs))
flat = as.numeric(sim$lf_obs_flat)
stopifnot(length(flat) == sum(d$lf_n_f * vapply(d$lf_obs_data$obs, ncol, 1L)))
offset = 0L; props = numeric(length(flat))
for (j in seq_along(d$lf_fishery_f)) {
  nb = ncol(d$lf_obs_data$obs[[j]])   # the flat vector runs through each sample's columns
  for (i in seq_len(d$lf_n_f[j])) {
    idx = offset + seq_len(nb); obs = flat[idx]; p = obs / sum(obs)
    props[idx] = (p + d$lf_addtocomp) / sum(p + d$lf_addtocomp)
    d$lf_obs_data$obs[[j]][i, ] = obs
    offset = offset + nb
  }
}
d$lf_obs_flat = flat; d$lf_obs_ints = as.integer(round(flat)); d$lf_obs_prop = props
cfg = opal_from_legacy(d, calendar, stored$parameters, stored$map, bounds = stored$bounds,
                       random = stored$random, phases = stored$phases)
start = suppressWarnings(opal_obj(opal_setup(cfg), control = stored$control))
chk_flat = identical(as.numeric(start$data$lf_obs_flat), flat)
cat("setup data carries the simulated compositions:", chk_flat, "\n")
t0 = proc.time()[["elapsed"]]
fit = opal_fit(start, n_passes = 2L, check = FALSE)
obj = opal_rtmb(fit, fresh = TRUE)
pol = ss3_newton_polish(obj, fit$fit$opt$par)
opt = fit$fit$opt; opt$par = setNames(pol$par, names(opt$par)); opt$objective = pol$objective
fit = opal_attach_fit(fit, opt, check = TRUE, check_args = list(gradient_tolerance = 1e-4))
secs = proc.time()[["elapsed"]] - t0
est = opal_rtmb(fit, fresh = TRUE)$report(pol$par)
nt = d$n_year
term = function(r, nm) r[[nm]][nt]
out = data.table(fit = id, sim_seed = 20261218L, composition_data_carried = chk_flat,
  objective = opt$objective, max_gradient = pol$max_gradient, seconds = secs,
  check_passes = isTRUE(fit$validation$fit$passes), check_status = fit$validation$fit$metrics$status,
  B0_true = truth$B0, B0_est = est$B0, B0_re = est$B0 / truth$B0 - 1,
  ssb_term_true = term(truth, "spawning_biomass_y"), ssb_term_est = term(est, "spawning_biomass_y"),
  dep_term_true = term(truth, "static_depletion_y"), dep_term_est = term(est, "static_depletion_y"),
  max_abs_re_ssb = max(abs(est$spawning_biomass_y / truth$spawning_biomass_y - 1)))
out[, `:=`(ssb_term_re = ssb_term_est / ssb_term_true - 1, dep_term_re = dep_term_est / dep_term_true - 1)]
print(t(out))
fwrite(out, file.path(out_dir, paste0("04-simulation-", id, ".csv")))
