# Shared set-up for the engine-validation run (sandbox, 2026-12-18). Source with R --no-init-file.
# opal 361e3e9 installed from a local clone into /home/user/work/lib (read-only clone of upstream).
.libPaths(c(Sys.getenv("OPAL_LIB", "/home/user/work/lib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB); library(Matrix)})
TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")   # every random-effect build
ROOT <- Sys.getenv("EV_ROOT", "/home/user/opal-sandbox")
EVD  <- file.path(ROOT, "orchestration/opal-milestone-1/prototypes/engine-validation")
OUT  <- file.path(EVD, "output"); CACHE <- "/home/user/work/s/cache"; dir.create(CACHE, FALSE, TRUE)
REF  <- "/home/user/work/s/out"   # the io-yft run's outputs (sandbox branch claude/opal-milestone-1-io-yft-re-mcmc, output/)
`%||%` <- function(a, b) if (is.null(a)) b else a
now <- function() proc.time()[[3]]
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])

# Penalised-model inputs for each model: data, parameters at the penalised optimum, map, bounds (named by expanded active names).
model_inputs <- function(name) {
  cf <- file.path(CACHE, paste0(name, "-pen.rds")); if (file.exists(cf)) return(readRDS(cf))
  m <- switch(name,
    "io-yft" = {
      source("/home/user/work/ref/io-yft-re-mcmc/scripts/00-setup.R", local = TRUE)
      fx <- readRDS(file.path(REF, "01-fit-fixed.rds"))$fit; objf <- opal_rtmb(fx, fresh = TRUE)
      list(data = fx$data, parameters = objf$env$parList(par = objf$env$last.par.best), map = fx$map, bounds = fx$bounds)
    },
    "epo-bet" = , "npo-swo" = {
      f <- if (name == "epo-bet") "case-studies/epo-bet/vignettes/data/epo-bet-opal-fits.rds" else "case-studies/npo-swo/vignettes/data/npo-swo-opal-fits.rds"
      o <- readRDS(file.path(ROOT, f))$O2
      list(data = o$data, parameters = o$fit$parameters, map = o$map, bounds = o$bounds)
    },
    "opaka" = {
      i <- opaka_quickstart_inputs(); x <- suppressMessages(suppressWarnings(opal_obj(i$data, i$parameters, i$map)))
      t <- system.time(fit <- suppressWarnings(opal_fit(x, newton_steps = 5L)))
      cat("penalised fit s:", t[["elapsed"]], "\n")
      list(data = fit$data, parameters = fit$fit$parameters, map = fit$map, bounds = fit$bounds, fit_sec = t[["elapsed"]])
    },
    "wcpo-bet" = {   # the bundled opal_baseline model: the runnable WCPO bigeye (wcpo_bet_data alone has no compositions)
      x <- suppressMessages(suppressWarnings(opal_obj(opal_baseline_data, opal_baseline_parameters, opal_baseline_map)))
      t <- system.time(fit <- suppressWarnings(opal_fit(x, newton_steps = 5L)))
      cat("penalised fit s:", t[["elapsed"]], "\n")
      list(data = fit$data, parameters = fit$fit$parameters, map = fit$map, bounds = fit$bounds, fit_sec = t[["elapsed"]])
    })
  m$name <- name; saveRDS(m, cf); m
}

# Random-effect inputs: rdev_y random, log_sigma_r free (sigma_R estimated); start at the penalised optimum.
re_inputs <- function(m) {
  p <- m$parameters; map <- m$map
  lv <- suppressWarnings(max(c(0L, unlist(lapply(map, function(z) as.integer(as.character(z)))) ), na.rm = TRUE))
  map$log_sigma_r <- NULL      # NULL map entry = every element free
  list(data = m$data, parameters = p, map = map, random = "rdev_y")
}
pen_obj <- function(m) RTMB::MakeADFun(func = cmb(opal_model, m$data), parameters = m$parameters, map = m$map, silent = TRUE)
re_obj  <- function(m) { r <- re_inputs(m); RTMB::MakeADFun(func = cmb(opal_model, r$data), parameters = r$parameters, map = r$map, random = r$random, silent = TRUE) }

# bounds for the RE objective's active parameters: stored bounds by expanded name, sigma_R as get_bounds() gives
re_bounds <- function(m, obj) {
  nm <- opal:::.opal_expand_parameter_names(names(obj$par)); lo <- rep(-Inf, length(nm)); up <- rep(Inf, length(nm))
  b <- m$bounds
  if (!is.null(b)) { bn <- b$names %||% names(b$lower); if (is.null(bn) && !is.null(m$bounds_names)) bn <- m$bounds_names
    if (!is.null(bn)) { i <- match(nm, bn); lo[!is.na(i)] <- b$lower[i[!is.na(i)]]; up[!is.na(i)] <- b$upper[i[!is.na(i)]] } }
  s <- which(names(obj$par) == "log_sigma_r"); lo[s] <- log(0.1); up[s] <- log(2)
  list(lower = lo, upper = up, names = nm)
}
