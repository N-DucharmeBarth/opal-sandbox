suppressPackageStartupMessages({library(opal, lib.loc = "/tmp/lib-pr"); library(RTMB)})
cat("opal", format(packageVersion("opal")), "from", find.package("opal"), "\n")
bio <- biology(natural_mortality = 0.6,
  growth = c(L1 = 22, L2 = 144, k = 0.5, A1 = 0.25, A2 = 7), growth_cv = 0.1,
  maturity = c(length_50 = 75, length_95 = 100), length_weight = c(a = 2.459e-05, b = 2.9667), steepness = 0.8)
cfg <- opal_config(io_yft_obs, dt = 0.25, catch_method = "harvest_rate", biology = bio)
cfg$parameters$random[cfg$parameters$parameter == "recruitment_deviation"] <- TRUE
cfg$parameters$estimate[cfg$parameters$parameter == "sigma_r"] <- TRUE
TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")
x <- opal_build(opal_obj(suppressWarnings(opal_setup(cfg))))
w <- readRDS("/tmp/rv/ioyft/02b-re-warm.rds"); s <- readRDS("/tmp/rv/ioyft/02b-re-warm-sd.rds")
par <- setNames(w$opt$par, w$par_names)
opt <- list(par = par, objective = w$opt$objective, convergence = 0L)
cat("stored nlminb objective", format(w$opt$objective, digits = 12), " conv", w$opt$convergence, "\n")
rnd <- grepl("^rdev_y", names(s$par)); cat("n random", sum(rnd), " max |rdev| at modes", max(abs(s$par[rnd])), "\n")
t0 <- proc.time()[[3]]
r <- tryCatch(withCallingHandlers(
  opal:::.opal_attach_fit(x, opt, check = FALSE, random_start = unname(s$par[rnd])),
  message = function(m) cat(sprintf("[%.1f s] MSG: %s\n", proc.time()[[3]] - t0, conditionMessage(m))),
  warning = function(w) invokeRestart("muffleWarning")), error = function(e) e)
cat(sprintf("[%.1f s] ", proc.time()[[3]] - t0))
if (inherits(r, "error")) cat("ERROR:", conditionMessage(r), "\n") else {
  cat("attached objective", format(r$fit$opt$objective, digits = 12), "\n")
  o <- opal_rtmb(r); cat("re-evaluated from stored fit:", format(as.numeric(o$fn(r$fit$opt$par)), digits = 12), "\n")
}
