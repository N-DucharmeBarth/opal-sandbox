# Question 6: rules for the b of a deviation at a bound, over data sets (Monte Carlo SE in brackets).
d <- do.call(rbind, lapply(list.files(Sys.getenv("OUT", "/tmp/outb"), "csv$", full.names = TRUE), read.csv))
write.csv(d, "bounds-replicates.csv", row.names = FALSE); options(width = 200)
ms <- function(v, k) sprintf(paste0("%.", k, "f (%.", k, "f)"), mean(v), sd(v) / sqrt(length(v)))
one <- function(x) data.frame(side = x$side[1], gap = x$gap[1], rule = x$rule[1], fits = nrow(x), ok = sum(x$ok), settled = sum(x$ok & x$settled), refits = round(mean(x$refits), 1), held = sum(x$n_held > 0),
  b_minus_free = ms((x$b - x$b_free)[x$ok], 3), worst_b = round(max(abs(x$b - x$b_free)[x$ok]), 3), abs_B0_pct = ms(abs(x$B0_vs_free[x$ok]), 2), worst_B0 = round(max(abs(x$B0_vs_free[x$ok])), 2))
s <- do.call(rbind, by(d, d[c("rule", "gap", "side")], one)); print(s, row.names = FALSE)
cat("\nAll gaps:\n"); d2 <- transform(d, side = "both", gap = NA); print(do.call(rbind, by(d2, d2$rule, one)), row.names = FALSE)
