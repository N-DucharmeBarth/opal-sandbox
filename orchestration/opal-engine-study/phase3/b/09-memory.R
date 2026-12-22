# Peak resident memory of build + objective + gradient (no tape printing). Rscript --no-init-file 09-memory.R <lib> <model> <catch> [dyn]
args <- commandArgs(TRUE); .libPaths(c(args[1], .libPaths()))
lean <- !(length(args) > 3 && args[4] == "walk")
options(opal.proto.catch = args[3], opal.proto.dyn = if (lean) "lean" else "walk")
if (lean) options(opal.proto.lik = "lean", opal.proto.zero_cells = TRUE, opal.proto.sel = "batched")
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
hwm <- function() { l <- readLines("/proc/self/status"); as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", l[grepl("^VmHWM", l)])) / 1024 }
inp <- proto_inputs(args[2]); ob <- proto_obj(inp); invisible(ob$fn(ob$par)); invisible(ob$gr(ob$par)); invisible(ob$gr(ob$par))
cat(sprintf("%s,%s,%s,%.0f,%.2f\n", args[2], args[3], if (lean) "lean" else "walk", hwm(), as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])))
