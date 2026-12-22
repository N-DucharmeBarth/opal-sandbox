# Shared set-up for worker B (opal engine bugs). Source with R --no-init-file.
# OPAL_LIB selects the installed opal: lib-dev (dev 8ee5dd9), lib-361 (361e3e9) or lib-fix (the fix).
.libPaths(c(Sys.getenv("OPAL_LIB", "/home/user/work-b/lib-dev"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB)})
SB <- Sys.getenv("SB_ROOT", "/home/user/wt-b")
OUTD <- file.path(SB, "orchestration/opal-engine-study/b-engine-bugs/output")
`%||%` <- function(a, b) if (is.null(a)) b else a
# Diagnostics of one evaluation: objective, max harvest rate (hrate_ysa), min numbers-at-age, penalty.
diag_obj <- function(obj, par = obj$par) {
  v <- tryCatch(as.numeric(obj$fn(par)), error = function(e) NaN)
  r <- obj$report()
  c(objective = v, max_hrate = max(r$hrate_ysa),
    n_neg = sum(r$number_ysa < 0), min_number = min(r$number_ysa),
    lp_penalty = as.numeric(r$lp_penalty))
}
