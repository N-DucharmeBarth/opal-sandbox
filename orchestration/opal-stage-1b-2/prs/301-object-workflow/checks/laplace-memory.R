# Memory and time of a build with random deviations and one marginal value and gradient, one
# engine per process: Rscript --no-init-file laplace-memory.R <library> <opal checkout> <model> new|old [compress]
# compress: TMB's tmbad.sparse_hessian_compress = 1.
a <- commandArgs(TRUE); library(opal, lib.loc = a[1]); suppressMessages(library(testthat))
env <- new.env(parent = asNamespace("opal"))
for (f in list.files(file.path(a[2], "tests/testthat"), "^helper-", full.names = TRUE)) sys.source(f, env)
quiet <- function(x) suppressWarnings(suppressMessages(x))
s <- quiet(opal_setup(env$walk_config(a[3]))); e <- quiet(opal:::.opal_engine_inputs(s$config)); i <- s$inputs
R <- intersect(c("rdev_y", "init_rdev_a"), names(e$parameters))
if (!is.na(a[5])) invisible(capture.output(TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")))
peak <- function() as.numeric(sub("\\D+(\\d+).*", "\\1", grep("VmHWM", readLines("/proc/self/status"), value = TRUE))) / 1024^2
now <- function() as.numeric(sub("\\D+(\\d+).*", "\\1", grep("VmRSS", readLines("/proc/self/status"), value = TRUE))) / 1024^2
cat(sprintf("%s %s before: %.2f GB\n", a[3], a[4], now()))
t <- system.time(o <- if (a[4] == "new") opal:::.opal_engine_object(e, opal:::.opal_engine_objective, random = R, silent = TRUE) else
  quiet(RTMB::MakeADFun(opal:::cmb(opal::opal_model, opal:::.opal_runtime_data(i$data, i$map, i$parameters)), i$parameters, map = i$map, random = R, silent = TRUE)))[[3]]
cat(sprintf("  build %.1f s, now %.2f, peak %.2f GB\n", t, now(), peak()))
t <- system.time(v <- o$fn(o$par))[[3]]; cat(sprintf("  value %.10g %.1f s, now %.2f, peak %.2f GB\n", v, t, now(), peak()))
t <- system.time(g <- o$gr(o$par))[[3]]; cat(sprintf("  gradient %.6g %.1f s, now %.2f, peak %.2f GB\n", max(abs(g)), t, now(), peak()))
p <- o$par; p[1] <- p[1] + 0.01
t <- system.time({ v <- o$fn(p); g <- o$gr(p) })[[3]]; cat(sprintf("  next value and gradient %.10g %.8g %.1f s, peak %.2f GB\n", v, max(abs(g)), t, peak()))
