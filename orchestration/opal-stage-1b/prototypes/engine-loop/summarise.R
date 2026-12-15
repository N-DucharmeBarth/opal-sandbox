# Summarise results.csv: per model and engine, median over repeats (range in
# brackets) and ratios to opal_model. Usage: Rscript --no-init-file summarise.R
here <- dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))))
r <- read.csv(file.path(here, "results.csv"))
m <- c("build_s", "events_s", "fn_ms", "gr_ms", "tape_opstack", "tape_values", "tape_inputs", "peak_rss_mb")
out <- NULL
for (mo in unique(r$model)) for (en in unique(r$engine)) {
  x <- r[r$model == mo & r$engine == en, ]
  base <- r[r$model == mo & r$engine == "opal", ]
  for (k in m) {
    v <- x[[k]]; b <- base[[k]]
    out <- rbind(out, data.frame(model = mo, engine = en, metric = k, n = sum(!is.na(v)),
      median = median(v), min = min(v), max = max(v),
      ratio_to_opal = median(v) / median(b),
      ratio_lo = min(v) / max(b), ratio_hi = max(v) / min(b)))
  }
}
write.csv(out, file.path(here, "summary.csv"), row.names = FALSE)
fmt <- function(z) formatC(z, digits = 3, format = "g")
for (k in m) {
  cat("\n", k, "\n")
  y <- out[out$metric == k, ]
  print(data.frame(model = y$model, engine = y$engine, median = fmt(y$median),
    range = paste0(fmt(y$min), "-", fmt(y$max)), ratio = fmt(y$ratio_to_opal),
    ratio_range = paste0(fmt(y$ratio_lo), "-", fmt(y$ratio_hi))), row.names = FALSE)
}
