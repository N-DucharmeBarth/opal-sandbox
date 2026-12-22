# Reviewer R: shared set-up. opal 361e3e9 in /home/user/rlib361; raw material in git worktrees under /home/user/wt
# (one per branch, see review.md). Run with Rscript --no-init-file.
.libPaths(c(Sys.getenv("R_REVIEW_LIB", "/home/user/rlib361"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB)})
TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")
WT  <- "/home/user/wt"
IO  <- file.path(WT, "opal-milestone-1-io-yft-re-mcmc/orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/output")
EV  <- file.path(WT, "opal-milestone-1-engine-validation/orchestration/opal-milestone-1/prototypes/engine-validation")
BA  <- file.path(WT, "opal-engine-study-bias-adj/orchestration/opal-engine-study/a-bias-adjustment")
EB  <- file.path(WT, "opal-engine-study-engine-bugs/orchestration/opal-engine-study/b-engine-bugs")
ZC  <- file.path(WT, "opal-engine-study-zero-cell/orchestration/opal-engine-study/z-zero-cell-osa-sim")
ROUT <- "/home/user/opal-sandbox/orchestration/opal-engine-study/r-review/output"
SCR <- Sys.getenv("R_REVIEW_SCRATCH", "/tmp/claude-0/s/575925017593/scratchpad"); dir.create(SCR, FALSE, TRUE)
`%||%` <- function(a, b) if (is.null(a)) b else a
# io-yft penalised (fixed-sigma) model as stored by the io-yft run: data, map, bounds, parameters at the penalised optimum
io_pen <- function() {
  fx <- readRDS(file.path(IO, "01-fit-fixed.rds"))$fit
  obj <- RTMB::MakeADFun(func = cmb(opal_model, fx$data), parameters = fx$fit$parameters, map = fx$map, silent = TRUE)
  list(fit = fx, data = fx$data, map = fx$map, bounds = fx$bounds, parameters = fx$fit$parameters, obj = obj)
}
bounds_for <- function(obj, b) {
  nm <- opal:::.opal_expand_parameter_names(names(obj$par)); bn <- b$names %||% names(b$lower)
  lo <- rep(-Inf, length(nm)); up <- rep(Inf, length(nm)); i <- match(nm, bn)
  lo[!is.na(i)] <- b$lower[i[!is.na(i)]]; up[!is.na(i)] <- b$upper[i[!is.na(i)]]; list(lower = lo, upper = up, names = nm)
}
