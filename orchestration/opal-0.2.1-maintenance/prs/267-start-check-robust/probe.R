# Probe the start check of a random-effect opal model (#267).
# Usage: Rscript probe.R <case> <n>
#   case: vignette (rdev_y random, rdev_y = 0, log_sigma_r free)
#         repro232 (init_rdev_a + rdev_y random, log_sigma_r free, quickstart start)
suppressPackageStartupMessages(library(opal))
args <- commandArgs(TRUE)
case <- args[[1]]; n <- as.integer(args[[2]])
cat("opal", format(packageVersion("opal")), "RTMB", format(packageVersion("RTMB")),
    "TMB", format(packageVersion("TMB")), "Matrix", format(packageVersion("Matrix")),
    R.version.string, "\n")
cat("BLAS", extSoftVersion()[["BLAS"]], "LAPACK", La_library(), "\n")
inputs <- opaka_quickstart_inputs()
map <- inputs$map
parameters <- inputs$parameters
if (case == "vignette") {
  map$log_sigma_r <- NULL
  parameters$rdev_y[] <- 0
  random <- "rdev_y"
} else {
  map$log_sigma_r <- factor(1)
  random <- c("init_rdev_a", "rdev_y")
}
x <- opal_obj(inputs$data, parameters, map, random = random)
make <- function(trace = FALSE) {
  data <- opal:::.opal_runtime_data(x$data, x$map, x$parameters)
  RTMB::MakeADFun(opal:::cmb(opal:::opal_model, data), x$parameters, map = x$map,
                  random = x$random, silent = !trace,
                  inner.control = list(maxit = 1000, trace = as.integer(trace)))
}
res <- vector("list", n)
for (i in seq_len(n)) {
  obj <- make()
  t0 <- proc.time()[[3]]
  f <- obj$fn(obj$par)
  rnd <- obj$env$last.par.best[obj$env$random]
  g <- obj$gr(obj$par)
  b <- tryCatch({opal_build(x); "ok"}, error = function(e) conditionMessage(e))
  res[[i]] <- data.frame(i = i, fn = f, gr_ok = all(is.finite(g)), build = b)
  cat(sprintf("%s run %d fn=%.17g gr_finite=%s sum(gr)=%.17g sum(re)=%.17g build=%s %.1fs\n",
              case, i, f, all(is.finite(g)), sum(g), sum(rnd), b,
              proc.time()[[3]] - t0))
  if (!is.finite(f) || !all(is.finite(g)) || b != "ok") {
    cat("---- failure: inner Newton trace of a new object ----\n")
    o2 <- make(TRUE); print(o2$fn(o2$par)); print(range(o2$gr(o2$par)))
  }
}
r <- do.call(rbind, res)
cat("SUMMARY", case, "n", n, "nonfinite_fn", sum(!is.finite(r$fn)),
    "nonfinite_gr", sum(!r$gr_ok), "build_fail", sum(r$build != "ok"),
    "distinct_fn", length(unique(r$fn)), "\n")
