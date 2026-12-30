# Opakapaka, rdev_y random, stopped early: does the printed advice (newton_steps
# with a new control), or a tighter inner tolerance, bring the distance below 0.01?
suppressMessages(pkgload::load_all("/home/user/opal", quiet = TRUE))
q <- function(x) suppressWarnings(suppressMessages(x))
i <- opaka_quickstart_inputs()
obj <- q(opal_build(opal_obj(i$data, i$parameters, map = i$map, random = "rdev_y")))
line <- function(label, x) {
  o <- q(opal_rtmb(x, fresh = TRUE)); p <- x$fit$opt$par
  g <- as.vector(o$gr(p)); H <- as.matrix(.opal_fit_hessian(o, p))
  held <- .opal_kkt_held(p, g, x$bounds$lower, x$bounds$upper); f <- !held
  d <- if (isTRUE(.opal_hessian_pd(H[f, f])$positive)) {
    max(abs(solve(H[f, f], g[f])) / sqrt(diag(solve(H[f, f]))))
  } else NA
  cat(sprintf("%-44s grad %8.2g | dist %8.2g | iterations %s\n", label, max(abs(g[f])), d,
              paste(x$fit$opt$iterations, collapse = ","))); flush(stdout())
}
control <- list(iter.max = 1000, eval.max = 2000)
for (it in c(20, 40, 60)) {
  early <- q(opal_fit(obj, check = FALSE, control = list(iter.max = it, eval.max = 2 * it)))
  line(sprintf("stopped at %d", it), early)
  line("  newton_steps 5, new control", q(opal_fit(early, newton_steps = 5, control = control,
                                                    check = FALSE)))
  line("  newton_steps 5, old control", q(opal_fit(early, newton_steps = 5, check = FALSE)))
}
# The inner (Laplace) tolerance, at a fit at the default settings.
fit <- q(opal_fit(obj, check = FALSE))
line("default", fit)
for (tol in c(1e-8, 1e-10, 1e-12)) {
  tight <- q(opal_build(opal_obj(i$data, i$parameters, map = i$map, random = "rdev_y",
                                 makeadfun_args = list(inner.control = list(tol10 = 0, tol = tol)))))
  line(sprintf("default, inner tol %.0e", tol), q(opal_fit(tight, check = FALSE)))
}
