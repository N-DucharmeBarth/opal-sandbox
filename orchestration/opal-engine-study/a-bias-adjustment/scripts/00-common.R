# Shared set-up, worker A (bias adjustment). opal 361e3e9 installed from a local clone into /home/user/work-a/lib.
# Adapted from engine-validation/scripts/00-common.R (branch claude/opal-milestone-1-engine-validation); paths are this worker's.
.libPaths(c("/home/user/work-a/lib", .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB); library(Matrix)})
TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")
ROOT <- "/home/user/wt-a"
AD   <- file.path(ROOT, "orchestration/opal-engine-study/a-bias-adjustment")
OUT  <- file.path(AD, "output"); CACHE <- "/home/user/work-a/cache"; dir.create(CACHE, FALSE, TRUE)
REF  <- "/home/user/work-a/out"   # io-yft run outputs (branch claude/opal-milestone-1-io-yft-re-mcmc, output/)
SETUP <- "/home/user/work-a/ref/io-yft-re-mcmc/scripts/00-setup.R"
`%||%` <- function(a, b) if (is.null(a)) b else a
now <- function() proc.time()[[3]]

model_inputs <- function(name) {
  cf <- file.path(CACHE, paste0(name, "-pen.rds")); if (file.exists(cf)) return(readRDS(cf))
  m <- switch(name,
    "io-yft" = {
      sys.source(SETUP, envir = environment())
      fx <- readRDS(file.path(REF, "01-fit-fixed.rds"))$fit; objf <- opal_rtmb(fx, fresh = TRUE)
      list(data = fx$data, parameters = objf$env$parList(par = objf$env$last.par.best), map = fx$map, bounds = fx$bounds)
    },
    "io-yft-c2" = {   # bundled io_yft_data (SS3 conversion C2)
      x <- suppressMessages(suppressWarnings(opal_obj(io_yft_data, io_yft_parameters, io_yft_map)))
      t <- system.time(fit <- suppressWarnings(opal_fit(x, newton_steps = 5L)))
      list(data = fit$data, parameters = fit$fit$parameters, map = fit$map, bounds = fit$bounds, fit_sec = t[["elapsed"]])
    },
    "epo-bet" = , "npo-swo" = {
      f <- if (name == "epo-bet") "case-studies/epo-bet/vignettes/data/epo-bet-opal-fits.rds" else "case-studies/npo-swo/vignettes/data/npo-swo-opal-fits.rds"
      o <- readRDS(file.path(ROOT, f))$O2
      list(data = o$data, parameters = o$fit$parameters, map = o$map, bounds = o$bounds)
    },
    "opaka" = {
      i <- opaka_quickstart_inputs(); x <- suppressMessages(suppressWarnings(opal_obj(i$data, i$parameters, i$map)))
      t <- system.time(fit <- suppressWarnings(opal_fit(x, newton_steps = 5L)))
      list(data = fit$data, parameters = fit$fit$parameters, map = fit$map, bounds = fit$bounds, fit_sec = t[["elapsed"]])
    })
  m$name <- name; saveRDS(m, cf); m
}
pen_obj <- function(m, data = m$data, parameters = m$parameters)
  RTMB::MakeADFun(func = cmb(opal_model, data), parameters = parameters, map = m$map, silent = TRUE)
re_map <- function(m, fix_sigma = FALSE) { map <- m$map; if (!fix_sigma) map$log_sigma_r <- NULL; map }
re_obj <- function(m, data = m$data, parameters = m$parameters, fix_sigma = FALSE)
  RTMB::MakeADFun(func = cmb(opal_model, data), parameters = parameters, map = re_map(m, fix_sigma), random = "rdev_y", silent = TRUE)
