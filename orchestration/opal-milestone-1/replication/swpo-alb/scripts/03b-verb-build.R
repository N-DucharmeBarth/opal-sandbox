# Handover review, part 1. SWPO albacore M3 (region 1), built with the stage 1a
# interface only. Inputs: 10-swpo-alb-inputs.R. Variant "annual" (default):
# dt = 1 with MFCL's October-September model year. HR_ALB_DT=0.25 tries
# quarterly steps.
# Notes marked [A] awkward, [C] interface gap, [D] defect, [E] design limitation.
.libPaths(c(Sys.getenv("OPAL_LIB", "/home/user/rlib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
out_dir = Sys.getenv("HR_OUT", "/home/user/opal-sandbox/orchestration/opal-milestone-1/replication/swpo-alb/cache")
dt = as.numeric(Sys.getenv("HR_ALB_DT", "1"))
z = readRDS(file.path(out_dir, "swpo-alb-cv.rds")); cv = z$cv; d = cv$data; mf = cv$mfcl
fleet = c("LL_DWFN_1a", "LL_DWFN_1b", "LL_DWFN_1c", "LL_DWFN_1d", "LL_PICT_1ab_5", "LL_PICT_1ab_6", "LL_AUNZ_1ab",
          "LL_DWFN_1cd", "LL_PICT_1cd", "LL_AUNZ_1cd", "TR_1c", "TR_1d", "DN_1cd", "LL_index", "TR_index")

# ---- observations in calendar time -------------------------------------
# MFCL's model month 1 is October: model month m of model year Y is calendar
# month (m + 8) %% 12 + 1, in calendar year Y - 1 for October-December.
cal = function(model_year, model_month) { m = (model_month + 8) %% 12 + 1; list(year = model_year - (m >= 10), month = m) }
inc = mf$incidents[fishery <= 13 & catch > 0]
catch = inc[, .(fleet = fleet[fishery], year, month, value = catch,
                units = ifelse(d$catch_units_f[fishery] == 1, "t", "n"))]
catch = catch[, .(value = sum(value)), by = .(fleet, year, month, units)]      # weeks within a month summed
cp = as.data.table(d$cpue_data); cc = cal(cp$year, cp$month)
indices = data.table(index = fleet[cp$fishery], fleet = fleet[cp$fishery], year = cc$year, month = cc$month,
                     value = cp$value, sd_log = cp$se, units = "numbers")
# [D] quarterly samples (cv$lf_season) with dt = 1 put several samples of a fleet in one step, and
# opal_setup() then stops with "Long composition edges must be finite, increasing and contiguous."
# HR_ALB_LF=quarterly reproduces it. Otherwise one sample per fleet and model year (the sandbox's
# cv$lf), dated January of the model year: an annual row (month NA) is rejected with an October year.
quarterly_lf = identical(Sys.getenv("HR_ALB_LF"), "quarterly") || dt < 1
lfw = copy(if (quarterly_lf) cv$lf_season else cv$lf); bins = setdiff(names(lfw), c("fishery", "year", "month", "ts"))
lf = melt(lfw, id.vars = c("fishery", "year", "month"), measure.vars = bins, variable.name = "bin", value.name = "count")
lf[, bin := as.numeric(as.character(bin))]
cl = if (quarterly_lf) cal(lf$year, lf$month * 3 - 1) else list(year = lf$year, month = 1L)   # the middle month of MFCL's quarter
lf = lf[, .(fleet = fleet[fishery], type = "length", year = cl$year, month = cl$month,
            bin_lower = bin, bin_upper = bin + 2, count)]
obs = opal_data(catch = catch, indices = indices, compositions = lf)
print(summary(obs))

# ---- biology ---------------------------------------------------------------
# [C] biology() takes growth parameters, not lengths at age: MFCL gives mean
# length and SD at age, so a von Bertalanffy curve with K multipliers at ages
# 1-4 is fitted to MFCL's mid-year lengths first (as the sandbox does).
n_age = d$n_age; mid = unname((z$laa_month[6, ] + z$laa_month[7, ]) / 2)
g = optim(c(log(mid[1]), log(mid[n_age]), log(0.2), rep(0, 4)), function(x) sum((get_growth(n_age, A1 = 1, A2 = n_age,
          L1 = exp(x[1]), L2 = exp(x[2]), log_k = x[3], log_k_mult = x[4:7], k_mult_ages = 1:4) - mid)^2),
          method = "BFGS", control = list(maxit = 5000, reltol = 1e-14))$par
at_age = function(v) if (dt == 1) v else data.frame(age = seq_len(n_age), value = v)   # quarterly: interpolated to the 48 classes
bio = biology(natural_mortality = at_age(d$M), growth = c(L1 = exp(g[1]), L2 = exp(g[2]), k = exp(g[3]), A1 = 1, A2 = n_age),
              growth_cv = c(mf$sd_a[1] / mid[1], mf$sd_a[n_age] / mid[n_age]), growth_variability = "sd",
              maturity = at_age(d$maturity), weight = at_age(d$weight * 1000), fecundity = at_age(d$fecundity * 1000),   # MFCL: t per fish; the model's mass unit is kg
              spawning_potential = at_age(d$spawning_potential * 1000), length_weight = c(a = d$lw_a * 1000, b = d$lw_b),
              steepness = 0.8, sigma_r = z$sigma_r, n_age = as.integer(n_age / dt))
cfg = opal_config(obs, dt = dt, year_start_month = 10, catch_method = "harvest_rate", biology = bio)
print(cfg)

# ---- likelihood: MFCL's multinomial with its divisors; no priors -------------
# (the converter's counts are already capped at 1000 fish per MFCL sample)
with_lf = intersect(fleet, unique(obs$compositions$fleet))
cfg = weights(cfg, "length_composition", distribution = "multinomial")
cfg = weights(cfg, "length_composition", var_adjust = setNames(cv$meta$lf_var_adjust, fleet)[with_lf])
cfg = weights(cfg, "prior", lambda = 0)
cfg = weights(cfg, "initial_recruitment", lambda = 0)   # MFCL scales its initial population apart from the SRR

# ---- selectivity: double normal, MFCL's groups share; the LL index logistic ---
cfg = form(cfg, "selectivity_length", setdiff(fleet, "LL_index"), form = "double_normal")
cfg = vary(cfg, "selectivity_length", "LL_DWFN_1a", by = by_mirror("LL_DWFN_1c"))
cfg = vary(cfg, "selectivity_length", "LL_DWFN_1b", by = by_mirror("LL_DWFN_1d"))
cfg = vary(cfg, "selectivity_length", "LL_PICT_1ab_5", by = by_mirror("LL_PICT_1ab_6"))
# peak and the two widths estimated. [A] slot = applies to every selectivity version, and errors on the logistic
# one, so the double normal versions have to be listed
dn_versions = unique(cfg$versions$version[cfg$versions$quantity == "selectivity_length" & cfg$versions$form == "double_normal"])
cfg = parameter_values(cfg, "selectivity", version = dn_versions, slot = "plateau_fraction", estimate = FALSE)

# ---- growth: K multipliers (no verb: a direct edit, as in the IO yellowfin article) and MFCL's SDs
if (dt == 1) {
  km = cfg$parameters[cfg$parameters$parameter == "growth_k", ][rep(1, 4), ]
  km$parameter = "growth_k_multiplier"; km$index = 1:4; km$init = exp(g[4:7])
  km$prior = "none"; km$prior_par1 = km$prior_par2 = NA_real_; km$origin = "user"
  cfg$parameters = rbind(cfg$parameters, km); rownames(cfg$parameters) = NULL
}
cfg = parameter_values(cfg, "growth_sd_1", init = mf$sd_a[1])
cfg = parameter_values(cfg, "growth_sd_2", init = mf$sd_a[n_age])

# ---- initial state and recruitment -------------------------------------------
fisheries = fleet[1:13]
cfg = initial_state(cfg, initial_f = setNames(rep(0, 13), fisheries), deviations = TRUE)
cfg = parameter_values(cfg, "initial_deviation", estimate = TRUE)
# one deviation for age class 1 and one shared by the older classes: `share` has no verb
i = cfg$parameters$parameter == "initial_deviation" & cfg$parameters$index >= 2
cfg$parameters$share[i] = "ages_2_plus"
n_step = nrow(cfg$calendar)
late = which(c(cfg$calendar$year[-1], Inf) > 2020)
cfg = parameter_values(cfg, "recruitment_deviation", index = late, estimate = FALSE)
if (dt < 1) {
  # [E] annual recruitment in a quarterly model is recruitment(deviations = "per_year"), stage 7.
  # Stand-in: the deviations of the other three quarters fixed at the lower bound (-5).
  off = which(c(cfg$calendar$step_in_year[-1], 1L) != 1L)
  cfg = parameter_values(cfg, "recruitment_deviation", index = off, init = -5, estimate = FALSE)
}
print(summary(cfg))

setup = opal_setup(cfg)
print(setup$messages[, c("phase", "kind", "id")])
saveRDS(list(obs = obs, bio = bio, cfg = cfg, setup = setup, g = g, fleet = fleet), file.path(out_dir, sprintf("swpo-alb-step1-dt%s.rds", dt)))
t0 = proc.time()[["elapsed"]]
fit = opal_fit(opal_obj(setup), newton_steps = 5L)
cat("fit seconds:", proc.time()[["elapsed"]] - t0, "\n")
print(fit)
saveRDS(fit, file.path(out_dir, sprintf("swpo-alb-fit-dt%s.rds", dt)))
