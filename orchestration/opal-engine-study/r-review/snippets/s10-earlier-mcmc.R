# Claim 10: the earlier MCMC (fixed-sigma, R-hat 1.476). Are the quantities it reported (B0, terminal depletion) themselves
# unconverged? Rank-normalised R-hat / ESS of B0 and depletion from the stored per-draw values (Qall, all post-warm-up draws),
# per-chain means; and the better-mixed validation run (fisheries 14-15 fixed, adapt_delta 0.9) as a reference for log_B0.
source("00-common.R"); suppressPackageStartupMessages(library(posterior))
for (tag in c("fixed", "random")) {
  x <- readRDS(file.path(IO, sprintf("03-mcmc-%s-dense.rds", tag)))$res; nch <- dim(x$samples)[2]; Q <- readRDS(file.path(IO, sprintf("03-mcmc-%s-dense-analysis.rds", tag)))$Qall
  for (k in 1:2) { a <- matrix(Q[, k], ncol = nch)   # rows ordered draw-within-chain
    cat(sprintf("[%s] %-9s rhat %.4f ess_bulk %.0f ess_tail %.0f | chain means %s | MCSE of mean %.3g (%.2f%% of mean)\n", tag, c("B0", "depletion")[k],
      rhat(a), ess_bulk(a), ess_tail(a), paste(signif(colMeans(a), 4), collapse = " "), mcse_mean(a), 100 * mcse_mean(a) / mean(a))) }
}
t3 <- readRDS(file.path(EV, "output/t3-mcmc-dense.rds"))$monitor; e <- readRDS(file.path(IO, "03-mcmc-fixed-dense.rds"))$res$monitor
g <- function(mm, v) { r <- as.data.frame(mm); r[r$variable == v, c("mean", "sd", "rhat", "ess_bulk")] }
cat("log_B0, earlier run:   "); print(g(e, "log_B0"), row.names = FALSE); cat("log_B0, validation t3 (variable 1 = log_B0; fisheries 14-15 fixed, adapt_delta 0.9): "); print(g(t3, "1"), row.names = FALSE)
cat(sprintf("difference in log_B0 means: %.4f = %.2f posterior SD (about %.1f%% in B0)\n", g(t3, "1")$mean - g(e, "log_B0")$mean, (g(t3, "1")$mean - g(e, "log_B0")$mean) / g(e, "log_B0")$sd, 100 * (exp(g(t3, "1")$mean - g(e, "log_B0")$mean) - 1)))
