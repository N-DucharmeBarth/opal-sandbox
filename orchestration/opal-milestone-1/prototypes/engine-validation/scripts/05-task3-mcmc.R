# Task 3: NUTS on io-yft (sigma_R fixed, sigma_R = 0.6), the way opal_mcmc() sets it up, with the selectivity of fisheries 14 and 15 fixed at the MLE.
# args: variant (dense|stan) chains warmup draws seed. dense: Qinv from the fitted Hessian, skip_optimization = TRUE, no bounds (SparseNUTS 1.0.2
# refuses bounds with a dense metric); stan: opal_mcmc()'s own default (stan metric, bounds, skip_optimization).
a <- commandArgs(TRUE); variant <- a[1]; chains <- as.integer(a[2]); warm <- as.integer(a[3]); ndraw <- as.integer(a[4]); seed <- as.integer(a[5])
source("/home/user/opal-sandbox/orchestration/opal-milestone-1/prototypes/engine-validation/scripts/00-common.R")
m <- model_inputs("io-yft"); map <- m$map; mm <- matrix(as.integer(as.character(map$par_sel)), nrow(m$parameters$par_sel)); mm[14:15, ] <- NA
if (variant == "dense2") mm[c(1, 2, 3, 10, 12), 2] <- NA   # widths below one length bin for well-sampled fleets (review: fisheries 1, 2, 3, 10, 12) fixed at their estimates
map$par_sel <- factor(mm)
obj <- RTMB::MakeADFun(func = cmb(opal_model, m$data), parameters = m$parameters, map = map, silent = TRUE)
cat("n par", length(obj$par), " fn", obj$fn(obj$par), " max|gr|", max(abs(obj$gr(obj$par))), "\n")
th <- obj$par; nm <- opal:::.opal_expand_parameter_names(names(th)); b <- m$bounds; bn <- b$names %||% names(b$lower)
lower <- rep(-Inf, length(th)); upper <- rep(Inf, length(th)); i <- match(nm, bn); lower[!is.na(i)] <- b$lower[i[!is.na(i)]]; upper[!is.na(i)] <- b$upper[i[!is.na(i)]]
cat("bounded parameters:", sum(is.finite(lower) | is.finite(upper)), "\n")
args <- list(obj = obj, num_samples = ndraw, num_warmup = warm, chains = chains, cores = min(chains, 4), init = "last.par.best", laplace = FALSE, seed = seed, refresh = as.integer(Sys.getenv("EV_REFRESH", "0")), print = FALSE, skip_monitor = FALSE, control = list(adapt_delta = 0.9))
if (variant %in% c("dense", "dense2")) {
  t <- system.time({ H <- obj$he(th); H <- (H + t(H)) / 2; Qinv <- solve(H) })[[3]]; ev <- eigen(H, only.values = TRUE)$values
  cat("Hessian s", t, " eig range", range(ev), "\n"); args <- c(args, list(metric = "dense", skip_optimization = TRUE, Q = H, Qinv = Qinv))
} else { args <- c(args, list(metric = "stan", skip_optimization = TRUE, lower = lower, upper = upper)) }
t <- system.time(res <- do.call(SparseNUTS::sample_snuts, args))[[3]]; cat("wall s:", t, "\n")
nw <- res$warmup; post <- lapply(res$sampler_params, function(x) x[-seq_len(nw), , drop = FALSE])
mon <- as.data.frame(res$monitor); mon$variable <- rownames(mon) %||% mon$variable
divs <- sapply(post, function(x) sum(x[, "divergent__"])); nd <- sapply(post, nrow)
S <- list(variant = variant, chains = chains, warm = warm, ndraw = ndraw, sec = t, divergent = divs, n_post = nd, div_rate = sum(divs) / sum(nd), leap = sapply(post, function(x) mean(x[, "n_leapfrog__"])), step = sapply(post, function(x) x[1, "stepsize__"]),
  depth = sapply(post, function(x) mean(x[, "treedepth__"])), rhat_max = max(mon$rhat, na.rm = TRUE), ess_bulk_min = min(mon$ess_bulk, na.rm = TRUE), ess_tail_min = min(mon$ess_tail, na.rm = TRUE),
  n_rhat_gt_1.01 = sum(mon$rhat > 1.01, na.rm = TRUE), monitor = mon, lower = lower, upper = upper)
d <- res$samples; if (length(dim(d)) == 3) { dm <- apply(d, 3, function(z) z); S$frac_outside_bounds <- mean(apply(dm, 1, function(r) any(r < lower | r > upper))); S$n_outside_each <- colSums(sweep(dm, 2, lower, "<") | sweep(dm, 2, upper, ">")) }
S$mon_sigmaR_note <- "sigma_R fixed"
saveRDS(S, file.path(OUT, sprintf("t3-mcmc-%s%s.rds", variant, Sys.getenv("EV_TAG", "")))); saveRDS(res$samples, sprintf("/home/user/work/s/t3-draws-%s%s.rds", variant, Sys.getenv("EV_TAG", "")))
cat(sprintf("RESULT %s: max rhat %.3f  min ess_bulk %.0f  min ess_tail %.0f  divergent %d / %d (%.2f%%)  leap %s  step %s  wall %.0f s\n", variant, S$rhat_max, S$ess_bulk_min, S$ess_tail_min, sum(divs), sum(nd), 100 * S$div_rate, paste(round(S$leap, 1), collapse = " "), paste(round(S$step, 3), collapse = " "), t))
print(head(mon[order(mon$ess_bulk), c("variable", "rhat", "ess_bulk", "ess_tail")], 12))
