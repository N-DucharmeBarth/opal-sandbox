# #320 final run: read each case study's fit with the by-name outputs of #348
# (opal_estimates(), summary(), opal_catchability(), opal_osa()) and compare
# names, years and values with SS3's or MFCL's own output.
# Usage: Rscript --no-init-file named-outputs.R io|npo|epo|swpo
# Run the case's other scripts first; same environment variables (OPAL_LIB,
# WORK_DIR, EPO320_TMP, HR_OUT_NPO). Writes <case>/tables/10-*.csv
# (io-yft: results/10-*.csv).
.libPaths(c(Sys.getenv("OPAL_LIB", "/opt/opal-320-lib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
case = commandArgs(TRUE)[1]
root = "/home/user/opal-sandbox"
rep_dir = file.path(root, "orchestration/opal-milestone-1/replication")
out = file.path(rep_dir, c(io = "io-yft/results", npo = "npo-swo/tables",
                           epo = "epo-bet/tables", swpo = "swpo-alb/tables")[[case]])
num = function(d) { d = copy(as.data.table(d)); for (j in names(d)) if (is.double(d[[j]])) set(d, j = j, value = signif(d[[j]], 6)); d }
save_csv = function(d, name) fwrite(num(d), file.path(out, paste0("10-", name, ".csv")))
# opal recruitment against a reference series, shifted by -2..2 steps
lags = function(opal, ref) rbindlist(lapply(-2:2, function(l) {
  i = seq_along(opal); j = i + l; k = j >= 1 & j <= length(ref)
  data.table(lag = l, cor_log_recruitment = cor(log(opal[i[k]]), log(ref[j[k]]), use = "complete.obs")) }))
# every estimate but the deviation vectors, the bounds in use and the catchabilities
named = function(fit, cfg = NULL) {
  e = as.data.table(if (is.null(cfg)) opal_estimates(fit) else opal_estimates(fit, cfg))
  keep = !e$quantity %in% c("recruitment_deviation", "initial_state")
  save_csv(e[keep, .(label, unit, estimate, se, at_bound, origin, effect, engine_name)], "estimates")
  cat("estimates:", nrow(e), "rows;", sum(!is.finite(e$se)), "without SE;", sum(e$at_bound %in% TRUE), "at bounds\n")
  print(summary(fit)$at_bounds_labelled)
  save_csv(opal_catchability(fit), "catchability")
  o = opal_derived(opal_osa(fit), "osa")
  save_csv(o$summary, "osa-summary")
  print(as.data.table(o$residuals)[, .(first_year = min(year), last_year = max(year), rows = .N), by = dataset])
  invisible(e)
}

if (case == "io") {
  fit = opal_read(file.path(Sys.getenv("WORK_DIR"), "F2_AGESF-refit.rds"))
  named(fit)
} else if (case == "npo") {
  d = Sys.getenv("HR_OUT_NPO", "/tmp/hr320")
  fit = readRDS(file.path(d, "npo-swo-fit.rds")); step = readRDS(file.path(d, "npo-swo-step1.rds"))
  x = readRDS(file.path(d, "npo-swo-inputs.rds"))
  writeLines(step$setup$messages$text, file.path(out, "10-setup-messages.txt"))
  e = named(fit, step$cfg)
  # LnQ of 07-index-month-1/ss_summary.sso
  lnq = c(S1 = -7.3905, S2 = -7.42537, S3 = -7.34651, S4 = -7.62955, S6 = -8.59204, S7 = -4.34257, S2_1994_97 = -7.22332)
  q = as.data.table(opal_catchability(fit))
  save_csv(q[, .(index_name, opal = q, ss3 = exp(lnq[index_name]), ratio = q / exp(lnq[index_name]))], "q-vs-ss3")
  # peak (double normal) or 50% point (logistic) against SS3's first selectivity parameter
  sel = e[quantity == "selectivity_length" & slot %in% c("peak", "l50")]
  sel[, ss3 := sapply(version, function(v) {
    i = match(v, sub("_.*$", "", x$fleet_names))
    if (grepl("_(1994_97|2004_09)$", v)) i = grep(paste0("^", sub("_.*", "", v), "_.*", sub("^[^_]+_", "", v), "$"), x$fleet_names)
    x$sel_ss3_pars[grepl(sprintf("\\(%d\\)$", x$ss3_fleet[i[1]]), Label)]$Value[1] })]
  save_csv(sel[, .(label, unit, opal = estimate, ss3)], "selectivity-vs-ss3")
  rd = e[parameter == "recruitment_deviation"]
  # deviations, not numbers: SS3's recruitment deviations on opal's years
  save_csv(rbindlist(lapply(-2:2, function(l) data.table(lag = l, cor_deviation =
    cor(rd$estimate, x$par0$rdev_y[match(rd$year + l, x$years)], use = "complete.obs")))), "recruitment-lags")
} else if (case == "epo") {
  fit = readRDS(file.path(Sys.getenv("EPO320_TMP", "/tmp/epo320"), "fits.rds"))$new_jit2
  e = named(fit)
  # O0 (SS3's parameters) and O2 of the case study's cache against SS3 B1
  tr = readRDS(file.path(root, "case-studies/epo-bet/vignettes/data/epo-bet-opal-cache.rds"))$trajectory
  ss = tr[model == "SS3 B1"]
  save_csv(rbindlist(lapply(c("O0", "O2"), function(m) cbind(model = m, lags(tr[model == m]$recruits, ss$recruits)))), "recruitment-lags")
  # the refit's recruitment is the cached O2's, so its rows are on the same calendar
  cat("refit vs cached O2, max relative recruitment difference:",
      max(abs(opal_report(fit)$number_ysa[seq_len(nrow(ss)), 1, 1] / tr[model == "O2"]$recruits - 1)), "\n")
  print(e[parameter == "recruitment_deviation"][c(1, .N), .(label, year, step_in_year)])
} else if (case == "swpo") {
  d = file.path(rep_dir, "swpo-alb/cache")
  mf = readRDS(file.path(d, "swpo-alb-cv.rds"))$cv$mf
  s = readRDS(file.path(d, "swpo-alb-step1-dt1.rds"))
  # the verb build with no bias adjustment, as the MFCL-derived configuration has
  cfg = parameter_values(s$cfg, "recruitment_bias_adjustment", init = 0)
  cfg = parameter_values(cfg, "initial_bias_adjustment", init = 0)
  msg = character()
  st = withCallingHandlers(opal_setup(cfg), message = function(m) { msg <<- c(msg, conditionMessage(m)); invokeRestart("muffleMessage") })
  writeLines(msg, file.path(out, "10-setup-messages.txt"))
  fit = opal_fit(opal_obj(st), newton_steps = 5L)
  e = named(fit, cfg)
  r = opal_report(fit); rd = e[parameter == "recruitment_deviation"]
  save_csv(lags(r$number_ysa[seq_len(nrow(rd)), 1, 1], mf$recruitment_y), "recruitment-lags")
  # each fleet's selectivity at age against every MFCL fleet's
  msel = t(sapply(seq_len(dim(mf$sel_fsa)[1]), function(f) colMeans(mf$sel_fsa[f, , ])))
  osel = r$sel_fya[, 1, ]
  M = suppressWarnings(sapply(seq_len(nrow(osel)), function(f) apply(msel, 1, function(g) cor(osel[f, ], g))))
  save_csv(data.table(fleet = s$fleet, cor_own = diag(M), cor_best = apply(M, 2, max, na.rm = TRUE),
                      best_mfcl_fleet = s$fleet[apply(M, 2, which.max)]), "selectivity-vs-mfcl")
}
