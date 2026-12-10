# Test 2 for the methods of brief section 5: Pope without the harvest-rate
# cap (at test 2's draws, regenerated with the same seed) and estimated F
# (CV 0.05, centred; draws around its own mode, as test 2 does for Baranov).
# Rscript --no-init-file test2b-map-section5.R
source(file.path(dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)))), "setup.R"))

dat <- shark_data()
ndraw <- as.integer(Sys.getenv("NDRAW", "1000"))

fit_mode <- function(meth) {
  f <- file.path(proto_dir, "cache", paste0("mode-", meth, ".rds"))
  if (file.exists(f)) return(readRDS(f))
  obj <- shark_obj(method_cfgs[[meth]](), dat)
  opt <- nlminb(obj$par, obj$fn, obj$gr, control = list(eval.max = 4000, iter.max = 2000))
  for (i in 1:3) opt$par <- opt$par - as.vector(solve(optimHess(opt$par, obj$fn, obj$gr), as.vector(obj$gr(opt$par))))
  H <- optimHess(opt$par, obj$fn, obj$gr)
  out <- list(par = opt$par, nll = obj$fn(opt$par), maxgrad = max(abs(obj$gr(opt$par))),
              H = H, conv = opt$convergence)
  saveRDS(out, f)
  out
}

make_draws <- function(md, bounds) {
  set.seed(20261210)
  L <- t(chol(solve(md$H)))
  z <- matrix(rnorm(ndraw * length(md$par)), length(md$par))
  list(mvn_x1 = t(md$par + L %*% z), mvn_x3 = t(md$par + 3 * L %*% z),
       uniform = t(sapply(seq_len(ndraw), function(i) runif(length(bounds$lo), bounds$lo, bounds$hi))))
}
base_bounds <- function(md) {
  nm <- names(md$par); lo <- hi <- md$par
  lo[nm == "log_R0"] <- log(1000) - 2;  hi[nm == "log_R0"] <- log(1000) + 2
  lo[nm == "rec_dev"] <- -1.8;           hi[nm == "rec_dev"] <- 1.8
  lo[nm == "sel_a50"] <- 40;             hi[nm == "sel_a50"] <- 250
  lo[nm == "sel_log_slope"] <- log(0.02); hi[nm == "sel_log_slope"] <- log(1)
  lo[nm == "log_q"] <- md$par[nm == "log_q"] - 3; hi[nm == "log_q"] <- md$par[nm == "log_q"] + 3
  lo[nm %in% c("log_Fbar", "F_dev")] <- log(1e-4); hi[nm %in% c("log_Fbar", "F_dev")] <- log(3)
  lo[nm == "log_sigma_F"] <- log(0.05); hi[nm == "log_sigma_F"] <- log(3)
  list(lo = lo, hi = hi)
}

summarise_map <- function(D, dn, meth) {
  fin <- is.finite(D[, "nll"])
  cres <- ifelse(is.finite(D[, "cres"]), D[, "cres"], Inf)
  data.frame(test = "2-map", case = dn, method = meth, n = nrow(D),
    frac_cres_gt_1e6 = mean(cres > 1e-6), frac_cres_gt_1e3 = mean(cres > 1e-3),
    frac_cres_gt_1e1 = mean(cres > 0.1), frac_nonfinite = mean(!fin),
    median_cres = median(cres), max_F_q99 = unname(quantile(D[, "fmax"], 0.99, na.rm = TRUE)),
    frac_dep_lt_0.1 = mean(D[, "dep"] < 0.1, na.rm = TRUE))
}

rows <- list()
mdb <- fit_mode("baranov_k3")
db <- make_draws(mdb, base_bounds(mdb))
for (dn in names(db)) {
  cfg <- method_cfgs$pope_1_nocap()
  D <- t(apply(db[[dn]], 1, point_diag, cfg = cfg, dat = dat))
  rows[[length(rows) + 1]] <- summarise_map(D, dn, "pope_1_nocap"); cat(dn, "nocap done\n")
}
mde <- fit_mode("estf05_c")
cat("estf05_c mode nll", mde$nll, "max|grad|", mde$maxgrad, "\n")
de <- make_draws(mde, base_bounds(mde))
for (dn in names(de)) {
  cfg <- method_cfgs$estf05_c()
  D <- t(apply(de[[dn]], 1, point_diag, cfg = cfg, dat = dat))
  rows[[length(rows) + 1]] <- summarise_map(D, dn, "estf05_c"); cat(dn, "estf done\n")
}
res <- do.call(rbind, rows)
print(res, digits = 3)
write.csv(res, file.path(proto_dir, "test2b.csv"), row.names = FALSE)
