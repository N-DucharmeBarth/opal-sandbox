# Task 2: why opal_fit() with random effects from opal's default start failed on io-yft (3.8 h, non-finite objective at opt$par).
# Part B (cheap): evaluate the Laplace objective at the warm-started optimum theta* from a fresh inner start (random effects at their
# configured start, as opal's runtime resets them) and from the conditional modes; and on the line from the default start to theta*.
# Part A: nlminb from the default start (bounds as opal_fit, default control), traced, capped at 60 minutes.
source("/home/user/opal-sandbox/orchestration/opal-milestone-1/prototypes/engine-validation/scripts/00-common.R")
source("/home/user/work/ref/io-yft-re-mcmc/scripts/00-setup.R"); OUT <- file.path(EVD, "output")  # 00-setup.R sets OUT to the run directory   # cfg1, make_cfg_re (reads nothing else)
w <- readRDS(file.path(REF, "02b-re-warm.rds")); sdr <- readRDS(file.path(REF, "02b-re-warm-sd.rds")); thstar <- w$opt$par; sefix <- sqrt(diag(sdr$sd$cov.fixed))
x <- suppressMessages(opal_obj(suppressWarnings(opal_setup(make_cfg_re()))))
obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = x$random, silent = TRUE)
env <- obj$env; r <- env$random; th_def <- obj$par; stopifnot(identical(names(th_def), w$par_names))
lo <- x$bounds$lower; up <- x$bounds$upper; names(lo) <- names(up) <- NULL
start_full <- env$last.par.best; cat("random start range:", range(start_full[r]), " n random", length(r), "\n")
reset <- function() { env$last.par.best[] <- start_full; env$last.par[] <- start_full; env$value.best <- Inf }
zsc <- function(th) (th - thstar) / sefix
diag1 <- function(th, label) {
  t <- system.time(v <- tryCatch(as.numeric(obj$fn(th)), error = function(e) NaN))[[3]]
  pb <- env$last.par.best; g <- tryCatch(max(abs(env$f(env$last.par, order = 1)[r])), error = function(e) NA)
  z <- zsc(th); cat(sprintf("%s: obj %s  %.1f s  inner max|grad| %.3g  rdev modes range [%.2f, %.2f]  max|z| %.1f (%s)  sigma_R %.3f  atbound %d\n", label, format(v, digits = 10), t, g,
     min(env$last.par[r]), max(env$last.par[r]), max(abs(z)), names(th)[which.max(abs(z))], exp(th[names(th) == "log_sigma_r"]), sum(th <= lo + 1e-8 | th >= up - 1e-8))); flush.console()
  list(label = label, value = v, sec = t, inner_grad = g, rdev_min = min(env$last.par[r]), rdev_max = max(env$last.par[r]), maxz = max(abs(z)), nonfinite = !is.finite(v)) }
B <- list()
cat("== Part B: fresh vs warm inner start\n")
reset(); B$def <- diag1(th_def, "default start, fresh")
reset(); B$star_fresh <- diag1(thstar, "theta*, fresh inner start (random effects at 0)")
B$star_warm <- diag1(thstar, "theta*, same call again (warm: modes from the call before)")
env$last.par.best[] <- sdr$par; env$last.par[] <- sdr$par; env$value.best <- Inf; B$star_modes <- diag1(thstar, "theta*, inner start at the stored conditional modes")
for (tt in c(0.5)) { reset(); B[[paste0("line", tt)]] <- diag1(th_def + tt * (thstar - th_def), sprintf("on the line to theta* (t=%.2f), fresh", tt)) }
saveRDS(B, file.path(OUT, "t2-partB.rds"))
cat("== Part A: traced nlminb from the default start (cap 3600 s)\n")
reset(); t0 <- now(); nf <- 0; ng <- 0; tr <- NULL; capped <- FALSE
rec <- function(kind, th, v, extra = NA) { z <- zsc(th); tr <<- rbind(tr, data.frame(kind = kind, n = if (kind == "fn") nf else ng, sec = now() - t0, value = v, maxz = max(abs(z)), maxz_par = names(th)[which.max(abs(z))], sigma_r = exp(th[names(th) == "log_sigma_r"]),
   logB0 = th[1], n_atbound = sum(th <= lo + 1e-8 | th >= up - 1e-8), rdev_min = min(env$last.par.best[r]), rdev_max = max(env$last.par.best[r]), inner_grad = tryCatch(max(abs(env$f(env$last.par.best, order = 1)[r])), error = function(e) NA), extra = extra))
  cat(sprintf("[%.0fs] %s %d value %s max|z| %.1f (%s) sigma_R %.3f rdev [%.2f, %.2f] inner grad %.2g\n", now() - t0, kind, tr$n[nrow(tr)], format(v, digits = 9), tail(tr$maxz, 1), tail(tr$maxz_par, 1), tail(tr$sigma_r, 1), tail(tr$rdev_min, 1), tail(tr$rdev_max, 1), tail(tr$inner_grad, 1))); flush.console() }
fn <- function(p) { if (now() - t0 > 3600) { capped <<- TRUE; stop("cap") }; nf <<- nf + 1; v <- tryCatch(as.numeric(obj$fn(p)), error = function(e) NaN); rec("fn", p, v); v }
gr <- function(p) { if (now() - t0 > 3600) { capped <<- TRUE; stop("cap") }; ng <<- ng + 1; g <- obj$gr(p); rec("gr", p, obj$env$value.best, extra = max(abs(g))); g }
o <- tryCatch(nlminb(th_def, fn, gr, lower = lo, upper = up), error = function(e) conditionMessage(e))
cat("end:", if (is.list(o)) paste(o$convergence, o$message, o$iterations) else o, " capped", capped, " fn calls", nf, " gr calls", ng, " s", now() - t0, "\n")
saveRDS(list(trace = tr, B = B, nlminb = if (is.list(o)) o else NULL, capped = capped, sec = now() - t0, nf = nf, ng = ng), file.path(OUT, "t2-partA.rds"))
