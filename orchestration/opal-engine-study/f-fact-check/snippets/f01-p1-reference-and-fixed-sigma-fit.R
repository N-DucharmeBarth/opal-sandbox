# Fact-check F: P1 full-rank io-yft reference and the WCPO ar5 r = 40 fixed-sigma fit.
# Inputs extracted with git show from origin/claude/opal-engine-study:
#   orchestration/opal-engine-study/p1-reduced-rank/output/{ref-fullrank-yft,fit-wcpo-ar5-040-fixed-sc,fit-wcpo-ar5-040-est-sc}.rds
# and output/fit-table.csv. Run: Rscript --no-init-file f01-...R <dir with the rds and csv>
args <- commandArgs(TRUE); d <- if (length(args)) args[1] else "."
show <- function(x, depth = 1) utils::str(x, max.level = depth, give.attr = FALSE, list.len = 60)
ref <- readRDS(file.path(d, "ref-fullrank-yft.rds")); cat("== ref-fullrank-yft\n"); show(ref, 2)
fx <- readRDS(file.path(d, "fit-wcpo-ar5-040-fixed-sc.rds")); cat("== fit-wcpo-ar5-040-fixed-sc\n"); show(fx)
es <- readRDS(file.path(d, "fit-wcpo-ar5-040-est-sc.rds")); cat("== names of fit-wcpo-ar5-040-est-sc\n"); print(names(es))
ft <- read.csv(file.path(d, "fit-table.csv"))
yft <- ft[ft$model == "yft", c("label", "B0", "depl", "sigma_R")]
# reference B0: sigma 0.6 fixed and estimated (from ref; names printed above)
cat("\n== fixed-sigma WCPO fit: convergence record\n")
print(names(fx$fit1))
cat("no restart stored (fit2 absent):", is.null(fx$fit2), "; maxgr after fit", fx$maxgr_after_fit, "\n")
cat("n_fixed", fx$n_fixed, "n_free (not at a bound)", fx$n_free, "; at bounds:",
    paste(fx$names[fx$par <= fx$lower + 1e-6 | fx$par >= fx$upper - 1e-6], collapse = ", "), "\n")
cat("est fit: n_free", es$n_free, "maxgr after fit / restart", es$maxgr_after_fit, es$maxgr_after_restart, "\n")
cat("inner Hessian at optimum (fixed fit): smallest eigenvalues", fx$re_hess_eig, "condition", fx$re_hess_cond, "\n")
cat("\n== io-yft B0 change against full rank (B0 sigma 0.6:", ref$fixed$B0, "; estimated:", ref$est$B0, ")\n")
yft$refB0 <- ifelse(yft$sigma_R == 0.6, ref$fixed$B0, ref$est$B0)
yft$dB0_pct <- round(100 * (yft$B0 / yft$refB0 - 1), 1)
print(yft[order(yft$sigma_R == 0.6, yft$label), c("label", "sigma_R", "B0", "dB0_pct", "depl")], row.names = FALSE)
w <- ft[ft$model == "wcpo", c("label", "sigma_R", "B0", "depl", "objective", "maxgr", "pdHess")]
cat("\n== WCPO converged reduced-rank fits: B0 range", range(w$B0), "; depletion range", range(w$depl), "\n")
print(w, row.names = FALSE)
