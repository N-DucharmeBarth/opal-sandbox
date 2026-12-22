lib <- commandArgs(TRUE)[1]; suppressPackageStartupMessages(library(opal, lib.loc = lib))
cat("== lib", lib, "\n")
try_sim <- function(label, obj) { set.seed(1); r <- tryCatch(obj$simulate(), error = function(e) e)
  if (inherits(r, "error")) cat(label, "-> ERROR:", conditionMessage(r), "\n") else {
    cat(label, "-> ok; simulated rdev_y:", if (!is.null(r$rdev_y)) paste(round(head(r$rdev_y, 3), 4), collapse = " ") else "none", "\n"); invisible(r) } }
inputs <- opaka_quickstart_inputs()
fe <- opal_rtmb(opal_build(opal_obj(inputs$data, inputs$parameters, inputs$map)))
re <- opal_rtmb(opal_build(opal_obj(inputs$data, inputs$parameters, inputs$map, random = "rdev_y")))
sfe <- try_sim("opakapaka fixed effects", fe)
sre <- try_sim("opakapaka rdev_y random", re)
cat("objective at start: FE", format(fe$fn(fe$par), digits = 15), " RE", format(re$fn(re$par), digits = 15), "\n")
saveRDS(list(sfe = sfe, sre = sre, fe = fe$fn(fe$par), re = re$fn(re$par), fe_rep = fe$report(fe$env$last.par.best)), paste0("/tmp/rv/sim-", basename(lib), ".rds"))
# io_yft, rdev random (no fit)
bio <- biology(natural_mortality = 0.6, growth = c(L1 = 22, L2 = 144, k = 0.5, A1 = 0.25, A2 = 7), growth_cv = 0.1,
  maturity = c(length_50 = 75, length_95 = 100), length_weight = c(a = 2.459e-05, b = 2.9667), steepness = 0.8)
cfg <- opal_config(io_yft_obs, dt = 0.25, catch_method = "harvest_rate", biology = bio)
cfg$parameters$random[cfg$parameters$parameter == "recruitment_deviation"] <- TRUE
TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")
xi <- suppressWarnings(suppressMessages(opal_build(opal_obj(opal_setup(cfg)))))
cat("io_yft random:", xi$random, "\n")
oi <- suppressWarnings(opal_rtmb(xi))
try_sim("io_yft rdev_y random", oi)
