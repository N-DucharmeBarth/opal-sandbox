suppressMessages({library(testthat); library(opal)})
src <- Sys.getenv("OPAL_SRC")
for (f in list.files(file.path(src, "tests/testthat"), "^helper", full.names = TRUE)) sys.source(f, envir = globalenv())
x <- small_opal_object(TRUE)
failing <- opal_obj(x$data, x$parameters, x$map, random = "rdev_y", bounds = x$bounds,
                    makeadfun_args = list(inner.control = list(mgcmax = 1e-12)))
blas <- "The BLAS library gives wrong results"
local_mocked_bindings(.opal_blas_faulty = function() "Cholesky factorisation (n = 40)", .package = "opal")
show <- function(label, expr) {
  m <- tryCatch({force(expr); "NO ERROR"}, error = function(e) conditionMessage(e))
  cat(sprintf("%-40s BLAS=%s | %s\n", label, grepl(blas, m, fixed = TRUE), substr(gsub("\n", " ", m), 1, 90)))
}
show("opal_build(unbuilt)", opal_build(failing))
show("opal_fit(unbuilt)", opal_fit(failing, check = FALSE))
show("opal_jitter(unbuilt)", opal_jitter(failing, 2, seed = 1))
show("opal_multistart(unbuilt)", opal_multistart(failing, list(start = NULL)))
# Built object read in a new session (runtime not cached), start now failing.
built <- opal_build(x)
fit <- opal_fit(built, check = FALSE)
rm(list = ls(opal:::.opal_obj_cache, all.names = TRUE), envir = opal:::.opal_obj_cache)
local_mocked_bindings(.opal_runtime_start_value = function(object)
  list(ok = FALSE, value = NaN, stage = "inner", error = ""), .package = "opal")
show("opal_fit(built, uncached)", opal_fit(built, check = FALSE))
show("opal_rtmb(built, fresh)", opal_rtmb(built, fresh = TRUE))
show("opal_attach_fit(built, uncached)", opal_attach_fit(built, fit$fit$opt, check = FALSE))
show("opal_jitter(fit) [no check expected]", opal_jitter(fit, 2, seed = 1))
show("opal_fit(fit, start) [no check]", opal_fit(fit, check = FALSE))
