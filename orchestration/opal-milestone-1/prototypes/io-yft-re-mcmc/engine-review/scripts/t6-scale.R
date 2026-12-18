# args: n_random compress. Last n recruitment deviations random, the rest fixed at the fit-1 values.
a <- commandArgs(TRUE); nr <- as.integer(a[1]); comp <- as.integer(a[2])
source("/home/user/work/s/00-setup.R"); TMB::config(tmbad.sparse_hessian_compress = comp, DLL = "RTMB")
hwm <- function() as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", grep("VmHWM", readLines("/proc/self/status"), value = TRUE))) / 1024
fx <- readRDS(file.path(OUT, "01-fit-fixed.rds"))$fit; objf <- opal_rtmb(fx, fresh = TRUE); pl <- objf$env$parList(par = objf$env$last.par.best); rm(objf); gc(FALSE)
x <- suppressMessages(opal_obj(suppressWarnings(opal_setup(make_cfg_re()))))
for (n in intersect(names(pl), names(x$parameters))) if (length(pl[[n]]) == length(x$parameters[[n]])) x$parameters[[n]] <- pl[[n]]
n <- length(x$parameters$rdev_y); m <- x$map; if (nr < n) m$rdev_y <- factor(c(rep(NA, n - nr), seq_len(nr)))
tb <- system.time(obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = m, random = "rdev_y", silent = TRUE))[[3]]; h0 <- hwm()
th <- system.time(H <- obj$env$spHess(obj$env$last.par, random = TRUE))[[3]]; h1 <- hwm(); r <- obj$env$random
te <- sapply(1:3, function(i) { p <- obj$env$last.par; p[r] <- p[r] + rnorm(length(r), 0, 1e-4); system.time(obj$env$spHess(p, random = TRUE))[[3]] })
out <- c(n = nr, compress = comp, build = tb, hwm_build = h0, sp_first = th, hwm_hess = h1, sp_eval = median(te), nnz = length(H@x))
print(out); saveRDS(out, sprintf("/home/user/work/out/t6-scale-%d-%d.rds", nr, comp))
