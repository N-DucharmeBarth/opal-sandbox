# Test 1: Newton stress. Catch x1, x1.5, x2, x3 and near depletion, at the
# true parameters. Per method: max relative catch residual, max F, non-finite
# objective or gradient, and the gradient of the truncated iteration versus
# the converged (k = 25) gradient.
# Rscript --no-init-file test1-newton-stress.R
source(file.path(dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)))), "setup.R"))

dat <- shark_data()
par <- make_par(shark_cfg())

# Stress: catches from F x mult along the true F path (f_path_catch()),
# so every stressed catch is feasible at the true parameters. Near depletion:
# the multiplier (grid 0.25) that takes terminal SSB/S0 closest to 0.05.
cfg25 <- shark_cfg("baranov", 25L)
base <- f_path_catch(par, cfg25, dat)
stress <- function(m) f_path_catch(par, cfg25, dat, m, base$F)
scan <- data.frame(mult = seq(1, 15, by = 0.25))
scan$depT <- sapply(scan$mult, function(m) tail(stress(m)$dep, 1))
m_dep <- scan$mult[which.min(abs(scan$depT - 0.05))]
cat("near-depletion multiplier:", m_dep, " terminal SSB/S0", scan$depT[scan$mult == m_dep], "\n")
# Infeasible catch: the data's catch x2 at the true parameters exceeds what
# the population can supply late in the series (reported separately).
mults <- c(1, 1.5, 2, 3, m_dep, 15, 30, 50)   # x15-x50: total F at age ~1-3.4 per year
rows <- list()
cases <- c(lapply(mults, function(m) list(m = m, lab = sprintf("F x%g", m))),
           list(list(m = 2, lab = "catch x2 (infeasible)")))
for (cs in cases) {
  m <- cs$m
  d <- dat
  d$catch <- if (grepl("infeasible", cs$lab)) dat$catch * 2 else stress(m)$catch
  g25 <- shark_obj(cfg25, d)$gr()
  true_dep <- if (grepl("infeasible", cs$lab)) NA else tail(stress(m)$dep, 1)
  trueF <- if (grepl("infeasible", cs$lab)) NA else max(stress(m)$F)
  for (meth in c("baranov_k2", "baranov_k3", "baranov_k6", "baranov_k25", "pope_1", "pope_4")) {
    cfg <- method_cfgs[[meth]]()
    pd <- point_diag(unlist(par[est_names]), cfg, d)
    obj <- shark_obj(cfg, d)
    fn <- obj$fn(); gr <- obj$gr()
    rows[[length(rows) + 1]] <- data.frame(
      test = "1-stress", case = cs$lab, method = meth,
      true_max_fleetF = trueF, true_depT = true_dep, max_cres = pd[["cres"]], max_Fage = pd[["fmax"]], dep = pd[["dep"]],
      nll = fn, nonfinite = !is.finite(fn) || any(!is.finite(gr)),
      grad_reldiff_vs_k25 = reldiff(gr, g25),
      grad_maxabs_diff = max(abs(gr - g25)))
  }
}
res <- do.call(rbind, rows)
print(res, digits = 3)
write.csv(res, file.path(proto_dir, "test1.csv"), row.names = FALSE)
