args <- commandArgs(TRUE); .libPaths(c(args[1], .libPaths()))
suppressPackageStartupMessages(library(opal))
inputs <- opaka_quickstart_inputs()
map <- inputs$map; map$log_sigma_r <- factor(1)
x <- opal_build(opal_obj(inputs$data, inputs$parameters, map, random = c("init_rdev_a", "rdev_y")))
fit_file <- file.path(dirname(args[1]), "opaka-re-fit.rds")
if (!file.exists(fit_file)) opal_save(opal_fit(x, n_passes = 2L, check = FALSE), fit_file)
f <- opal_read(fit_file)
good <- f$fit$opt
summ <- function(label, r, t) {
  if (inherits(r, "error")) cat(label, "ERROR", conditionMessage(r), "s", t, "\n") else {
    p <- r$fit$diagnostics$optimisation$passes
    cat(label, "objective", format(r$fit$opt$objective, digits = 15), "conv", r$fit$opt$convergence,
        "iters", paste(vapply(p, function(q) q$iterations %||% NA_real_, 1), collapse = "/"),
        "evals", paste(vapply(p, function(q) sum(unlist(q$evaluations)) %||% NA_real_, 1), collapse = "/"),
        "maxgrad", format(r$fit$diagnostics$optimisation$max_gradient, digits = 3), "s", round(t, 1), "\n")
  }
}
run <- function(label, expr) { t0 <- proc.time()[[3]]; r <- tryCatch(expr, error = function(e) e); summ(label, r, proc.time()[[3]] - t0); invisible(r) }
run("refit of start-fit from good optimum:", { old <- opal_attach_fit(x, list(par = opal_rtmb(x)$par, objective = x$build$objective, convergence = 0L), check = FALSE); rm(f); gc(); opal_fit(old, start = good$par, check = FALSE) })
