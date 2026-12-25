# From the installed pre-release: README quick start as printed, a fit stored by 0.2.4
a <- commandArgs(TRUE); .libPaths(c(a[1], .libPaths())); library(opal, lib.loc = a[1]); cat(format(packageVersion("opal")), find.package("opal"), "\n")
L <- readLines(a[2]); i <- grep("^## Quick start", L); b <- grep("^```", L); b <- b[b > i][1:2]
code <- L[(b[1] + 1):(b[2] - 1)]; cat(code, sep = "\n"); pdf(NULL)
source(textConnection(code), echo = FALSE, print.eval = TRUE)
str(assessment$validation$fit, max.level=1)
x <- opal_read(a[3]); cat("0.2.4 fit read; created with", format(x$provenance$opal_version %||% x$provenance$package_version %||% NA), "\n")
o <- opal_build(x); cat("objective stored", format(x$fit$opt$objective, digits = 15), "README", format(assessment$fit$opt$objective, digits = 15), "\n"); invisible(opal_check(x)); summary(x)
