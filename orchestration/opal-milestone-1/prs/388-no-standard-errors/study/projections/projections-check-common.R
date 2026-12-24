# Run with OPAL_LIB set to a library holding opal dev 59bd47ab.
if (nzchar(Sys.getenv("OPAL_LIB"))) .libPaths(c(Sys.getenv("OPAL_LIB"), .libPaths()))
suppressMessages(library(opal))
stopifnot(packageVersion("opal") >= "0.2.3")
inp <- opaka_quickstart_inputs()
build <- function(par = inp$parameters, map = inp$map)
  suppressWarnings(RTMB::MakeADFun(cmb(opal_model, inp$data), par, map = map, silent = TRUE))
fit <- function(obj, lower, upper, start = obj$par) {
  opt <- list(par = pmin(pmax(start, lower), upper))
  for (i in 1:3) opt <- suppressWarnings(nlminb(opt$par, obj$fn, obj$gr, lower = lower,
    upper = upper, control = list(eval.max = 1e4, iter.max = 1e4)))
  obj$fn(opt$par); opt
}
base <- build(); b <- get_bounds(base, inp$parameters)
# The default start ends in a local minimum (objective 1832.41); a steeper first
# logistic slope (par_sel[1, 2]) gives a lower one (1831.67), used here.
start <- base$par; start[5] <- -2.76
free <- fit(base, b$lower, b$upper, start)
cat(sprintf("free fit: objective %.4f, max|gr| %.1e\n", free$objective, max(abs(base$gr(free$par)))))
base$fn(free$par)
se <- sqrt(diag(solve(base$he(free$par)))); base$fn(free$par)
