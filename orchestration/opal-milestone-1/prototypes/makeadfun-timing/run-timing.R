# Times benchmark cases with opal's benchmark harness (benchmark_child(), the
# same function CI's memory job runs) for several opal libraries, each case in
# a fresh R process, in interleaved rounds so drift on this machine hits every
# library equally.
# Usage: Rscript --no-init-file run-timing.R <harness_root> <out.rds> <rounds> <cases> <sha>...
args <- commandArgs(TRUE)
root <- normalizePath(args[1]); out <- args[2]; rounds <- as.integer(args[3])
cases <- strsplit(args[4], ",")[[1]]; shas <- args[-(1:4)]
libs <- setNames(file.path("/home/user/libs", shas), shas)
rows <- if (file.exists(out)) readRDS(out) else NULL
set.seed(1)
for (r in seq_len(rounds)) {
  for (sha in sample(shas)) for (case in cases) {
    t0 <- Sys.time()
    res <- callr::r(function(root, case, library) {
      source(file.path(root, "tests/testthat/helper-benchmark.R"), local = globalenv())
      x <- benchmark_child(case, library, 20L, FALSE, FALSE)
      x$value[x$metric == "median_seconds"]
    }, args = list(root, case, libs[[sha]]), libpath = .libPaths(),
    env = c(OPAL_BENCHMARK_ROOT = root, OMP_NUM_THREADS = "1",
            OPENBLAS_NUM_THREADS = "1", MKL_NUM_THREADS = "1"),
    system_profile = FALSE, user_profile = FALSE)
    rows <- rbind(rows, data.frame(round = r, sha = sha, case = case, median_seconds = res,
                                   wall = as.numeric(difftime(Sys.time(), t0, units = "secs"))))
    saveRDS(rows, out)
    message(sprintf("round %d %s %-18s %.3f s", r, sha, case, res))
  }
}
