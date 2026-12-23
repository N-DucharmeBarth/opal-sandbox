# NUTS on the fixed-sigma model with the selectivity of fisheries 14 and 15 (1 and 0 LF observations) fixed at the MLE.
# Otherwise as the measurement run's 03a (dense metric from SparseNUTS's own optimisation, no bounds, same seed).
.libPaths(c("/home/user/work/lib", .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB)})
TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")
fit <- readRDS("/home/user/work/s/out/01-fit-fixed.rds")$fit
obj <- opal_rtmb(fit, fresh = TRUE); pl <- obj$env$parList(par = obj$env$last.par.best)
map <- fit$map; m <- matrix(as.integer(as.character(map$par_sel)), nrow(pl$par_sel)); m[14:15, ] <- NA; map$par_sel <- factor(m)
obj2 <- RTMB::MakeADFun(func = cmb(opal_model, fit$data), parameters = pl, map = map, silent = TRUE)
cat("n par:", length(obj2$par), " fn:", obj2$fn(obj2$par), " max gr:", max(abs(obj2$gr(obj2$par))), "\n")
t <- system.time(res <- SparseNUTS::sample_snuts(obj2, num_samples = 500, num_warmup = 300, chains = 3, cores = 3,
   init = "last.par.best", metric = "dense", skip_optimization = FALSE, seed = 20261218, refresh = 0, print = FALSE, skip_monitor = FALSE, laplace = FALSE))
cat("wall s:", t[["elapsed"]], "\n")
saveRDS(list(res = res, sec = t[["elapsed"]]), "/home/user/work/out/m1-nuts-fix-sel.rds")
nw <- res$warmup; post <- lapply(res$sampler_params, function(x) x[-seq_len(nw), , drop = FALSE])
cat("div:", sapply(post, function(x) sum(x[, "divergent__"])), " leap:", sapply(post, function(x) mean(x[, "n_leapfrog__"])), " step:", sapply(post, function(x) x[1, "stepsize__"]), "\n")
mon <- as.data.frame(res$monitor); print(mon[order(mon$ess_bulk), c("variable", "rhat", "ess_bulk", "ess_tail")][1:10, ]); cat("max rhat", max(mon$rhat, na.rm = TRUE), "\n")
