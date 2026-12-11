# Part U: sdreport cost (tuna, form F, S0, fixed1). One step per process:
#   prep  : data, short fit (nlminb, 100 iterations), Hessian (optimHess) -> rds
#   a|b|c|d : MakeADFun with ADREPORT set a-d, then sdreport() with the stored
#             fit and Hessian (same for all sets); time, values, peak RSS
#   draws : 100 multivariate-normal draws from the same Hessian; history
#           N[step, age, p] rebuilt in plain R for each
# Usage: Rscript --no-init-file timing-sdreport.R out.csv P step [workdir]
args <- commandArgs(TRUE)
source(file.path(dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)[1]))), "common.R"))
out <- args[1]; P <- as.integer(args[2]); step <- args[3]
wd <- if (length(args) >= 4) args[4] else tempdir()
hwm <- function() as.numeric(gsub("[^0-9]", "", grep("^VmHWM", readLines("/proc/self/status"), value = TRUE))) / 1024
cfg <- make_config("tuna", P, "fixed1")
fit_file <- file.path(wd, sprintf("sdreport-fit-P%d.rds", P))
el <- function(expr) { t0 <- proc.time()[["elapsed"]]; force(expr); proc.time()[["elapsed"]] - t0 }
if (step == "prep") {
  dat <- make_data(cfg)
  obj <- make_obj(cfg, dat)
  t_fit <- el(opt <- nlminb(obj$par, obj$fn, obj$gr, control = list(iter.max = 1000, eval.max = 2000)))
  t_h <- el(H <- optimHess(opt$par, obj$fn, obj$gr))
  H <- (H + t(H)) / 2
  e <- eigen(H, symmetric = TRUE); ev <- e$values
  # a non-positive-definite Hessian (fit not converged) is made positive
  # definite by clamping eigenvalues, so SEs are finite; timing is unaffected
  n_clamp <- sum(ev <= 1e-8 * max(ev))
  if (n_clamp) H <- e$vectors %*% diag(pmax(ev, 1e-8 * max(ev))) %*% t(e$vectors)
  saveRDS(list(dat = dat, xhat = opt$par, H = H, obj = opt$objective), fit_file)
  row <- data.frame(part = "U", P = P, step = step, n_par = length(opt$par),
    n_adreport = NA, seconds = t_fit + t_h, build_s = NA, fit_s = t_fit, hessian_s = t_h,
    min_eig = min(ev), max_gr = max(abs(obj$gr(opt$par))), peak_rss_mb = hwm(),
    se_a_reldiff = NA, note = sprintf("nlminb %d iterations: %s; %d eigenvalues clamped",
                                      opt$iterations, opt$message, n_clamp))
} else if (step %in% c("a", "b", "c", "d")) {
  fit <- readRDS(fit_file)
  lev <- match(step, letters[1:4])
  tb <- el(obj <- make_obj(cfg, fit$dat, adrep = lev))
  obj$fn(fit$xhat)
  ts <- el(sd <- sdreport(obj, par.fixed = fit$xhat, hessian.fixed = fit$H))
  v <- sd$value; s <- sd$sd
  # fit and Hessian fixed as stored; set (a) is the first 3 nT + 1 values (ssb, S0, static, dynamic depletion)
  na <- 3 * cfg$nT + 1
  sa <- s[seq_len(na)]
  ref_file <- file.path(wd, sprintf("sdreport-se-a-P%d.rds", P))
  if (step == "a") saveRDS(sa, ref_file)
  ra <- readRDS(ref_file)
  rd <- max(abs(sa - ra) / pmax(abs(ra), 1e-300))
  row <- data.frame(part = "U", P = P, step = step, n_par = length(fit$xhat),
    n_adreport = length(v), seconds = ts, build_s = tb, fit_s = NA, hessian_s = NA,
    min_eig = NA, max_gr = NA, peak_rss_mb = hwm(), se_a_reldiff = rd,
    note = sprintf("finite SEs in (a): %d of %d", sum(is.finite(sa)), na))
} else if (step == "draws") {
  fit <- readRDS(fit_file)
  obj <- make_obj(cfg, fit$dat)
  e <- eigen(fit$H, symmetric = TRUE)
  V <- e$vectors %*% diag(1 / pmax(e$values, 1e-8 * max(e$values))) %*% t(e$vectors)
  set.seed(5)
  X <- fit$xhat + e$vectors %*% (sqrt(1 / pmax(e$values, 1e-8 * max(e$values))) *
    matrix(rnorm(100 * nrow(V)), nrow(V)))
  pl <- lapply(seq_len(100), function(i) obj$env$parList(X[, i]))
  ts <- el(h <- lapply(pl, function(p) run_engine(p, fit$dat, cfg, report = TRUE)$hist))
  row <- data.frame(part = "U", P = P, step = step, n_par = length(fit$xhat),
    n_adreport = length(h[[1]]), seconds = ts, build_s = NA, fit_s = NA, hessian_s = NA,
    min_eig = min(e$values), max_gr = NA, peak_rss_mb = hwm(), se_a_reldiff = NA,
    note = sprintf("100 draws, plain-R history; finite %s", all(vapply(h, function(x) all(is.finite(x)), TRUE))))
}
suppressWarnings(write.table(row, out, sep = ",", row.names = FALSE,
                             col.names = !file.exists(out), append = TRUE))
print(row)
