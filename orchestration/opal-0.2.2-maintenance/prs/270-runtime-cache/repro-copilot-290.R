# PR 290 Copilot comments C1-C3: reproduce (runtime builds and cache slots).
suppressPackageStartupMessages({library(opal); library(testthat)})
T <- "/home/user/opal/tests/testthat"
for (f in c("helper-opal-fit.R", "helper-opal-object.R")) source(file.path(T, f))
cnt <- new.env(); cnt$n <- 0L; assign("cnt290", cnt, globalenv())
trace(opal:::.opal_obj_make_runtime, quote(cnt290$n <- cnt290$n + 1L), print = FALSE,
      where = asNamespace("opal"))
builds <- function(expr) { cnt$n <- 0L; force(expr); cnt$n }
slots <- function() length(opal:::.opal_cache_state$order)
at <- function(b0) { x <- small_opal_object(FALSE); p <- x$parameters; p$log_B0 <- b0
  opal_obj(x$data, p, x$map, bounds = x$bounds) }

# C1: a converted legacy fit (no MCMC), evicted, then opal_build().
opal_clear_cache(); options(opal.runtime_cache_size = 1)
conv <- opal_from_fit(make_opal_fit_fixture(mcmc = FALSE))
opal_build(at(15.1))
cat("C1 opal_build(converted) after eviction: runtime builds =", builds(opal_build(conv)), "\n")

# C2: opal_read(rebuild = TRUE) of a built object not checked in this session, limit 0.
x <- opal_build(at(15.2)); file <- tempfile(fileext = ".rds"); opal_save(x, file)
opal_clear_cache(); options(opal.runtime_cache_size = 0)
cat("C2 opal_read(rebuild = TRUE) at limit 0: runtime builds =",
    builds(opal_read(file, rebuild = TRUE)), "\n")

# C3: four cached runtimes at limit 4, then reattach a cached fit.
opal_clear_cache(); options(opal.runtime_cache_size = 4)
fit <- opal_fit(opal_build(at(15.3)), check = FALSE)   # 2 slots
opal_build(at(15.4)); opal_build(at(15.5))              # 4 slots
cat("C3 before reattach: slots =", slots(), "\n")
re <- opal_attach_fit(fit, fit$fit$opt, check = FALSE)
cat("C3 after reattach: slots =", slots(), "\n")
