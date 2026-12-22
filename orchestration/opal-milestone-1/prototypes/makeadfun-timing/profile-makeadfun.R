# Rprof of one io_yft MakeADFun (after a warm-up) with opal at a given library.
# Usage: Rscript --no-init-file profile-makeadfun.R <harness_root> <library>
args <- commandArgs(TRUE)
Sys.setenv(OPAL_BENCHMARK_ROOT = args[1])
source(file.path(args[1], "tests/testthat/helper-benchmark.R"))
benchmark_load(args[2])
inputs <- benchmark_inputs("io_yft")
invisible(benchmark_objective(inputs))
gc()
g0 <- gc.time()
f <- tempfile()
Rprof(f, interval = 0.01, gc.profiling = TRUE)
t <- system.time(obj <- benchmark_objective(inputs))
Rprof(NULL)
cat("elapsed", t[["elapsed"]], "user", t[["user.self"]], "sys", t[["sys.self"]],
    "gc", sum(gc.time() - g0)[1], "\n")
p <- summaryRprof(f)
print(head(p$by.self, 15))
print(head(p$by.total[grep("MakeADFun|opal_model|Tape|retape|Rcpp|ADFun", rownames(p$by.total)), ], 15))
