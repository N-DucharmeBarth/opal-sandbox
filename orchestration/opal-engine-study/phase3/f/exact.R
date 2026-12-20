# F: exactness table. Rscript --no-init-file exact.R <proto-lib> <label> <model> <ref opts ;> <test opts> ...
#   exact.R <lib> <label> <model> "ref1 ref2 ..." "test1 test2 ..." ["test..." ...]   (each a space-separated opt=val list)
# Runs the reference and each test in a child (eval.R), prints relative differences of objective, gradient, ADREPORT values.
# Env F_SELSTEP, F_SDREP are inherited. Writes output/exact-<label>-<model>.csv.
args <- commandArgs(TRUE); lib <- args[1]; label <- args[2]; model <- args[3]
Fd <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/f"
run <- function(o, l = lib) { f <- tempfile(fileext = ".rds")
  st <- system2(file.path(R.home("bin"), "Rscript"), c("--no-init-file", file.path(Fd, "eval.R"), l, f, model, strsplit(o, " ")[[1]])); stopifnot(st == 0); readRDS(f) }
ref <- run(args[4], Sys.getenv("F_REFLIB", lib))
rows <- lapply(args[-(1:4)], function(o) { x <- run(o)
  # ADREPORT values compared by position within each name (names repeat per element); rows of the test absent in the reference are skipped
  key <- function(o) paste(o$adrep_names, ave(seq_along(o$adrep_names), o$adrep_names, FUN = seq_along))
  ad <- if (!is.null(ref$adrep) && length(ref$adrep)) { i <- match(key(x), key(ref)); ok <- !is.na(i); max(abs(x$adrep[ok] - ref$adrep[i[ok]]) / pmax(abs(ref$adrep[i[ok]]), 1e-8)) } else NA
  nadr <- length(x$adrep); dd <- sum(grepl("dynamic_depletion_y", x$adrep_names))
  data.frame(model = model, label = label, ref = args[4], test = o, fn_ref = sprintf("%.14g", ref$fn), fn_test = sprintf("%.14g", x$fn),
    fn_rel = abs(x$fn - ref$fn) / abs(ref$fn), gr_rel_max = max(abs(x$gr - ref$gr)) / max(1, max(abs(ref$gr))), adrep_rel_max = ad, n_adrep = nadr, n_dyn_depl = dd,
    inf_fn_ref = ref$inf_fn, inf_fn_test = x$inf_fn, inf_gr_nonfinite = sum(!is.finite(x$inf_gr)), simulate = x$sim_ok,
    load = as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])) })
tab <- do.call(rbind, rows); print(tab, row.names = FALSE)
dir.create(file.path(Fd, "output"), showWarnings = FALSE)
utils::write.csv(tab, file.path(Fd, "output", sprintf("exact-%s-%s.csv", label, model)), row.names = FALSE)
cat(if (all(tab$fn_rel <= 1e-10 & tab$gr_rel_max <= 1e-10)) "EXACT PASS (<= 1e-10)\n" else "EXACT FAIL (> 1e-10)\n")
