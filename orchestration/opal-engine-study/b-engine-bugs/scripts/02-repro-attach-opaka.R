# Bug 2 on a small bundled random-effect fit: opaka, rdev_y random, sigma_R estimated (as vignettes/phased-estimation.qmd).
# Shows (a) what opal_fit()'s final attach starts from, (b) the Laplace objective at the fitted optimum from rdev = 0 versus the modes.
source("/home/user/wt-b/orchestration/opal-engine-study/b-engine-bugs/scripts/00-common.R")
cat("opal", as.character(packageDescription("opal")$RemoteSha %||% packageVersion("opal")), " lib", Sys.getenv("OPAL_LIB"), "\n")
inputs <- opaka_quickstart_inputs()
fit_one <- suppressWarnings(opal_fit(suppressMessages(opal_obj(inputs$data, inputs$parameters, inputs$map)), check = FALSE))
map <- inputs$map; map$log_sigma_r <- NULL
parameters <- fit_one$fit$parameters; parameters$rdev_y[] <- 0; parameters$log_sigma_r <- inputs$parameters$log_sigma_r
random <- opal_build(opal_obj(inputs$data, parameters, map, random = "rdev_y"))
random <- opal_update(random, phases = opal_phases(random, log_sigma_r = 2, rdev_y = 2))
t <- system.time(fit <- suppressWarnings(opal_fit(random, check = FALSE)))[["elapsed"]]
cat("opal_fit seconds:", t, " objective", format(fit$fit$opt$objective, digits = 12), " sigma_R", exp(fit$fit$opt$par[["log_sigma_r"]]), "\n")
modes <- fit$fit$parameters$rdev_y; cat("modes range", range(modes), "\n")
# Laplace objective at theta* from a fresh runtime: rdev start = 0 (what opal_attach_fit() rebuilds) vs the modes
x0 <- opal:::.opal_obj_unfitted(fit); obj <- opal:::.opal_obj_make_runtime(x0, check = FALSE); r <- obj$env$random
th <- fit$fit$opt$par
reset <- function(v) { obj$env$last.par.best[r] <- v; obj$env$last.par[r] <- v; obj$env$value.best <- Inf }
reset(0); t0 <- system.time(f0 <- as.numeric(obj$fn(th)))[[3]]; z0 <- obj$env$last.par.best[r]
reset(modes); t1 <- system.time(f1 <- as.numeric(obj$fn(th)))[[3]]
cat(sprintf("objective at theta*: from rdev = 0 %.9f (%.2f s); from modes %.9f (%.2f s); stored %.9f\n", f0, t0, f1, t1, fit$fit$opt$objective))
# the stored last_par_best versus a re-attach of the stored optimum (public opal_attach_fit)
re <- suppressWarnings(opal_attach_fit(fit, fit$fit$opt, check = FALSE))
cat("re-attach objective", format(re$fit$opt$objective, digits = 12), " max |rdev diff| vs stored modes", max(abs(re$fit$parameters$rdev_y - modes)), "\n")
saveRDS(list(t = t, f0 = f0, f1 = f1, t0 = t0, t1 = t1, modes = modes, stored = fit$fit$opt$objective), file.path(OUTD, paste0("02-attach-opaka-", basename(Sys.getenv("OPAL_LIB")), ".rds")))
