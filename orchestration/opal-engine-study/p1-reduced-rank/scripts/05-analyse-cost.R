# Cost table, fitted exponents and the log-log figure. Reads output/cost-*.rds and S's table.csv (full rank, zero-cell variant).
P1 <- "/home/user/opal-sandbox/orchestration/opal-engine-study/p1-reduced-rank"
fs <- list.files(file.path(P1, "output"), "^cost-.*rds$", full.names = TRUE)
rows <- lapply(fs, function(f) { R <- readRDS(f); p <- strsplit(sub("^cost-", "", sub("\\.rds$", "", basename(f))), "-")[[1]]
  data.frame(src = p[1], k = if (p[1] == "yft") 256 else as.integer(p[2]), basis = if (p[1] == "yft") p[2] else p[3], r = as.integer(tail(p, 1)),
    tape_lines = R$tape_lines, build_s = R$build, hwm_gb = R$hwm_end, hess_first_s = R$hess_first, hess_steady_s = R$hess_steady, density = R$re_hess_density, fn_s = R$fn_median, gr_s = R$gr_median, outer_s = R$outer_median, load = R$load_start) })
tab <- do.call(rbind, rows); tab$r[tab$basis == "full"] <- NA; tab <- tab[order(tab$src, tab$basis, tab$k, tab$r), ]; rownames(tab) <- NULL
write.csv(tab, file.path(P1, "output/cost-table.csv"), row.names = FALSE)
S <- read.csv("/home/user/opal-sandbox/orchestration/opal-engine-study/s-scaling/output/table.csv"); S <- S[S$variant == "zero" & S$src == "sim", ]
fitexp <- function(k, y) { ok <- is.finite(y) & y > 0; if (sum(ok) < 3) return(c(b = NA, lo = NA, hi = NA)); m <- lm(log(y[ok]) ~ log(k[ok])); ci <- suppressWarnings(confint(m)[2, ]); c(b = unname(coef(m)[2]), lo = unname(ci[1]), hi = unname(ci[2])) }
ex <- list(); costs <- c("tape_lines", "build_s", "hess_first_s", "hess_steady_s", "gr_s", "outer_s", "hwm_gb")
Sx <- data.frame(k = S$k, tape_lines = S$tape_lines, build_s = S$build_s, hess_first_s = S$hess_first_s, hess_steady_s = S$hess_steady_s, gr_s = S$gr_s, outer_s = S$outer_s, hwm_gb = S$hwm_end_gb)
for (cn in costs) ex[[length(ex) + 1]] <- data.frame(series = "full rank (S, zero-cell)", cost = cn, t(fitexp(Sx$k, Sx[[cn]])))
sy <- tab[tab$src == "syn", ]
for (bs in unique(sy$basis)) for (rr in c(20, 40)) { d <- sy[sy$basis == bs & sy$r == rr, ]; d <- rbind(d, tab[tab$src == "yft" & tab$basis == bs & tab$r == rr, names(d)]); d <- d[order(d$k), ]
  for (cn in costs) ex[[length(ex) + 1]] <- data.frame(series = sprintf("%s r = %d", bs, rr), cost = cn, t(fitexp(d$k, d[[cn]]))) }
prop <- sy[round(sy$k / sy$r) %in% 11:13, ]; # r = k/12 series (k >= 512; the k = 256 point is r = 21, io-yft run at r = 20 is used)
prop <- rbind(tab[tab$src == "yft" & tab$basis == "ar5" & tab$r == 20, names(prop)], prop)
for (cn in costs) ex[[length(ex) + 1]] <- data.frame(series = "ar5 r = k/12", cost = cn, t(fitexp(prop$k, prop[[cn]])))
EX <- do.call(rbind, ex); rownames(EX) <- NULL; write.csv(EX, file.path(P1, "output/cost-exponents.csv"), row.names = FALSE); print(tab, digits = 3); print(EX, digits = 3)
# figure
png(file.path(P1, "fig-cost-vs-k.png"), 1500, 650, res = 150); par(mfrow = c(1, 2), mar = c(4.2, 4.5, 2.2, 1))
pl <- function(cn, ylab, main) { ks <- c(256, 512, 1024, 2048); yl <- range(c(Sx[[cn]], sy[[cn]], tab[[cn]]), na.rm = TRUE)
  plot(NA, xlim = c(250, 2100), ylim = yl, log = "xy", xlab = "k (recruitment deviations)", ylab = ylab, main = main)
  points(Sx$k, Sx[[cn]], pch = 19, col = "black", type = "b"); cols <- c(ar5_20 = "#1b9e77", ar5_40 = "#d95f02", ar5_prop = "#7570b3"); 
  for (rr in c(20, 40)) { d <- rbind(tab[tab$src == "yft" & tab$basis == "ar5" & tab$r == rr, ], sy[sy$basis == "ar5" & sy$r == rr, names(tab)]); d <- d[order(d$k), ]; lines(d$k, d[[cn]], type = "b", pch = 17, col = cols[paste0("ar5_", rr)]) }
  d <- sy[round(sy$k / sy$r) %in% 11:13 & sy$basis == "ar5", ]; d <- d[order(d$k), ]; if (nrow(d)) lines(d$k, d[[cn]], type = "b", pch = 15, col = cols["ar5_prop"])
  abline(a = log10(Sx[[cn]][1]) - 0, b = 0, lty = 0); legend("topleft", c("full rank (S)", "r = 20", "r = 40", "r = k/12"), col = c("black", cols), pch = c(19, 17, 17, 15), bty = "n", cex = 0.85) }
pl("hess_steady_s", "steady random-effect Hessian (s)", "Inner Hessian"); pl("outer_s", "outer iteration, fn + gr (s)", "Laplace outer iteration"); dev.off()
