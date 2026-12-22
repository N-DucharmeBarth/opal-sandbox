# Task 3: NUTS on a fitted opal object via SparseNUTS, dense or sparse metric from the stored fit.
# args: model (fixed|random) metric (dense|sparse|stan) chains warmup draws seed [limit_min]
a <- commandArgs(TRUE); model <- a[1]; metric <- a[2]; chains <- as.integer(a[3]); warm <- as.integer(a[4])
ndraw <- as.integer(a[5]); seed <- as.integer(a[6])
source("/home/user/work/s/00-setup.R")
tag <- sprintf("03-mcmc-%s-%s", model, metric)
fit <- readRDS(file.path(OUT, if (model == "fixed") "01-fit-fixed.rds" else "02-fit-random.rds"))$fit
obj <- opal_rtmb(fit, fresh = TRUE)
bnd <- fit$bounds
if (length(fit$random)) {  # joint density: rebuild without random, all parameters free
  pl <- obj$env$parList(par = obj$env$last.par.best)
  obj <- RTMB::MakeADFun(func = cmb(opal_model, fit$data), parameters = pl, map = fit$map, random = NULL, silent = TRUE)
}
cat("n par:", length(obj$par), "\n")
t <- system.time(res <- SparseNUTS::sample_snuts(obj, num_samples = ndraw, num_warmup = warm, chains = chains, cores = min(chains, 4),
   init = "last.par.best", metric = metric, skip_optimization = FALSE, seed = seed, refresh = 0, print = FALSE,
   skip_monitor = FALSE, laplace = FALSE))
cat("wall s:", t[["elapsed"]], "\n")
saveRDS(list(res = res, sec = t[["elapsed"]], model = model, metric = metric, chains = chains, warm = warm, ndraw = ndraw), file.path(OUT, paste0(tag, ".rds")))
print(res$monitor[, c("rhat", "ess_bulk", "ess_tail")] |> summary())
