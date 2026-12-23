# Shared set-up for worker W (WCPO bigeye engine levers). Source with R --no-init-file.
# Engine: opal upstream dev b69f483b + dm-zero-cell.patch, installed in /home/user/p3-lib.
.libPaths(c(Sys.getenv("P3_LIB", "/home/user/p3-lib"), .libPaths()))

suppressPackageStartupMessages({library(opal); library(RTMB); library(Matrix)})
TMB::config(tmbad.sparse_hessian_compress = as.integer(Sys.getenv("W_COMPRESS", "1")), DLL = "RTMB")
options(opal.skip_zero_cells = !identical(Sys.getenv("W_ZERO", "1"), "0"))
W   <- "/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo"; WIN <- "/home/user/opal-sandbox/orchestration/opal-engine-study/w-wcpo-levers/output"
OUT <- file.path(W, "output"); LOGD <- file.path(W, "logs")
`%||%` <- function(a, b) if (is.null(a)) b else a
now <- function() proc.time()[[3]]
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
rss_mb <- function() { l <- readLines("/proc/self/status"); as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", l[grepl("^VmRSS", l)])) / 1024 }
hwm_mb <- function() { l <- readLines("/proc/self/status"); as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", l[grepl("^VmHWM", l)])) / 1024 }
tape_lines <- function(obj) { tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); n <- length(readLines(tf)) - 1; unlink(tf); n }
D0 <- opal_baseline_data; P0 <- opal_baseline_parameters; M0 <- opal_baseline_map
pen_obj <- function(P = P0, M = M0) RTMB::MakeADFun(func = cmb(opal_model, D0), parameters = P, map = M, silent = TRUE)
re_map <- function(M = M0) { M$log_sigma_r <- NULL; M }   # every sigma_R element free
re_obj <- function(P, M = re_map()) RTMB::MakeADFun(func = cmb(opal_model, D0), parameters = P, map = M, random = "rdev_y", silent = TRUE)

# ---- Laplace-fit pieces shared by the driver scripts ----
# bounds for the RE objective's active parameters: opal_baseline_bounds in order for the non-rdev entries, sigma_R as opal's set_bounds (log 0.1 .. log 2)
re_bounds <- function(obj) {
  nm <- names(obj$par); b <- opal_baseline_bounds; keep <- names(b$lower) != "rdev_y"; lo <- b$lower[keep]; up <- b$upper[keep]
  s <- nm == "log_sigma_r"; stopifnot(identical(nm[!s], names(lo)))
  L <- numeric(length(nm)); U <- numeric(length(nm)); L[!s] <- lo; U[!s] <- up; L[s] <- log(0.1); U[s] <- log(2)
  list(lower = L, upper = U)
}
# SE scale from the diagonal of the inverse joint Hessian of the penalised fit (eigenvalue floor 1e-8 * max), sigma_R 0.1
scale_se <- function(P, obj) {
  po <- pen_obj(P, M0); H <- po$he(po$par); H <- (H + t(H)) / 2; ev <- eigen(H, symmetric = TRUE)
  ev$values <- pmax(ev$values, 1e-8 * max(ev$values)); V <- ev$vectors %*% (t(ev$vectors) / ev$values)
  fixj <- which(names(po$par) != "rdev_y"); th <- names(obj$par); ix <- which(th != "log_sigma_r")
  stopifnot(identical(th[ix], names(po$par)[fixj])); se <- rep(0.1, length(th)); se[ix] <- sqrt(diag(V)[fixj]); se
}
proj_grad <- function(g, th, b, tol = 1e-8) { g[(th <= b$lower + tol & g > 0) | (th >= b$upper - tol & g < 0)] <- 0; g }
# ---- P3 additions ----
qlab <- function(t) sprintf("%d Q%d", 1951L + (t - 1L) %/% 4L + 1L, (t - 1L) %% 4L + 1L)   # step t = 1 is 1952 Q1 (cpue year 1952)
blocks <- function(v, thr = 0.1) { # contiguous runs of steps with |loading| > thr (v unit-norm)
  ix <- which(abs(v) > thr); if (!length(ix)) return("none"); br <- c(0, which(diff(ix) > 1), length(ix))
  paste(vapply(seq_len(length(br) - 1), function(i) { s <- ix[(br[i] + 1):br[i + 1]]; if (length(s) == 1) qlab(s) else paste0(qlab(min(s)), "-", qlab(max(s))) }, ""), collapse = "; ") }

# ---- P3a stage set-up ----
# stage 1: rdev_y of the last N_TERM steps mapped to 0; stage 2: + par_sel active elements 16 and 19 fixed at the penalised values; stage 3: + log_sigma_r fixed at log(0.6)
stage_setup <- function(stage, n_term = as.integer(Sys.getenv("S3_NTERM", "8")), drop_sel = c(16L, 19L)) {
  pen <- readRDS(file.path(WIN, "11-pen-summary.rds")); P <- pen$parameters; M <- M0; nt <- D0$n_year
  if (stage >= 4) { n_term <- 0L; if (stage == 5) drop_sel <- integer(0) }   # 4: sigma_R and par_sel[16],[19] fixed, all deviations free; 5: sigma_R fixed alone
  term <- if (n_term > 0) seq.int(nt - n_term + 1L, nt) else integer(0); P$rdev_y[term] <- 0
  M$rdev_y <- factor(ifelse(seq_len(nt) %in% term, NA, seq_len(nt)), levels = setdiff(seq_len(nt), term))
  dsel <- integer(0)
  if (stage >= 2 && length(drop_sel)) { lv <- levels(M0$par_sel); M$par_sel <- factor(as.character(M0$par_sel), levels = setdiff(lv, as.character(drop_sel))); dsel <- drop_sel }
  sig_free <- stage < 3
  list(P = P, M = M, term = term, dsel = dsel, sig_free = sig_free, penM = M)
}
st_obj <- function(st, P = st$P) { M <- st$M; if (st$sig_free) M$log_sigma_r <- NULL; RTMB::MakeADFun(func = cmb(opal_model, D0), parameters = P, map = M, random = "rdev_y", silent = TRUE) }
st_pen_obj <- function(st, P = st$P) RTMB::MakeADFun(func = cmb(opal_model, D0), parameters = P, map = { M <- st$M; M$log_sigma_r <- factor(NA); M }, silent = TRUE)
st_bounds <- function(st, obj) {
  nm <- names(obj$par); b <- opal_baseline_bounds; keep <- names(b$lower) != "rdev_y"; lo <- b$lower[keep]; up <- b$upper[keep]
  if (length(st$dsel)) { pos <- which(names(lo) == "par_sel")[st$dsel]; lo <- lo[-pos]; up <- up[-pos] }
  s <- nm == "log_sigma_r"; L <- numeric(length(nm)); U <- numeric(length(nm))
  stopifnot(identical(nm[!s], names(lo))); L[!s] <- lo; U[!s] <- up; L[s] <- log(0.1); U[s] <- log(2); list(lower = L, upper = U)
}
st_scale_se <- function(st, obj) {
  po <- st_pen_obj(st); H <- po$he(po$par); H <- (H + t(H)) / 2; ev <- eigen(H, symmetric = TRUE)
  ev$values <- pmax(ev$values, 1e-8 * max(ev$values)); V <- ev$vectors %*% (t(ev$vectors) / ev$values)
  fixj <- which(names(po$par) != "rdev_y"); th <- names(obj$par); ix <- which(th != "log_sigma_r")
  stopifnot(identical(th[ix], names(po$par)[fixj])); se <- rep(0.1, length(th)); se[ix] <- sqrt(diag(V)[fixj]); se
}
# P3b patch switches (only effective in an engine build that contains the matching patch)
options(opal.p3_batch_comp = identical(Sys.getenv("P3_COMP", "0"), "1"))
options(opal.p3_fast_lik = identical(Sys.getenv("P3_LIK", "0"), "1"))
# fully mapped parameters as numeric constants (engine patch p3-pre): names with every element NA in the map
p3_fixed_opt <- function(P, M) { nm <- names(M)[vapply(M, function(m) all(is.na(m)), TRUE)]; setNames(P[nm], nm) }
p3_set_fixed <- function(P, M) options(opal.p3_fixed = if (identical(Sys.getenv("P3_FIXED", "0"), "1")) p3_fixed_opt(P, M) else NULL)
p3_set_fixed(P0, M0)
options(opal.p3_sel = identical(Sys.getenv("P3_SEL", "0"), "1"), opal.p3_dyn = identical(Sys.getenv("P3_DYN", "0"), "1"), opal.p3_skip0 = identical(Sys.getenv("P3_SKIP0", "0"), "1"))
