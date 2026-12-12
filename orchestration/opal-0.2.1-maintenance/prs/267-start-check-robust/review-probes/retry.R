# Real (not mocked) failed first attempt, then the retry: is the build identical to a clean build?
lib <- commandArgs(TRUE)[1]; .libPaths(c(lib, .libPaths()))
suppressMessages({library(opal); library(testthat)})
.h <- new.env(parent = asNamespace("opal")); for (.f in Sys.glob(file.path(commandArgs(TRUE)[2], "tests/testthat/helper-*.R"))) sys.source(.f, .h); small_opal_object <- .h$small_opal_object
real <- opal:::.opal_runtime_start_value
for (model in c("small", "vignette")) {
  x <- if (model == "small") small_opal_object(TRUE) else {
    inputs <- opaka_quickstart_inputs(); p <- inputs$parameters; p$rdev_y[] <- 0
    m <- inputs$map; m$log_sigma_r <- NULL; opal_obj(inputs$data, p, m, random = "rdev_y") }
  clean <- opal_build(x)
  oc <- opal_rtmb(clean, fresh = TRUE)
  for (how in c("fn", "gr")) {
    calls <- 0L; first <- NULL
    with_mocked_bindings(.opal_runtime_start_value = function(object) {
      calls <<- calls + 1L
      if (calls == 1L) {
        env <- object$env; ic <- env$inner.control
        if (how == "fn") {
          env$inner.control$mgcmax <- 1e-12      # every inner Newton drops out
          r <- real(object)
        } else {
          # fn succeeds; gr's inner Newton fails (gradient-side failure)
          v <- object$fn(object$par)
          env$inner.control$mgcmax <- 1e-12
          try(stop("opal start check: no inner error", call. = FALSE), silent = TRUE)
          g <- object$gr(object$par)
          r <- list(ok = FALSE, stage = "inner", value = v,
                    error = geterrmessage(), gfinite = all(is.finite(g)))
        }
        env$inner.control <- ic
        first <<- r
        return(r)
      }
      real(object)
    }, .package = "opal", {
      b <- opal_build(x)
    })
    ob <- opal_rtmb(b, fresh = TRUE)
    cat(model, how, "calls", calls, "| first error:", substr(gsub("\n", " ", first$error), 1, 100), "\n")
    cat("  build identical:", identical(b$build$objective, clean$build$objective),
        "| fresh fn identical:", identical(ob$fn(ob$par), oc$fn(oc$par)), "\n")
  }
}
