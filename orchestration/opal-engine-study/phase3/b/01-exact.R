# Exactness of a cap form against the same options with catch = "pope" (slack fits).
# Usage: Rscript --no-init-file 01-exact.R <proto-lib> <label> <opt=val ...>   (catch=... is added/compared here)
args <- commandArgs(TRUE); lib <- args[1]; label <- args[2]; opts <- args[-(1:2)]
K <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k"
run <- function(o) { f <- tempfile(fileext = ".rds")
  st <- system2(file.path(R.home("bin"), "Rscript"), c("--no-init-file", file.path(K, "eval-models.R"), lib, f, o)); stopifnot(st == 0); readRDS(f) }
base <- run(c(opts, "catch=pope")); cap <- run(opts)
tab <- do.call(rbind, lapply(names(base), function(m) { x <- base[[m]]; y <- cap[[m]]
  data.frame(model = m, label = label, options = paste(opts, collapse = ";"), fn_identical = identical(x$fn, y$fn),
    gr_identical = identical(x$gr, y$gr), fn_rel = abs(y$fn - x$fn) / abs(x$fn),
    gr_rel_max = max(abs(y$gr - x$gr)) / max(1, max(abs(x$gr))), load = as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])) }))
print(tab, row.names = FALSE); write.csv(tab, file.path("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/b/output", sprintf("exact-%s.csv", label)), row.names = FALSE)
