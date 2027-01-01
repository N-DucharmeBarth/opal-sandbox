library(opal)
tr <- function(expr) { r <- tryCatch(withCallingHandlers(expr, warning = function(w) {cat("WARNING:", substr(conditionMessage(w),1,400), "\n"); invokeRestart("muffleWarning")}, message = function(m) {cat("MSG:", substr(conditionMessage(m),1,300), "\n"); invokeRestart("muffleMessage")}), error = function(e) {cat("ERROR [", class(e)[1], "]:", substr(conditionMessage(e),1,600), "\n"); NULL}); invisible(r) }
ft <- function(cfg, ...) { t0 <- Sys.time(); f <- tr(opal_fit(opal_obj(suppressMessages(opal_setup(cfg, engine = "event_walk"))), ...)); cat("fit secs", round(as.numeric(Sys.time()-t0, units="secs"),1), "\n"); f }
sh <- function(f) { e <- opal_estimates(f); print(subset(e, quantity != "recruitment_deviation", c(label, unit, estimate, se, at_bound)), row.names = FALSE) }
cfg <- readRDS("mycfg.rds")
fit0 <- ft(cfg)
cat("\n--- free steepness\n"); c1 <- tr(parameter_values(cfg, "steepness", estimate = TRUE)); f1 <- ft(c1); print(f1); sh(f1)
cat("\n--- steepness 0.7 fixed\n"); c2 <- tr(parameter_values(cfg, "steepness", init = 0.7)); f2 <- ft(c2)
cat("\n--- growth: change k via biology? via parameter_values\n"); c3 <- tr(parameter_values(cfg, "growth_k", init = 0.2)); f3 <- ft(c3)
cat("--- growth: estimate L2\n"); c3b <- tr(parameter_values(cfg, "growth_L2", estimate = TRUE)); f3b <- ft(c3b); if (!is.null(f3b)) sh(f3b)
cat("\n--- weight: help says weights()\n"); c4 <- tr(weights(cfg, "length_composition", target = "trawl", lambda = 0.5)); c4b <- tr(weights(cfg, "index", lambda = 2)); print(cfg$likelihood[, 1:6]); f4 <- ft(c4)
cat("\n--- selectivity form: double normal for trawl\n"); c5 <- tr(form(cfg, "selectivity", "trawl", "double_normal")); c5 <- tr(form(cfg, "selectivity_length", version = "trawl", form = "double_normal"))
saveRDS(list(fit0=fit0,f1=f1,f2=f2,f3=f3,f4=f4, c5=c5), "s4.rds")
cat("\n--- compare\n"); tr(print(opal_compare(fit0, f1, f2, f3, f4)))
tr(print(opal_compare(list(base = fit0, h_free = f1, h07 = f2, k02 = f3, halfcomp = f4))))
