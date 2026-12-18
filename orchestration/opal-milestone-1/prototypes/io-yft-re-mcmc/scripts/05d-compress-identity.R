# Identity check of tmbad.sparse_hessian_compress 0 vs 1: only the last 40 recruitment deviations random (the rest fixed at the fixed-fit values).
source("/home/user/work/s/00-setup.R")
hwm <- function() as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", grep("VmHWM", readLines("/proc/self/status"), value = TRUE))) / 1024
fx <- readRDS(file.path(OUT, "01-fit-fixed.rds"))$fit; objf <- opal_rtmb(fx, fresh = TRUE); pl <- objf$env$parList(par = objf$env$last.par.best)
x <- opal_obj(suppressWarnings(opal_setup(make_cfg_re())))
for (n in intersect(names(pl), names(x$parameters))) if (length(pl[[n]]) == length(x$parameters[[n]])) x$parameters[[n]] <- pl[[n]]
n <- length(x$parameters$rdev_y); m <- x$map; mr <- factor(c(rep(NA, n - 40), seq_len(40))); m$rdev_y <- mr
res <- list()
for (comp in c(0L, 1L)) {
  TMB::config(tmbad.sparse_hessian_compress = comp, DLL = "RTMB")
  tb <- system.time(obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = m, random = "rdev_y", silent = TRUE))[[3]]
  th <- system.time(H <- obj$env$spHess(obj$env$last.par, random = TRUE))[[3]]
  th2 <- median(replicate(5, system.time(obj$env$spHess(obj$env$last.par, random = TRUE))[[3]]))
  p <- obj$par; f <- obj$fn(p); g <- obj$gr(p)
  tf <- median(replicate(5, system.time(obj$fn(p + 1e-8 * seq_along(p)))[[3]])); tg <- median(replicate(5, system.time(obj$gr(p + 1e-8 * seq_along(p)))[[3]]))
  res[[as.character(comp)]] <- list(f = f, g = g, H = as.matrix(H), build = tb, sp_first = th, sp_med = th2, fn_s = tf, gr_s = tg, hwm = hwm(), n = nrow(H), nnz = length(H@x))
  cat("compress", comp, "build", tb, "spHess first", th, "median", th2, "fn", tf, "gr", tg, "HWM MB", hwm(), "n", nrow(H), "nnz", length(H@x), "\n"); flush.console()
}
a <- res[["0"]]; b <- res[["1"]]
cmp <- c(f_abs = abs(a$f - b$f), f_rel = abs(a$f - b$f) / abs(a$f), g_abs = max(abs(a$g - b$g)), g_rel = max(abs(a$g - b$g)) / max(abs(a$g)),
  H_abs = max(abs(a$H - b$H)), H_rel = max(abs(a$H - b$H)) / max(abs(a$H)))
print(cmp); res$cmp <- cmp; res$H <- NULL
for (k in c("0", "1")) res[[k]]$H <- NULL
saveRDS(res, file.path(OUT, "05d-compress-identity.rds"))
