# Copied from the handover review (sandbox branch claude/opal-milestone-1-handover-review) with the library path and output directory made configurable.
# Handover review, part 1. NPO swordfish B7 (single sex, one season), built
# with the stage 1a interface only: opal_data(), biology(), opal_config(), the
# verbs, opal_setup(), opal_fit(). Inputs: 00-npo-swo-inputs.R.
# Notes marked [A] awkward, [C] interface gap, [D] defect, [E] design limitation.
.libPaths(c(Sys.getenv("OPAL_LIB", "/opt/opal-320-lib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
out_dir = Sys.getenv("HR_OUT", "/tmp/hr320")
x = readRDS(file.path(out_dir, "npo-swo-inputs.rds"))

# ---- names --------------------------------------------------------------
short = paste0(sub("_.*$", "", x$fleet_names),
               ifelse(grepl("_(1994_97|2004_09)$", x$fleet_names), sub("^.*_([0-9]{4}_[0-9]{2})$", "_\\1", x$fleet_names), ""))
stopifnot(!anyDuplicated(short))
n_fish = x$n_fishery_catch                     # 25 fisheries
fisheries = short[seq_len(n_fish)]
idx_names = short[(n_fish + 1):length(short)]  # S1 S2 S3 S4 S6 S7 S2_1994_97
# the fleet whose selectivity each index uses (SS3 pattern 15 mirrors)
idx_fleet = c(S1 = "F6", S2 = "F1", S3 = "F3", S4 = "F3", S6 = "S6", S7 = "F8", S2_1994_97 = "F1_1994_97")

# ---- observations as long tables ---------------------------------------
catch = rbindlist(lapply(seq_len(n_fish), function(f) data.table(
  fleet = fisheries[f], year = x$years, value = x$catch[, 1, f],
  units = if (x$catch_units_f[f] == 1) "t" else "1000s")))[value > 0]
cp = copy(x$cpue)[, index := idx_names[fishery - n_fish]]
indices = cp[, .(index, fleet = idx_fleet[index], year, value, sd_log = se, units = "numbers")]
lf = x$lf[, .(fleet = short[fishery], type = "length", year, bin_lower = bin, bin_upper = bin + 5, count = value)]
fleets = data.table(fleet = c(fisheries, "S6"), type = c(rep("fishery", n_fish), "survey"))
obs = opal_data(fleets = fleets, catch = catch, indices = indices, compositions = lf)
print(summary(obs))

# ---- biology --------------------------------------------------------------
# [C] min_age follows dt (1 year): the first age class cannot be age 0, so SS3's
# ages 0-15 are age classes 1-16 here and every age is labelled one year high.
g = sapply(x$growth_mid, exp)
bio = biology(natural_mortality = x$M,
              growth = c(L1 = g[["log_L1"]], L2 = g[["log_L2"]], k = g[["log_k"]], A1 = 2, A2 = 16),
              growth_cv = c(g[["log_CV1"]], g[["log_CV2"]]),
              maturity = x$maturity, weight = x$weight, fecundity = x$fecundity,
              spawning_potential = x$spawning_potential,
              length_weight = x$lw, steepness = 0.9, sigma_r = 0.42)
cfg = opal_config(obs, dt = 1, catch_method = "harvest_rate", biology = bio)
print(cfg)

# ---- likelihood: SS3's multinomial with lambda 0.5, priors off -------------
cfg = weights(cfg, "length_composition", distribution = "multinomial", lambda = 0.5, add_to_comp = 1e-3)
cfg = weights(cfg, "prior", lambda = 0)        # SS3's prior lambda is 0

# ---- selectivity -----------------------------------------------------------
dn = c("F1", "F3", "F6", "F7", "F8", "F1_1994_97")     # SS3 pattern 24; F2, F4, F2_2004_09 logistic (default)
cfg = form(cfg, "selectivity_length", dn, form = "double_normal")
mirrors = list(F4 = "F5", F8 = "F9", F6 = c("F10", "F11"), F1 = c("F12", "F14"),
               F2 = c("F13", "F15", "F16", "F19"), F3 = c("F17", "F18"),
               F1_1994_97 = "F12_1994_97", F2_2004_09 = c("F15_2004_09", "F16_2004_09", "F19_2004_09"))
for (src in names(mirrors)) cfg = vary(cfg, "selectivity_length", mirrors[[src]], by = by_mirror(src))

# SS3's estimates as starting values, in cm. [A] one call per slot and version:
# parameter_values() takes one slot name at a time.
ss = x$sel_ss3_pars
ss3_fleet_of = setNames(x$ss3_fleet, x$short %||% short)
for (v in c(dn, "F2", "F4", "F2_2004_09")) {
  p = ss[grepl(sprintf("\\(%d\\)$", ss3_fleet_of[[v]]), Label)]
  if (v %in% dn) {
    vals = c(peak = p$Value[1], plateau_fraction = plogis(p$Value[2]),
             ascending_width = sqrt(log(2) * exp(p$Value[3])), descending_width = min(2000, sqrt(log(2) * exp(p$Value[4]))))   # F1_1994_97: SS3's 3459 cm is above the default upper bound (2049 cm)
    est = !is.na(p$Active_Cnt[1:4])
  } else {
    vals = c(l50 = p$Value[1], l95_minus_l50 = p$Value[2]); est = c(TRUE, TRUE)
  }
  for (k in seq_along(vals)) cfg = parameter_values(cfg, "selectivity", version = v, slot = names(vals)[k],
                                                    init = vals[[k]], estimate = est[k])
}
print(summary(cfg)$selectivity)

# S6, the recruitment index (SS3 units 33): numbers of the first age class.
# [E] no "fixed" selectivity form runs in stage 1a, so an age-based double
# normal is pinned to 1 at the first age class and ~0 above it.
cfg = form(cfg, "selectivity_age", "S6", form = "double_normal")
for (sl in list(list("peak", 0), list("plateau_fraction", 1e-3), list("ascending_width", 0.12), list("descending_width", 0.12)))
  cfg = parameter_values(cfg, "selectivity", version = "S6", slot = sl[[1]], init = sl[[2]], estimate = FALSE)

# ---- initial state and recruitment ----------------------------------------
# SS3: F6's initial F estimated (start 0.326), deviations of the 11 youngest
# initial age classes estimated, the last recruitment deviation fixed.
init_f = setNames(rep(0, length(fisheries)), fisheries); init_f[["F6"]] = 0.326
cfg = initial_state(cfg, initial_f = init_f, deviations = TRUE)
cfg = parameter_values(cfg, "initial_f", target = "F6", estimate = TRUE)
cfg = parameter_values(cfg, "initial_deviation", index = 1:11, estimate = TRUE)
cfg = parameter_values(cfg, "recruitment_deviation", index = 47, estimate = FALSE)
cfg = parameter_values(cfg, "recruitment_bias_adjustment", init = x$bias_adj)
if (!identical(Sys.getenv("HR_SWO_INIT_BIAS"), "default"))   # SS3's ramp continued into the initial ages (default: 1)
  cfg = parameter_values(cfg, "initial_bias_adjustment", init = x$init_bias_adj)
print(summary(cfg))

# ---- setup and fit ---------------------------------------------------------
setup = opal_setup(cfg)
print(setup)
print(setup$messages[, c("phase", "kind", "id")])
obj = opal_obj(setup)
saveRDS(list(obs = obs, bio = bio, cfg = cfg, setup = setup, fisheries = fisheries, idx_names = idx_names,
             idx_fleet = idx_fleet, short = short), file.path(out_dir, "npo-swo-step1.rds"))
t0 = proc.time()[["elapsed"]]
fit = opal_fit(obj, newton_steps = 5L)
cat("fit seconds:", proc.time()[["elapsed"]] - t0, "\n")
print(fit)
print(opal_check(fit))
saveRDS(fit, file.path(out_dir, "npo-swo-fit.rds"))
