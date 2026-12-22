suppressPackageStartupMessages({library(opal); library(testthat)})
cat("opal from", find.package("opal"), "\n")
source(file.path(Sys.getenv("TESTS"), "helper-opal-fit.R"))
source(file.path(Sys.getenv("TESTS"), "helper-opal-object.R"))
n <- 0L
real <- opal:::.opal_runtime_start_check
assignInNamespace(".opal_runtime_start_check", function(object) { n <<- n + 1L; real(object) }, "opal")
count <- function(label, expr) { n <<- 0L; force(expr); cat(sprintf("%-40s %d\n", label, n)) }
count("first fit (unbuilt)", fit <- opal_fit(small_opal_object(TRUE), check = FALSE))
count("fit of built object", { b <- opal_build(small_opal_object(TRUE)); opal_fit(b, check = FALSE) })
count("two-phase fit from unbuilt", {
  x <- opal_build(small_opal_object(TRUE))
  opal_fit(opal_update(x, phases = opal_phases(x, rdev_y = 2)), check = FALSE) })
count("opal_profile, 2 values", opal_profile(fit, "log_B0", c(14.9, 15.1)))
count("opal_jitter(fit, 2)", opal_jitter(fit, 2, seed = 1))
cat("objective", sprintf("%.15g", fit$fit$opt$objective), "\n")
