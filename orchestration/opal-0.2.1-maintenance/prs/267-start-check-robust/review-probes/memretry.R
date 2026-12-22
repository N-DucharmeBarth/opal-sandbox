# Transient lack of memory at the Hessian taping, freed before the retry (run under ulimit -v).
lib <- commandArgs(TRUE)[1]; .libPaths(c(lib, .libPaths()))
suppressMessages({library(opal); library(testthat)})
hog_gb <- as.numeric(commandArgs(TRUE)[2])
inputs <- opaka_quickstart_inputs(); p <- inputs$parameters; p$rdev_y[] <- 0
m <- inputs$map; m$log_sigma_r <- NULL
x <- opal_obj(inputs$data, p, m, random = "rdev_y")
e <- new.env(); e$hog <- numeric(hog_gb * 2^30 / 8); e$hog[] <- 1
real_reset <- opal:::.opal_runtime_reset_random
real_tape <- opal:::.opal_runtime_tape_hessian
ntape <- 0L; tape_err <- character()
res <- with_mocked_bindings(
  .opal_runtime_reset_random = function(object) {
    if (exists("hog", e)) { rm("hog", envir = e); gc() ; cat("hog freed before retry\n") }
    real_reset(object)
  },
  .opal_runtime_tape_hessian = function(object) {
    ntape <<- ntape + 1L
    tryCatch(real_tape(object), error = function(err) { tape_err <<- c(tape_err, conditionMessage(err)); stop(err) })
  },
  .package = "opal", tryCatch(opal_build(x), error = function(err) conditionMessage(err)))
cat("tape calls", ntape, "| tape errors:", tape_err, "\n")
if (is.character(res)) cat("FAILED:", res, "\n") else {
  cat("build objective", format(res$build$objective, digits = 17), "\n")
  o <- opal_rtmb(res)
  cat("fn at start", format(o$fn(o$par), digits = 17), "\n")
  saveRDS(list(build = res$build$objective, fn = o$fn(o$par), gr = o$gr(o$par)), commandArgs(TRUE)[3])
}
