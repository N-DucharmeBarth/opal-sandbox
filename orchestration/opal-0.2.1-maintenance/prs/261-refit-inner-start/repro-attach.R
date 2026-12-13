args <- commandArgs(TRUE); .libPaths(c(args[1], .libPaths()))
suppressPackageStartupMessages(library(opal))
inputs <- opaka_quickstart_inputs()
map <- inputs$map; map$log_sigma_r <- factor(1)
x <- opal_build(opal_obj(inputs$data, inputs$parameters, map, random = c("init_rdev_a", "rdev_y")))
good_file <- file.path(dirname(args[1]), "good-opt.rds")
if (!file.exists(good_file)) {
  t0 <- proc.time()[[3]]
  f <- opal_fit(x, n_passes = 2L, check = FALSE)
  cat("first fit objective", f$fit$opt$objective, "s", proc.time()[[3]] - t0, "\n")
  saveRDS(f$fit$opt, good_file)
}
good <- readRDS(good_file)
# An earlier "fit" at the start: its stored random effects are the start's
# inner optimum (extreme deviations).
start <- opal_rtmb(x)$par
old <- opal_attach_fit(x, list(par = start, objective = x$build$objective, convergence = 0L),
                       check = FALSE)
rd <- old$fit$last_par_best[names(old$fit$last_par_best) == "rdev_y"]
cat("old objective", old$fit$opt$objective, "max|rdev_y|", max(abs(rd)), "\n")
r1 <- tryCatch(opal_attach_fit(old, good, check = FALSE), error = function(e) e)
cat("attach good on old:", if (inherits(r1, "error")) paste("ERROR", conditionMessage(r1)) else
    paste("objective", r1$fit$opt$objective), "\n")
t0 <- proc.time()[[3]]
r2 <- tryCatch(opal_fit(old, start = good$par, check = TRUE), error = function(e) e)
cat("opal_fit(old, start = good):", if (inherits(r2, "error")) paste("ERROR", conditionMessage(r2)) else
    paste("objective", r2$fit$opt$objective, "check", isTRUE(r2$validation$fit$passes)),
    "s", proc.time()[[3]] - t0, "\n")
