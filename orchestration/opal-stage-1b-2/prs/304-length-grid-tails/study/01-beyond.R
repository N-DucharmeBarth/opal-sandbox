# How much of each age lies beyond the length grid, at each end. Rscript 01-beyond.R
source("common.R")
rows <- list()
for (m in c("opakapaka", "io_yft", "opal_baseline", "wcpo_bet", "npo_swo", "epo_bet")) {
  x <- tryCatch(beyond(engine_inputs(study_config(m))), error = function(e) {
    message(m, ": ", conditionMessage(e)); NULL })
  if (!is.null(x)) rows[[m]] <- cbind(model = m, x)
}
# Case studies that the new engine cannot run yet: the mean length and SD at age that 0.2.0's model
# gives get_pla() at the stored fit.
growth_of_fit <- function(f) {
  got <- NULL
  original <- ns$get_pla
  assignInNamespace("get_pla", function(len_lower, len_upper, mu_a, sd_a) {
    got <<- list(mean = as.numeric(mu_a), sd = abs(as.numeric(sd_a)), lower = min(len_lower),
                 upper = max(len_upper))
    original(len_lower, len_upper, mu_a, sd_a)
  }, "opal")
  on.exit(assignInNamespace("get_pla", original, "opal"))
  quiet(ns$opal_model(f$fit$parameters, f$data))
  got
}
for (s in list(list("npo_bsh", "npo-bsh", "npo-bsh-opal-fits.rds", "O2"),
               list("swpo_alb", "swpo-alb", "swpo-alb-opal-fits.rds", "O1"))) {
  g <- growth_of_fit(stored_fit(s[[2]], s[[3]], s[[4]]))
  rows[[s[[1]]]] <- data.frame(model = s[[1]], age_class = seq_along(g$mean), mean = g$mean,
    sd = g$sd, below = pnorm((g$lower - g$mean) / g$sd),
    above = pnorm((g$upper - g$mean) / g$sd, lower.tail = FALSE),
    grid = sprintf("%g-%g", g$lower, g$upper))
}
all <- do.call(rbind, rows)
write.csv(all, "results/beyond-by-age.csv", row.names = FALSE)
s <- do.call(rbind, lapply(split(all, factor(all$model, unique(all$model))), function(x) data.frame(
  model = x$model[1], grid = x$grid[1], ages = nrow(x), below_max = max(x$below),
  below_age = which.max(x$below), below_second = sort(x$below, TRUE)[2],
  above_max = max(x$above), above_age = which.max(x$above))))
write.csv(s, "results/beyond-summary.csv", row.names = FALSE)
print(s, digits = 3, row.names = FALSE)
