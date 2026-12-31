# The table of README.md from results/*.csv: how far each prior on the uncentred catchability moves
# B0 and the last year's depletion from the fit without it. Rscript 02-table.R
x <- do.call(rbind, lapply(list.files("results", "[.]csv$", full.names = TRUE), function(f) {
  d <- read.csv(f)
  if (is.null(d$weight)) d$weight <- 1
  d
}))
none <- x[is.na(x$sd_q), ]
key <- function(d) paste(d$model, d$times, d$weight, d$sd_B0)
to <- none[match(key(x), key(none)), ]
x$B0_pct <- 100 * (x$B0 / to$B0 - 1)
x$B0_in_se <- log(x$B0 / to$B0) / to$se_log_B0
x$depletion_change <- x$depletion - to$depletion
x$depletion_in_se <- x$depletion_change / to$se_depletion
x$se_B0_ratio <- x$se_log_B0 / to$se_log_B0
x$se_depletion_ratio <- x$se_depletion / to$se_depletion
x <- x[order(x$weight < 1, x$model, x$times, !is.na(x$sd_B0), is.na(x$sd_q), -x$sd_q), ]
show <- c("model", "n_index", "weight", "times", "sd_B0", "sd_q", "B0", "se_log_B0", "depletion",
          "se_depletion", "B0_pct", "B0_in_se", "depletion_change", "se_B0_ratio",
          "se_depletion_ratio")
write.csv(x[c(show, "depletion_in_se", "gradient", "check", "q_over_start")], "summary.csv",
          row.names = FALSE)
options(width = 200)
print(format(x[!is.na(x$sd_q), show], digits = 3), row.names = FALSE)
