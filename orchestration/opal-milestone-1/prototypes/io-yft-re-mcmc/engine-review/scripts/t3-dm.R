.libPaths(c("/home/user/work/lib2", .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB)})
med <- function(f, n = 30) median(replicate(n, system.time(f())[[3]]))
fit <- readRDS("/home/user/work/s/out/01-fit-fixed.rds")$fit; d <- fit$data
x0 <- opal_rtmb(fit, fresh = TRUE); pl <- x0$env$parList(par = x0$env$last.par.best); rm(x0)
nops <- function(obj) { tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); n <- length(readLines(tf)) - 1; unlink(tf); n }
mk <- function(skip) { options(opal.dm_skip_zero = skip); t <- system.time(o <- RTMB::MakeADFun(func = cmb(opal_model, d), parameters = pl, map = fit$map, silent = TRUE))[[3]]; attr(o, "build") <- t; o }
a <- mk(FALSE); b <- mk(TRUE); p <- a$par; set.seed(1); q <- p + rnorm(length(p), 0, 0.05)
cat("ops:", nops(a), nops(b), " build s:", attr(a, "build"), attr(b, "build"), "\n")
cat("fn at mle:", a$fn(p), b$fn(p), " diff", a$fn(p) - b$fn(p), "\n"); cat("fn at perturbed:", a$fn(q), b$fn(q), " diff", a$fn(q) - b$fn(q), "\n")
cat("max abs gradient difference at perturbed:", max(abs(a$gr(q) - b$gr(q))), " max |gr|", max(abs(a$gr(q))), "\n")
for (i in 1:2) cat("fn ms", 1000 * med(function() a$fn(p + rnorm(length(p), 0, 1e-6))), 1000 * med(function() b$fn(p + rnorm(length(p), 0, 1e-6))), " gr ms", 1000 * med(function() a$gr(p + rnorm(length(p), 0, 1e-6))), 1000 * med(function() b$gr(p + rnorm(length(p), 0, 1e-6))), "\n")
th <- sapply(1:2, function(i) c(system.time(a$he(p + 1e-6 * i))[[3]], system.time(b$he(p + 1e-6 * i))[[3]])); cat("joint Hessian s (rows: current, skip-zero):\n"); print(th)
saveRDS(list(ops = c(nops(a), nops(b))), "/home/user/work/out/t3-dm.rds")
