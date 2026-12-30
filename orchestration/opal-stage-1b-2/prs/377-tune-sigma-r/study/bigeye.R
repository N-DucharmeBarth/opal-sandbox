# opal_tune_sigma_r() to its end on the bundled WCPO bigeye model: Rscript bigeye.R <method> <starting fit>
suppressMessages(library(opal)); a <- commandArgs(TRUE); f <- readRDS(a[2]); said <- character()
t <- system.time(z <- tryCatch(withCallingHandlers(opal_tune_sigma_r(f, a[1], check = FALSE),
  message = function(m) { if (inherits(m, "opal_condition")) said <<- c(said, conditionMessage(m)); invokeRestart("muffleMessage") },
  warning = function(w) { said <<- c(said, conditionMessage(w)); invokeRestart("muffleWarning") }), error = identity))[3]
ok <- inherits(z, "opal_obj"); r <- if (ok) z$fit$diagnostics$sigma_r_tuning else list(path = z$path)
cat(a[1], if (ok) "settled" else conditionMessage(z), round(t / 60), "min\n"); print(r$path); print(r$probe)
if (ok) { print(unlist(r[c("sigma_r", "approximate_se", "se_log_sigma_r", "n_deviations", "sum_b", "n_refits", "several")])); cat("b[202]", r$bias_adj_y[202], "\n") }
cat(unique(said), sep = "\n"); saveRDS(r, paste0(a[1], ".rds"))
