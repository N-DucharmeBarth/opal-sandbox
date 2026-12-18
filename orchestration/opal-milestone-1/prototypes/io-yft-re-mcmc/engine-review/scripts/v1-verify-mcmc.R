.libPaths(c("/home/user/work/lib", .libPaths()))
suppressPackageStartupMessages({library(opal); library(posterior)})
O <- "/home/user/work/s/out"
fit <- readRDS(file.path(O, "01-fit-fixed.rds"))$fit
# par_sel layout
ps <- fit$parameters$par_sel; mp <- fit$map$par_sel
cat("par_sel dim:", dim(ps), " n estimated:", sum(!is.na(mp)), "\n")
mpm <- matrix(as.integer(as.character(mp)), nrow(ps), ncol(ps))
est <- which(!is.na(mpm)); # element order of estimated = order of factor levels
lay <- data.frame(k = seq_along(est), fishery = row(ps)[est], slot = col(ps)[est], lev = mpm[est])
lay <- lay[order(lay$lev), ]; lay$k <- seq_len(nrow(lay))
lay$sel_type <- fit$data$sel_type_f[lay$fishery]; lay$basis <- if (is.null(fit$data$sel_basis_f)) NA else fit$data$sel_basis_f[lay$fishery]
nm <- names(fit$fit$opt$par); ipar <- which(nm == "par_sel")
lay$mle <- fit$fit$opt$par[ipar]; lay$lower <- fit$bounds$lower[ipar]; lay$upper <- fit$bounds$upper[ipar]
cat("sel_type_f:", fit$data$sel_type_f, "\n"); cat("removal_switch_f:", fit$data$removal_switch_f, "\n")
cat("lf_n_f:", fit$data$lf_n_f, " lf_fishery_f:", fit$data$lf_fishery_f, "\n")
str(fit$data$priors, max.level = 2, list.len = 6)
for (tag in c("fixed", "random")) {
  cat("\n================ ", tag, "\n")
  r <- readRDS(file.path(O, sprintf("03-mcmc-%s-dense.rds", tag))); x <- r$res; nw <- x$warmup
  S <- x$samples[(nw + 1):dim(x$samples)[1], , , drop = FALSE]
  d <- as_draws_array(S); sm <- summarise_draws(d, "mean", "sd", "rhat", "ess_bulk", "ess_tail")
  cat("max rhat", max(sm$rhat, na.rm = TRUE), " n>1.01:", sum(sm$rhat > 1.01, na.rm = TRUE), " min/median ess_bulk", min(sm$ess_bulk), median(sm$ess_bulk), " min tail", min(sm$ess_tail), " n bulk<400:", sum(sm$ess_bulk < 400), "\n")
  post <- lapply(x$sampler_params, function(m) m[-seq_len(nw), , drop = FALSE])
  cat("div:", sapply(post, function(m) sum(m[, "divergent__"])), " steps:", sapply(post, function(m) m[1, "stepsize__"]), " leap:", sapply(post, function(m) mean(m[, "n_leapfrog__"])), "\n")
  cat("warmup div:", sapply(x$sampler_params, function(m) sum(m[seq_len(nw), "divergent__"])), " total grads:", sapply(x$sampler_params, function(m) sum(m[, "n_leapfrog__"])), "\n")
  cat("accept:", sapply(post, function(m) mean(m[, "accept_stat__"])), "\n")
  ss <- as.data.frame(sm[grepl("par_sel", sm$variable), ]); ss$k <- as.integer(sub("par_sel\\[(\\d+)\\]", "\\1", ss$variable))
  ss <- merge(lay, ss, by = "k"); ss <- ss[order(ss$k), ]
  # per-chain means for each
  pc <- t(sapply(ss$variable, function(v) apply(S[, , v], 2, mean))); colnames(pc) <- paste0("c", seq_len(ncol(pc)))
  pq <- t(sapply(ss$variable, function(v) quantile(S[, , v], c(0.01, 0.5, 0.99)))); colnames(pq) <- c("q01", "q50", "q99")
  out <- cbind(ss[, c("k", "fishery", "slot", "sel_type", "mle", "lower", "upper", "mean", "sd", "rhat", "ess_bulk")], round(pq, 2), round(pc, 2))
  print(format(out, digits = 3), row.names = FALSE)
  # divergences vs worst params
  dv <- unlist(lapply(post, function(m) m[, "divergent__"] == 1))
  dm <- matrix(S, ncol = dim(S)[3]); colnames(dm) <- dimnames(S)[[3]]
  for (v in head(ss$variable[order(ss$ess_bulk)], 5)) cat(v, " div quantiles:", round(quantile(dm[dv, v], c(.05, .5, .95)), 2), " all:", round(quantile(dm[, v], c(.05, .5, .95)), 2), "\n")
  if (tag == "random") { v <- "log_sigma_r"; cat(v, "mean sd", mean(dm[, v]), sd(dm[, v]), " exp mean median sd", mean(exp(dm[, v])), median(exp(dm[, v])), sd(exp(dm[, v])), "\n") }
  a <- readRDS(file.path(O, sprintf("03-mcmc-%s-dense-analysis.rds", tag)))
  cat("Qall mean/sd:\n"); print(rbind(colMeans(a$Qall), apply(a$Qall, 2, sd)))
  cat("Q mean/sd:\n"); print(signif(rbind(colMeans(a$Q, na.rm = TRUE), apply(a$Q, 2, sd, na.rm = TRUE)), 4))
  saveRDS(list(lay = lay, out = out), sprintf("/home/user/work/out/v1-sel-%s.rds", tag))
}
s1 <- readRDS(file.path(O, "01-summary-fixed.rds")); s2 <- readRDS(file.path(O, "02-summary-random.rds"))
print(signif(rbind(s1$point, s2$point), 4)); print(signif(rbind(s1$msy, s2$msy), 4)); print(s1$rdev_se); print(s2$rdev_se)
