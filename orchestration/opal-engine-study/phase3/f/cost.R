# Cost harness (contract §4): one CSV row per call, appended to output/cost.csv.
#   Rscript --no-init-file cost.R <lib> <model> <label> [option=value ...]
# Joint objective: map as the model's; Laplace: rdev_y (or rdev_z) random, sigma_R free (K_SIGMA=map keeps the model's map).
# Compression set from the state mode (proto_compress()). Run one process per row, alone on the machine.
args <- commandArgs(TRUE)
lib <- args[1]; model <- args[2]; label <- args[3]
.libPaths(c(lib, .libPaths()))
for (a in args[-(1:3)]) {
  kv <- strsplit(a, "=", fixed = TRUE)[[1]]
  v <- if (kv[2] %in% c("TRUE", "FALSE")) as.logical(kv[2]) else kv[2]
  do.call(options, stats::setNames(list(v), paste0("opal.proto.", kv[1])))
}
if (Sys.getenv("F_ATOMIC", "1") == "0") options(opal.atomic_matmul = FALSE)   # F: plain matmul on the tape instead of the atomic one
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
# F: per-step selectivity (C's data$sel_mult_fya) with F_SELSTEP=1; added after stamping (not part of the record)
.pi <- proto_inputs
proto_inputs <- function(name) { o <- .pi(name)
  if (Sys.getenv("F_SELSTEP", "0") == "1") { d <- o$data; fy <- seq_len(d$n_year); mult <- array(1, c(d$n_fishery, d$n_year, d$n_age))
    for (f in seq_len(d$n_fishery)) for (a in seq_len(d$n_age)) mult[f, , a] <- 1 + 0.2 * sin(2 * pi * fy / 40 + f) * (a / d$n_age)
    o$data$sel_mult_fya <- mult }
  o }
now <- function() proc.time()[[3]]
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
hwm_mb <- function() { l <- readLines("/proc/self/status"); as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", l[grepl("^VmHWM", l)])) / 1024 }
tape_lines <- function(obj) { tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); n <- length(readLines(tf)) - 1; unlink(tf); n }
compress <- proto_compress()
r <- list(model = model, label = label, options = proto_options_string(), compress = compress,
          selstep = Sys.getenv("F_SELSTEP", "0"), atomic = Sys.getenv("F_ATOMIC", "1"), lib_sha = tryCatch(system2("git", c("-C", "/home/user/opal", "rev-parse", "--short", "HEAD"), stdout = TRUE), error = function(e) NA),
          load_start = load1())
t0 <- now(); inp <- proto_inputs(model); oj <- proto_obj(inp); r$build_joint_s <- now() - t0
r$proto <- if (is.null(inp$data$opal_proto)) "none" else paste(names(inp$data$opal_proto)[names(inp$data$opal_proto) != "fixed_values"],
  vapply(inp$data$opal_proto[names(inp$data$opal_proto) != "fixed_values"], function(v) paste(format(v), collapse = ","), ""), sep = "=", collapse = ";")
th <- oj$par; r$objective_joint <- oj$fn(th); invisible(oj$gr(th))
tg <- sapply(1:5, function(i) system.time(oj$gr(th + rnorm(length(th), 0, 1e-9)))[[3]])
r$grad_joint_median_s <- median(tg); r$tape_joint <- tape_lines(oj); rm(oj); invisible(gc())
if (Sys.getenv("K_LAPLACE", "1") == "1") {
  t0 <- now(); orr <- proto_obj(inp, random = TRUE, keep_sigma_map = Sys.getenv("K_SIGMA", "free") == "map"); r$build_laplace_s <- now() - t0
  r$n_random <- length(orr$env$random); r$n_fixed <- length(orr$par)
  t0 <- now(); r$objective_laplace <- orr$fn(orr$par); r$laplace_fn_first_s <- now() - t0
  fn <- gr <- numeric(2)
  for (i in 1:2) { th2 <- orr$par * (1 + 1e-4 * i); t1 <- now(); orr$fn(th2); fn[i] <- now() - t1; t1 <- now(); orr$gr(th2); gr[i] <- now() - t1 }
  r$laplace_fn_s <- median(fn); r$laplace_gr_s <- median(gr)
  full <- orr$env$last.par.best; rr <- orr$env$random; hh <- numeric(3)
  for (i in 1:3) { fl <- full; fl[rr] <- fl[rr] + 1e-6 * i; t1 <- now(); H <- orr$env$spHess(fl, random = TRUE); hh[i] <- now() - t1 }
  r$inner_hess_first_s <- hh[1]; r$inner_hess_steady_s <- median(hh[2:3])
  Ht <- as(H, "TsparseMatrix"); r$inner_hess_nnz <- length(Ht@x); r$inner_hess_bandwidth <- max(abs(Ht@i - Ht@j))
  Hs <- Matrix::forceSymmetric(H, uplo = if (all(Ht@i <= Ht@j)) "U" else "L")
  L <- tryCatch(Matrix::Cholesky(Hs, perm = TRUE, LDL = FALSE, super = FALSE), error = function(e) NULL)
  r$nnz_L <- if (is.null(L)) NA else length(L@x)
  r$tape_laplace <- tape_lines(orr)
}
r$peak_mb <- hwm_mb(); r$load_end <- load1()
row <- as.data.frame(lapply(r, function(v) if (length(v) == 1) v else paste(v, collapse = ",")))
print(t(row))
f <- file.path(K_DIR, "..", "f", "output", "cost.csv")
old <- if (file.exists(f)) utils::read.csv(f) else NULL
utils::write.csv(if (is.null(old)) row else merge(old, row, all = TRUE, sort = FALSE), f, row.names = FALSE)
