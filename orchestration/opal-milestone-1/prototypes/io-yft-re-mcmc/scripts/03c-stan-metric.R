# Task 3 (comparison): opal's default metric (stan diagonal), 2 chains, run under `timeout 1800`; progress printed every 10 iterations.
source("/home/user/work/s/00-setup.R")
fit <- readRDS(file.path(OUT, "01-fit-fixed.rds"))$fit
obj <- opal_rtmb(fit, fresh = TRUE)
t <- system.time(res <- SparseNUTS::sample_snuts(obj, num_samples = 150, num_warmup = 150, chains = 2, cores = 2, init = "last.par.best",
  metric = "stan", skip_optimization = TRUE, laplace = FALSE, seed = 20261218, refresh = 10, print = TRUE, skip_monitor = TRUE))
cat("wall s:", t[[3]], "\n"); saveRDS(res, file.path(OUT, "03c-stan-metric.rds"))
