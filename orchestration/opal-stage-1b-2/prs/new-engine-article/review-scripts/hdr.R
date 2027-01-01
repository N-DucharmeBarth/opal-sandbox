library(opal)
tr <- function(expr) { r <- tryCatch(withCallingHandlers(expr, warning = function(w) {cat("WARNING:", substr(conditionMessage(w),1,500), "\n"); invokeRestart("muffleWarning")}, message = function(m) {cat("MSG:", substr(conditionMessage(m),1,400), "\n"); invokeRestart("muffleMessage")}), error = function(e) {cat("ERROR [", class(e)[1], "]:", substr(conditionMessage(e),1,700), "\n"); NULL}); invisible(r) }
tm <- function(expr) { t0 <- Sys.time(); r <- tr(expr); cat("secs", round(as.numeric(Sys.time()-t0, units="secs"),1), "\n"); r }
sh <- function(f) { e <- opal_estimates(f); print(subset(e, !quantity %in% c("recruitment_deviation","initial_deviation"), c(label, unit, estimate, se, at_bound)), row.names = FALSE) }
