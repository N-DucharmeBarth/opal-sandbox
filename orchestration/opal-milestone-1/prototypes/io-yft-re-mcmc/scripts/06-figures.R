# Figures for results.md (PNG in output/).  Reads out/*.rds produced by the numbered scripts.
OUT <- "/home/user/work/s/out"; FIG <- Sys.getenv("FIGDIR", file.path(OUT, "fig")); dir.create(FIG, showWarnings = FALSE)
f1 <- readRDS(file.path(OUT, "01-summary-fixed.rds")); f2 <- readRDS(file.path(OUT, "02-summary-random.rds"))
mf <- readRDS(file.path(OUT, "03-mcmc-fixed-dense.rds"))$res
mr_file <- file.path(OUT, "03-mcmc-random-dense.rds"); mr <- if (file.exists(mr_file)) readRDS(mr_file)$res else NULL
post <- function(m) { nw <- m$warmup; S <- m$samples[(nw + 1):dim(m$samples)[1], , , drop = FALSE]; S <- S[, , -dim(S)[3], drop = FALSE]; matrix(S, ncol = dim(S)[3], dimnames = list(NULL, dimnames(S)[[3]])) }
Df <- post(mf); Dr <- if (!is.null(mr)) post(mr)
# 1 recruitment deviations (years 1..255; year 256 is fixed at 0 in this model) and terminal depletion
png(file.path(FIG, "fig1-recruitment-depletion.png"), 1500, 700, res = 130); par(mfrow = c(1, 2), mar = c(4, 4, 2, 1))
cols <- c(fixed = "#1b6ca8", random = "#c2410c", nuts_fixed = "#2f855a", nuts_random = "#6b46c1")
cn <- grep("^rdev_y\\[", colnames(Df)); yrs <- 1:255
q <- function(D, cn) apply(D[, cn], 2, quantile, c(.05, .5, .95))
qf <- q(Df, cn[yrs]); plot(yrs, qf[2, ], type = "n", ylim = c(-1.5, 1.5), xlab = "model step (quarter)", ylab = "recruitment deviation (log scale)", main = "Recruitment deviations")
polygon(c(yrs, rev(yrs)), c(qf[1, ], rev(qf[3, ])), col = adjustcolor(cols["nuts_fixed"], .25), border = NA); lines(yrs, qf[2, ], col = cols["nuts_fixed"], lwd = 1)
if (!is.null(Dr)) { cr <- grep("^rdev_y\\[", colnames(Dr)); qr <- q(Dr, cr[yrs]); polygon(c(yrs, rev(yrs)), c(qr[1, ], rev(qr[3, ])), col = adjustcolor(cols["nuts_random"], .25), border = NA); lines(yrs, qr[2, ], col = cols["nuts_random"]) }
lines(yrs, f2$rdev[yrs], col = cols["random"], lwd = 1.5); abline(h = 0, lty = 3)
legend("topright", c("NUTS fixed-sigma model (median, 90%)", "NUTS RE model (median, 90%)", "Laplace RE mode"), col = cols[c("nuts_fixed", "nuts_random", "random")], lwd = 2, bty = "n", cex = .7)
# terminal depletion: point +- 1.64 SE and NUTS 90% interval
dl <- function(D) { nm <- colnames(D); NULL }
est <- data.frame(model = c("fixed (MLE, delta SE)", "RE (Laplace, delta SE)"), m = c(f1$point["depl_term"], f2$point["depl_term"]), se = c(f1$depl_se, f2$depl_se))
qs <- readRDS(file.path(OUT, "03-mcmc-fixed-dense-analysis.rds"))$Qall; rows <- list(c(est$m[1] - 1.645 * est$se[1], est$m[1], est$m[1] + 1.645 * est$se[1]), c(est$m[2] - 1.645 * est$se[2], est$m[2], est$m[2] + 1.645 * est$se[2]),
  quantile(qs[, "depl_term"], c(.05, .5, .95)))
labs <- c("fixed: MLE ± 1.645 SE", "RE: Laplace ± 1.645 SE", "fixed: NUTS 5/50/95%")
if (file.exists(file.path(OUT, "03-mcmc-random-dense-Q.rds"))) { qr2 <- readRDS(file.path(OUT, "03-mcmc-random-dense-Q.rds"))$Qall; rows[[4]] <- quantile(qr2[, "depl_term"], c(.05, .5, .95)); labs[4] <- "RE: NUTS 5/50/95%" }
par(mar = c(4, 11, 2, 1)); plot(NA, xlim = range(unlist(rows)) + c(-.02, .02), ylim = c(0.5, length(rows) + .5), yaxt = "n", xlab = "terminal static depletion (SB / SB0)", ylab = "", main = "Terminal depletion")
for (i in seq_along(rows)) { segments(rows[[i]][1], i, rows[[i]][3], i, lwd = 3, col = c(cols["fixed"], cols["random"], cols["nuts_fixed"], cols["nuts_random"])[i]); points(rows[[i]][2], i, pch = 19) }
axis(2, seq_along(rows), labs, las = 1, cex.axis = .7); dev.off()
# 2 peak memory of the RE build
png(file.path(FIG, "fig2-memory-re-build.png"), 900, 600, res = 130); par(mar = c(5, 5, 2, 1))
b <- barplot(c(14, 1.4), names.arg = c("compress = 0\n(bad_alloc at 14 GB cap)", "compress = 1"), col = c("#b91c1c", "#2f855a"), ylab = "peak resident memory (GB)", main = "RE build and first Hessian, io-yft, 256 random effects", cex.main = .8)
text(b, c(14, 1.4), c(">= 14 (failed)", "1.4"), pos = 3); dev.off()
# 3 trace plots of the slowest-mixing parameters (fixed model)
png(file.path(FIG, "fig3-trace-slow-parameters.png"), 1500, 800, res = 130); par(mfrow = c(2, 1), mar = c(4, 4, 2, 1))
nw <- mf$warmup; for (p in c("par_sel[14]", "par_sel[31]")) { k <- match(p, dimnames(mf$samples)[[3]]); S <- mf$samples[(nw + 1):dim(mf$samples)[1], , k]
  matplot(S, type = "l", lty = 1, col = c("#1b6ca8", "#c2410c", "#2f855a"), xlab = "post-warm-up draw", ylab = p, main = paste("Trace of", p, "(3 chains)")) }; dev.off()
if (!is.null(mr)) { png(file.path(FIG, "fig4-trace-sigma-r.png"), 1500, 800, res = 130); par(mfrow = c(2, 1), mar = c(4, 4, 2, 1)); nw <- mr$warmup
  for (p in c("log_sigma_r", "log_B0")) { k <- match(p, dimnames(mr$samples)[[3]]); S <- mr$samples[(nw + 1):dim(mr$samples)[1], , k]
    matplot(S, type = "l", lty = 1, col = c("#1b6ca8", "#c2410c", "#2f855a", "#6b46c1"), xlab = "post-warm-up draw", ylab = p, main = paste("Trace of", p, "(RE model, 4 chains)")) }; dev.off() }
cat("figures written to", FIG, "\n")
