.libPaths(c("/home/user/work/lib", .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB)})
fit <- readRDS("/home/user/work/s/out/01-fit-fixed.rds")$fit; d <- fit$data
x0 <- opal_rtmb(fit, fresh = TRUE); pl <- x0$env$parList(par = x0$env$last.par.best); rm(x0)
ophist <- function(obj) { tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); l <- readLines(tf); unlink(tf)
  l <- l[-1]; op <- sub("^\\s*(\\S+).*$", "\\1", l); cat("lines", length(l), "\n"); print(l[c(400000, 700000, 900000)]); sort(table(op), decreasing = TRUE) }
mk <- function(data) RTMB::MakeADFun(func = cmb(opal_model, data), parameters = pl, map = fit$map, silent = TRUE)
a <- ophist(mk(d)); d2 <- d; d2$lf_switch <- 0L; b <- ophist(mk(d2)); d3 <- d2; d3$cpue_switch <- 0L
nm <- union(names(a), names(b)); tab <- data.frame(op = nm, full = as.integer(a[nm]), nolf = as.integer(b[nm])); tab[is.na(tab)] <- 0; tab$lf <- tab$full - tab$nolf
print(tab[order(-tab$full), ][1:30, ], row.names = FALSE); saveRDS(tab, "/home/user/work/out/t1b-ops.rds")
print(body(opal:::.opal_ddirmult)); print(body(opal:::.opal_matmul))
