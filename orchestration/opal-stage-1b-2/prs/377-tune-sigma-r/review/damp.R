# The refits of trace.R with one change: b half way between the one used and the new one. Does it settle, and where?
suppressMessages(library(opal)); q <- function(e) suppressWarnings(suppressMessages(e)); f <- readRDS("base_fit.rds"); ns <- asNamespace("opal"); o <- readRDS("trace.rds")
est <- ns$.opal_bias_check_fit(f, "x"); st <- ns$.opal_sigma_first_state(f, "x", est); args <- ns$.opal_bias_refit_args(f, "x"); args$check <- FALSE
n <- length(o); st$vectors$bias_adj_y <- (o[[n]]$used + o[[n]]$new) / 2; value <- log(.78675)
for (i in 1:7) { r <- q(ns$.opal_sigma_refit(value, st, "update", est, args, "x")); if (!is.null(r$failed)) { cat(r$failed, "\n"); break }
  used <- as.numeric(r$state$x$data$bias_adj_y); new <- r$state$vectors$bias_adj_y
  cat(sprintf("refit %d sigma_r %.5f update implies %.5f ss3 implies %.5f bchange %.5f b[202] used %.4f new %.4f\n", i, exp(value), exp(value + r$change), ns$.opal_sigma_ss3(r$state$x, r$state$counted, exp(value)), r$b_change, used[202], new[202]))
  st <- r$state; st$vectors$bias_adj_y <- (used + new) / 2 }
