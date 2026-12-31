# Sampled deviations: mean over data sets (Monte Carlo SE), chains with R-hat of log B0 at most 1.05.
x <- read.csv("mcmc-replicates.csv"); ms <- function(v, k = 1) sprintf(paste0("%.", k, "f (%.", k, "f)"), mean(v), sd(v) / sqrt(length(v)))
g <- x$rhat_log_B0 <= 1.05 & x$ess_log_B0 >= 100
print(do.call(rbind, lapply(split(x, list(x$b, x$lambda), drop = TRUE), function(a) { d <- a[a$rhat_log_B0 <= 1.05 & a$ess_log_B0 >= 100, ]
  data.frame(lambda = d$lambda[1], b = d$b[1], runs = nrow(a), used = nrow(d), B0 = ms(100 * (d$B0_median / d$B0_true - 1)), depletion = ms(100 * (d$depl_median / d$depl_true - 1)),
    dynamic = ms(100 * (d$dyn_median / d$dyn_true - 1)), mean_multiplier = ms(d$mult_mean, 3), last_step = ms(d$mult_end_mean, 3), worst_rhat_B0 = max(d$rhat_log_B0), rhat_any = max(d$rhat)) })), row.names = FALSE)
