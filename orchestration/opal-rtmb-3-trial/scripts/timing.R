a <- commandArgs(TRUE); v <- a[1]; n <- a[2]; rnd <- a[3] == "re"
suppressMessages({library(opal); library(RTMB)})
stopifnot(format(packageVersion("RTMB")) == c(old="2.0", new="3.0")[[n]],
          format(packageVersion("TMB")) == c(old="1.9.25", new="1.9.27")[[n]])
hwm <- function() as.numeric(sub("\\D*(\\d+).*", "\\1", grep("VmHWM", readLines("/proc/self/status"), value = TRUE))) / 1024
e <- new.env(); for (nm in c("io_yft_data","io_yft_parameters","io_yft_map")) utils::data(list=nm, package="opal", envir=e)
f <- cmb(opal_model, e$io_yft_data); map <- e$io_yft_map
if (rnd) { k <- length(e$io_yft_parameters$rdev_y); map$rdev_y <- factor(c(rep(NA, k - 20), seq_len(20))) }
el <- function(expr) system.time(expr, gcFirst = TRUE)[["elapsed"]]
m0 <- hwm()
tape <- el(obj <- MakeADFun(f, e$io_yft_parameters, map = map, random = if (rnd) "rdev_y", silent = TRUE))
m1 <- hwm()
p <- obj$par; obj$fn(p)
first_gr <- el(obj$gr(p))
gr <- el(for (i in 1:100) obj$gr(p + i * 1e-7)) / 100
fn <- el(for (i in 1:100) obj$fn(p + i * 1e-7)) / 100
m2 <- hwm()
he <- if (rnd) el(for (i in 1:50) obj$env$spHess(obj$env$last.par, random = TRUE)) / 50 else el(obj$he(p))
m3 <- hwm()
oh <- el(optimHess(p, obj$fn, obj$gr))
m4 <- hwm()
cat(v, n, a[3], length(p), tape, first_gr, gr, fn, he, oh, m0, m1, m2, m3, m4, "\n")
