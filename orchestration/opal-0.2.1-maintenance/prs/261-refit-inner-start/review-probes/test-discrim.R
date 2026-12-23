# Candidate discriminating test: the optimiser runtime's inner start for a refit.
test_that("a refit's optimiser starts inner solves from the configured random effects (#261)", {
  x <- opal_build(small_opal_object(TRUE))
  fitted <- opal_fit(x, check = FALSE)
  away <- fitted$fit$opt$par
  away[["log_B0"]] <- away[["log_B0"]] + 2
  old <- opal_attach_fit(x, list(par = away, objective = opal_rtmb(x, fresh = TRUE)$fn(away),
                                 convergence = 0L), check = FALSE)
  seen <- NULL
  passes <- opal:::.opal_optimise_passes
  testthat::local_mocked_bindings(.opal_optimise_passes = function(object, ...) {
    if (is.null(seen)) seen <<- object$env$last.par.best[object$env$random]
    passes(object, ...)
  }, .package = "opal")
  opal_fit(old, start = fitted$fit$opt$par, n_passes = 1L, check = FALSE)
  expect_identical(unname(seen), unname(as.numeric(x$parameters$rdev_y)))
})
