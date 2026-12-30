# Coverage of nominal 95% intervals, and the paired difference to the study's answers.
d <- read.csv("opaka-replicates.csv"); d$cell <- paste(d$sigma_true, d$info)
for (m in c("ss3", "update")) { z <- d[d$method == m & d$ok, ]; u <- z[z$usable %in% TRUE, ]
  r <- u$sigma / u$sigma_study - 1; cat(m, "answers", nrow(z), "study usable", nrow(u), "difference % median", signif(100 * median(abs(r)), 2), "max", signif(100 * max(abs(r)), 3), "\n") }
s <- d[d$method == "ss3" & d$ok, ]; ok <- !is.na(s$se_ls)
cat("ss3 with SE", sum(ok), "of", nrow(s), "; 95% interval of sigma_r holds the truth in", sum(abs(log(s$sigma / s$sigma_true))[ok] < 1.96 * s$se_ls[ok]), "\n")
w <- merge(d[d$method == "ss3", c("cell", "rep", "sigma")], d[d$method == "update", c("cell", "rep", "sigma")], by = c("cell", "rep")); print(tapply(w$sigma.x / w$sigma.y, w$cell, function(x) round(range(x), 2)))
