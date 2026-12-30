# Random recruitment deviations on both engines, before #301: a Laplace fit with nlminb(),
# then sdreport(). Legacy preset. log_sigma_r stays as the model has it (estimated or fixed).
# Rscript --no-init-file first-laplace.R <library with opal> <opal checkout> <model> [compress]
a <- commandArgs(TRUE)
library(opal, lib.loc = a[1])
suppressMessages(library(testthat))
env <- new.env(parent = asNamespace("opal"))
for (f in list.files(file.path(a[2], "tests/testthat"), "^helper-", full.names = TRUE)) sys.source(f, env)
if (!is.na(a[4])) invisible(capture.output(TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")))
quiet <- function(x) suppressWarnings(suppressMessages(x))
time <- function(x) unname(system.time(x)[["elapsed"]])
s <- quiet(opal_setup(env$walk_config(a[3])))
e <- quiet(opal:::.opal_engine_inputs(s$config))
random <- intersect(c("rdev_y", "init_rdev_a"), names(e$parameters))
i <- s$inputs
old <- quiet(opal_rtmb(opal_build(opal_obj(i$data, i$parameters, i$map, random = random)), fresh = TRUE))
new <- opal:::.opal_engine_object(e, opal:::.opal_engine_objective, random = random, silent = TRUE)
stopifnot(identical(names(old$par), names(new$par)))
b <- e$bounds; b <- b[b$parameter %in% unique(names(new$par)), ]
bound <- function(name) unlist(lapply(unique(names(new$par)), function(n) {
  m <- e$map[[n]]; lev <- if (is.null(m)) seq_along(e$parameters[[n]]) else as.integer(m)
  k <- which(!is.na(lev) & !duplicated(lev)); k <- k[order(lev[k])]
  b[[name]][match(paste(n, k), paste(b$parameter, b$position))]
}))
lo <- bound("lower"); hi <- bound("upper")
fit <- function(o) {
  t <- time({
    r <- nlminb(o$par, o$fn, o$gr, lower = lo, upper = hi, control = list(eval.max = 1e4, iter.max = 1e4))
    r <- nlminb(r$par, o$fn, o$gr, lower = lo, upper = hi, control = list(eval.max = 1e4, iter.max = 1e4))
  })
  g <- as.vector(o$gr(r$par)); g[r$par <= lo + 1e-8 | r$par >= hi - 1e-8] <- 0
  sd <- RTMB::sdreport(o, par.fixed = r$par, getReportCovariance = FALSE)
  list(value = r$objective, par = r$par, gradient = max(abs(g)), time = t, message = r$message,
       se = sqrt(diag(sd$cov.fixed)), se_random = sqrt(sd$diag.cov.random), random = sd$par.random)
}
n <- fit(new); o <- fit(old)
cat(sprintf("%s: %d fixed, %d random; marginal %.10g / %.10g; gradient %.2g / %.2g; %.0f / %.0f s\n",
  a[3], length(n$par), length(n$random), n$value, o$value, n$gradient, o$gradient, n$time, o$time))
z <- function(p, q, s) max(abs(p - q) / s, na.rm = TRUE)
cat(sprintf("  largest difference in SE units: fixed %.2g, random %.2g; SE ratio %.6f to %.6f (fixed), %.6f to %.6f (random)\n",
  z(n$par, o$par, o$se), z(n$random, o$random, o$se_random), min(n$se / o$se, na.rm = TRUE), max(n$se / o$se, na.rm = TRUE),
  min(n$se_random / o$se_random), max(n$se_random / o$se_random)))
cat(sprintf("  SEs not finite: %d / %d\n", sum(!is.finite(n$se)), sum(!is.finite(o$se))))
saveRDS(list(new = n, old = o), file.path(Sys.getenv("OUT", tempdir()), paste0("laplace-", a[3], if (!is.na(a[4])) "-compress", ".rds")))
