# Rscript summarise-yft.R <dir of csv files> <out.csv>: the yellowfin runs of run-yft.R.
a <- commandArgs(TRUE); d <- do.call(rbind, lapply(list.files(a[1], "csv$", full.names = TRUE), read.csv)); write.csv(d, a[2], row.names = FALSE)
for (z in split(d, d$method)) { e <- z$sigma / z$sigma_true - 1; b <- z$B0 / z$B0_true - 1
  cat(z$method[1], "answers", sum(z$outcome == "settled"), "of", nrow(z), "bias %", round(100 * mean(e), 1), "SE", round(100 * sd(e) / sqrt(nrow(z)), 1),
      "B0 %", round(100 * mean(b), 1), "SE", round(100 * sd(b) / sqrt(nrow(z)), 1), "refits", median(z$n_refits), max(z$n_refits), "seconds", round(median(z$sec)), round(max(z$sec)), "several", sum(z$several), "\n") }
