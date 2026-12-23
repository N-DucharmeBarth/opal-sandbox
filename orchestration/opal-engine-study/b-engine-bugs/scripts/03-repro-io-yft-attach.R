# Both bugs on io-yft (opal's bundled io_yft_obs set up as the study did), at the study's Laplace optimum theta*
# (02b-re-warm.rds, sandbox branch claude/opal-milestone-1-io-yft-re-mcmc) with its stored conditional modes (02b-re-warm-sd.rds).
# (1) joint objective at theta* with rdev = 0 (posfun cap), (2) Laplace objective from rdev = 0 vs from the modes,
# (3) opal's own attach: opal_attach_fit(x, list(par = theta*, ...)) on the unfitted random-effect object.
source("/home/user/wt-b/orchestration/opal-engine-study/b-engine-bugs/scripts/00-common.R")
REF <- Sys.getenv("REF_DIR", "/home/user/work-b/ref")
TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")
cat("opal", as.character(packageVersion("opal")), " lib", Sys.getenv("OPAL_LIB"), "\n")
bio <- biology(natural_mortality = 0.6, growth = c(L1 = 22, L2 = 144, k = 0.5, A1 = 0.25, A2 = 7), growth_cv = 0.1,
  maturity = c(length_50 = 75, length_95 = 100), length_weight = c(a = 2.459e-05, b = 2.9667), steepness = 0.8)
cfg <- opal_config(io_yft_obs, dt = 0.25, catch_method = "harvest_rate", biology = bio)
cfg$parameters$random[cfg$parameters$parameter == "recruitment_deviation"] <- TRUE
cfg$parameters$estimate[cfg$parameters$parameter == "sigma_r"] <- TRUE
w <- readRDS(file.path(REF, "02b-re-warm.rds")); sdr <- readRDS(file.path(REF, "02b-re-warm-sd.rds")); th <- w$opt$par
x <- suppressMessages(opal_obj(suppressWarnings(opal_setup(cfg))))
# (1) joint objective with the deviations fixed at 0 / at the modes
oj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = NULL, silent = TRUE)
nm <- names(oj$par); u <- which(nm == "rdev_y"); stopifnot(identical(nm[nm != "rdev_y"], w$par_names))
p <- oj$par; p[-u] <- th; p[u] <- 0
# the dynamics diagnostics come from a copy without compositions and index (their likelihoods error on negative numbers)
d0 <- x$data; d0$lf_switch <- 0L; d0$cpue_switch <- 0L
od <- RTMB::MakeADFun(func = cmb(opal_model, d0), parameters = x$parameters, map = x$map, random = NULL, silent = TRUE)
joint <- function(p) { v <- tryCatch(as.numeric(oj$fn(p)), error = function(e) NaN); r <- od$report(p)
  c(objective = v, max_hrate = max(r$hrate_ysa), n_neg = sum(r$number_ysa < 0), min_number = min(r$number_ysa), lp_penalty = as.numeric(r$lp_penalty)) }
J <- rbind(rdev0 = joint(p)); p[u] <- sdr$par[names(sdr$par) == "rdev_y"]; J <- rbind(J, modes = joint(p)); print(J, digits = 8)
# (2) Laplace objective from rdev = 0 vs modes
obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = x$random, silent = TRUE)
env <- obj$env; r <- env$random; stopifnot(identical(names(obj$par), w$par_names))
reset <- function(v) { env$last.par.best[r] <- v; env$last.par[r] <- v; env$value.best <- Inf }
ZERO <- Sys.getenv("RDEV0", "1") == "1"   # RDEV0=0 skips the fresh (rdev = 0) inner starts, which with the cap fix ran >10 min
f0 <- NA_real_; t0 <- NA_real_
if (ZERO) { reset(0); t0 <- system.time(f0 <- tryCatch(as.numeric(obj$fn(th)), error = function(e) NaN))[[3]] }
env$last.par.best[] <- sdr$par; env$last.par[] <- sdr$par; env$value.best <- Inf; t1 <- system.time(f1 <- as.numeric(obj$fn(th)))[[3]]
cat(sprintf("Laplace objective at theta*: from rdev = 0: %s (%.1f s); from modes: %.8f (%.1f s)\n", format(f0, digits = 10), t0, f1, t1))
# (3) opal_attach_fit() itself, as opal_fit() calls it at the end of a fit
opt <- list(par = th, objective = f1, convergence = 0L, message = "study optimum")
t2 <- NA; a <- NULL
if (ZERO) t2 <- system.time(a <- tryCatch(suppressWarnings(opal_attach_fit(x, opt, check = FALSE)), error = function(e) e))[[3]]
if (ZERO) cat(sprintf("opal_attach_fit(): %s (%.1f s)\n", if (inherits(a, "error")) paste("ERROR:", conditionMessage(a)) else paste("ok, objective", format(a$fit$opt$objective, digits = 10)), t2))
# (4) the fix's internal path: the attach runtime starts from the conditional modes (only in the fixed library)
t3 <- NA; a2 <- NULL
if (exists(".opal_attach_fit", asNamespace("opal"))) {
  modes <- sdr$par[names(sdr$par) == "rdev_y"]
  t3 <- system.time(a2 <- tryCatch(suppressWarnings(opal:::.opal_attach_fit(x, opt, check = FALSE, random_start = modes)), error = function(e) e))[[3]]
  cat(sprintf("opal:::.opal_attach_fit(random_start = modes): %s (%.1f s)\n", if (inherits(a2, "error")) paste("ERROR:", conditionMessage(a2)) else paste("ok, objective", format(a2$fit$opt$objective, digits = 10)), t3))
}
saveRDS(list(joint = J, f0 = f0, t0 = t0, f1 = f1, t1 = t1, attach = if (is.null(a)) NULL else if (inherits(a, "error")) conditionMessage(a) else a$fit$opt$objective, t_attach = t2, t_modes = t3, attach_modes = if (is.null(a2)) NULL else if (inherits(a2, "error")) conditionMessage(a2) else a2$fit$opt$objective),
        file.path(OUTD, paste0("03-io-yft-attach-", basename(Sys.getenv("OPAL_LIB")), if (!ZERO) "-nozero", ".rds")))
