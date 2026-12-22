a <- commandArgs(TRUE); .libPaths(c(a[1], .libPaths()))
suppressPackageStartupMessages({library(opal); library(testthat)})
source(file.path(a[2], "helper-opal-fit.R")); source(file.path(a[2], "helper-opal-object.R"))
x0 <- small_opal_object(FALSE)
map <- x0$map; map$par_sel <- factor(c(1, 1, 2, 2, rep(NA, 8))); map$rdev_y <- NULL
ph <- rep(NA_real_, length(x0$parameters$par_sel)); ph[!is.na(map$par_sel)] <- 2
x <- opal_build(opal_obj(x0$data, x0$parameters, map, random = "rdev_y", bounds = list(lower = c(13, 1, 0.1), upper = c(22, 100, 50)), phases = list(par_sel = ph, rdev_y = rep(2, length(x0$parameters$rdev_y)))))
print(names(opal_rtmb(x)$par))
fitted <- opal_fit(x, check = FALSE)
away <- fitted$fit$opt$par; away[["log_B0"]] <- away[["log_B0"]] + 2
old <- opal_attach_fit(x, list(par = away, objective = opal_rtmb(x, fresh = TRUE)$fn(away), convergence = 0L), check = FALSE)
r <- names(old$fit$parameters$rdev_y)
cat("old rdev range", range(old$fit$parameters$rdev_y), " cfg", range(x$parameters$rdev_y), "\n")
refit <- opal_fit(old, start = fitted$fit$opt$par, check = FALSE)
first <- opal_fit(x, start = fitted$fit$opt$par, check = FALSE)
cat("phased refit identical to first fit:", identical(refit$fit$opt, first$fit$opt),
    " phase1 par identical:", identical(refit$fit$diagnostics$optimisation$phases[[1]]$par,
                                         first$fit$diagnostics$optimisation$phases[[1]]$par), "\n")
print(c(refit = refit$fit$opt$objective, first = first$fit$opt$objective), digits = 17)
