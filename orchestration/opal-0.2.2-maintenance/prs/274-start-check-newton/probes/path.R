# #274 emulation 2: the inner Newton path at the configured fixed start, under
# (a) tiny perturbations of the inner start (rdev_y = sd * N(0,1)) and
# (b) line-search knobs (ustep, power, u0). Records outcome and TMB's error.
suppressPackageStartupMessages(library(opal))
a <- commandArgs(TRUE); part <- a[1]
inputs <- opaka_quickstart_inputs(); map <- inputs$map; parameters <- inputs$parameters
map$log_sigma_r <- NULL; parameters$rdev_y[] <- 0
x <- opal_obj(inputs$data, parameters, map, random = "rdev_y")
data <- opal:::.opal_runtime_data(x$data, x$map, x$parameters)
obj <- RTMB::MakeADFun(opal:::cmb(opal:::opal_model, data), x$parameters, map = x$map,
                       random = x$random, silent = TRUE)
env <- obj$env; p0 <- env$par; r <- env$random; ic0 <- env$inner.control
one <- function(u, ic) {
  p <- p0; p[r] <- u
  env$inner.control <- modifyList(ic0, ic)
  env$last.par.best <- p; env$last.par <- p; env$value.best <- Inf
  try(stop("marker"), silent = TRUE)
  t0 <- proc.time()[[3]]
  v <- obj$fn(obj$par)
  err <- if (!is.finite(v)) trimws(sub("^Error.*? : ", "", geterrmessage())) else ""
  data.frame(v = v, err = substr(err, 1, 60), t = round(proc.time()[[3]] - t0, 2))
}
out <- list()
if (part == "u") {
  set.seed(1)
  for (sd in c(1e-12, 1e-8, 1e-4, 1e-2, 0.1, 0.3)) for (k in 1:6) {
    out[[length(out) + 1]] <- cbind(sd = sd, k = k, one(sd * rnorm(length(r)), list()))
  }
} else {
  for (us in c(1, 0.5, 0.1, 0.01, 1e-3)) for (pw in c(0.3, 0.5, 0.7, 0.9)) for (u0 in c(1e-6, 1e-4, 1e-2)) {
    out[[length(out) + 1]] <- cbind(ustep = us, power = pw, u0 = u0, one(rep(0, length(r)), list(ustep = us, power = pw, u0 = u0)))
  }
}
res <- do.call(rbind, out)
print(res, digits = 12)
print(table(res$err))
