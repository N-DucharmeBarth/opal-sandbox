suppressMessages({library(opal); library(ggplot2)}); load("a.RData"); options(width = 140)
f <- function(sd) { index$sd_log <- sd; observations <<- opal_data(catch = catch, indices = index, compositions = lengths)
  cfg <- to_fit(with_ss3_numbers(opaka_model(width = 1, at_length = TRUE))$cfg)
  fit <- suppressMessages(opal_fit(opal_obj(opal_setup(cfg, engine = "event_walk")), newton_steps = 5L))
  s <- opal_report(fit)$spawning_output[1:75]; e <- opal_estimates(fit)
  c(sd = sd, passes = fit$validation$fit$passes, over_ss3 = mean_ratio(s), over_truth = over_truth(s), B0 = e$estimate[e$label == "B0"]) }
print(round(rbind(f(0.1), f(0.02), f(0.005)), 4))
