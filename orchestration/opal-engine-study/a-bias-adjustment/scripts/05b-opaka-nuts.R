# Task 3 (opaka): NUTS, 4 chains x (500 + 1000), dense metric from the joint Hessian at the fitted point, no bounds passed to SparseNUTS.
# args: fixed|re   (fixed: sigma_R fixed at 0.52; re: sigma_R free, started from the Laplace optimum). bias_adj_y = 1 in both.
source("/home/user/wt-a/orchestration/opal-engine-study/a-bias-adjustment/scripts/03-lib.R")
mode <- commandArgs(TRUE)[1]; m <- model_inputs("opaka"); d <- m$data; d$bias_adj_y <- rep(1, length(d$bias_adj_y))
if (mode == "fixed") { f <- pen_fit(m, d, log_sigma_r = log(0.52)); obj <- f$obj; par0 <- f$par }
if (mode == "re") {
  lap <- readRDS(file.path(OUT, "02-opaka-full.rds")); ro <- re_obj(m, data = d); ro$fn(lap$par); pj <- ro$env$parList(par = ro$env$last.par.best)
  obj <- RTMB::MakeADFun(func = cmb(opal_model, d), parameters = pj, map = re_map(m), random = NULL, silent = TRUE); par0 <- obj$par }
cat(mode, "n par", length(obj$par), "max gr at start", max(abs(obj$gr(par0))), "\n")
H <- obj$he(par0); H <- (H + t(H)) / 2; ev <- eigen(H, symmetric = TRUE); cat("Hessian eig range", range(ev$values), "\n")
if (any(ev$values <= 1e-6)) H <- ev$vectors %*% (pmax(abs(ev$values), 1e-3) * t(ev$vectors)); Qinv <- solve(H); Qinv <- (Qinv + t(Qinv)) / 2
obj$par <- par0; obj$fn(par0)
t <- system.time(res <- SparseNUTS::sample_snuts(obj, num_samples = 1000, num_warmup = 500, chains = 4, cores = 2, init = "last.par.best", metric = "dense",
  skip_optimization = TRUE, Qinv = Qinv, laplace = FALSE, seed = 20261218, refresh = 0, print = FALSE, skip_monitor = FALSE))
cat("wall s:", t[["elapsed"]], "\n")
x <- res; nw <- x$warmup; S <- x$samples[(nw + 1):dim(x$samples)[1], , , drop = FALSE]; S <- S[, , seq_len(dim(S)[3] - 1), drop = FALSE]; dm <- matrix(S, ncol = dim(S)[3]); colnames(dm) <- dimnames(S)[[3]]
Qall <- t(apply(dm, 1, function(p) { rp <- obj$report(p); c(B0 = rp$B0, depl_term = tail(rp$static_depletion_y, 1), sigma_r = rp$sigma_r) }))
set.seed(7); idx <- sort(sample(nrow(dm), 300)); Q <- t(sapply(idx, function(i) qty(obj, dm[i, ], d, "opaka")))
post <- lapply(x$sampler_params, function(mm) mm[-seq_len(nw), , drop = FALSE])
diag <- list(divergences = sapply(post, function(mm) sum(mm[, "divergent__"])), mean_treedepth = sapply(post, function(mm) mean(mm[, "treedepth__"])), stepsize = sapply(post, function(mm) mm[1, "stepsize__"]))
mon <- as.data.frame(x$monitor); diag$rhat_max <- max(mon$rhat, na.rm = TRUE); diag$ess_bulk_min <- min(mon$ess_bulk, na.rm = TRUE)
saveRDS(list(mode = mode, sec = t[["elapsed"]], Qall = Qall, Q = Q, diag = diag, monitor = mon[, c("variable", "mean", "median", "sd", "rhat", "ess_bulk")], eig = range(ev$values)), file.path(OUT, sprintf("05b-opaka-nuts-%s.rds", mode)))
print(diag); print(apply(Qall, 2, function(z) c(mean = mean(z), median = median(z), sd = sd(z)))); print(apply(Q, 2, function(z) c(mean = mean(z), median = median(z))))
