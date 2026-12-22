# Step 4/5 analysis: bounds, #351 region (lp_penalty > 0, sum_F >= 1), B0 / terminal depletion from draws. args: tag
tag <- commandArgs(TRUE)[1]
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p4-wcpo-mcmc/scripts/12-common.R")
f <- readRDS(file.path(SCR, "12-pen-fit-full.rds"))$fit; res <- readRDS(file.path(SCR, sprintf("14-res-%s.rds", tag)))
obj <- RTMB::MakeADFun(func = cmb(opal_model, D0), parameters = f$fit$parameters, map = M0, silent = TRUE)
b <- opal_baseline_bounds; nm <- names(obj$par); grp <- nm
d <- res$samples; dm <- matrix(aperm(d, c(1, 2, 3)), ncol = dim(d)[3], dimnames = list(NULL, dimnames(d)[[3]])); dm <- dm[, seq_along(nm), drop = FALSE]
cat("draws", nrow(dm), " cols", ncol(dm), " names match:", identical(colnames(dm), nm), "\n")
chain <- rep(seq_len(dim(d)[2]), each = dim(d)[1])
out <- sweep(dm, 2, b$lower, "<") | sweep(dm, 2, b$upper, ">")
cat("share of draws outside bounds, by group (any element / mean elementwise):\n")
og <- t(sapply(split(seq_along(nm), nm), function(i) c(n = length(i), any = mean(rowSums(out[, i, drop = FALSE]) > 0), elem = mean(out[, i, drop = FALSE]))))
print(og); cat("any group:", mean(rowSums(out) > 0), "\n")
fin <- logical(nrow(dm)); pen <- numeric(nrow(dm)); maxF <- numeric(nrow(dm)); B0 <- numeric(nrow(dm)); dep <- numeric(nrow(dm)); fnv <- numeric(nrow(dm))
cobs <- D0$catch_obs_ysf; units <- D0$catch_units_f
for (i in seq_len(nrow(dm))) {
  th <- dm[i, ]; v <- try(obj$fn(th), silent = TRUE); fnv[i] <- if (inherits(v, "try-error")) NA else v; fin[i] <- is.finite(fnv[i])
  if (!fin[i]) next
  r <- obj$report(th); pen[i] <- as.numeric(r$lp_penalty); B0[i] <- as.numeric(r$B0); sb <- as.numeric(r$spawning_biomass_y); dep[i] <- sb[length(sb)] / B0[i]
  N <- r$number_ysa; sel <- r$sel_fya; w <- r$weight_fya_mod; mx <- 0
  for (y in seq_len(dim(cobs)[1])) for (s in seq_len(dim(cobs)[2])) { sf <- 0
    for (ff in which(cobs[y, s, ] > 0)) { ns <- sum(N[y, s, ] * sel[ff, y, ] * (if (units[ff] == 1) w[ff, y, ] else 1)) + 1e-6; sf <- sf + cobs[y, s, ff] / ns }
    mx <- max(mx, sf) }
  maxF[i] <- mx
}
cat(sprintf("non-finite objective: %d / %d; lp_penalty > 0: %d; max sum_F >= 1 (any y,s): %d; max sum_F range %.3f..%.3f (median %.3f)\n", sum(!fin), length(fin), sum(pen > 0, na.rm = TRUE), sum(maxF >= 1), min(maxF[fin]), max(maxF[fin]), median(maxF[fin])))
th0 <- f$fit$last_par_best; r0 <- obj$report(th0); sb0 <- as.numeric(r0$spawning_biomass_y)
q <- function(x) signif(quantile(x, c(.05, .5, .95), na.rm = TRUE), 4)
cat("B0 draws q05/50/95:", q(B0[fin]), " fit:", signif(as.numeric(r0$B0), 4), "\n"); cat("terminal depletion draws q05/50/95:", q(dep[fin]), " fit:", signif(sb0[length(sb0)] / as.numeric(r0$B0), 4), "\n")
cat("by chain B0 median:", tapply(B0, chain, median), " dep median:", tapply(dep, chain, median), "\n")
cat("range of key params: log_B0", range(dm[, 1]), " log_cpue_q", apply(dm[, nm == "log_cpue_q"], 2, range), "\n")
saveRDS(list(og = og, any = mean(rowSums(out) > 0), fnv = fnv, fin = fin, pen = pen, maxF = maxF, B0 = B0, dep = dep, chain = chain, fit_B0 = as.numeric(r0$B0), fit_dep = sb0[length(sb0)] / as.numeric(r0$B0)), file.path(OUT, sprintf("15-analysis-%s.rds", tag)))
# thinned draws (every 2nd), rounded, for the record
saveRDS(round(dm[seq(1, nrow(dm), 2), ], 5), file.path(OUT, sprintf("15-draws-thin-%s.rds", tag)), compress = "xz")
