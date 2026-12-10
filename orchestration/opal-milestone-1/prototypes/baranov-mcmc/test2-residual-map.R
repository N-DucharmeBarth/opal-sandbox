# Test 2: residual map. Fit Baranov k = 3 to the data (nlminb), then evaluate
# the model at points drawn widely around the mode:
#   mvn_x1, mvn_x3: multivariate normal from the inverse Hessian, SD x1 and x3;
#   uniform: prior-like uniform draws within bounds (below).
# Per draw set and method (Baranov k = 2, 3, 6; Pope 1 for reference):
# fraction of points with catch residual > 1e-6, > 1e-3, non-finite objective.
# Rscript --no-init-file test2-residual-map.R
source(file.path(dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)))), "setup.R"))

dat <- shark_data()
ndraw <- as.integer(Sys.getenv("NDRAW", "1000"))

fit_mode <- function(meth) {
  f <- file.path(proto_dir, "cache", paste0("mode-", meth, ".rds"))
  if (file.exists(f)) return(readRDS(f))
  obj <- shark_obj(method_cfgs[[meth]](), dat)
  opt <- nlminb(obj$par, obj$fn, obj$gr, control = list(eval.max = 2000, iter.max = 1000))
  for (i in 1:3) opt$par <- opt$par - as.vector(solve(optimHess(opt$par, obj$fn, obj$gr), as.vector(obj$gr(opt$par))))
  H <- optimHess(opt$par, obj$fn, obj$gr)
  out <- list(par = opt$par, nll = obj$fn(opt$par), maxgrad = max(abs(obj$gr(opt$par))),
              H = H, conv = opt$convergence)
  saveRDS(out, f)
  out
}

md <- fit_mode("baranov_k3")
cat("mode nll", md$nll, "max|grad|", md$maxgrad, "\n")
V <- solve(md$H)
nm <- names(md$par)
set.seed(20261210)
L <- t(chol(V))
z <- matrix(rnorm(ndraw * length(md$par)), length(md$par))
draws <- list(
  mvn_x1 = t(md$par + L %*% z),
  mvn_x3 = t(md$par + 3 * L %*% z))
# uniform bounds (prior-like)
lo <- hi <- md$par
lo[nm == "log_R0"] <- log(1000) - 2;  hi[nm == "log_R0"] <- log(1000) + 2
lo[nm == "rec_dev"] <- -1.8;           hi[nm == "rec_dev"] <- 1.8
lo[nm == "sel_a50"] <- 40;             hi[nm == "sel_a50"] <- 250
lo[nm == "sel_log_slope"] <- log(0.02); hi[nm == "sel_log_slope"] <- log(1)
lo[nm == "log_q"] <- md$par[nm == "log_q"] - 3; hi[nm == "log_q"] <- md$par[nm == "log_q"] + 3
draws$uniform <- t(sapply(seq_len(ndraw), function(i) runif(length(lo), lo, hi)))

rows <- list(); pts <- list()
for (dn in names(draws)) for (meth in c("baranov_k2", "baranov_k3", "baranov_k6", "baranov_k25", "pope_1")) {
  cfg <- method_cfgs[[meth]]()
  D <- t(apply(draws[[dn]], 1, point_diag, cfg = cfg, dat = dat))
  pts[[paste(dn, meth)]] <- data.frame(draws = dn, method = meth, D)
  fin <- is.finite(D[, "nll"])
  cres <- ifelse(is.finite(D[, "cres"]), D[, "cres"], Inf)
  rows[[length(rows) + 1]] <- data.frame(
    test = "2-map", case = dn, method = meth, n = nrow(D),
    frac_cres_gt_1e6 = mean(cres > 1e-6), frac_cres_gt_1e3 = mean(cres > 1e-3),
    frac_cres_gt_1e1 = mean(cres > 0.1),
    frac_nonfinite = mean(!fin),
    median_cres = median(cres), max_F_q99 = unname(quantile(D[, "fmax"], 0.99, na.rm = TRUE)),
    frac_dep_lt_0.1 = mean(D[, "dep"] < 0.1, na.rm = TRUE))
  cat(dn, meth, "done\n")
}
res <- do.call(rbind, rows)
print(res, digits = 3)
write.csv(res, file.path(proto_dir, "test2.csv"), row.names = FALSE)
saveRDS(pts, file.path(proto_dir, "cache", "test2-points.rds"))
