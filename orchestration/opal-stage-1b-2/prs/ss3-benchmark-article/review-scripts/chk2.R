suppressMessages({library(opal); library(ggplot2)}); load("a.RData"); options(width = 140)
qi <- opaka_quickstart_inputs()$data
cat("len ramp", length(qi$bias_adj_y), " first/last", head(round(qi$bias_adj_y, 2), 12), "...", tail(round(qi$bias_adj_y, 2), 12), "\n")
cat("shown rows of parameter:\n"); print(head(subset(to_fit(matched$cfg)$parameters, parameter == "recruitment_bias_adjustment"), 3))
f <- function(cfg) { fit <- suppressMessages(opal_fit(opal_obj(opal_setup(cfg, engine = "event_walk")), newton_steps = 5L))
  s <- opal_report(fit)$spawning_output[1:75]; e <- opal_estimates(fit)
  c(passes = fit$validation$fit$passes, over_ss3 = mean_ratio(s), over_truth = over_truth(s), B0 = e$estimate[e$label == "B0"], obj = fit$opt$objective %||% NA, first = s[1] / ss3$spawning[1], last = s[75] / ss3$spawning[75]) }
base <- to_fit(matched$cfg)
ramp <- parameter_values(base, "recruitment_bias_adjustment", init = qi$bias_adj_y)
one <- parameter_values(base, "recruitment_bias_adjustment", init = 1)
both <- parameter_values(ramp, "initial_bias_adjustment", init = qi$init_bias_adj_a)
print(round(rbind(article = f(base), ss3_ramp = f(ramp), ramp_and_initial = f(both), full = f(one)), 4))
# in-sample: SS3's recruits vs opal's
r <- opal_report(fitted); cat("mean rec ratio opal/ss3:", mean(r$recruitment[1:75] / ss3$recruits), "\n")
