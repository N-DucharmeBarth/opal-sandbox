# Fit tables, smoothing loss and recruitment figure. Reads output/fit-*.rds, ref-fullrank-yft.rds.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p1-reduced-rank/scripts/00-common.R")
fs <- list.files(file.path(P1, "output"), "^fit-.*rds$", full.names = TRUE); ref <- readRDS(file.path(P1, "output/ref-fullrank-yft.rds"))
pen_w <- readRDS(file.path(P1, "input/11-pen-summary.rds")); pen_y <- yft_x(TRUE)$parameters$rdev_y
cs <- function(cm, nm) sum(cm[startsWith(names(cm), nm)])   # components can be per-observation vectors (WCPO)
rows <- list(); F <- list()
for (f in fs) { R <- readRDS(f); F[[R$label]] <- R
  refd <- if (R$k == 256) (if (R$sigma == "fixed") ref$fixed$rdev else ref$est$rdev) else pen_w$parameters$rdev_y
  B <- make_basis(R$type, R$k, R$r); pr <- as.vector(B %*% project(B, refd))
  rows[[length(rows) + 1]] <- data.frame(label = R$label, model = sub("-.*", "", R$label), basis = R$type, r = R$r, sigma = R$sigma, scaled = grepl("-sc$", R$label), share = if (is.null(R$share)) NA else R$share,
    objective = R$objective, n_fixed = R$n_fixed, aic = R$aic, conv = R$fit1$opt$convergence, iters = if (is.null(R$fit1$opt$iterations)) NA else R$fit1$opt$iterations, ng = R$fit1$ng, sec = R$sec_total, capped = R$fit1$capped,
    maxgr = R$maxgr, pdHess = if (is.null(R$pdHess)) NA else R$pdHess, B0 = R$B0, depl = R$depletion, sigma_R = R$sigma_R, var_ref = var(refd), var_lost = var(refd) - var(pr), frac_lost = 1 - var(pr) / var(refd), rmse_proj = sqrt(mean((refd - pr)^2)),
    cpue_rmse = if (is.null(R$resid)) NA else R$resid$cpue_rmse, lf_rmse = if (is.null(R$resid)) NA else R$resid$lf_rmse, lp_cpue = cs(R$comp, "lp_cpue"), lp_lf = cs(R$comp, "lp_lf"), lp_rec = cs(R$comp, "lp_rec"), load = R$load_end) }
T <- do.call(rbind, rows); T <- T[order(T$model, T$sigma, T$basis, T$r, T$scaled), ]; write.csv(T, file.path(P1, "output/fit-table.csv"), row.names = FALSE)
op <- options(width = 250); print(T[, c("label", "objective", "n_fixed", "aic", "conv", "iters", "sec", "capped", "maxgr", "pdHess", "B0", "depl", "sigma_R", "frac_lost", "cpue_rmse", "lf_rmse")], digits = 5); options(op)
cat("\nFull rank reference:\n"); for (n in names(ref)) cat(n, sprintf("obj %.3f B0 %.4g depl %.4f sigma_R %.4f AIC %.1f cpue_rmse %.4f lf_rmse %.5f lp_cpue %.2f lp_lf %.2f lp_rec %.2f\n", ref[[n]]$objective, ref[[n]]$B0, ref[[n]]$depletion, ref[[n]]$sigma_R, ref[[n]]$aic, ref[[n]]$resid$cpue_rmse, ref[[n]]$resid$lf_rmse, cs(ref[[n]]$comp, "lp_cpue"), cs(ref[[n]]$comp, "lp_lf"), cs(ref[[n]]$comp, "lp_rec")))
# figure: recruitment series, full rank vs bases
png(file.path(P1, "fig-recruitment.png"), 1600, 1000, res = 150); par(mfrow = c(2, 1), mar = c(4, 4.5, 2, 1))
cols <- c("#1b9e77", "#d95f02", "#7570b3", "#e7298a")
pick <- function(m, sg) { n <- names(F)[startsWith(names(F), paste0(m, "-")) & grepl(paste0("-", sg, "-sc$"), names(F))]; n[order(n)] }
yy <- pick("yft", "fixed"); sel <- yy[grepl("ar5-020|ar5-040|ar9-020|spl-020|spl-040", yy)]
plot(ref$fixed$rdev, type = "l", lwd = 2, col = "black", ylim = range(c(ref$fixed$rdev, unlist(lapply(F[sel], `[[`, "rdev")))), xlab = "model step (quarter)", ylab = "recruitment deviation", main = "io-yft (k = 256), sigma_R fixed 0.6: full-rank Laplace vs reduced rank")
for (i in seq_along(sel)) lines(F[[sel[i]]]$rdev, col = cols[(i - 1) %% 4 + 1], lwd = 1.3, lty = 1 + (i > 4)); legend("bottomright", c("full rank", sub("^yft-|-fixed-sc$", "", sel)), col = c("black", cols[(seq_along(sel) - 1) %% 4 + 1]), lwd = c(2, rep(1.3, length(sel))), lty = c(1, 1 + (seq_along(sel) > 4)), bty = "n", cex = 0.7, ncol = 2)
ww <- intersect(c("wcpo-ar5-020-est-sc", "wcpo-ar5-040-est-sc", "wcpo-pol-020-est-sc", "wcpo-spl-020-est-sc", "wcpo-yr-067-est-sc"), names(F)); if (length(ww)) { plot(pen_w$parameters$rdev_y, type = "l", lwd = 2, col = "black", ylim = range(c(pen_w$parameters$rdev_y, unlist(lapply(F[ww], `[[`, "rdev")))), xlab = "model step (quarter)", ylab = "recruitment deviation", main = "WCPO bigeye (k = 268): penalised full-rank vs reduced rank (Laplace)")
  for (i in seq_along(ww)) lines(F[[ww[i]]]$rdev, col = cols[i], lwd = 1.3); legend("bottomright", c("penalised full rank", sub("^wcpo-|-est-sc$", "", ww)), col = c("black", cols[seq_along(ww)]), lwd = c(2, rep(1.3, length(ww))), bty = "n", cex = 0.7) }
dev.off()
