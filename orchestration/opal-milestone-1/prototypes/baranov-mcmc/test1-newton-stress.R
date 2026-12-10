# Test 1: Newton stress. Catch x1, x1.5, x2, x3 and near depletion, at the
# true parameters. Per method: max relative catch residual, max F, non-finite
# objective or gradient, and the gradient of the truncated iteration versus
# the converged (k = 25) gradient.
# Rscript --no-init-file test1-newton-stress.R
source(file.path(dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)))), "setup.R"))

dat <- shark_data()
par <- make_par(shark_cfg())

# Near depletion: the largest multiplier (grid of 0.1) at which converged
# Baranov still matches the catch (residual < 1e-8), i.e. the catch is just
# below what the population can supply in its worst year.
cfg25 <- shark_cfg("baranov", 25L)
scan <- data.frame(mult = seq(3, 12, by = 0.25))
scan$cres <- sapply(scan$mult, function(m) {
  d <- dat; d$catch <- d$catch * m
  point_diag(unlist(par[est_names]), cfg25, d)[["cres"]]
})
print(scan)
good <- is.finite(scan$cres) & scan$cres < 1e-8
first_bad <- which(!good)[1]
stopifnot(!is.na(first_bad), first_bad > 1)
m_dep <- scan$mult[first_bad - 1]
cat("near-depletion multiplier:", m_dep, "\n")

mults <- c(1, 1.5, 2, 3, m_dep)
rows <- list()
for (m in mults) {
  d <- dat; d$catch <- d$catch * m
  g25 <- shark_obj(cfg25, d)$gr()
  for (meth in c("baranov_k2", "baranov_k3", "baranov_k6", "baranov_k25", "pope_1", "pope_4")) {
    cfg <- method_cfgs[[meth]]()
    pd <- point_diag(unlist(par[est_names]), cfg, d)
    obj <- shark_obj(cfg, d)
    fn <- obj$fn(); gr <- obj$gr()
    rows[[length(rows) + 1]] <- data.frame(
      test = "1-stress", case = sprintf("catch x%g", m), method = meth,
      max_cres = pd[["cres"]], max_F = pd[["fmax"]], dep = pd[["dep"]],
      nll = fn, nonfinite = !is.finite(fn) || any(!is.finite(gr)),
      grad_reldiff_vs_k25 = reldiff(gr, g25),
      grad_maxabs_diff = max(abs(gr - g25)))
  }
}
res <- do.call(rbind, rows)
print(res, digits = 3)
write.csv(res, file.path(proto_dir, "test1.csv"), row.names = FALSE)
