# Which bias adjustment does not settle on the bundled WCPO bigeye model: refits with sigma_r fixed near the value the search
# went round (0.78675), each with the Methot-Taylor values of the one before. Needs base_fit.rds from base.R.
suppressMessages(library(opal)); q <- function(e) suppressWarnings(suppressMessages(e)); f <- readRDS("base_fit.rds"); ns <- asNamespace("opal")
est <- ns$.opal_bias_check_fit(f, "x"); st <- ns$.opal_sigma_first_state(f, "x", est); args <- ns$.opal_bias_refit_args(f, "x"); args$check <- FALSE
out <- list()
for (i in 1:9) { t <- system.time(r <- q(ns$.opal_sigma_refit(log(.78675), st, "update", est, args, "x")))[3]
  if (!is.null(r$failed)) { cat(i, r$failed, "\n"); break }
  used <- as.numeric(r$state$x$data$bias_adj_y); new <- r$state$vectors$bias_adj_y; d <- new - used; k <- order(-abs(d))[1:4]; x <- r$state$x
  cat(sprintf("refit %d %.0fs implied %.5f obj %.6f bchange %.5f nll-gr %.1e\n", i, t, exp(log(.78675) + r$change), x$fit$opt$objective, r$b_change, max(abs(opal_rtmb(x)$gr(x$fit$opt$par)))))
  print(data.frame(step = k, used = used[k], new = new[k], dev = x$fit$parameters$rdev_y[k], se = r$state$mt$se_y[k]), digits = 5); cat("at bound", unlist(r$state$mt$at_bound), "\n")
  out[[i]] <- list(used = used, new = new, dev = x$fit$parameters$rdev_y, par = x$fit$opt$par); saveRDS(out, "trace.rds"); st <- r$state }
