suppressMessages(devtools::load_all("/home/user/opal", quiet = TRUE))
m <- "opal_baseline"
for (which in c("cv","old","new")) {
  d <- opal_baseline_data; d$growth_model <- "cessation"; d$growth_sd_model <- if (which == "cv") "cv" else "sd"
  d$growth_age_offset <- 0
  p <- get_parameters(d, model = m)
  if (which == "old") { p$log_SD1 <- p$log_CV1 + p$log_L1; p$log_SD2 <- p$log_CV2 + p$log_L2 }
  if (!is.null(d$priors)) d$priors <- get_priors(p, d)
  t0 <- Sys.time()
  x <- tryCatch(opal_fit(opal_obj(d, p, get_map(p))), error = function(e) conditionMessage(e))
  if (is.character(x)) { cat(which, "ERROR", x, "\n"); next }
  r <- opal_report(x); g <- c("log_L0","log_rmax","log_k_gc","t50_gc")
  cat(sprintf("%s: obj %.4f conv %d maxgrad %.2g B0 %.2f R0 %.4f secs %.0f | %s\n", which, x$fit$opt$objective,
      x$fit$opt$convergence, max(abs(x$fit$gradient %||% NA)), r$B0, r$R0,
      as.numeric(Sys.time()-t0, units="secs"), paste(sprintf("%s=%.4f", g, x$fit$opt$par[g]), collapse=" ")))
  cat("  SD1/SD2", exp(p$log_SD1 %||% NA), exp(p$log_SD2 %||% NA), "\n")
}
