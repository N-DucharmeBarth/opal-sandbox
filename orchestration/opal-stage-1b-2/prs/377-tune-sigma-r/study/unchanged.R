# Fits that do not call the function, before and after: same objective, gradient, results.
suppressMessages(library(opal)); q <- function(x) suppressWarnings(suppressMessages(x))
f <- opal_read(system.file("extdata", "opaka_quickstart_fit.rds", package = "opal"))
sig <- function(x) { o <- opal_rtmb(x); list(par = x$fit$opt$par, objective = x$fit$opt$objective,
  gr = o$gr(x$fit$opt$par), report = opal_report(x), sd = summary(x$fit$sdr %||% NULL)) }
sec <- system.time({ a <- q(opal_fit(f, check = FALSE)); b <- q(opal_bias_adjust(f, check = FALSE)) })[[3]]
m <- f$map; m$log_sigma_r <- factor(1); g <- q(opal_obj(f$data, f$parameters, m))
cc <- tryCatch(sig(q(opal_fit(g, check = FALSE))), error = conditionMessage)
saveRDS(list(a = sig(a), b = sig(b), c = cc), commandArgs(TRUE)[1]); cat("seconds", sec, "\n")
