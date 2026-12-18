# #320 swpo-alb: source of the 1.33 objective units between the verb build and the legacy build at the same estimates.
# lf_addtocomp (1e-8) is added to the predicted catch at length in the model's own number units before normalising
# (R/likelihoods.R: `pred <- pred + lf_addtocomp`), so the floor is a larger share of the prediction when numbers
# are in thousands (verb build) than in individuals (legacy). Test: scale the floor by 1000 in one build or the other.
# Run: R --no-init-file -f 03e-composition-floor.R  (after 00, 03a, 03b)
.libPaths(c(Sys.getenv("OPAL_LIB", "/home/user/rlib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB); library(data.table)})
root = "/home/user/opal-sandbox"; rep_dir = file.path(root, "orchestration/opal-milestone-1/replication/swpo-alb"); tabs = file.path(rep_dir, "tables")
q = function(e) suppressMessages(suppressWarnings(e))
a = readRDS(file.path(rep_dir, "cache/alb-annual-legacy.rds")); L = a$data; PL = a$legacy_fit$parameters; ML = a$map
cfg = readRDS(file.path(rep_dir, "cache/swpo-alb-step1-dt1.rds"))$cfg
cfg = q(parameter_values(cfg, "recruitment_bias_adjustment", init = 0)); cfg = q(parameter_values(cfg, "initial_bias_adjustment", init = 0))
ao = opal_obj(q(opal_setup(cfg))); V = ao$data; PV = ao$parameters; MV = ao$map
ei = lapply(ML, function(z) which(!is.na(z))); Pc = PV; for (k in names(ei)) if (length(ei[[k]])) Pc[[k]][ei[[k]]] = PL[[k]][ei[[k]]]
ev = function(dat, par, map) { r = MakeADFun(cmb(opal_model, dat), par, map = map, silent = TRUE); rp = r$report()
  c(objective = r$fn(r$par), lp_cpue = sum(rp$lp_cpue), lp_lf = sum(rp$lp_lf), lp_rec = sum(rp$lp_rec)) }
V2 = V; V2$lf_addtocomp = V$lf_addtocomp / 1000; L2 = L; L2$lf_addtocomp = L$lf_addtocomp * 1000
tab = rbind(data.table(build = "legacy (numbers in individuals)", lf_addtocomp = L$lf_addtocomp, t(ev(L, PL, ML))),
            data.table(build = "verb (numbers in thousands)", lf_addtocomp = V$lf_addtocomp, t(ev(V, Pc, MV))),
            data.table(build = "verb, floor / 1000", lf_addtocomp = V2$lf_addtocomp, t(ev(V2, Pc, MV))),
            data.table(build = "legacy, floor x 1000", lf_addtocomp = L2$lf_addtocomp, t(ev(L2, PL, ML))))
fwrite(tab, file.path(tabs, "03-composition-floor.csv")); print(tab)
# per fleet composition term, legacy vs verb (default floors)
rl = MakeADFun(cmb(opal_model, L), PL, map = ML, silent = TRUE)$report(); rv = MakeADFun(cmb(opal_model, V), Pc, map = MV, silent = TRUE)$report()
pf = data.table(fishery = sort(unique(L$lf_fishery)), legacy = as.numeric(tapply(rl$lp_lf, L$lf_fishery, sum)), verb = as.numeric(tapply(rv$lp_lf, V$lf_fishery, sum)))
pf[, diff := verb - legacy]; fwrite(pf, file.path(tabs, "03-composition-floor-by-fleet.csv")); print(pf)
# identical inputs to the likelihood: observed counts, sample sizes, divisors, bins; the predicted proportions agree to 4e-8
chk = data.table(item = c("observed counts (lf_obs_flat)", "effective sample sizes (lf_n)", "bin range (lf_minbin, lf_maxbin)", "variance divisors, fleets with data",
                          "predicted proportions, max absolute difference"),
  result = c(all(L$lf_obs_flat == V$lf_obs_flat), all(L$lf_n == V$lf_n), all(L$lf_minbin == V$lf_minbin & L$lf_maxbin == V$lf_maxbin),
             all(L$lf_var_adjust[unique(L$lf_fishery)] == V$lf_var_adjust[unique(L$lf_fishery)]),
             max(mapply(function(x, y) max(abs(x - y)), rl$lf_pred_row, rv$lf_pred_row))))
fwrite(chk, file.path(tabs, "03-composition-inputs-check.csv")); print(chk)
