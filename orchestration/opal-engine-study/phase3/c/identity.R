# Identity and exactness test (contract §4).
#   Rscript --no-init-file identity.R <dev-lib> <proto-lib> [label]            all options off: identical()
#   Rscript --no-init-file identity.R <dev-lib> <proto-lib> label opt=val ...   options on in the proto run:
#                                                                               relative differences (exact: <= 1e-10)
# K_MODELS=opaka,ioyft,wcpo (default). Writes output/identity-<label>.csv.
args <- commandArgs(TRUE)
dev_lib <- args[1]; proto_lib <- args[2]; label <- if (length(args) >= 3) args[3] else "off"; opts <- args[-(1:3)]
K <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/c"
run <- function(lib, out, o = character()) {
  st <- system2(file.path(R.home("bin"), "Rscript"), c("--no-init-file", file.path(K, "eval-models.R"), lib, out, o))
  if (st != 0) stop("child failed: ", lib)
  readRDS(out)
}
a <- run(dev_lib, tempfile(fileext = ".rds"))
b <- run(proto_lib, tempfile(fileext = ".rds"), opts)
rows <- lapply(names(a), function(nm) {
  x <- a[[nm]]; y <- b[[nm]]
  same_names <- identical(x$par_names, y$par_names)
  fn_rel <- abs(y$fn - x$fn) / abs(x$fn)
  gr_rel <- if (length(x$gr) == length(y$gr)) max(abs(y$gr - x$gr)) / max(1, max(abs(x$gr))) else NA
  data.frame(model = nm, label = label, options = if (length(opts)) paste(opts, collapse = ";") else "none",
             fn_dev = sprintf("%.15g", x$fn), fn_proto = sprintf("%.15g", y$fn),
             fn_identical = identical(x$fn, y$fn), gr_identical = identical(x$gr, y$gr),
             fn_rel = fn_rel, gr_rel_max = gr_rel, same_par_names = same_names,
             load = as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1]))
})
tab <- do.call(rbind, rows); print(tab, row.names = FALSE)
dir.create(file.path(K, "output"), showWarnings = FALSE)
utils::write.csv(tab, file.path(K, "output", sprintf("identity-%s.csv", label)), row.names = FALSE)
if (!length(opts)) {
  cat(if (all(tab$fn_identical & tab$gr_identical)) "IDENTITY PASS\n" else "IDENTITY FAIL\n")
} else {
  cat(if (all(tab$fn_rel <= 1e-10 & (is.na(tab$gr_rel_max) | tab$gr_rel_max <= 1e-10))) "EXACT PASS (<= 1e-10)\n" else "EXACT FAIL (> 1e-10)\n")
}
