# Worker D: cost per outer iteration (Laplace fn + gr) against the series length, recommended combination.
#   Rscript --no-init-file scaling.R <lib> <model> <state> [opt=val ...]
# model: synth<k> (S's mirror-tiled io-yft, k = 256 m steps) or trunc<n> (io-yft prefix, for state = random,
# whose sparse-Hessian build needs about 16 MB per composition, A). Random effects: rdev_y (deterministic) or
# logN_ta (random). One row appended per call to output/scaling.csv; load with every timing.
args <- commandArgs(TRUE)
lib <- args[1]; model <- args[2]; state <- args[3]; opts <- args[-(1:3)]
.libPaths(c(lib, .libPaths()))
D_DIR <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d"
suppressMessages({library(opal); library(RTMB); library(Matrix)})
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a/common.R")
for (a in c("fixed=TRUE", "sel=batched", "zero_cells=TRUE", opts)) {
  kv <- strsplit(a, "=", fixed = TRUE)[[1]]
  v <- if (kv[2] %in% c("TRUE", "FALSE")) as.logical(kv[2]) else kv[2]
  do.call(options, stats::setNames(list(v), paste0("opal.proto.", kv[1])))
}
options(opal.proto.state = state)
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
hwm_mb <- function() { l <- readLines("/proc/self/status"); as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", l[grepl("^VmHWM", l)])) / 1024 }
now <- function() proc.time()[[3]]
set_compress(state == "deterministic")
inp <- base_inputs(model)
if (state == "random") inp <- opal:::opal_proto_state_setup(inp, log_sigma_N = log(0.1))
inp$data <- opal:::opal_proto_stamp_data(inp$data, inp$map, inp$parameters)
re <- if (state == "random") "logN_ta" else "rdev_y"
r <- list(model = model, state = state, options = paste(opts, collapse = ";"), T = inp$data$n_year * inp$data$n_season,
          lib_sha = system2("git", c("-C", "/home/user/opal", "rev-parse", "--short", "HEAD"), stdout = TRUE), load_start = load1())
t0 <- now(); ob <- RTMB::MakeADFun(func = cmb(opal_model, inp$data), parameters = inp$parameters, map = inp$map,
                                   random = re, silent = TRUE); r$build_s <- now() - t0
r$n_random <- length(ob$env$random)
t0 <- now(); f1 <- ob$fn(ob$par); r$first_fn_s <- now() - t0
it <- numeric(2)
for (i in 1:2) { p <- ob$par * (1 + 1e-4 * i); t0 <- now(); ob$fn(p); ob$gr(p); it[i] <- now() - t0 }
r$outer_iter_s <- median(it); r$objective <- f1
H <- ob$env$spHess(ob$env$last.par.best, random = TRUE); Ht <- as(H, "TsparseMatrix"); r$inner_nnz <- length(Ht@x)
r$peak_mb <- hwm_mb(); r$load_end <- load1()
row <- as.data.frame(r); print(t(row))
f <- file.path(D_DIR, "output", "scaling.csv")
old <- if (file.exists(f)) utils::read.csv(f) else NULL
utils::write.csv(if (is.null(old)) row else merge(old, row, all = TRUE, sort = FALSE), f, row.names = FALSE)
