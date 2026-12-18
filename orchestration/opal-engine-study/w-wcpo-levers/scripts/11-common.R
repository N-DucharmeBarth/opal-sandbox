# Shared set-up for worker W (WCPO bigeye engine levers). Source with R --no-init-file.
# Engine: opal upstream dev b69f483b + dm-zero-cell.patch, installed in /home/user/w-lib.
.libPaths(c("/home/user/w-lib", .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB); library(Matrix)})
TMB::config(tmbad.sparse_hessian_compress = as.integer(Sys.getenv("W_COMPRESS", "1")), DLL = "RTMB")
options(opal.skip_zero_cells = !identical(Sys.getenv("W_ZERO", "1"), "0"))
W   <- "/home/user/wt-w/orchestration/opal-engine-study/w-wcpo-levers"
OUT <- file.path(W, "output"); LOGD <- file.path(W, "logs")
`%||%` <- function(a, b) if (is.null(a)) b else a
now <- function() proc.time()[[3]]
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
rss_mb <- function() { l <- readLines("/proc/self/status"); as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", l[grepl("^VmRSS", l)])) / 1024 }
hwm_mb <- function() { l <- readLines("/proc/self/status"); as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", l[grepl("^VmHWM", l)])) / 1024 }
tape_lines <- function(obj) { tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); n <- length(readLines(tf)) - 1; unlink(tf); n }
D0 <- opal_baseline_data; P0 <- opal_baseline_parameters; M0 <- opal_baseline_map
pen_obj <- function(P = P0, M = M0) RTMB::MakeADFun(func = cmb(opal_model, D0), parameters = P, map = M, silent = TRUE)
re_map <- function(M = M0) { M$log_sigma_r <- NULL; M }   # every sigma_R element free
re_obj <- function(P, M = re_map()) RTMB::MakeADFun(func = cmb(opal_model, D0), parameters = P, map = M, random = "rdev_y", silent = TRUE)
