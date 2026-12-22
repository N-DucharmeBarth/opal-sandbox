library(opal, lib.loc = "/tmp/lib-pr")
ns <- asNamespace("opal")
inputs <- opaka_quickstart_inputs()
x <- opal_obj(inputs$data, inputs$parameters, inputs$map, random = "rdev_y")
f <- readRDS("/tmp/rv/fit-lib-pr.rds")
orig <- get("opal_fit", ns); state <- new.env(); state$armed <- TRUE
wrap <- function(...) { a <- list(...)
  if (!is.null(a$obj) && state$armed) { state$armed <- FALSE; stop("forced attach failure") }
  orig(...) }
unlockBinding("opal_fit", ns); assign("opal_fit", wrap, ns)
g <- suppressWarnings(opal_fit(x, check = FALSE))
assign("opal_fit", orig, ns)
saveRDS(g, "/tmp/rv/fit-opaka-retried.rds")
cat("opt identical:", identical(f$fit$opt, g$fit$opt), " max |d last_par_best|:", max(abs(f$fit$last_par_best - g$fit$last_par_best)), "\n")
cmp <- function(a, b) { a <- unlist(a); b <- unlist(b); ok <- is.finite(a) & is.finite(b)
  c(n = length(a), max_abs = max(c(0, abs(a[ok]-b[ok]))), max_rel = max(c(0, abs(a[ok]-b[ok])/pmax(abs(a[ok]),1e-12))), same_na = identical(is.na(a), is.na(b))) }
rf <- opal_report(f); rg <- opal_report(g)
nm <- intersect(names(rf), names(rg)); nm <- nm[vapply(rf[nm], is.numeric, NA)]
m <- t(sapply(nm, function(k) cmp(rf[[k]], rg[[k]]))); cat("report: worst rel diff", max(m[, "max_rel"]), "in", rownames(m)[which.max(m[, "max_rel"])], "; all same NA:", all(m[, "same_na"] == 1), "\n")
of <- opal_rtmb(f); og <- opal_rtmb(g)
set.seed(1); sf <- of$simulate(of$env$last.par.best); set.seed(1); sg <- og$simulate(og$env$last.par.best)
nm <- names(sf)[vapply(sf, is.numeric, NA)]
m <- t(sapply(nm, function(k) cmp(sf[[k]], sg[[k]]))); cat("simulate: worst rel diff", max(m[, "max_rel"]), "in", rownames(m)[which.max(m[, "max_rel"])], "\n")
k <- intersect(c("cpue_log_obs", "lf_obs_flat", "wf_obs_flat"), nm); print(m[k, , drop = FALSE])
ck <- suppressMessages(opal_check(g)); cat("opal_check on retried fit, status:", format(ck$validation$fit$result$status %||% "?"), "\n")
t0 <- proc.time()[[3]]
osf <- suppressWarnings(suppressMessages(opal_osa(f))); cat("osa time", proc.time()[[3]] - t0, "\n")
osg <- suppressWarnings(suppressMessages(opal_osa(g)))
a <- osf$derived$osa$result$residuals; b <- osg$derived$osa$result$residuals
cat("OSA rows", nrow(a), " max |dresidual|", max(abs(a$residual - b$residual), na.rm = TRUE), " NA pattern identical", identical(is.na(a$residual), is.na(b$residual)), "\n")
print(osf$derived$osa$result$summary); print(osg$derived$osa$result$summary)
