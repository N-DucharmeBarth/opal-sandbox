# Full-rank Laplace reference on io-yft: re-evaluate the stored optima in this engine build (b69f483b + zero-cell) and extract diagnostics.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p1-reduced-rank/scripts/00-common.R")
out <- list()
for (sg in c("fixed", "est")) {
  x <- suppressMessages(yft_x(sg == "fixed"))
  rd <- if (sg == "fixed") readRDS(file.path(P1, "input/s02b-laplace-sigma06.rds"))$rdev else readRDS(file.path(P1, "input/02b-rdev.rds"))  # rdev_y of the sigma_R-estimated Laplace fit (extract of 02b-re-warm-sd.rds, 8.5 MB, not kept)
  stopifnot(length(rd) == 256); x$parameters$rdev_y <- as.numeric(rd); obj <- mk_obj(x)
  par <- if (sg == "fixed") readRDS(file.path(P1, "input/s02b-laplace-sigma06.rds"))$opt$par else readRDS(file.path(P1, "input/02b-re-warm.rds"))$opt$par
  stopifnot(length(par) == length(obj$par)); t <- tm(f <- obj$fn(par)); cat(sg, "objective", format(f, digits = 10), "inner solve s", t, "\n")
  last <- obj$env$last.par.best; q <- quantities(obj, last); rp <- obj$report(last)
  out[[sg]] <- list(objective = f, par = par, rdev = unname(last[obj$env$random]), B0 = q$B0, sigma_R = q$sigma_R, depletion = q$depletion, ssb = q$ssb, comp = q$comp, n_fixed = length(par), aic = 2 * f + 2 * length(par), report_names = names(rp), resid = diag_resid(rp, x$data))
  cat(sprintf("cpue rmse %.4f lf rmse %.5f\n", out[[sg]]$resid$cpue_rmse, out[[sg]]$resid$lf_rmse))
  if (FALSE) { cat("report names:", paste(names(rp), collapse = " "), "\n"); cat("data names lf/cpue:", paste(grep("lf|cpue", names(x$data), value = TRUE), collapse = " "), "\n") }
}
saveRDS(out, file.path(P1, "output/ref-fullrank-yft.rds"))
