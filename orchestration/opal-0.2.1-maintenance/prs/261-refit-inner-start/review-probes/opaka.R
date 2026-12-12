a <- commandArgs(TRUE); .libPaths(c(a[1], .libPaths())); mode <- a[2]
suppressPackageStartupMessages(library(opal))
inputs <- opaka_quickstart_inputs()
map <- inputs$map; map$log_sigma_r <- factor(1)
x <- opal_build(opal_obj(inputs$data, inputs$parameters, map, random = c("init_rdev_a", "rdev_y")))
fit_file <- file.path(dirname(dirname(a[1])), "opaka-re-fit.rds")
early_file <- file.path(dirname(dirname(a[1])), "opaka-re-early.rds")
show <- function(label, r, t) {
  if (inherits(r, "error")) return(cat(label, "ERROR", conditionMessage(r), "\n"))
  p <- r$fit$diagnostics$optimisation$passes
  hwm <- grep("VmHWM", readLines("/proc/self/status"), value = TRUE)
  cat(sprintf("%s objective %.15f conv %d iters %s evals %s maxgrad %s lpb_sum %.17g time %.1f %s\n", label,
      r$fit$opt$objective, as.integer(r$fit$opt$convergence),
      paste(vapply(p, function(q) q$iterations, 1), collapse = "/"),
      paste(vapply(p, function(q) q$evaluations[[1]], 1), collapse = "/"),
      format(r$fit$diagnostics$optimisation$max_gradient %||% NA, digits = 3), sum(r$fit$last_par_best), t, gsub("\\s+", " ", hwm)))
}
run <- function(label, expr) { t0 <- proc.time()[[3]]; r <- tryCatch(expr, error = function(e) e); show(label, r, proc.time()[[3]] - t0); invisible(r) }
if (mode == "make") {
  opal_save(opal_fit(x, n_passes = 2L, check = FALSE), fit_file, overwrite = TRUE)
  opal_save(opal_fit(x, n_passes = 1L, control = list(iter.max = 3L, eval.max = 6L), check = FALSE), early_file, overwrite = TRUE)
}
if (mode == "conv") run("default refit of converged fit:", opal_fit(opal_read(fit_file), n_passes = 1L, check = FALSE))
if (mode == "early") run("default refit of early fit:", opal_fit(opal_read(early_file), n_passes = 2L, control = list(iter.max = 10000L, eval.max = 10000L), check = FALSE))
if (mode == "cfg") { f <- opal_read(fit_file); st <- opal_rtmb(x)$par
  run("refit of converged fit from configured start:", opal_fit(f, start = st, n_passes = 1L, check = FALSE)) }
if (mode == "attach") { f <- opal_read(fit_file)
  run("attach of converged opt on converged fit:", opal_attach_fit(f, f$fit$opt, check = FALSE)) }
