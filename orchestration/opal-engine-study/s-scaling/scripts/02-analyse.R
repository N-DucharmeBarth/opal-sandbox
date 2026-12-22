# Reads output/res-*.rds; writes output/table.csv, output/fits.csv, output/scaling.png
here <- Sys.getenv("S_DIR", "/home/user/opal-sandbox/orchestration/opal-engine-study/s-scaling")
fs <- list.files(file.path(here, "output"), "^res-.*\\.rds$", full.names = TRUE)
g <- function(R, n, f = identity) { v <- tryCatch(f(R[[n]]), error = function(e) NA); if (is.null(v) || length(v) == 0) NA_real_ else v }
rows <- lapply(fs, function(f) { R <- readRDS(f)
  data.frame(label = R$label, src = R$src, variant = R$variant, k = R$k, tape_lines = g(R, "tape_lines"), build_s = g(R, "build"), hwm_build_gb = g(R, "hwm_build"),
    hwm_hess_gb = g(R, "hwm_hess"), hwm_end_gb = g(R, "hwm_end"), hess_first_s = g(R, "hess_first"), hess_steady_s = g(R, "hess_steady"), density = g(R, "re_hess_density"),
    inner_its_true = g(R, "inner_true", function(z) z$its), inner_s_true = g(R, "inner_true", function(z) z$sec), inner_its_zero = g(R, "inner_zero", function(z) z$its),
    inner_zero_err = g(R, "inner_zero", function(z) as.numeric(z$err)),
    fn_s = g(R, "fn_median"), gr_s = g(R, "gr_median"), outer_s = g(R, "outer_median"), n_outer_rep = g(R, "n_outer_rep"), load_start = g(R, "load_start"), load_end = g(R, "load_end")) })
tab <- do.call(rbind, rows); tab <- tab[order(tab$variant, tab$src, tab$k), ]; write.csv(tab, file.path(here, "output/table.csv"), row.names = FALSE)
print(tab, digits = 4)
# power laws on the simulated series (k = 256, 512, 1024, 2048 when present), per variant
costs <- c("tape_lines", "build_s", "hess_first_s", "hess_steady_s", "inner_s_true", "fn_s", "gr_s", "outer_s", "hwm_hess_gb")
fit <- do.call(rbind, lapply(c("base", "zero"), function(v) { d <- tab[tab$src == "sim" & tab$variant == v, ]
  do.call(rbind, lapply(costs, function(cn) { y <- d[[cn]]; ok <- is.finite(y) & y > 0; if (sum(ok) < 3) return(NULL)
    dd <- data.frame(ly = log(y[ok]), lk = log(d$k[ok])); l <- lm(ly ~ lk, dd); n <- sum(ok); b <- coef(l)[2]; se <- summary(l)$coefficients[2, 2]; ci <- b + c(-1, 1) * qt(0.975, n - 2) * se
    data.frame(variant = v, cost = cn, n_points = n, k_min = min(d$k[ok]), k_max = max(d$k[ok]), a = exp(coef(l)[1]), b = b, ci_lo = ci[1], ci_hi = ci[2], r2 = summary(l)$r.squared,
      pred_1000 = exp(predict(l, data.frame(lk = log(1000)))[[1]]), pred_2000 = exp(predict(l, data.frame(lk = log(2000)))[[1]]), pred_1000_hi = exp(predict(l, data.frame(lk = log(1000)), interval = 'prediction')[1, 'upr']), pred_1000_lo = exp(predict(l, data.frame(lk = log(1000)), interval = 'prediction')[1, 'lwr']), pred_2000_hi = exp(predict(l, data.frame(lk = log(2000)), interval = 'prediction')[1, 'upr']), pred_2000_lo = exp(predict(l, data.frame(lk = log(2000)), interval = 'prediction')[1, 'lwr']), row.names = NULL) })) }))
names(fit)[names(fit) == "a"] <- "a_intercept"; write.csv(fit, file.path(here, "output/fits.csv"), row.names = FALSE); print(fit, digits = 3)
# extrapolated full fit time = outer iterations x (fn + gr) per iteration (io-yft: 13 fast driver, 133 default; report-revision.md)
ex <- do.call(rbind, lapply(c("base", "zero"), function(v) { f <- fit[fit$variant == v & fit$cost == "outer_s", ]; if (!nrow(f)) return(NULL)
  do.call(rbind, lapply(c(1000, 2000), function(kk) { s <- if (kk == 1000) c(f$pred_1000, f$pred_1000_lo, f$pred_1000_hi) else c(f$pred_2000, f$pred_2000_lo, f$pred_2000_hi)
    data.frame(variant = v, k = kk, outer_iter_s = s[1], lo = s[2], hi = s[3], fit13_h = 13 * s[1] / 3600, fit13_lo_h = 13 * s[2] / 3600, fit13_hi_h = 13 * s[3] / 3600,
      fit133_h = 133 * s[1] / 3600, fit133_lo_h = 133 * s[2] / 3600, fit133_hi_h = 133 * s[3] / 3600) })) }))
write.csv(ex, file.path(here, "output/extrapolation.csv"), row.names = FALSE); print(ex, digits = 3)
# better-constrained extrapolation: one outer iteration = r x (steady Hessian time), r observed at k = 256..1024 (both variants, simulated series)
sim <- tab[tab$src == "sim" & is.finite(tab$outer_s), ]; sim$r <- sim$outer_s / sim$hess_steady_s; sim$rg <- sim$gr_s / sim$hess_steady_s; print(sim[, c("label", "r", "rg")])
ex2 <- do.call(rbind, lapply(c("base", "zero"), function(v) { f <- fit[fit$variant == v & fit$cost == "hess_steady_s", ]; rr <- sim$r[sim$variant == v]; rg <- sim$rg[sim$variant == v]
  do.call(rbind, lapply(c(1000, 2000), function(kk) { H <- f$a_intercept * kk^f$b; data.frame(variant = v, k = kk, hess_steady_s = H, gr_lo_s = min(rg) * H, gr_mid_s = median(rg) * H, gr_hi_s = max(rg) * H, outer_lo_s = min(rr) * H, outer_mid_s = median(rr) * H, outer_hi_s = max(rr) * H,
    fit13_lo_h = 13 * min(rr) * H / 3600, fit13_mid_h = 13 * median(rr) * H / 3600, fit13_hi_h = 13 * max(rr) * H / 3600, fit133_lo_h = 133 * min(rr) * H / 3600, fit133_mid_h = 133 * median(rr) * H / 3600, fit133_hi_h = 133 * max(rr) * H / 3600) })) }))
write.csv(ex2, file.path(here, "output/extrapolation-ratio.csv"), row.names = FALSE); print(ex2, digits = 3)
# zero-skip / base ratios by k (simulated series)
b <- tab[tab$src == "sim" & tab$variant == "base", ]; z <- tab[tab$src == "sim" & tab$variant == "zero", ]; mk <- merge(b, z, by = "k", suffixes = c("_b", "_z"))
rat <- data.frame(k = mk$k, tape = mk$tape_lines_z / mk$tape_lines_b, hess_steady = mk$hess_steady_s_z / mk$hess_steady_s_b, hess_first = mk$hess_first_s_z / mk$hess_first_s_b, gr = mk$gr_s_z / mk$gr_s_b, outer = mk$outer_s_z / mk$outer_s_b, mem = mk$hwm_end_gb_z / mk$hwm_end_gb_b)
write.csv(rat, file.path(here, "output/zero-skip-ratios.csv"), row.names = FALSE); print(rat, digits = 3)
# figure
png(file.path(here, "output/scaling.png"), 1500, 900, res = 150); op <- par(mfrow = c(1, 2), mar = c(4.5, 4.5, 2, 1))
cs <- c(hess_first_s = "#1b6ca8", hess_steady_s = "#5aa9e6", fn_s = "#c4572b", gr_s = "#7a3b8f", outer_s = "#222222", inner_s_true = "#2f8f4e")
d <- tab[tab$src == "sim" & tab$variant == "base", ]; ks <- c(200, 3000)
plot(NA, xlim = ks, ylim = range(unlist(d[names(cs)]), na.rm = TRUE) * c(0.7, 1.5), log = "xy", xlab = "random effects k (log R deviations)", ylab = "seconds (one call; load noted in results.md)", main = "Cost against k, RTMB, io-yft-like, base")
for (n in names(cs)) { y <- d[[n]]; ok <- is.finite(y); points(d$k[ok], y[ok], pch = 19, col = cs[n]); lines(d$k[ok], y[ok], col = cs[n]); fr <- fit[fit$variant == "base" & fit$cost == n, ]
  if (nrow(fr)) curve(fr$a_intercept * x^fr$b, from = 256, to = 2800, add = TRUE, lty = 3, col = cs[n]) }
abline(h = 1800, col = "grey50", lty = 2); text(2800, 1800, "30 min", pos = 3, cex = 0.7, col = "grey40")
e2 <- ex2[ex2$variant == "base" & ex2$k == 2000, ]; points(c(2000, 2000), c(e2$gr_mid_s, e2$outer_mid_s), pch = 1, cex = 1.6, col = cs[c("gr_s", "outer_s")], lwd = 2)
legend("bottomright", legend = c("first Hessian", "steady Hessian", "fn (inner solve)", "gradient", "outer iteration (fn+gr)", "inner solve (true start)"), col = cs[c("hess_first_s", "hess_steady_s", "fn_s", "gr_s", "outer_s", "inner_s_true")], pch = 19, lty = 1, cex = 0.7, bty = "n")
mtext("open circles at k = 2000: estimated, not measured", side = 3, line = -1.2, cex = 0.7, adj = 0.03)
mem <- tab[tab$src == "sim", ]; plot(mem$k, mem$hwm_hess_gb, log = "xy", xlim = ks, ylim = c(0.5, 20), pch = ifelse(mem$variant == "base", 19, 1), xlab = "random effects k", ylab = "peak memory (GB)", main = "Peak resident memory"); abline(h = 15, lty = 2, col = "grey50")
text(300, 15, "machine 15 GB", pos = 3, cex = 0.7, col = "grey40"); fm <- fit[fit$variant == "base" & fit$cost == "hwm_hess_gb", ]; if (nrow(fm)) curve(fm$a_intercept * x^fm$b, from = 256, to = 2800, add = TRUE, lty = 3)
legend("topleft", legend = c("base", "zero-count skip"), pch = c(19, 1), bty = "n", cex = 0.8); par(op); dev.off()
