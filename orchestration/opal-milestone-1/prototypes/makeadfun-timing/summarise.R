# Medians, spread (min-max and MAD/median) per commit and case, and ratio to eee199a.
x <- readRDS(commandArgs(TRUE)[1])
s <- do.call(rbind, lapply(split(x, list(x$sha, x$case), drop = TRUE), function(d)
  data.frame(case = d$case[1], sha = d$sha[1], n = nrow(d), median = median(d$median_seconds),
             min = min(d$median_seconds), max = max(d$median_seconds),
             rel_mad = mad(d$median_seconds) / median(d$median_seconds))))
ref <- setNames(s$median[s$sha == "eee199a"], s$case[s$sha == "eee199a"])
s$ratio_vs_eee199a <- s$median / ref[s$case]
s <- s[order(s$case, match(s$sha, c("eee199a", "410dc75", "02a0ad2", "3efc6f8"))), ]
print(format(s, digits = 4), row.names = FALSE)
