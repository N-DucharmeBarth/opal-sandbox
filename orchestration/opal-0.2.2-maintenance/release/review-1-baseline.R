# Usage: Rscript --no-init-file review-1-baseline.R <lib> <label> <outdir> [<read-file>]
# opal_baseline: why the biology check fails; save the fit; optionally read a
# file saved by another version and show its summary and a re-check.
args <- commandArgs(TRUE)
.libPaths(c(args[1], .libPaths()))
suppressPackageStartupMessages(library(opal))
cat("opal", as.character(packageVersion("opal")), "\n")
if (length(args) >= 4) {
  y <- opal_read(args[4])
  cat("--- read", args[4], "\n")
  print(summary(y))
  rec <- y$validation$fit
  cat("record version:", rec$version, " passes:", rec$passes,
      " current:", opal:::.opal_validation_current(y, "fit"), "\n")
  cat("metric names:", paste(names(rec$metrics), collapse = ", "), "\n")
  z <- withCallingHandlers(opal_check(y), warning = function(w) {
    cat("WARNING:", substr(conditionMessage(w), 1, 300), "\n"); invokeRestart("muffleWarning")})
  cat("re-check passes:", z$validation$fit$passes, " status:", z$validation$fit$metrics$status, "\n")
  print(summary(z))
  quit(save = "no")
}
x <- opal_obj(data = opal_baseline_data, parameters = opal_baseline_parameters, map = opal_baseline_map)
fit <- suppressWarnings(opal_fit(x, newton_steps = 5L))
v <- fit$validation$fit
cat("passes:", v$passes, " status:", if (is.null(v$metrics$status)) "(none)" else v$metrics$status, "\n")
print(v$metrics$biology$checks[!v$metrics$biology$checks])
str(v$metrics$biology$metrics)
d <- opal_baseline_data$catch_obs_ysf
r <- opal_report(fit)$catch_pred_ysf
cat("dim obs:", dim(d), " dim pred:", dim(r), "\n")
cat("obs: any NA", anyNA(d), " any <0", any(d < 0, na.rm = TRUE), " range", range(d, na.rm = TRUE), "\n")
cat("pred: any NA", anyNA(r), " any <0", any(r < 0, na.rm = TRUE), " finite", all(is.finite(r)), "\n")
if (identical(dim(r), dim(d))) {
  e <- abs(r - d) / pmax(1, d); cat("max rel catch error (finite part):", max(e[is.finite(e)]), "\n")
}
cat("convergence:", fit$fit$opt$convergence, " message:", fit$fit$opt$message, "\n")
cat("max_gradient:", v$metrics$max_gradient, " kkt:", v$metrics$max_gradient_kkt,
    " positive_hessian:", v$metrics$positive_hessian, "\n")
print(summary(fit))
opal_save(fit, file.path(args[3], paste0("baseline-", args[2], ".rds")), overwrite = TRUE)
