# Step 4: one cost row. Rscript --no-init-file 04-cost.R <lib> <model> <state> [label]
args <- commandArgs(TRUE); lib <- args[1]; model <- args[2]; state <- args[3]; label <- if (length(args) >= 4) args[4] else ""
.libPaths(c(lib, .libPaths()))
A <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a"
source(file.path(A, "common.R"))
now <- function() proc.time()[[3]]
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
hwm_mb <- function() { l <- readLines("/proc/self/status"); as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", l[grepl("^VmHWM", l)])) / 1024 }
tape_lines <- function(obj) { tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); n <- length(readLines(tf)) - 1; unlink(tf); n }
# prototype options of the tape diet (both states the same): fixed, sel batched, zero cells, lean walk, lean lik
options(opal.proto.fixed = TRUE, opal.proto.sel = "batched", opal.proto.zero_cells = TRUE, opal.proto.dyn = "lean",
        opal.proto.dyn_skip0 = TRUE, opal.proto.lik = "lean")
comp <- if (state == "random") 0L else 1L
set_compress(comp == 1L)
r <- list(model = model, state = state, label = label, compress = comp, load_start = load1())
inp <- state_inputs(model, state); r$n_year <- inp$data$n_year; r$lib_sha <- tryCatch(system2("git", c("-C", "/home/user/opal", "rev-parse", "--short", "HEAD"), stdout = TRUE), error = function(e) NA)
if (state == "deterministic") inp$random <- "rdev_y"
t0 <- now(); oj <- state_obj(inp, FALSE); r$build_joint_s <- now() - t0
th <- oj$par; r$objective_joint <- oj$fn(th); invisible(oj$gr(th))
tg <- sapply(1:5, function(i) system.time(oj$gr(th + rnorm(length(th), 0, 1e-9)))[[3]])
r$grad_joint_median_s <- median(tg); r$tape_joint <- tape_lines(oj); rm(oj); invisible(gc())
t0 <- now(); orr <- state_obj(inp, TRUE); r$build_laplace_s <- now() - t0
r$n_random <- length(orr$env$random); r$n_fixed <- length(orr$par)
t0 <- now(); r$objective_laplace <- orr$fn(orr$par); r$laplace_fn_first_s <- now() - t0
t0 <- now(); invisible(orr$gr(orr$par)); r$laplace_gr_first_s <- now() - t0
fn <- gr <- numeric(5)
for (i in 1:5) { th2 <- orr$par * (1 + 1e-4 * i); t1 <- now(); orr$fn(th2); fn[i] <- now() - t1; t1 <- now(); orr$gr(th2); gr[i] <- now() - t1 }
r$laplace_fn_s <- median(fn); r$laplace_gr_s <- median(gr); r$outer_iter_s <- r$laplace_fn_s + r$laplace_gr_s
full <- orr$env$last.par.best; rr <- orr$env$random; hh <- numeric(4)
for (i in 1:4) { fl <- full; fl[rr] <- fl[rr] + 1e-6 * i; t1 <- now(); H <- orr$env$spHess(fl, random = TRUE); hh[i] <- now() - t1 }
r$inner_hess_first_s <- hh[1]; r$inner_hess_steady_s <- median(hh[2:4])
Ht <- as(H, "TsparseMatrix"); r$inner_hess_nnz <- length(Ht@x); r$inner_hess_bandwidth_raw <- max(abs(Ht@i - Ht@j))
Hs <- Matrix::forceSymmetric(H, uplo = if (all(Ht@i <= Ht@j)) "U" else "L")
L <- tryCatch(Matrix::Cholesky(Hs, perm = TRUE, LDL = FALSE, super = FALSE), error = function(e) NULL)
r$nnz_L <- if (is.null(L)) NA else length(L@x)
# bandwidth in time order: row k of logN_ta couples to rows k +- 1 (state) or rdev_y step index
r$tape_laplace <- tape_lines(orr)
r$peak_mb <- hwm_mb(); r$load_end <- load1()
row <- as.data.frame(lapply(r, function(v) if (length(v) == 1) v else paste(v, collapse = ",")))
print(t(row))
f <- file.path(A, "output", "cost.csv"); dir.create(dirname(f), showWarnings = FALSE)
old <- if (file.exists(f)) utils::read.csv(f) else NULL
utils::write.csv(if (is.null(old)) row else merge(old, row, all = TRUE, sort = FALSE), f, row.names = FALSE)
