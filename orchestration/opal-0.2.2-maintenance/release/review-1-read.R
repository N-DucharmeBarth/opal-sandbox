# Usage: Rscript --no-init-file review-1-read.R <lib> <file.rds>...  (reads fits saved by another version)
args <- commandArgs(TRUE); .libPaths(c(args[1], .libPaths())); suppressPackageStartupMessages(library(opal))
ns <- asNamespace("opal"); n <- new.env(); n$c <- 0L
trace(".opal_runtime_start_check", tracer = quote(assign("c", get("c", n) + 1L, n)), where = ns, print = FALSE)
for (f in args[-1]) {
  t0 <- proc.time()[[3]]
  y <- opal_read(f, rebuild = TRUE)
  cat("\n==", basename(f), "read+rebuild", round(proc.time()[[3]] - t0, 1), "s; start checks", n$c, "\n")
  print(summary(y))
  cat("record current:", ns$.opal_validation_current(y, "fit"), "\n")
  t0 <- proc.time()[[3]]
  z <- withCallingHandlers(opal_check(y), warning = function(w) { cat("WARN:", substr(conditionMessage(w), 1, 150), "\n"); invokeRestart("muffleWarning") })
  m <- z$validation$fit$metrics
  cat("recheck", round(proc.time()[[3]] - t0, 1), "s: passes", z$validation$fit$passes, "status", m$status,
      "max_gradient", signif(m$max_gradient, 4), "blas", if (is.null(m$blas)) "(absent)" else paste(m$blas), "\n")
  cat("objective identical to stored:", identical(y$fit$opt$objective, z$fit$opt$objective), "\n")
  r <- opal_report(z); cat("report ok, B0", signif(r$B0, 8), "\n")
  cat("cached:", length(ls(ns$.opal_obj_cache)), "checked:", length(ns$.opal_cache_state$checked), "\n")
}
