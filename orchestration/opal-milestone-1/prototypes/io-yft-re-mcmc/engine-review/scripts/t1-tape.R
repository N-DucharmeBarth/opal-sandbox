.libPaths(c("/home/user/work/lib", .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB)})
hwm <- function() as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", grep("VmHWM", readLines("/proc/self/status"), value = TRUE))) / 1024
rss <- function() as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", grep("VmRSS", readLines("/proc/self/status"), value = TRUE))) / 1024
med <- function(f, n = 20) median(replicate(n, system.time(f())[[3]]))
fit <- readRDS("/home/user/work/s/out/01-fit-fixed.rds")$fit
d <- fit$data; cat("n_len", d$n_len, " n_age", d$n_age, " n_year", d$n_year, " n_season", d$n_season, " n_fishery", d$n_fishery, " n_lf", d$n_lf, " lf_switch", d$lf_switch, "\n")
cat("schemes:", !is.null(d$lf_rebin_s), if (!is.null(d$lf_rebin_s)) paste(sapply(d$lf_rebin_s, function(m) paste(dim(m), collapse = "x")), collapse = " "), " nbins:", if (!is.null(d$lf_nbins_i)) paste(names(table(d$lf_nbins_i)), table(d$lf_nbins_i), collapse = " "), "\n")
if (!is.null(d$lf_obs_ints)) cat("lf obs cells:", length(d$lf_obs_ints), " zero cells:", sum(d$lf_obs_ints == 0), " frac zero:", mean(d$lf_obs_ints == 0), "\n")
if (!is.null(d$lf_rebin_s)) cat("rebin nnz frac:", sapply(d$lf_rebin_s, function(m) mean(m != 0)), "\n")
cat("catch obs > 0 cells:", sum(d$catch_obs_ysf > 0), "of", length(d$catch_obs_ysf), "\n")
x0 <- opal_rtmb(fit, fresh = TRUE); pl <- x0$env$parList(par = x0$env$last.par.best); rm(x0); gc()
ophist <- function(obj) { tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); l <- readLines(tf); unlink(tf)
  l <- l[-1]; op <- sub("^\\s*\\S+\\s+(\\S+).*$", "\\1", l); list(n = length(l), tab = sort(table(op), decreasing = TRUE), head = head(l, 3)) }
build <- function(data, ...) { r0 <- rss(); t <- system.time(obj <- RTMB::MakeADFun(func = cmb(opal_model, data), parameters = pl, map = fit$map, silent = TRUE, ...))[[3]]
  cat("build s:", t, " rss before/after MB:", r0, rss(), " hwm:", hwm(), "\n"); obj }
res <- list()
cat("--- full\n"); obj <- build(d); h <- ophist(obj); print(h$head); cat("lines:", h$n, "\n"); print(head(h$tab, 25)); res$full <- h
p <- obj$par; res$fn_ms <- 1000 * med(function() obj$fn(p + rnorm(length(p), 0, 1e-6))); res$gr_ms <- 1000 * med(function() obj$gr(p + rnorm(length(p), 0, 1e-6))); cat("fn ms", res$fn_ms, " gr ms", res$gr_ms, "\n")
cat("--- joint Hessian\n"); t1 <- system.time(H <- obj$he(p))[[3]]; t2 <- system.time(H <- obj$he(p + 1e-6))[[3]]; cat("he first s", t1, " second s", t2, " hwm", hwm(), "\n"); res$he <- c(t1, t2)
H <- (H + t(H)) / 2; ir <- which(names(p) == "rdev_y"); Hr <- H[ir, ir]; saveRDS(list(H = H, names = names(p)), "/home/user/work/out/t1-H.rds")
C <- abs(cov2cor(Hr)); lag <- abs(row(C) - col(C)); ql <- sapply(c(1, 2, 4, 8, 16, 31, 62, 100, 150, 200, 250), function(L) c(lag = L, med = median(C[lag == L]), max = max(C[lag == L])))
print(signif(t(ql), 3)); cat("frac |scaled H| > 1e-3:", mean(C > 1e-3), " >1e-2:", mean(C > 1e-2), " >1e-6:", mean(C > 1e-6), "\n")
ev <- eigen(Hr, only.values = TRUE)$values; cat("rdev-block eigen: min", min(ev), " max", max(ev), " prior precision", 1 / 0.36, " n within 10% of prior:", sum(ev < 1.1 / 0.36), " n > 10x prior:", sum(ev > 10 / 0.36), "\n"); res$ev <- ev
# banded approximation of logdet
ld <- as.numeric(determinant(Hr)$modulus); for (b in c(8, 16, 31, 62, 124)) { Hb <- Hr; Hb[lag > b] <- 0; e <- tryCatch(as.numeric(determinant(Hb)$modulus), error = function(e) NA); cat("band", b, " logdet err:", e - ld, " min eig:", min(eigen(Hb, only.values = TRUE)$values), "\n") }
cat("logdet", ld, "\n")
rm(obj); gc()
cat("--- no LF\n"); d2 <- d; d2$lf_switch <- 0L; obj <- build(d2); h <- ophist(obj); cat("lines:", h$n, "\n"); print(head(h$tab, 25)); res$nolf <- h; rm(obj); gc()
cat("--- vectorize enable\n"); obj <- tryCatch({ o <- RTMB::MakeADFun(func = function(parms) { RTMB::TapeConfig(vectorize = "enable"); opal_model(parms, d) }, parameters = pl, map = fit$map, silent = TRUE); o }, error = function(e) { cat("ERR", conditionMessage(e), "\n"); NULL })
if (!is.null(obj)) { h <- ophist(obj); cat("lines:", h$n, "\n"); print(head(h$tab, 25)); cat("fn", obj$fn(p), "\n"); cat("fn ms", 1000 * med(function() obj$fn(p + rnorm(length(p), 0, 1e-6))), " gr ms", 1000 * med(function() obj$gr(p + rnorm(length(p), 0, 1e-6))), "\n"); res$vec <- h }
saveRDS(res, "/home/user/work/out/t1-tape.rds")
