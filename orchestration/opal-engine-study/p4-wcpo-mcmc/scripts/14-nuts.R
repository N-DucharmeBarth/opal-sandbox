# Step 4: NUTS on the joint WCPO bigeye posterior (rdev_y sampled, sigma_R fixed 0.6 as opal_baseline_map), dense metric from the penalised fit's Hessian.
# args: tag chains warmup draws seed metric(dense|diag|stan) priors(none|wide)
a <- commandArgs(TRUE); tag <- a[1]; chains <- as.integer(a[2]); warm <- as.integer(a[3]); ndraw <- as.integer(a[4]); seed <- as.integer(a[5]); metric <- a[6]; pri <- a[7]
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p4-wcpo-mcmc/scripts/12-common.R")
f <- readRDS(file.path(SCR, "12-pen-fit-full.rds"))$fit; hh <- readRDS(file.path(SCR, "13-hessian.rds")); th <- hh$th; H <- hh$H
base <- cmb(opal_model, D0)
fn <- base; if (pri == "wide") stop("wide-prior variant: see 14b")
obj <- RTMB::MakeADFun(func = fn, parameters = f$fit$parameters, map = M0, silent = TRUE)
b <- opal_baseline_bounds; lower <- b$lower; upper <- b$upper; stopifnot(length(lower) == length(th), identical(names(th), names(obj$par)))
Qinv <- solve(H)
if (metric == "diag") { Qinv <- diag(1 / diag(H)); metric_arg <- "dense" } else metric_arg <- metric
args <- list(obj = obj, num_samples = ndraw, num_warmup = warm, chains = chains, cores = min(chains, 2), init = "last.par.best", laplace = FALSE, seed = seed,
  refresh = 50L, print = FALSE, skip_monitor = FALSE, control = list(adapt_delta = 0.9), metric = metric_arg, skip_optimization = TRUE, Q = H, Qinv = Qinv)
cat("start: load", load1(), " tag", tag, " metric", metric, " warm", warm, " draws", ndraw, "\n")
t <- system.time(res <- do.call(SparseNUTS::sample_snuts, args))[[3]]; cat("wall s:", t, " load", load1(), "\n")
saveRDS(res, file.path(SCR, sprintf("14-res-%s.rds", tag)))
nw <- res$warmup; post <- lapply(res$sampler_params, function(x) x[-seq_len(nw), , drop = FALSE]); wp <- lapply(res$sampler_params, function(x) x[seq_len(nw), , drop = FALSE])
mon <- as.data.frame(res$monitor); mon$variable <- rownames(mon) %||% mon$variable
md <- max(res$sampler_params[[1]][, "treedepth__"])
S <- list(tag = tag, metric = metric, chains = chains, warm = warm, ndraw = ndraw, wall = t, load_end = load1(),
  per_chain = data.frame(chain = seq_len(chains), leap_mean = sapply(post, function(x) mean(x[, "n_leapfrog__"])), leap_max = sapply(post, function(x) max(x[, "n_leapfrog__"])),
    leap_mean_warm = sapply(wp, function(x) mean(x[, "n_leapfrog__"])), depth_mean = sapply(post, function(x) mean(x[, "treedepth__"])), depth_max = sapply(post, function(x) max(x[, "treedepth__"])),
    depth_hits = sapply(post, function(x) sum(x[, "treedepth__"] >= 10)), div = sapply(post, function(x) sum(x[, "divergent__"])), div_warm = sapply(wp, function(x) sum(x[, "divergent__"])),
    step = sapply(post, function(x) x[1, "stepsize__"]), accept = sapply(post, function(x) mean(x[, "accept_stat__"]))),
  rhat_max = max(mon$rhat, na.rm = TRUE), ess_bulk_min = min(mon$ess_bulk, na.rm = TRUE), ess_tail_min = min(mon$ess_tail, na.rm = TRUE), n_rhat_gt_1.01 = sum(mon$rhat > 1.01, na.rm = TRUE), n_rhat_gt_1.1 = sum(mon$rhat > 1.1, na.rm = TRUE), monitor = mon)
d <- res$samples; cat("samples dim", dim(d), "\n")
cat(sprintf("RESULT %s: max rhat %.3f  min ess_bulk %.0f  div %s  leap %s  step %s  wall %.0f s\n", tag, S$rhat_max, S$ess_bulk_min, paste(S$per_chain$div, collapse = "/"), paste(round(S$per_chain$leap_mean, 1), collapse = " "), paste(signif(S$per_chain$step, 3), collapse = " "), t))
saveRDS(S, file.path(OUT, sprintf("14-summary-%s.rds", tag)))
print(head(mon[order(-mon$rhat), c("variable", "rhat", "ess_bulk", "ess_tail")], 12))
