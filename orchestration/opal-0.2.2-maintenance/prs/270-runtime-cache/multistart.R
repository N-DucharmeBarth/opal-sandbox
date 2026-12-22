# #270 N1: a multistart on a random-effect fit whose runtime was evicted.
suppressPackageStartupMessages(library(opal))
inputs <- opaka_quickstart_inputs()
fit_one <- opal_fit(opal_build(opal_obj(inputs$data, inputs$parameters, inputs$map)), check = FALSE)
map <- inputs$map; map$log_sigma_r <- NULL
parameters <- fit_one$fit$parameters; parameters$rdev_y[] <- 0
parameters$log_sigma_r <- inputs$parameters$log_sigma_r
fit_random <- opal_fit(opal_build(opal_obj(inputs$data, parameters, map, random = "rdev_y")), check = FALSE)
# Push fit_random's runtime out of the cache (default limit 4).
for (b0 in 1:4) {
  p <- inputs$parameters; p$log_B0 <- p$log_B0 + b0 / 100
  opal_build(opal_obj(inputs$data, p, inputs$map))
}
counter <- new.env(); counter$n <- 0L
assign("counter_274", counter, envir = globalenv())
trace(opal:::.opal_obj_make_runtime, quote(counter_274$n <- counter_274$n + 1L), print = FALSE, where = asNamespace("opal"))
starts <- opal_jitter(fit_random, 2, seed = 1)
t0 <- proc.time()[["elapsed"]]
ms <- opal_multistart(fit_random, starts)
el <- proc.time()[["elapsed"]] - t0
cat("MULTISTART", round(el, 1), "s, runtimes built", counter$n, "\n")
