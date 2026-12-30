# "update" on the bundled WCPO bigeye model at 5009f5d4, then one refit from another start (the first fit) with the sigma_r and b returned.
suppressMessages(library(opal)); q <- function(e) suppressWarnings(suppressMessages(e)); f <- readRDS("base_fit.rds"); ns <- asNamespace("opal")
t <- system.time(z <- tryCatch(suppressWarnings(opal_tune_sigma_r(f, "update", check = FALSE, verbose = FALSE)), error = identity))[3]
saveRDS(z, "bigeye2.rds"); if (inherits(z, "error")) { cat(conditionMessage(z), "\n"); print(z$path); quit() }
r <- z$fit$diagnostics$sigma_r_tuning; cat("sigma", r$sigma_r, "se", r$approximate_se, "refits", r$n_refits, "min", t/60, "b202", r$bias_adj_y[202], "\n"); print(r$path); print(r$probe)
est <- ns$.opal_bias_check_fit(f, "x"); args <- ns$.opal_bias_refit_args(f, "x"); args$check <- FALSE; st <- ns$.opal_sigma_first_state(f, "x", est); st$vectors <- list(bias_adj_y = r$bias_adj_y, init_bias_adj_a = r$init_bias_adj_a)
v <- q(ns$.opal_sigma_refit(log(r$sigma_r), st, 1, "update", est, args, "x")); cat("own refit: failed", v$failed, "implied", exp(log(r$sigma_r) + v$change), "b change", v$b_change, "obj", v$state$x$fit$opt$objective, "returned", z$fit$opt$objective, "\n")
