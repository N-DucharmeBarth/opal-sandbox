# #320 swpo-alb (annual variant), step 3 continued. The verb build (03b) leaves opal's bias adjustments at 1
# (recruitment_bias_adjustment, initial_bias_adjustment); the sandbox's converter has none (0, as MFCL). Set both to 0
# with parameter_values(), then compare with the legacy build at the legacy estimates and after a refit.
# Run: R --no-init-file -f 03d-verb-bias0.R   (after 00, 03a, 03b)
.libPaths(c(Sys.getenv("OPAL_LIB", "/home/user/rlib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB); library(data.table)})
root = "/home/user/opal-sandbox"; rep_dir = file.path(root, "orchestration/opal-milestone-1/replication/swpo-alb"); tabs = file.path(rep_dir, "tables")
quiet = function(expr) suppressMessages(suppressWarnings(expr))
a = readRDS(file.path(rep_dir, "cache/alb-annual-legacy.rds")); L = a$data; PL = a$legacy_fit$parameters; ML = a$map
s = readRDS(file.path(rep_dir, "cache/swpo-alb-step1-dt1.rds")); cfg = s$cfg
cfg1 = cfg   # as built by 03b (bias adjustments 1)
cfg = parameter_values(cfg, "recruitment_bias_adjustment", init = 0) |> quiet()
cfg = parameter_values(cfg, "initial_bias_adjustment", init = 0) |> quiet()
setup = opal_setup(cfg) |> quiet(); ao = opal_obj(setup); V = ao$data; PV = ao$parameters; MV = ao$map
stopifnot(all(V$bias_adj_y == 0), all(V$init_bias_adj_a == 0))
ev = function(dat, par, map) { o = MakeADFun(cmb(opal_model, dat), par, map = map, silent = TRUE); r = o$report()
  c(objective = o$fn(o$par), lp_cpue = sum(r$lp_cpue), lp_lf = sum(r$lp_lf), lp_rec = sum(r$lp_rec), lp_penalty = sum(r$lp_penalty),
    B0 = r$B0, dep_last = r$static_depletion_y[69]) }
est_idx = lapply(ML, function(z) which(!is.na(z)))
Pc = PV; for (k in names(est_idx)) if (length(est_idx[[k]])) Pc[[k]][est_idx[[k]]] = PL[[k]][est_idx[[k]]]
a1 = opal_obj(opal_setup(cfg1) |> quiet()); P1 = a1$parameters; for (k in names(est_idx)) if (length(est_idx[[k]])) P1[[k]][est_idx[[k]]] = PL[[k]][est_idx[[k]]]
tab = rbind(data.table(what = "verb build as in 03b (bias adjustments 1), legacy estimates", t(ev(a1$data, P1, a1$map))),
            data.table(what = "legacy build at the legacy estimates", t(ev(L, PL, ML))),
            data.table(what = "verb build (bias adjustments 0), legacy estimates in the verb's parameters", t(ev(V, Pc, MV))),
            data.table(what = "verb build (bias adjustments 0), legacy estimates and all legacy parameters", t(ev(V, PL[names(PV)], MV))))
fwrite(tab, file.path(tabs, "03-verb-bias0-at-legacy-estimates.csv")); print(tab)
# refit of the verb build with bias 0, default start, as in the handover review
t1 = system.time(f <- opal_fit(opal_obj(setup), newton_steps = 5L, check = TRUE) |> quiet())[["elapsed"]]
r = opal_report(f); v = f$validation$fit; ab = v$metrics$at_bounds; o = f$fit$opt
fa = readRDS(file.path(rep_dir, "cache/alb-annual-legacy.rds")); la = opal_fit(opal_obj(L, PL, ML, bounds = a$bounds), newton_steps = 0L, check = FALSE) |> quiet(); rl = opal_report(la)
cmp = rbind(data.table(build = "legacy (annual variant)", objective = la$fit$opt$objective, B0 = rl$B0, ssb_first = rl$spawning_biomass_y[1], ssb_last = rl$spawning_biomass_y[69], dep_last = rl$static_depletion_y[69]),
            data.table(build = "verb, bias adjustments 0, refit", objective = o$objective, B0 = r$B0, ssb_first = r$spawning_biomass_y[1], ssb_last = r$spawning_biomass_y[69], dep_last = r$static_depletion_y[69]))
cmp[, `:=`(max_gradient = c(NA, max(abs(opal_rtmb(f, fresh = TRUE)$gr(o$par)))), n_at_bounds = c(NA, length(ab$parameter %||% ab[[1]])), check_passes = c(NA, isTRUE(v$passes)))]
fwrite(cmp, file.path(tabs, "03-verb-bias0-refit.csv")); print(cmp)
ssb_rel = r$spawning_biomass_y[1:69] / rl$spawning_biomass_y[1:69] - 1; print(summary(ssb_rel))
fwrite(data.table(stat = names(summary(ssb_rel)), value = as.numeric(summary(ssb_rel))), file.path(tabs, "03-verb-bias0-ssb-rel.csv"))
# where the remaining objective difference at the legacy estimates comes from: one legacy data key at a time into the verb data
keys = Filter(function(k) !isTRUE(all.equal(V[[k]], L[[k]])) && k %in% names(L), names(V))
sw = rbindlist(lapply(setdiff(keys, c("catch_obs_ysf", "weight", "fecundity", "spawning_potential", "lw_a", "years", "first_yr", "last_yr", "first_yr_catch")), function(k) {
  Vk = V; Vk[[k]] = L[[k]]; data.table(key_from_legacy = k, t(tryCatch(ev(Vk, Pc, MV), error = function(e) rep(NA_real_, 7)))) }))
fwrite(sw, file.path(tabs, "03-verb-bias0-swap-keys.csv")); print(sw[, 1:5])
