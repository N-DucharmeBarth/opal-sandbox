# Two confounded parameters (curvature e along their difference) beside three
# well determined ones: distance from a gradient of rounding size, 1e-9.
suppressMessages(pkgload::load_all("/home/user/opal", quiet = TRUE))
for (e in c(1e-10, 1e-13, 1e-14, 2e-15, 1e-15)) {
  H <- diag(5); H[1, 2] <- H[2, 1] <- 1 - e
  report <- structure(list(gradient.fixed = c(1e-9, -1e-9, 0, 0, 0)), opal_hessian = H)
  d <- .opal_estimates_distance(list(fit = list(opt = list(par = numeric(5))), bounds = list()), report)
  se <- sqrt(diag(solve(H)))
  exact <- sqrt(1 / (e * (2 - e)))
  cat(sprintf("e %.0e | PD %s | dist %.4f | se of the pair %.2g (%.3f of exact) | others %s\n", e,
              .opal_hessian_pd(H)$positive, d$distance, se[1], se[1] / exact,
              paste(signif(se[3:5], 3), collapse = " ")))
}
