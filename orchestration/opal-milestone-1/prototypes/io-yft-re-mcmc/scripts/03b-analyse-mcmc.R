# args: rds-tag model(fixed|random)
a <- commandArgs(TRUE); tag <- a[1]; model <- a[2]; nthin <- as.integer(a[3])
source("/home/user/work/s/00-setup.R"); source("/home/user/work/s/common.R")
r <- readRDS(file.path(OUT, paste0(tag, ".rds"))); x <- r$res
sp <- x$sampler_params; mon <- as.data.frame(x$monitor)
nw <- x$warmup; cat("warmup:", nw, " dims:", dim(x$samples), "\n")
post <- lapply(sp, function(m) m[-seq_len(nw), , drop = FALSE])
div <- sapply(post, function(m) sum(m[, "divergent__"])); td <- sapply(post, function(m) mean(m[, "treedepth__"]))
mxtd <- sapply(post, function(m) sum(m[, "treedepth__"] >= as.numeric(x$max_treedepth))); nl <- sapply(post, function(m) mean(m[, "n_leapfrog__"]))
ss <- sapply(post, function(m) m[1, "stepsize__"])
diag <- list(divergences = div, mean_treedepth = td, n_max_treedepth = mxtd, mean_leapfrog = nl, stepsize = ss,
  n_draws_per_chain = sapply(post, nrow), sec_total = r$sec, timing = x$timing)
print(diag)
worst <- mon[order(mon$ess_bulk), c("variable", "rhat", "ess_bulk", "ess_tail")][1:12, ]; print(worst)
print(mon[order(-mon$rhat), c("variable", "rhat", "ess_bulk")][1:8, ])
# quantities on post-warmup draws
fit <- readRDS(file.path(OUT, "01-fit-fixed.rds"))$fit   # data/weights as in the fixed fit (same data list)
if (model == "fixed") { obj <- opal_rtmb(fit, fresh = TRUE) } else {
  fx <- fit; objf <- opal_rtmb(fx, fresh = TRUE); pl <- objf$env$parList(par = objf$env$last.par.best)
  xr <- opal_obj(suppressWarnings(opal_setup(make_cfg_re())))
  for (n in intersect(names(pl), names(xr$parameters))) if (length(pl[[n]]) == length(xr$parameters[[n]])) xr$parameters[[n]] <- pl[[n]]
  obj <- RTMB::MakeADFun(func = cmb(opal_model, xr$data), parameters = xr$parameters, map = xr$map, random = NULL, silent = TRUE) }
S <- x$samples[(nw + 1):dim(x$samples)[1], , , drop = FALSE]; S <- S[, , seq_len(dim(S)[3] - 1), drop = FALSE]  # drop lp__
dm <- matrix(S, ncol = dim(S)[3]); colnames(dm) <- dimnames(S)[[3]]
cat("draw matrix:", dim(dm), " obj par:", length(obj$par), "\n")
fw <- fleet_weights(fit); set.seed(7); idx <- sort(sample(nrow(dm), min(nthin, nrow(dm))))
t <- system.time(Q <- do.call(rbind, parallel::mclapply(seq_along(idx), function(i) { p <- dm[idx[i], ]; tryCatch(c(quantities(fit, obj, p)[c("B0","R0","sigma_r","depl_term","rdev_1","rdev_64","rdev_128","rdev_192","rdev_256","rdev_mean")] , msy_at(fit, obj, p, fw)), error = function(e) rep(NA_real_, 15)) }, mc.cores = 3)))
cat("quantity computation s:", t[[3]], "for", length(idx), "draws\n")
Qall <- do.call(rbind, parallel::mclapply(seq_len(nrow(dm)), function(i) { rp <- obj$report(dm[i, ]); c(B0 = rp$B0, depl_term = tail(rp$static_depletion_y, 1)) }, mc.cores = 3))
saveRDS(list(Q = Q, Qall = Qall, idx = idx), file.path(OUT, paste0(tag, "-Q.rds"))); cat("NA rows in Q:", sum(!complete.cases(Q)), "\n"); print(head(Q[!complete.cases(Q), , drop = FALSE]))
print(apply(Q, 2, qs)); print(apply(Qall, 2, qs))
cm <- cor(dm); diag(cm) <- 0; hi <- which(abs(cm) > 0.9, arr.ind = TRUE); hi <- hi[hi[,1] < hi[,2], , drop = FALSE]
cat("pairs |cor|>0.9:", nrow(hi), "\n"); print(head(data.frame(a = colnames(dm)[hi[,1]], b = colnames(dm)[hi[,2]], cor = cm[hi]), 15))
# divergence locations: mean of each parameter in divergent vs not
dv <- unlist(lapply(post, function(m) m[, "divergent__"] == 1))
if (sum(dv) > 0) { z <- scale(dm); dz <- colMeans(z[dv, , drop = FALSE]); print(head(sort(abs(dz), decreasing = TRUE), 10)) }
saveRDS(list(diag = diag, worst = worst, Q = Q, Qall = Qall, idx = idx, hi = if (nrow(hi)) data.frame(a = colnames(dm)[hi[,1]], b = colnames(dm)[hi[,2]], cor = cm[hi]) else NULL,
  monitor = mon), file.path(OUT, paste0(tag, "-analysis.rds")))
