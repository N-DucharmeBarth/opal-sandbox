# Shared set-up for worker P4 (WCPO bigeye NUTS pilot). Source with R --no-init-file.
# Engine: opal upstream dev b69f483b + dm-zero-cell.patch, installed in /home/user/p4-lib.
.libPaths(c("/home/user/p4-lib", .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB); library(Matrix)})
TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")
options(opal.skip_zero_cells = TRUE)
W   <- "/home/user/opal-sandbox/orchestration/opal-engine-study/p4-wcpo-mcmc"
OUT <- file.path(W, "output"); LOGD <- file.path(W, "logs"); SCR <- "/home/user/p4-scratch"; dir.create(SCR, FALSE, TRUE)
`%||%` <- function(a, b) if (is.null(a)) b else a
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
hwm_mb <- function() { l <- readLines("/proc/self/status"); as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", l[grepl("^VmHWM", l)])) / 1024 }
tape_lines <- function(obj) { tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); n <- length(readLines(tf)) - 1; unlink(tf); n }
D0 <- opal_baseline_data; P0 <- opal_baseline_parameters; M0 <- opal_baseline_map
