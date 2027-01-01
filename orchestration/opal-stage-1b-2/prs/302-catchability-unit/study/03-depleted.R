# A stock that an index sees at a few percent of its unfished size: what the upper bound of the default
# row does. The small model of helper-spec-301.R, with an index made by its own calculation (B0 660,
# q 0.002, no error) in years in which the stock is at 1.5 to 6% of the unfished one; B0 and q are estimated.
source("common.R")
h <- helpers
catch <- c(260, 56, 16, 6, 3)
V <- h$s301_walk(catch = catch)$V
cat("Stock that the index sees, % of the unfished:", signif(100 * V / 280, 2), "\n")
out <- NULL
for (years in list(3:5, 1:5)) for (start in c(700, 1000, 2000)) for (upper in c(10, 100, 1000, Inf)) {
  cfg <- h$s301_config(catch = catch, value = 0.002 * V[years], sd = rep(0.1, length(years)),
                       index_years = years, estimate = c("B0", "catchability"))
  cfg$parameters$init[cfg$parameters$parameter == "B0"] <- start
  cfg <- quiet(setting(cfg, "catchability_unit", "uncentred"))
  cfg <- quiet(form(cfg, "catchability", "cpue", "estimated"))
  q <- which(cfg$parameters$parameter == "catchability")
  cfg$parameters$upper[q] <- upper * cfg$parameters$init[q]
  x <- quiet(opal_fit(opal_obj(quiet(opal_setup(cfg, engine = "event_walk"))), newton_steps = 5))
  p <- x$fit$opt$par
  out <- rbind(out, data.frame(index = paste(range(years), collapse = "-"), start_B0 = start,
    upper = upper, B0 = exp(p[["log_B0"]]), q_over_start = exp(p[["log_cpue_q"]]) / cfg$parameters$init[q],
    objective = x$fit$opt$objective, iterations = x$fit$opt$iterations,
    bound = grepl("bound", paste(capture.output(print(quiet(opal_check(x)))), collapse = " "))))
}
write.csv(out, "depleted.csv", row.names = FALSE)
print(out, digits = 5)
