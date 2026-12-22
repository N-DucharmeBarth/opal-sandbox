# Why the refitted SC22 15-fishery model fails opal_check(), and the effect of
# replacing MFCL's missing-catch code (-1) with 0 in the data.
suppressPackageStartupMessages(library(opal))
out <- readRDS("/tmp/sc22-refits.rds")
for (k in names(out)) {
  ft <- out[[k]]; v <- ft$validation$fit
  cat("==", k, " contract:", ft$contract_version %||% attr(ft, "contract") %||% ft$model_contract %||% "?", "\n")
  str(v, max.level = 2, list.len = 30)
  b <- ft$fit$opt$par; lo <- ft$bounds$lower; up <- ft$bounds$upper
  i <- which(abs(b - lo) < 1e-6 | abs(b - up) < 1e-6); if (length(i)) print(data.frame(par = names(b)[i], idx = i, value = b[i], lower = lo[i], upper = up[i]))
}
print(grep("contract", names(out[[1]]), value = TRUE)); print(names(out[[1]]))
# catch fix on the 15-fishery refit
ft <- out[["retained15 opal_default"]]; d <- ft$data; d$catch_obs_ysf[d$catch_obs_ysf < 0] <- 0
obj <- opal_rtmb(ft, fresh = TRUE); p <- obj$env$last.par.best
cat("retained15 objective with -1 (stored data):", obj$fn(p), "\n")
a2 <- opal_obj(data = d, parameters = obj$env$parList(par = p), map = ft$map)
o2 <- opal_rtmb(a2, fresh = TRUE); cat("retained15 objective with 0:", o2$fn(o2$par), "\n")
dg <- opal:::.opal_diagnose_report(d, o2$env$parList(par = o2$par), o2$report(o2$par)); cat("biology passes with 0:", dg$passes, " max rel catch err", dg$metrics$max_relative_catch_error, "\n")
# same on the package model's fitted state
x <- readRDS("/tmp/pkg-fit.rds"); pf <- x$fit; ob <- opal_rtmb(pf, fresh = TRUE); pp <- ob$env$last.par.best
d <- pf$data; d$catch_obs_ysf[d$catch_obs_ysf < 0] <- 0
a3 <- opal_obj(data = d, parameters = ob$env$parList(par = pp), map = pf$map); o3 <- opal_rtmb(a3, fresh = TRUE)
cat("package objective -1 vs 0:", ob$fn(pp), o3$fn(o3$par), "\n")
dg <- opal:::.opal_diagnose_report(d, o3$env$parList(par = o3$par), o3$report(o3$par)); cat("package biology passes with 0:", dg$passes, "\n"); print(dg$checks[!dg$checks])
cat("package fit validation:\n"); str(pf$validation$fit, max.level = 2, list.len = 30)
