# Anatomy of one Laplace evaluation at the warm-start optimum (no fit). compress = 1.
source("/home/user/work/s/00-setup.R")
suppressPackageStartupMessages(library(Matrix))
hwm <- function() as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", grep("VmHWM", readLines("/proc/self/status"), value = TRUE))) / 1024
O <- "/home/user/work/s/out"; w <- readRDS(file.path(O, "02b-re-warm.rds")); sdr <- readRDS(file.path(O, "02b-re-warm-sd.rds"))
x <- opal_obj(suppressWarnings(opal_setup(make_cfg_re())))
tb <- system.time(obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = x$random, silent = TRUE))[[3]]
env <- obj$env; cat("build s", tb, " hwm", hwm(), " openmp:", tryCatch(TMB::openmp(DLL = "RTMB"), error = function(e) conditionMessage(e)), "\n")
stopifnot(identical(names(env$last.par.best), names(sdr$par)))
full <- sdr$par; r <- env$random; th <- w$opt$par
reset <- function(p = full) { env$last.par.best[] <- p; env$last.par[] <- p; env$value.best <- Inf }
# instrument the random-effect Hessian
nH <- 0; tH <- 0; sp0 <- env$spHess
env$spHess <- function(...) { t <- system.time(v <- sp0(...))[[3]]; if (isTRUE(list(...)$random)) { nH <<- nH + 1; tH <<- tH + t }; v }
ev <- function(what, p) { nH <<- 0; tH <<- 0; t <- system.time(v <- if (what == "fn") obj$fn(p) else obj$gr(p))[[3]]; c(s = t, nH = nH, sH = tH, val = if (what == "fn") as.numeric(v) else max(abs(v))) }
res <- list()
reset(); res$fn_first <- ev("fn", th); cat("first fn at optimum (tapes the Hessian):", res$fn_first, " hwm", hwm(), "\n")
reset(); res$fn_opt <- ev("fn", th); cat("fn at optimum, inner start at its solution:", res$fn_opt, "\n")
res$gr_opt <- ev("gr", th); cat("gr at optimum right after fn:", res$gr_opt, "\n")
# single Hessian evaluations at fresh points
tt <- sapply(1:3, function(i) { p <- full; p[r] <- p[r] + rnorm(length(r), 0, 1e-4); system.time(sp0(p, random = TRUE))[[3]] }); cat("spHess eval s:", tt, "\n"); res$spHess_s <- tt
tj <- median(replicate(10, system.time(env$f(full + rnorm(length(full), 0, 1e-6), order = 1))[[3]])); cat("joint gradient via env$f s:", tj, "\n"); res$joint_gr_s <- tj
# realistic outer steps: theta moved by a fraction of its SE in a random direction
se <- sqrt(diag(sdr$sd$cov.fixed)); set.seed(3); z <- rnorm(length(th))
for (k in c(0.1, 1)) { p2 <- th + k * se * z / sqrt(length(th)) * sqrt(length(th)) * 0.3   # 0.3*k SE per coordinate
  reset(); a <- ev("fn", p2); b <- ev("gr", p2); cat(sprintf("step %.2f SE/coord: fn %s | gr after fn %s\n", 0.3 * k, paste(signif(a, 6), collapse = " "), paste(signif(b, 6), collapse = " ")))
  res[[paste0("tmb_", k)]] <- list(fn = a, gr = b)
  reset(); b2 <- ev("gr", p2); cat("   gr alone from the old inner start:", signif(b2, 6), "\n"); res[[paste0("tmb_gr_", k)]] <- b2
  # hand-rolled: chord Newton with the Hessian of the previous point, then one Hessian for the log-determinant
  reset(); t0 <- proc.time()[[3]]; Hs <- as.matrix(forceSymmetric(sp0(full, random = TRUE), "L")); tH0 <- proc.time()[[3]] - t0   # previous point's Hessian (would be cached in a fit)
  R <- chol(Hs); p <- full; p[-r] <- p2; it <- 0; t1 <- proc.time()[[3]]
  repeat { g <- env$f(p, order = 1)[r]; if (max(abs(g)) < 1e-8 || it >= 200) break; p[r] <- p[r] - backsolve(R, forwardsolve(t(R), g)); it <- it + 1 }
  t2 <- proc.time()[[3]]; Hn <- as.matrix(forceSymmetric(sp0(p, random = TRUE), "L")); Rn <- chol(Hn)
  g <- env$f(p, order = 1)[r]; p[r] <- p[r] - backsolve(Rn, forwardsolve(t(Rn), g))   # one true Newton polish (free)
  val <- as.numeric(env$f(p, order = 0)) + sum(log(diag(Rn))) - 0.5 * length(r) * log(2 * pi); t3 <- proc.time()[[3]]
  cat(sprintf("   chord: %d inner gradient steps in %.2f s, + 1 Hessian: total %.2f s; value %.8f vs TMB %.8f (diff %.2e); final inner maxgr %.1e\n", it, t2 - t1, t3 - t1, val, a[["val"]], val - a[["val"]], max(abs(env$f(p, order = 1)[r]))))
  res[[paste0("chord_", k)]] <- c(it = it, s_inner = t2 - t1, s_total = t3 - t1, val = val) }
# inner tolerance / options
for (ic in list(list(tol10 = 1e-3), list(grad.tol = 1e-5), list(smartsearch = FALSE))) { p2 <- th + 0.3 * se * z; old <- env$inner.control; env$inner.control <- modifyList(old, ic)
  reset(); a <- tryCatch(ev("fn", p2), error = function(e) c(NA, NA, NA, NA)); cat("inner.control", names(ic), unlist(ic), ": fn", signif(a, 9), "\n"); res[[paste0("ic_", names(ic))]] <- a; env$inner.control <- old }
print(env$inner.control)
saveRDS(res, "/home/user/work/out/t2-laplace.rds"); cat("hwm", hwm(), "\n")
