# B. Convention cross-check. The studies' (method = "start", timing = "start") configuration is meant
# to be opal's. Take C2's stored estimates, build the opal model through opal_report(), and run the
# studies' dynamics() (simulations/timing/R/timing-model.R) with the same B0, h, sigma_r, recruitment
# deviations, M, spawning potential, the same 20 fishery selectivities at age (opal's sel_fya) and the
# same catch (data$catch_obs_ysf). Compare spawning biomass, depletion, numbers at age, recruits,
# catch by fishery and the index shape.
source(file.path(this.path::this.dir(), "00-common.R"))
source(file.path(proj_dir, "simulations", "timing", "R", "timing-model.R"))
fit = opal_read(path_c2); d = fit$data
pl  = opal_rtmb(fit, fresh = TRUE)$env$parList(fit$fit$opt$par)
r   = opal_report(fit)
nt  = d$n_year; na = d$n_age
sel = r$sel_fya[, 1, ]                       # fishery x age; identical in every year (checked below)
cat("selectivity constant in time:", all(vapply(c(50, 128, 256), function(t) max(abs(r$sel_fya[, t, ] - sel)), 0) == 0), "\n")
catch = d$catch_obs_ysf[, 1, ]
sig = exp(pl$log_sigma_r)
# Two runs: "as studied" (the studies' constant -sigma^2/2 recruitment bias correction) and
# "bias matched" (the deviations shifted so exp(rdev - sigma^2/2) equals opal's exp(rdev - bias_adj_y * sigma^2/2))
runs = list(as_studied = pl$rdev_y,
            bias_matched = pl$rdev_y - (d$bias_adj_y[seq_len(nt)] - 1) * sig^2 / 2)
rel = function(a, b) max(abs(a - b) / pmax(abs(b), 1e-300))
ci = d$cpue_data
tab = list(); ratio = list()
for (nm in names(runs)) {
  sim = dynamics(exp(pl$log_B0), exp(pl$log_h), sig, runs[[nm]], d$M, d$spawning_potential, sel, catch, "start")
  add = function(q, a, b, note = "") tab[[length(tab) + 1]] <<- data.frame(run = nm, quantity = q,
      max_abs_diff = max(abs(a - b)), max_rel_diff = rel(a, b), opal_range = sprintf("%.4g to %.4g", min(b), max(b)), note = note)
  add("spawning biomass (257 values)", sim$ssb_t, r$spawning_biomass_y)
  add("depletion (SSB / B0), vs opal static_depletion_y", sim$dep_t, r$static_depletion_y)
  add("initial numbers at age (step 1)", sim$N_ta[1, ], r$number_ysa[1, 1, ], "opal start: init F 1e-8 per fishery")
  add("spawning biomass, step 2 only", sim$ssb_t[2], r$spawning_biomass_y[2])
  add("numbers at age, start of step", sim$N_ta, r$number_ysa[, 1, ])
  add("recruits (age class 1)", sim$N_ta[, 1], r$number_ysa[, 1, 1])
  add("B0", exp(pl$log_B0), r$B0); add("R0", sim$R0, r$R0)
  cp = apply(sim$catch_tfa, c(1, 2), sum)
  add("catch by fishery and step (16 fisheries with catch)", cp[, 1:16], r$catch_pred_ysf[, 1, 1:16])
  # index: opal's prediction is q(t) * selected numbers at the index step; the ratio to N . sel at
  # the start of the step should be one constant per index series
  ratio[[nm]] = do.call(rbind, lapply(unique(ci$index), function(i) {
    k = which(ci$index == i); f = ci$fishery[k][1]; t = ci$ts[k]
    base = vapply(t, function(tt) sum(sim$N_ta[tt, ] * sel[f, ]), 0); q = r$cpue_pred[k] / base
    data.frame(run = nm, index = i, fishery = f, n = length(k), ratio_min = min(q), ratio_max = max(q),
               ratio_rel_spread = diff(range(q)) / mean(q)) }))
  cat(sprintf("%s: terminal depletion opal %.6f, studies' model %.6f; penalty %.3g\n", nm,
              r$static_depletion_y[nt + 1], sim$dep_t[nt + 1], as.numeric(sim$penalty)))
}
tab = do.call(rbind, tab); ratio = do.call(rbind, ratio)
print(tab, digits = 3); print(ratio)
write.csv(tab, file.path(out_dir, "02-convention-check.csv"), row.names = FALSE)
write.csv(ratio, file.path(out_dir, "02-index-ratio.csv"), row.names = FALSE)
