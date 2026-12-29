# opal_tune_sigma_r() against the study's table, on the same data sets.
# Rscript summarise.R <dir of csv files> <study's opaka-replicates.csv> <out prefix>
a <- commandArgs(TRUE); options(width = 180)
d <- do.call(rbind, lapply(list.files(a[1], "csv$", full.names = TRUE), read.csv))
s <- read.csv(a[2]); s <- s[s$method %in% c("C", "F"), ]
s$usable <- as.logical(s$ok) & !as.logical(s$at_low) & as.logical(s$settled) & s$sigma >= .05
s$method <- c(C = "ss3", F = "update")[s$method]
d <- merge(d, s[c("sigma_true", "info", "rep", "method", "sigma", "usable", "n_refits", "B0", "depl")],
           by = c("sigma_true", "info", "rep", "method"), suffixes = c("", "_study"))
d$ok <- d$outcome == "settled"; write.csv(d, paste0(a[3], "-replicates.csv"), row.names = FALSE)
pc <- function(x) round(100 * x, 1)
out <- do.call(rbind, lapply(split(d, list(d$info, d$sigma_true, d$method), drop = TRUE), function(z) {
  o <- z[z$ok, ]; u <- z[z$usable %in% TRUE, ]; both <- z[z$ok & z$usable %in% TRUE, ]
  e <- o$sigma / o$sigma_true - 1; ci <- abs(log(o$sigma / o$sigma_true)) < 1.96 * o$se_ls
  data.frame(method = z$method[1], sigma_true = z$sigma_true[1], info = z$info[1], n = nrow(z), usable = nrow(o), usable_study = nrow(u),
    bias = pc(mean(e)), se = pc(sd(e) / sqrt(nrow(o))), bias_study = pc(mean(u$sigma_study / u$sigma_true - 1)),
    max_diff = pc(max(abs(both$sigma / both$sigma_study - 1), 0)), B0 = pc(mean(o$B0 / o$B0_true - 1)), depl = pc(mean(o$depl / o$depl_true - 1)),
    refits = median(o$n_refits), max = max(o$n_refits), several = sum(o$several), refits_study = median(u$n_refits_study), sec = round(median(z$sec)), no_se = sum(is.na(o$se_ls)), cover = pc(mean(ci, na.rm = TRUE))) }))
print(out, row.names = FALSE); write.csv(out, paste0(a[3], "-summary.csv"), row.names = FALSE)
f <- d[!d$ok, ]; if (nrow(f)) print(f[c("sigma_true", "info", "rep", "method", "outcome", "last", "n_refits", "sigma_study", "usable")]); if (nrow(f)) cat(unique(f$why), sep = "\n")
