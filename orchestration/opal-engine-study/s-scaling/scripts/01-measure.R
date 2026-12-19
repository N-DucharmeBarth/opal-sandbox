# Usage: Rscript --no-init-file 01-measure.R <m> <base|zero> <sim|real>   (m = number of 256-step blocks; k = 256 m random effects)
a <- commandArgs(TRUE); m <- as.integer(a[1]); variant <- a[2]; src <- a[3]
here <- Sys.getenv("S_DIR", "/home/user/opal-sandbox/orchestration/opal-engine-study/s-scaling")
Sys.setenv(OPAL_LIB = if (variant == "zero") "/home/user/work/libz" else "/home/user/work/lib")
source(file.path(here, "scripts/00-build.R"))
TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")
if (variant == "zero") { stopifnot(is.function(opal:::.opal_skip_zero_cells)); options(opal.skip_zero_cells = TRUE) }
hwm <- function() as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", grep("VmHWM", readLines("/proc/self/status"), value = TRUE))) / 1024 / 1024  # GB
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
tm <- function(e) system.time(e)[[3]]
sv <- function() saveRDS(R, file.path(here, "output", paste0("res-", lab, ".rds")))
lab <- sprintf("%s-%04d-%s", src, 256L * m, variant); log <- function(...) { cat(sprintf("[%s %.0fs hwm %.2fGB load %.1f] ", lab, proc.time()[[3]], hwm(), load1()), sprintf(...), "\n", sep = ""); flush.console() }
x <- if (src == "real") build_tiled(1) else simulate_obs(build_tiled(m))
R <- list(label = lab, m = m, k = 256L * m, variant = variant, src = src, load_start = load1())
R$build <- tm(obj <- MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = "rdev_y", silent = TRUE))
R$hwm_build <- hwm(); r <- obj$env$random; k <- length(r); R$n_fixed <- length(obj$par); log("built in %.1fs; k=%d fixed=%d", R$build, k, R$n_fixed)
tp <- tempfile(); sink(tp); RTMB::GetTape(obj)$print(); sink(); R$tape_lines <- length(readLines(tp)) - 1L; unlink(tp); log("tape lines %d", R$tape_lines)
true <- obj$env$last.par[r]; theta <- obj$par
# random-effect Hessian at the true deviations: first call (builds the sparse-Hessian tape) and later calls
p0 <- obj$env$last.par
R$hess_first <- tm(H <- obj$env$spHess(p0, random = TRUE)); R$hwm_hess <- hwm(); R$nnz_lower <- length(H@x)
Hs <- Matrix::forceSymmetric(H, "L"); R$re_hess_density <- Matrix::nnzero(Hs) / k^2
log("first Hessian %.1fs, density %.4f", R$hess_first, R$re_hess_density); sv()
nrep <- function(t1) if (t1 < 60) 3L else if (t1 < 400) 2L else 1L
nh <- nrep(R$hess_first); R$hess_steady <- median(sapply(seq_len(nh), function(i) { p <- p0; p[r] <- p[r] + rnorm(k, 0, 1e-4); tm(obj$env$spHess(p, random = TRUE)) })); R$n_hess_rep <- nh
log("steady Hessian %.2fs (n=%d)", R$hess_steady, nh); sv()
# inner Newton iterations (TMB's inner solver, trace captured), from the true deviations and from 0
fr <- environment(obj$fn); fr$inner.control$trace <- 1
inner <- function(start) { obj$env$last.par[r] <- start; obj$env$last.par.best[r] <- start; out <- character()
  t <- tm(out <- capture.output(v <- try(obj$fn(theta), silent = TRUE)))
  list(its = sum(grepl("^iter:", out)), sec = t, value = if (inherits(v, "try-error")) NA_real_ else v, mgc = {l <- grep("^iter:", out, value = TRUE); if (length(l)) sub(".*mgc: *([^ ]+).*", "\\1", tail(l, 1)) else NA}, err = inherits(v, "try-error")) }
R$inner_true <- inner(true); log("inner from true: %d its %.1fs value %.3f mgc %s err %s", R$inner_true$its, R$inner_true$sec, R$inner_true$value, R$inner_true$mgc, R$inner_true$err)
mode <- obj$env$last.par[r]; sv()
if (Sys.getenv("SKIP0") == "1") { R$inner_zero <- list(its = NA, sec = NA, value = NA, mgc = NA, err = NA, skipped = TRUE); log("inner from 0 skipped (time budget)") } else {
R$inner_zero <- inner(rep(0, k)); log("inner from 0: %d its %.1fs value %.3f mgc %s err %s", R$inner_zero$its, R$inner_zero$sec, R$inner_zero$value, R$inner_zero$mgc, R$inner_zero$err) }
fr$inner.control$trace <- 0; sv()
# restore the mode if the zero start failed
if (isTRUE(R$inner_zero$err)) { obj$env$last.par[r] <- mode; obj$env$last.par.best[r] <- mode; invisible(obj$fn(theta)) }
R$mode_diff_zero_vs_true <- if (isFALSE(R$inner_zero$err)) abs(R$inner_zero$value - R$inner_true$value) else NA
# outer Laplace gradient at jittered fixed effects: fn (inner solve from the previous mode + logdet), then gr
t1 <- NULL; ng <- 1L; g_t <- c(); f_t <- c()
for (i in 1:3) { th <- theta + rnorm(length(theta), 0, 1e-3)
  ft <- tm(v <- obj$fn(th)); gt <- tm(g <- obj$gr(th)); f_t <- c(f_t, ft); g_t <- c(g_t, gt); log("outer %d: fn %.1fs gr %.1fs maxgr %.3g", i, ft, gt, max(abs(g)))
  if (i == 1 && ft + gt > 600) { log("stopping reps (slow)"); break }
  if (i == 2 && ft + gt > 300) { log("stopping reps (slow)"); break } }
R$fn_times <- f_t; R$gr_times <- g_t; R$gr_median <- median(g_t); R$fn_median <- median(f_t); R$outer_median <- median(f_t + g_t); R$n_outer_rep <- length(g_t)
R$hwm_end <- hwm(); R$load_end <- load1(); R$sessioninfo <- paste(R.version.string, "RTMB", packageVersion("RTMB"), "TMB", packageVersion("TMB"))
saveRDS(R, file.path(here, "output", paste0("res-", lab, ".rds"))); log("done")
