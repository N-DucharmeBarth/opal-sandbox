# Task 5a/b/d: build time, peak RSS, fn/gr cost, tape size, random-effect Hessian sparsity.
# args: mode (fixed|random|random_part) compress (0|1)
a <- commandArgs(TRUE); mode <- a[1]; comp <- as.integer(a[2])
source("/home/user/work/s/00-setup.R")
TMB::config(tmbad.sparse_hessian_compress = comp, DLL = "RTMB")
hwm <- function() as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", grep("VmHWM", readLines("/proc/self/status"), value = TRUE))) / 1024  # MB
cfg <- if (mode == "fixed") cfg1 else make_cfg_re()
x <- opal_obj(suppressWarnings(opal_setup(cfg)))
rnd <- x$random
if (mode == "random_part") { rnd <- "rdev_y"; x$parameters$rdev_y <- x$parameters$rdev_y }
cat("mode", mode, "compress", comp, "random:", rnd, " HWM before build MB:", hwm(), "\n")
tb <- system.time(obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = rnd, silent = TRUE))
cat("build s:", tb[[3]], " HWM after build MB:", hwm(), "\n"); flush.console()
par <- obj$par
med <- function(f, n = 20) median(replicate(n, system.time(f())[[3]]))
tf <- med(function() { p <- par + rnorm(length(par), 0, 1e-6); obj$fn(p) }); tg <- med(function() { p <- par + rnorm(length(par), 0, 1e-6); obj$gr(p) }, 20)
cat("fn median s:", tf, " gr median s:", tg, " HWM MB:", hwm(), "\n")
out <- list(mode = mode, compress = comp, build_s = tb[[3]], fn_s = tf, gr_s = tg, hwm_mb = hwm(), n_par = length(par))
if (length(rnd)) {
  th <- system.time(H <- obj$env$spHess(obj$env$last.par, random = TRUE))
  out$spHess_s <- th[[3]]; out$n_random <- nrow(H); out$nnz <- length(H@x); out$nnz_frac <- length(H@x) / nrow(H)^2
  out$H_class <- class(H)[1]
  cat("random Hessian: n", nrow(H), "nnz", length(H@x), "frac", out$nnz_frac, "class", out$H_class, "time s", th[[3]], "\n")
  # one outer gr with inner solve counted via silent=FALSE trace is not available; record inner iterations separately (05b)
}
# tape size
ad <- obj$env$ADFun
out$tape <- tryCatch(capture.output(print(ad)), error = function(e) conditionMessage(e))
cat(out$tape, sep = "\n")
out$hwm_final <- hwm()
saveRDS(out, file.path(OUT, sprintf("05a-cost-%s-c%d.rds", mode, comp)))
