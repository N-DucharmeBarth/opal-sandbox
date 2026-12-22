# One figure: tape lines by component, before and after the reductions, WCPO bigeye and io-yft (joint objective, measured).
OUT <- "/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/output"; FIG <- "/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/fig-tape-share-by-component.png"
comp <- function(ds, lab) { x <- readRDS(file.path(OUT, sprintf("32-tape-profile-%s-%s.rds", ds, lab))); g <- function(v) x$tape_lines[x$variant == v]
  dyn <- g("dynamics only"); c(`dynamics, growth, selectivity` = dyn, `CPUE` = g("dynamics + cpue") - dyn, `length compositions` = g("dynamics + length comp") - dyn, `weight compositions` = g("dynamics + weight comp") - dyn) }
cols <- c("#4C78A8", "#9C9C9C", "#F58518", "#54A24B")
png(FIG, width = 1500, height = 750, res = 150); par(mfrow = c(1, 2), mar = c(4, 5, 3, 1))
for (ds in c("wcpo", "ioyft")) { b <- comp(ds, "base"); a <- comp(ds, "allcomp"); M <- cbind(before = b, after = a) / 1e6
  barplot(M, col = cols, ylab = "tape lines (millions)", main = if (ds == "wcpo") "WCPO bigeye (268 random effects)" else "io-yft (256 random effects)", ylim = c(0, max(colSums(M)) * 1.18), width = 0.8, xlim = c(0, 2.4))
  text(c(0.5, 1.5) , colSums(M) + max(colSums(M)) * 0.06, sprintf("%.2f M", colSums(M)), cex = 0.9)
  if (ds == "wcpo") legend("topright", legend = rev(names(b)), fill = rev(cols), cex = 0.7, bty = "n") }
dev.off(); cat("wrote", FIG, "\n")
