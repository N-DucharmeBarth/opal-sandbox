# Question 5: mean of the tuned sigma_r (truth 0.6 for each distinct deviation; `leg`: true SD 0.6 / sqrt(steps)).
d <- do.call(rbind, lapply(list.files(Sys.getenv("OUTM", "/tmp/outm2/tune"), "csv$", full.names = TRUE), read.csv))
write.csv(d, "tune-replicates.csv", row.names = FALSE)
s <- do.call(rbind, by(d, d[c("rule", "count", "case")], function(x) { v <- x$sigma[!is.na(x$sigma)]
  data.frame(case = x$case[1], rule = x$rule[1], count = x$count[1], data_sets = nrow(x), settled = length(v), mean = mean(v), se = sd(v) / sqrt(length(v)), sd = sd(v)) }))
print(s, digits = 3, row.names = FALSE)
p <- merge(d[d$count == "once", ], d[d$count == "steps", ], by = c("case", "rep", "rule")); p$dif <- p$sigma.y - p$sigma.x
print(aggregate(dif ~ rule + case, p, function(x) c(mean = mean(x), se = sd(x) / sqrt(length(x)), n = length(x))), digits = 2)
