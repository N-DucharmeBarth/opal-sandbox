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

# ---- Laplace-fit pieces shared by the driver scripts ----
# bounds for the RE objective's active parameters: opal_baseline_bounds in order for the non-rdev entries, sigma_R as opal's set_bounds (log 0.1 .. log 2)
re_bounds <- function(obj) {
  nm <- names(obj$par); b <- opal_baseline_bounds; keep <- names(b$lower) != "rdev_y"; lo <- b$lower[keep]; up <- b$upper[keep]
  s <- nm == "log_sigma_r"; stopifnot(identical(nm[!s], names(lo)))
  L <- numeric(length(nm)); U <- numeric(length(nm)); L[!s] <- lo; U[!s] <- up; L[s] <- log(0.1); U[s] <- log(2)
  list(lower = L, upper = U)
}
# SE scale from the diagonal of the inverse joint Hessian of the penalised fit (eigenvalue floor 1e-8 * max), sigma_R 0.1
scale_se <- function(P, obj) {
  po <- pen_obj(P, M0); H <- po$he(po$par); H <- (H + t(H)) / 2; ev <- eigen(H, symmetric = TRUE)
  ev$values <- pmax(ev$values, 1e-8 * max(ev$values)); V <- ev$vectors %*% (t(ev$vectors) / ev$values)
  fixj <- which(names(po$par) != "rdev_y"); th <- names(obj$par); ix <- which(th != "log_sigma_r")
  stopifnot(identical(th[ix], names(po$par)[fixj])); se <- rep(0.1, length(th)); se[ix] <- sqrt(diag(V)[fixj]); se
}
proj_grad <- function(g, th, b, tol = 1e-8) { g[(th <= b$lower + tol & g > 0) | (th >= b$upper - tol & g < 0)] <- 0; g }
