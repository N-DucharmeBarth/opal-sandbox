# Worker D: one cell of the compatibility matrix (phase 3).
#   Rscript --no-init-file cell.R <lib> <model> <label> [opt=val ...]
# Options (opal.proto.* without the prefix) are set on top of the tape diet that
# every cell shares: fixed = TRUE, sel = "batched", zero_cells = TRUE (A's state
# mode needs `fixed`; C's lean forms need `zero_cells`).
# Environment: D_LF = 1 (multinomial) | 3 (Dirichlet-multinomial) length-composition likelihood;
#              D_SELSTEP = 1: per-step selectivity (C's data$sel_mult_fya test input);
#              D_SPARSE = 1: Laplace over the states (state = random) or rdev_y (deterministic): inner Hessian
#              nnz, bandwidth, nnz(L); D_TAPE = 0 skips the tape print (large models).
# Models: ioyft, wcpo, opaka, trunc<n> (io-yft prefix, A's build_trunc), synth<k>.
# Per cell, both build purposes: objective and gradient (saved for the exactness
# comparisons between cells), joint tape lines, joint gradient (median of 3),
# simulate() under "full"; the cap check at an infeasible point (deterministic:
# log_B0 - 1.5; random: every log N - 4, B's test); load average with every timing.
args <- commandArgs(TRUE)
lib <- args[1]; model <- args[2]; label <- args[3]; opts <- args[-(1:3)]
.libPaths(c(lib, .libPaths()))
D_DIR <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d"
LF <- as.integer(Sys.getenv("D_LF", "1"))
suppressMessages({library(opal); library(RTMB); library(Matrix)})
io_yft_data <- opal::io_yft_data; io_yft_data$lf_switch <- LF   # build_trunc()/build_tiled() read this global
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a/common.R")
io_yft_data <- opal::io_yft_data; io_yft_data$lf_switch <- LF
set_opts <- function(o) for (a in o) {
  kv <- strsplit(a, "=", fixed = TRUE)[[1]]
  v <- if (kv[2] %in% c("TRUE", "FALSE")) as.logical(kv[2]) else kv[2]
  do.call(options, stats::setNames(list(v), paste0("opal.proto.", kv[1])))
}
set_opts(c("fixed=TRUE", "sel=batched", "zero_cells=TRUE", opts))
state <- getOption("opal.proto.state", "deterministic")
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
hwm_mb <- function() { l <- readLines("/proc/self/status"); as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", l[grepl("^VmHWM", l)])) / 1024 }
tape_lines <- function(obj) { tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); n <- length(readLines(tf)) - 1; unlink(tf); n }
now <- function() proc.time()[[3]]
set_compress(state == "deterministic")

inputs <- function(purpose) {
  options(opal.proto.purpose = purpose)
  inp <- base_inputs(model)
  if (model %in% c("ioyft")) inp$data$lf_switch <- LF
  if (Sys.getenv("D_SELSTEP", "0") == "1") {
    d <- inp$data; fy <- seq_len(d$n_year); mult <- array(1, c(d$n_fishery, d$n_year, d$n_age))
    for (f in seq_len(d$n_fishery)) for (a in seq_len(d$n_age)) mult[f, , a] <- 1 + 0.2 * sin(2 * pi * fy / 40 + f) * (a / d$n_age)
    inp$data$sel_mult_fya <- mult
  }
  if (identical(getOption("opal.proto.rdev"), "matrix")) {   # deviation map: D_RDEV_MAP = identity | year4 (default)
    ny <- inp$data$n_year
    M <- if (Sys.getenv("D_RDEV_MAP", "year4") == "identity") diag(ny) else opal:::opal_proto_rdev_map_year((seq_len(ny) - 1L) %/% 4L)
    inp <- opal:::opal_proto_rdev_setup(inp, M)
  }
  if (state == "random") inp <- opal:::opal_proto_state_setup(inp, log_sigma_N = log(0.1))
  inp$data <- opal:::opal_proto_stamp_data(inp$data, inp$map, inp$parameters)
  inp
}
mk <- function(inp, random = NULL) RTMB::MakeADFun(func = cmb(opal_model, inp$data), parameters = inp$parameters,
                                                   map = inp$map, random = random, silent = TRUE)
r <- list(model = model, label = label, state = state, lf = LF, selstep = Sys.getenv("D_SELSTEP", "0"),
          options = paste(opts, collapse = ";"),
          lib_sha = system2("git", c("-C", "/home/user/opal", "rev-parse", "--short", "HEAD"), stdout = TRUE))
out <- list(row = NULL)
# ---- estimation build ----
r$load_start <- load1()
t0 <- now(); inp <- inputs("estimation"); oj <- mk(inp); r$build_est_s <- now() - t0
r$proto <- paste(names(inp$data$opal_proto)[!names(inp$data$opal_proto) %in% c("fixed_values", "version")],
  vapply(inp$data$opal_proto[!names(inp$data$opal_proto) %in% c("fixed_values", "version")], function(v) paste(format(v), collapse = ","), ""),
  sep = "=", collapse = ";")
th <- oj$par
out$fn <- oj$fn(th); out$gr <- as.numeric(oj$gr(th)); out$par_names <- names(th)
r$fn_est <- out$fn; r$gr_finite <- all(is.finite(out$gr))
tg <- sapply(1:3, function(i) system.time(oj$gr(th))[[3]]); r$grad_s <- median(tg); r$grad_load <- load1()
r$tape_est <- if (Sys.getenv("D_TAPE", "1") == "1") tape_lines(oj) else NA
# cap check at an infeasible point
th_inf <- th
if (state == "random") { k <- grepl("^logN_ta", names(th)); th_inf[k] <- th[k] - 4 } else { k <- names(th) == "log_B0"; th_inf[k] <- th[k] - 1.5 }
f_inf <- tryCatch(oj$fn(th_inf), error = function(e) NA); g_inf <- tryCatch(as.numeric(oj$gr(th_inf)), error = function(e) NA)
r$inf_fn <- f_inf; r$inf_fn_finite <- is.finite(f_inf); r$inf_gr_nonfinite <- sum(!is.finite(g_inf))
rep_inf <- tryCatch(oj$report(th_inf), error = function(e) NULL)
r$inf_max_h <- if (is.null(rep_inf$hrate_ysa)) NA else max(rep_inf$hrate_ysa)
invisible(oj$fn(th)); rm(oj); invisible(gc())
# ---- sparse (Laplace) ----
if (Sys.getenv("D_SPARSE", "0") == "1") {
  re <- if (state == "random") "logN_ta" else intersect(c("rdev_z", "rdev_y"), names(inp$parameters))[1]
  t0 <- now(); ol <- mk(inp, random = re); r$lap_fn <- ol$fn(ol$par); r$lap_first_s <- now() - t0
  full <- ol$env$last.par.best
  t0 <- now(); H <- ol$env$spHess(full, random = TRUE); r$inner_hess_s <- now() - t0
  Ht <- as(H, "TsparseMatrix"); r$inner_nnz <- length(Ht@x); r$inner_bw <- max(abs(Ht@i - Ht@j)); r$n_random <- length(ol$env$random)
  Hs <- Matrix::forceSymmetric(H, uplo = if (all(Ht@i <= Ht@j)) "U" else "L")
  L <- tryCatch(Matrix::Cholesky(Hs, perm = TRUE, LDL = FALSE, super = FALSE), error = function(e) NULL)
  r$nnz_L <- if (is.null(L)) NA else length(L@x)
  r$lap_load <- load1(); rm(ol); invisible(gc())
}
# ---- full build purpose ----
t0 <- now(); inpf <- inputs("full"); of <- mk(inpf); r$build_full_s <- now() - t0
out$fn_full <- of$fn(of$par); out$gr_full <- as.numeric(of$gr(of$par)); r$fn_full <- out$fn_full
r$gr_full_finite <- all(is.finite(out$gr_full))
r$simulate_ok <- tryCatch({ s <- of$simulate(of$par); length(s) > 0 }, error = function(e) paste("ERROR", conditionMessage(e)))
r$peak_mb <- hwm_mb(); r$load_end <- load1()
row <- as.data.frame(lapply(r, function(v) if (length(v) == 1) v else paste(v, collapse = ",")))
print(t(row))
out$row <- row
dir.create(file.path(D_DIR, "output", "cells"), showWarnings = FALSE, recursive = TRUE)
saveRDS(out, file.path(D_DIR, "output", "cells", sprintf("%s-%s.rds", model, label)))
