# Step 8: short MCMC pilot, joint density (states are parameters), SparseNUTS. Rscript 08-mcmc.R <model> <metric> <warmup> <samples> <chains>
args <- commandArgs(TRUE); model <- args[1]; metric <- args[2]; nw <- as.integer(args[3]); ns <- as.integer(args[4]); ch <- as.integer(args[5])
.libPaths(c("/home/user/lib-proto", .libPaths()))
A <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a"
source(file.path(A, "common.R"))
set_compress(FALSE)
options(opal.proto.fixed = (model != "opaka"), opal.proto.sel = "batched", opal.proto.zero_cells = TRUE, opal.proto.dyn = "lean",
        opal.proto.dyn_skip0 = TRUE, opal.proto.lik = "lean")
inp <- state_inputs(model, "random")
# start at the fitted mode if a fit was saved
fitf <- file.path(A, "output", sprintf("fit-%s-random.rds", model))
oj <- state_obj(inp, FALSE)
oL <- state_obj(inp, TRUE)
obj_use <- if (metric == "sparse") oL else oj
init <- oj$par
if (file.exists(fitf)) { ft <- readRDS(fitf); cat("start from the saved fit's fixed effects\n") }
# bias adjustment "one" is the MCMC mode of the contract (slot 4); the data's ramp is kept here (stated)
th <- init
t_gr <- median(sapply(1:5, function(i) system.time(oj$gr(th + rnorm(length(th), 0, 1e-9)))[[3]]))
cat(sprintf("joint gradient %.4f s, %d parameters\n", t_gr, length(th)))
lower <- rep(-Inf, length(th)); upper <- rep(Inf, length(th))
lower[names(th) == "log_sigma_N"] <- log(0.005); upper[names(th) == "log_sigma_N"] <- log(1.5)
t0 <- proc.time()[[3]]
res <- SparseNUTS::sample_snuts(obj = obj_use, globals = opal_globals(), init = "last.par.best", metric = metric, skip_optimization = (Sys.getenv("SKIPOPT","1") == "1"),
  laplace = FALSE, num_warmup = nw, num_samples = ns, chains = ch, cores = min(ch, 2L), lower = if (metric == "sparse") NULL else lower, upper = if (metric == "sparse") NULL else upper, seed = 1, control = list(adapt_delta = 0.9))
tt <- proc.time()[[3]] - t0
cat(sprintf("MCMC %s: %.1f s\n", metric, tt))
saveRDS(res, file.path(A, "output", sprintf("mcmc-%s-%s.rds", model, metric)))
sp <- as.data.frame(res$monitor); cat("monitor columns:", paste(colnames(sp), collapse = ", "), "\n")
rh <- sp[[grep("^Rhat$|^rhat$", colnames(sp), value = TRUE)[1]]]; es <- sp[[grep("ess_bulk|n_eff|ess", colnames(sp), value = TRUE)[1]]]
cat("Rhat summary:\n"); print(summary(rh)); cat("ESS summary:\n"); print(summary(es))
sampler <- lapply(res$sampler_params, function(m) c(leapfrog_mean = mean(m[, "n_leapfrog__"]), treedepth_mean = mean(m[, "treedepth__"]), divergent = sum(m[, "divergent__"]), stepsize = m[nrow(m), "stepsize__"]))
print(do.call(rbind, sampler))
fx <- rownames(sp)[!grepl("^logN", rownames(sp))]; print(sp[fx, ])
out <- data.frame(model = model, metric = metric, warmup = nw, samples = ns, chains = ch, time_s = tt, grad_s = t_gr,
  max_rhat = max(rh, na.rm = TRUE), min_neff = min(es, na.rm = TRUE), leapfrog_mean = mean(sapply(sampler, `[`, "leapfrog_mean")),
  divergences = sum(sapply(sampler, `[`, "divergent")), load = as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1]))
print(t(out)); write.csv(out, file.path(A, "output", sprintf("mcmc-%s-%s.csv", model, metric)), row.names = FALSE)
