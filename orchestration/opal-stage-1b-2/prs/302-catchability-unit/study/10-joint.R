# The joint density of stock, deviations and q with a flat prior on log q is the same posterior in both
# units: log q "uncentred" = log q "centred" - centre(stock, deviations), a shift with Jacobian 1. So
# integrating q too (here by Laplace) gives one marginal of B0; holding q outside the integral gives two.
source("common.R")
h <- helpers
cfg <- h$s301_random(h$s301_config(rec_lambda = 1, estimate = c("B0", "catchability", "recruitment_deviation")))
inputs <- quiet(opal_setup(cfg, engine = "event_walk"))$engine_inputs
marginal <- function(unit, random) {
  i <- inputs
  i$options$catchability_unit <- unit
  if (unit == "uncentred") i$parameters$log_cpue_q <- i$parameters$log_cpue_q - log(280)
  i$random <- random
  r <- ns$.opal_engine_object(i, ns$.opal_engine_objective, silent = TRUE)
  function(log_B0) {
    if ("log_cpue_q" %in% random) return(as.numeric(r$fn(log_B0)))
    # The best q outside the integral.
    stats::nlminb(r$par[["log_cpue_q"]], function(q) as.numeric(r$fn(c(log_B0 = log_B0, log_cpue_q = q))))$objective
  }
}
for (random in list("rdev_est", c("rdev_est", "log_cpue_q"))) {
  f <- lapply(c(centred = "centred", uncentred = "uncentred"), marginal, random)
  B0 <- c(700, 1000, 1700, 3000, 10000)
  out <- sapply(f, function(g) vapply(log(B0), g, 1))
  cat("integrated:", random, "\n")
  print(cbind(B0, out, difference = out[, 2] - out[, 1]), digits = 10)
}
