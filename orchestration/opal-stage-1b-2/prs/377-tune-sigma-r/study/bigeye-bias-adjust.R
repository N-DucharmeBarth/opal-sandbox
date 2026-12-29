# opal_bias_adjust() by hand on the bundled bigeye model with sigma_r 0.78675, started from the
# fit at 0.6 (its default start is not finite there): the change of b after each refit.
suppressMessages(library(opal)); q <- function(e) suppressWarnings(suppressMessages(e)); ns <- asNamespace("opal"); a <- commandArgs(TRUE)
base <- readRDS(a[1]); est <- ns$.opal_bias_check_fit(base, "x"); args <- ns$.opal_bias_refit_args(base, "x"); args$check <- FALSE
s0 <- ns$.opal_sigma_first_state(base, "x", est); f <- q(do.call(ns$.opal_bias_refit, c(list(ns$.opal_sigma_start(s0$x, s0$vectors, 0.78675), s0$vectors), args)))
cat("start: sigma_r", exp(f$fit$parameters$log_sigma_r), "max grad", max(abs(opal_rtmb(f)$gr(f$fit$opt$par))), "\n")
# As .opal_bias_iterate() does it, with the change after each refit.
mt <- ns$.opal_bias_compute(f, "x", est); v <- ns$.opal_bias_vectors(mt, f, "values", est); x <- f
for (i in 1:8) { used <- v; t <- system.time({ x <- q(do.call(ns$.opal_bias_refit, c(list(x, used), args)))
  mt <- ns$.opal_bias_compute(x, "x", est, strict = FALSE) })[3]
  v <- ns$.opal_bias_vectors(mt, x, "values", est); d <- ns$.opal_bias_in_use(x, v) - ns$.opal_bias_in_use(x, used); k <- which.max(abs(d))
  cat(sprintf("refit %d %.0f s max change %.5f at %d (used %.4f, new %.4f)\n", i, t, abs(d[k]), k, ns$.opal_bias_in_use(x, used)[k], ns$.opal_bias_in_use(x, v)[k])) }
