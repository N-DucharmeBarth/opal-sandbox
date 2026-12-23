# Task 5b: single RE evaluations with timing, inner iterations (trace), spHess sparsity. compress = 1.
source("/home/user/work/s/00-setup.R")
hwm <- function() as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", grep("VmHWM", readLines("/proc/self/status"), value = TRUE))) / 1024
x <- opal_obj(suppressWarnings(opal_setup(make_cfg_re())))
tb <- system.time(obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = x$random, silent = FALSE))
cat("build s:", tb[[3]], "HWM MB:", hwm(), "\n")
th <- system.time(H <- obj$env$spHess(obj$env$last.par, random = TRUE))
cat("spHess first call s:", th[[3]], " n:", nrow(H), " nnz:", length(H@x), " frac:", length(H@x)/nrow(H)^2, " HWM MB:", hwm(), "\n")
th2 <- system.time(H <- obj$env$spHess(obj$env$last.par, random = TRUE)); cat("spHess second call s:", th2[[3]], "\n")
cat("--- fn (start values)\n"); t1 <- system.time(f <- obj$fn(obj$par)); cat("fn s:", t1[[3]], "val", f, "HWM MB:", hwm(), "\n")
cat("--- fn again, same par (cached?)\n"); t1b <- system.time(f <- obj$fn(obj$par)); cat("fn s:", t1b[[3]], "\n")
p2 <- obj$par; p2[1] <- p2[1] + 0.01
cat("--- fn, perturbed par (warm start inner)\n"); t2 <- system.time(f2 <- obj$fn(p2)); cat("fn s:", t2[[3]], "val", f2, "\n")
cat("--- gr\n"); t3 <- system.time(g <- obj$gr(p2)); cat("gr s:", t3[[3]], "\n")
H0 <- obj$env$spHess(obj$env$last.par, random = TRUE)
saveRDS(list(build = tb[[3]], sp_first = th[[3]], sp_second = th2[[3]], n = nrow(H0), nnz = length(H0@x), fn_first = t1[[3]], fn_cached = t1b[[3]], fn_warm = t2[[3]], gr = t3[[3]], hwm = hwm()), file.path(OUT, "05b-re-eval.rds"))
