# #320 swpo-alb (annual variant, not stored), steps 2 and 4: refit through opal_setup() vs the legacy engine route,
# opal_check(), OSA, one simulated data set refitted. Run: R --no-init-file -f 02-refit-osa-sim.R
.libPaths(c(Sys.getenv("OPAL_LIB", "/home/user/rlib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
root = "/home/user/opal-sandbox"; rep_dir = file.path(root, "orchestration/opal-milestone-1/replication/swpo-alb")
tabs = file.path(rep_dir, "tables"); figs = file.path(rep_dir, "figures"); dir.create(figs, FALSE, TRUE)
quiet = function(expr) suppressMessages(suppressWarnings(expr))
a = readRDS(file.path(rep_dir, "cache/alb-annual-legacy.rds")); d = a$data; P = a$legacy_fit$parameters; mp = a$map; bd = a$bounds
NY = 69L
summ = function(fit) { fit = opal_check(fit); r = opal_report(fit); v = fit$validation$fit; o = fit$fit$opt
  g = opal_rtmb(fit, fresh = TRUE)$gr(o$par); ab = v$metrics$at_bounds
  c(objective = o$objective, max_gradient = max(abs(g)), n_par = length(o$par), B0 = r$B0, ssb_first = r$spawning_biomass_y[1],
    ssb_last = r$spawning_biomass_y[NY], dep_last = r$static_depletion_y[NY], max_hrate = max(r$hrate_ysa),
    lp_cpue = sum(r$lp_cpue), lp_lf = sum(r$lp_lf), lp_rec = sum(r$lp_rec), check_passes = as.numeric(isTRUE(v$passes)),
    n_at_bounds = length(ab$parameter %||% ab[[1]] %||% 0L), positive_hessian = as.numeric(isTRUE(v$metrics$positive_hessian))) }
traj = function(fit) { r = opal_report(fit); cbind(ssb = r$spawning_biomass_y[1:NY], dep = r$static_depletion_y[1:NY], rec = r$number_ysa[1:NY, 1, 1]) }
perturb = function(p) { p$log_B0 = p$log_B0 + 0.3; p$rdev_y[] = 0; p$init_rdev_a[] = 0; p }
stored = opal_fit(opal_obj(d, P, mp, bounds = bd), newton_steps = 0L, check = TRUE) |> quiet()   # the legacy estimates as a fit object
for (start in c("perturbed", "estimates")) {
  p0 = if (start == "perturbed") perturb(P) else P
  cfg = opal_from_legacy(d, list(first_year = 1954, dt = 1, year_start_month = 10), p0, mp, bounds = bd, random = character(), phases = NULL) |> quiet()
  new0 = opal_obj(opal_setup(cfg) |> quiet()); leg0 = opal_obj(d, p0, mp, bounds = bd, random = character())
  t1 = system.time(fn <- opal_fit(new0, newton_steps = 5L, check = TRUE) |> quiet())[["elapsed"]]
  t2 = system.time(fl <- opal_fit(leg0, newton_steps = 5L, check = TRUE) |> quiet())[["elapsed"]]
  sn = summ(fn); sl = summ(fl); so = summ(stored)
  res = data.table(start = start, route = c("legacy estimates (reference)", "legacy refit", "setup refit"), rbind(so, sl, sn), seconds = c(NA, t2, t1))
  fwrite(res, file.path(tabs, sprintf("02-refit-%s.csv", start))); print(res)
  pn = fn$fit$opt$par; pl = fl$fit$opt$par; po = stored$fit$opt$par
  tn = traj(fn); tl = traj(fl); to = traj(stored)
  td = data.table(start = start, par_setup_vs_legacy = max(abs(unname(pn) - unname(pl))), par_setup_vs_ref = max(abs(unname(pn) - unname(po))),
                  ssb_setup_vs_legacy = max(abs(tn[, 1] / tl[, 1] - 1)), ssb_setup_vs_ref = max(abs(tn[, 1] / to[, 1] - 1)),
                  dep_setup_vs_ref = max(abs(tn[, 2] / to[, 2] - 1)), rec_setup_vs_ref = max(abs(tn[, 3] / to[, 3] - 1)))
  fwrite(td, file.path(tabs, sprintf("02-trajectory-diffs-%s.csv", start))); print(td)
  if (start == "estimates") {
    fwrite(data.table(year = d$years, ssb_setup = tn[, 1], ssb_legacy = tl[, 1], dep_setup = tn[, 2], rec_setup = tn[, 3]), file.path(tabs, "02-trajectory.csv"))
    osa = tryCatch(opal_osa(fn), error = function(e) { cat("opal_osa:", conditionMessage(e), "\n"); NULL })
    if (!is.null(osa)) { o = opal_derived(osa, "osa"); fwrite(as.data.table(o$summary), file.path(tabs, "02-osa.csv")); print(o$summary)
      png(file.path(figs, "osa-sdnr.png"), 1000, 700, res = 110); print(plot_osa_sdnr(osa)); dev.off() }
    obj = opal_rtmb(fn, fresh = TRUE); set.seed(11); sim = obj$simulate(); d2 = fn$data; r1 = opal_report(fn)
    ok = tryCatch({ d2$cpue_data$value = exp(sim$cpue_log_obs); d2$lf_obs_flat = as.numeric(sim$lf_obs_flat); d2$lf_obs_ints = as.integer(round(sim$lf_obs_flat))
      f2 = opal_fit(opal_update(fn, data = d2), newton_steps = 5L, check = FALSE) |> quiet(); r2 = opal_report(f2)
      data.table(sim_objective = f2$fit$opt$objective, B0_rel = r2$B0 / r1$B0 - 1, dep_rel = r2$static_depletion_y[NY] / r1$static_depletion_y[NY] - 1, note = "")
    }, error = function(e) data.table(sim_objective = NA, B0_rel = NA, dep_rel = NA, note = conditionMessage(e)))
    fwrite(ok, file.path(tabs, "02-simulation.csv")); print(ok)
    est = opal_estimates(fn, cfg); fwrite(as.data.table(est), file.path(tabs, "02-estimates.csv"))
  }
}
