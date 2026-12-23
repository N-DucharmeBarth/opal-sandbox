args <- commandArgs(TRUE); .libPaths(c(args[1], .libPaths()))
suppressPackageStartupMessages(library(opal))
inputs <- opaka_quickstart_inputs()
map <- inputs$map; map$log_sigma_r <- factor(1)
x <- opal_build(opal_obj(inputs$data, inputs$parameters, map, random = c("init_rdev_a", "rdev_y")))
# An early-stopped fit (a few iterations), then a refit that continues it.
old <- opal_fit(x, n_passes = 1L, control = list(iter.max = 3L, eval.max = 6L), check = FALSE)
rd <- old$fit$last_par_best[names(old$fit$last_par_best) == "rdev_y"]
cat("early fit objective", old$fit$opt$objective, "max|rdev_y|", max(abs(rd)), "\n")
t0 <- proc.time()[[3]]
r <- tryCatch(opal_fit(old, n_passes = 2L, control = list(iter.max = 10000L, eval.max = 10000L)),
              error = function(e) e)
cat("refit:", if (inherits(r, "error")) paste("ERROR", conditionMessage(r)) else
    paste("objective", r$fit$opt$objective, "check", isTRUE(r$validation$fit$passes)),
    "s", proc.time()[[3]] - t0, "\n")
