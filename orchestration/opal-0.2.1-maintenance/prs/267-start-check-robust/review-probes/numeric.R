# Usage: Rscript numeric.R <lib>   -> prints build objective, fn/gr at start, fit, for small fixture and vignette random model
lib <- commandArgs(TRUE)[1]; .libPaths(c(lib, .libPaths()))
suppressMessages(library(opal))
.h <- new.env(parent = asNamespace("opal")); for (.f in Sys.glob(file.path(commandArgs(TRUE)[2], "tests/testthat/helper-*.R"))) sys.source(.f, .h); small_opal_object <- .h$small_opal_object
out <- list()
for (re in c(FALSE, TRUE)) {
  x <- opal_build(small_opal_object(re))
  o <- opal_rtmb(x, fresh = TRUE)
  out[[paste0("small", re)]] <- list(build = x$build$objective, fn = o$fn(o$par), gr = o$gr(o$par),
    lpb = o$env$last.par.best)
}
# vignette random chunk analogue
inputs <- opaka_quickstart_inputs()
p <- inputs$parameters; p$rdev_y[] <- 0
m <- inputs$map; if (!is.null(m$log_sigma_r)) m$log_sigma_r <- NULL
t0 <- Sys.time()
x <- opal_build(opal_obj(inputs$data, p, m, random = "rdev_y"))
out$vig_time <- as.numeric(Sys.time() - t0, units = "secs")
out$vig_build <- x$build$objective
o <- opal_rtmb(x)
out$vig_after <- list(lpb = o$env$last.par.best, fn = o$fn(o$par))
f <- nlminb(o$par, o$fn, o$gr, control = list(iter.max = 30))
out$vig_fit <- f[c("par", "objective")]
saveRDS(out, commandArgs(TRUE)[3])
cat("done", out$vig_build, out$vig_time, "\n")
