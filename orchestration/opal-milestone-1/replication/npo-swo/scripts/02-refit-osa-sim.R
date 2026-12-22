# #320 npo-swo, steps 2 and 4: refit through opal_setup() vs the legacy engine
# route from the same stored start, opal_check(), OSA, one simulated data set refitted.
# Fits: those that pass step 1 (O2, O2b and their -sexavg twins).
# Run: R --no-init-file -f 02-refit-osa-sim.R   (about 5-10 min)
.libPaths(c(Sys.getenv("OPAL_LIB", "/opt/opal-320-lib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
root = "/home/user/opal-sandbox"; rep_dir = file.path(root, "orchestration/opal-milestone-1/replication/npo-swo")
tabs = file.path(rep_dir, "tables"); figs = file.path(rep_dir, "figures"); dir.create(tabs, FALSE, TRUE); dir.create(figs, FALSE, TRUE)
ids = strsplit(Sys.getenv("NPO_IDS", "O2,O2b"), ",")[[1]]; sfxs = strsplit(Sys.getenv("NPO_SFX", "|-sexavg"), "|", fixed = TRUE)[[1]]
quiet = function(expr) suppressMessages(suppressWarnings(expr))
summ = function(fit) {
  fit = opal_check(fit); r = opal_report(fit); v = fit$validation$fit; o = fit$fit$opt; g = opal_rtmb(fit, fresh = TRUE)$gr(o$par)
  c(objective = o$objective, max_gradient = max(abs(g)), n_par = length(o$par), B0 = r$B0,
    ssb_first = r$spawning_biomass_y[1], ssb_last = r$spawning_biomass_y[47], dep_last = r$static_depletion_y[47],
    max_hrate = max(r$hrate_ysa), lp_cpue = sum(r$lp_cpue), lp_lf = sum(r$lp_lf), lp_rec = sum(r$lp_rec),
    check_passes = as.numeric(isTRUE(v$passes)), n_at_bounds = length(v$metrics$at_bounds$parameter %||% v$metrics$at_bounds[[1]] %||% 0L),
    positive_hessian = as.numeric(isTRUE(v$metrics$positive_hessian)))
}
trajs = function(fit) { r = opal_report(fit); cbind(ssb = r$spawning_biomass_y[1:47], dep = r$static_depletion_y[1:47]) }
# a deterministic perturbed start (same for both routes): B0 x e^0.3, deviations zero
perturb = function(p) { p$log_B0 = p$log_B0 + 0.3; p$rdev_y[] = 0; p$init_rdev_a[] = 0; p }
res = list(); est = list(); traj_cmp = list()
for (sfx in sfxs) {
  fits = readRDS(file.path(root, sprintf("case-studies/npo-swo/vignettes/data/npo-swo-opal-fits%s.rds", sfx)))
  for (n in ids) {
    id = paste0(n, sfx); f = fits[[n]]; cat("==", id, "\n")
    cfg = opal_from_legacy(f$data, list(first_year = 1975, dt = 1), perturb(f$parameters), f$map, bounds = f$bounds, random = f$random, phases = f$phases) |> quiet()
    new0 = opal_obj(opal_setup(cfg) |> quiet()); leg0 = opal_obj(f$data, perturb(f$parameters), f$map, bounds = f$bounds, random = f$random)
    t1 = system.time(fn <- quiet(opal_fit(new0, newton_steps = 5L, check = TRUE)))[["elapsed"]]
    t2 = system.time(fl <- quiet(opal_fit(leg0, newton_steps = 5L, check = TRUE)))[["elapsed"]]
        sn = summ(fn); sl = summ(fl); so = summ(f)
    res[[id]] = data.table(fit = id, route = c("stored", "legacy refit", "setup refit"), rbind(so, sl, sn),
                           seconds = c(NA, t2, t1))
    pn = fn$fit$opt$par; pl = fl$fit$opt$par; po = f$fit$opt$par
    stopifnot(identical(names(pn), names(pl)), identical(names(pn), names(po)))
    tn = trajs(fn); tl = trajs(fl); to = trajs(f)
    traj_cmp[[id]] = data.table(fit = id, ssb_setup_vs_legacy = max(abs(tn[, 1] / tl[, 1] - 1)), ssb_setup_vs_stored = max(abs(tn[, 1] / to[, 1] - 1)),
                                dep_setup_vs_stored = max(abs(tn[, 2] / to[, 2] - 1)),
                                par_setup_vs_legacy = max(abs(unname(pn) - unname(pl))), par_setup_vs_stored = max(abs(unname(pn) - unname(po))))
    est[[id]] = data.table(fit = id, par = names(pn), setup = pn, legacy = unname(pl), stored = unname(po), idx = seq_along(pn))
    
    print(res[[id]])
    # OSA on the setup-route refit
    osa = tryCatch(opal_osa(fn), error = function(e) {cat("opal_osa:", conditionMessage(e), "\n"); NULL})
    if (!is.null(osa)) {
      o = opal_derived(osa, "osa"); saveRDS(o$summary %||% o$datasets, file.path(tabs, sprintf("02-osa-%s.rds", id)))
      try(fwrite(as.data.table(o$summary %||% o$datasets), file.path(tabs, sprintf("02-osa-%s.csv", id))))
      if (id == "O2b") { png(file.path(figs, "osa-sdnr-O2b.png"), 1000, 700, res = 110); print(plot_osa_sdnr(osa)); dev.off() }
    }
    # one simulated data set (engine route), refit from the estimates
    obj = opal_rtmb(fn, fresh = TRUE); set.seed(11); sim = obj$simulate(); d2 = fn$data
    ok = tryCatch({
      d2$cpue_data$value = exp(sim$cpue_log_obs)
      d2$lf_obs_flat = as.numeric(sim$lf_obs_flat); d2$lf_obs_ints = as.integer(round(sim$lf_obs_flat))
      f2 = quiet(opal_fit(opal_update(fn, data = d2), newton_steps = 5L, check = FALSE))
      r2 = opal_report(f2); r1 = opal_report(fn)
      data.table(fit = id, sim_objective = f2$fit$opt$objective, B0_rel = r2$B0 / r1$B0 - 1,
                 dep_rel = r2$static_depletion_y[47] / r1$static_depletion_y[47] - 1, note = "")
    }, error = function(e) data.table(fit = id, sim_objective = NA, B0_rel = NA, dep_rel = NA, note = conditionMessage(e)))
    res[[paste0(id, "-sim")]] = ok; print(ok)
  }
}
sim_rows = rbindlist(res[grepl("-sim$", names(res))], fill = TRUE); fwrite(sim_rows, file.path(tabs, "02-simulation.csv"))
fwrite(rbindlist(res[!grepl("-sim$", names(res))], fill = TRUE), file.path(tabs, "02-refit.csv"))
fwrite(rbindlist(est), file.path(tabs, "02-estimates.csv")); fwrite(rbindlist(traj_cmp), file.path(tabs, "02-trajectory-diffs.csv"))
