# Figures for ../results.md: fig-sigma-r.png (every estimate), fig-profile.png (why refits collapse).
ink <- "#191919"; ink2 <- "#666666"; gridc <- "#e7e7e7"; s1 <- "#257de0"; s2 <- "#f47230"; s3 <- "#00b894"
r <- read.csv("opaka-replicates.csv", colClasses = c(method = "character"))
io <- read.csv("io-yft-replicates.csv", colClasses = c(method = "character"))
use <- function(d) is.finite(d$sigma) & d$ok & d$sigma >= .05 & (is.na(d$settled) | d$settled) & (is.na(d$why) | d$why == "")
lab <- c(A = "A opal", B = "B opal,\nb iterated", C = "C #377", F = "F EM\nupdate", E = "E Laplace")
png("../fig-sigma-r.png", 2000, 1240, res = 200); par(mfrow = c(2, 3), mar = c(3.6, 3.2, 2.6, .6), oma = c(1.6, 0, 0, 0), mgp = c(2, .5, 0), tcl = -.2, col.axis = ink2, col.lab = ink2, fg = "#c2c2c2")
for (i in c(1, .1)) for (s in c(.3, .6, .9)) { d <- r[r$sigma_true == s & r$info == i, ]
  plot(NA, xlim = c(.5, 5.5), ylim = c(0, 1.5), xaxt = "n", yaxt = "n", yaxs = "i", xlab = "", ylab = if (s == .3) expression(estimated ~ sigma[R]) else "", bty = "n", las = 1)
  axis(2, seq(0, 1.5, .5), las = 1); abline(h = seq(0, 1.5, .5), col = gridc); segments(.5, s, 5.5, s, col = ink, lwd = 1.5)
  title(sprintf("True %.1f, %s", s, if (i == 1) "compositions as in the model" else "a tenth of the compositions"), adj = 0, col.main = ink, cex.main = 1, font.main = 2)
  for (k in seq_along(lab)) { e <- d[d$method == names(lab)[k], ]; u <- use(e); set.seed(k)
    points(k + runif(sum(u), -.22, .22), e$sigma[u], pch = 16, cex = .6, col = adjustcolor(s1, .5))
    if (sum(u) > 1) segments(k - .32, mean(e$sigma[u]), k + .32, mean(e$sigma[u]), col = ink, lwd = 2.5)
    text(k, 1.42, sprintf("%d", sum(u)), cex = .85, col = ink)
    axis(1, k, lab[k], tick = FALSE, cex.axis = .85, padj = .4) } }
mtext("Each dot is one replicate with a usable answer; short bar: their mean; long line: truth. Number at the top: usable answers of 100.", 1, outer = TRUE, cex = .62, col = ink2, line = .3)
invisible(dev.off())
p <- read.csv("profile-1-4.csv"); cs <- data.frame(s = c(.3, .3, .6), i = c(1, .1, .1), r = c(1, 1, 1))
png("../fig-profile.png", 2000, 760, res = 200); par(mfrow = c(1, 3), mar = c(3.4, 3.4, 2.6, 2.2), oma = c(1.6, 0, 0, 0), mgp = c(2, .5, 0), tcl = -.2, col.axis = ink2, col.lab = ink2, fg = "#c2c2c2")
for (j in 1:3) { d <- p[p$sigma_true == cs$s[j] & p$info == cs$i[j] & p$rep == cs$r[j], ]; d <- d[order(d$sigma), ]
  plot(NA, xlim = c(.05, 1.75), ylim = c(-60, 125), log = "x", xaxt = "n", xlab = expression(sigma[R] ~ (fixed)), ylab = if (j == 1) expression(slope ~ of ~ the ~ objective ~ "in" ~ log(sigma[R])) else "", bty = "n", las = 1)
  axis(1, c(.05, .1, .2, .5, 1, 1.5)); abline(h = seq(-50, 100, 50), col = gridc); abline(h = 0, col = ink)
  title(sprintf("True %.1f, %s", cs$s[j], if (cs$i[j] == 1) "full compositions" else "a tenth"), adj = 0, col.main = ink, cex.main = 1)
  y <- d[c("slope_A", "slope_B", "slope_C")]; for (k in 1:3) lines(d$sigma, y[[k]], lwd = 2.5, col = c(s1, s2, s3)[k], lty = c(1, 2, 1)[k])
  if (j == 1) legend("topleft", c("A opal today", "B opal, b iterated", "C #377"), col = c(s1, s2, s3), lty = c(1, 2, 1), lwd = 2.5, bty = "n", text.col = ink, cex = .9) }
mtext("A method has an answer where its line crosses 0 upwards. Replicate 1 of three cases in which the refits of A, B and C all collapsed.", 1, outer = TRUE, cex = .62, col = ink2, line = .3)
invisible(dev.off())
