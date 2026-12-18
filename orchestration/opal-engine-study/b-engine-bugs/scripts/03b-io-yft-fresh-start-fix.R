# With the cap fixed, does the Laplace objective at the study's theta* from rdev = 0 (what a fresh attach does) finish, and how long?
# Run under `timeout`. Same set-up as 03-repro-io-yft-attach.R.
source("/home/user/wt-b/orchestration/opal-engine-study/b-engine-bugs/scripts/00-common.R")
REF <- Sys.getenv("REF_DIR", "/home/user/work-b/ref"); TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")
bio <- biology(natural_mortality = 0.6, growth = c(L1 = 22, L2 = 144, k = 0.5, A1 = 0.25, A2 = 7), growth_cv = 0.1,
  maturity = c(length_50 = 75, length_95 = 100), length_weight = c(a = 2.459e-05, b = 2.9667), steepness = 0.8)
cfg <- opal_config(io_yft_obs, dt = 0.25, catch_method = "harvest_rate", biology = bio)
cfg$parameters$random[cfg$parameters$parameter == "recruitment_deviation"] <- TRUE; cfg$parameters$estimate[cfg$parameters$parameter == "sigma_r"] <- TRUE
w <- readRDS(file.path(REF, "02b-re-warm.rds")); th <- w$opt$par
x <- suppressMessages(opal_obj(suppressWarnings(opal_setup(cfg))))
obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = x$random, silent = TRUE)
t0 <- system.time(f0 <- tryCatch(as.numeric(obj$fn(th)), error = function(e) NaN))[[3]]
cat(sprintf("opal %s: Laplace objective at theta* from rdev = 0: %s in %.0f s; max |rdev| at the inner optimum %.3f\n", as.character(packageVersion("opal")), format(f0, digits = 10), t0, max(abs(obj$env$last.par.best[obj$env$random]))))
