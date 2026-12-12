suppressPackageStartupMessages(library(opal))
cat("opal", format(packageVersion("opal")), "\n")
inputs <- opaka_quickstart_inputs()
map <- inputs$map
map$log_sigma_r <- factor(1)
x <- opal_obj(inputs$data, inputs$parameters, map, random = c("init_rdev_a", "rdev_y"))
t0 <- proc.time()[["elapsed"]]
res <- tryCatch(opal_fit(x, n_passes = 2L), error = function(e) e)
cat("opal_fit elapsed", proc.time()[["elapsed"]] - t0, "\n")
if (inherits(res, "error")) { cat("ERROR:", conditionMessage(res), "\n"); quit(status = 1) }
cat("objective", res$fit$opt$objective, "convergence", res$fit$opt$convergence,
    "check passes", isTRUE(res$validation$fit$passes), "\n")
chk <- opal_check(res)
cat("opal_check passes", isTRUE(chk$validation$fit$passes), "\n")
f <- tempfile(fileext = ".rds"); opal_save(res, f)
rb <- opal_read(f, rebuild = TRUE)
cat("opal_read(rebuild) objective", rb$fit$opt$objective, "\n")
xb <- opal_build(x)
fresh <- opal_rtmb(xb, fresh = TRUE)
cat("fresh$fn(opt$par)", fresh$fn(res$fit$opt$par), "\n")
