# Exactness of one option set against another within the prototype library (for inputs dev cannot take,
# e.g. per-step selectivity data$sel_mult_fya): Rscript exact-compare.R <lib> <model> "<optsA>" "<optsB>"
# opts as "name=value,name=value" (no prefix). Env K_LIK / K_GROWTH / K_SELMULT as in models.R. Joint and Laplace (inner) checks.
args <- commandArgs(TRUE); .libPaths(c(args[1], .libPaths()))
setopts <- function(s) { options(opal.proto.purpose = NULL, opal.proto.zero_cells = NULL, opal.proto.fixed = NULL, opal.proto.sel = NULL,
  opal.proto.lik = NULL, opal.proto.dyn = NULL, opal.proto.dyn_skip0 = NULL, opal.proto.state = NULL)
  for (kv in strsplit(s, ",")[[1]]) { z <- strsplit(kv, "=")[[1]]; if (length(z) == 2) { v <- if (z[2] %in% c("TRUE", "FALSE")) as.logical(z[2]) else z[2]
    do.call(options, setNames(list(v), paste0("opal.proto.", z[1]))) } } }
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/c/models.R")
invisible(capture.output(TMB::config(tmbad.sparse_hessian_compress = 1L, DLL = "RTMB")))
ev <- function(o) { setopts(o); inp <- proto_inputs(args[2]); ob <- proto_obj(inp); list(fn = ob$fn(ob$par), gr = ob$gr(ob$par), par = ob$par,
  tp = { tf <- tempfile(); sink(tf); RTMB::GetTape(ob)$print(); sink(); length(readLines(tf)) - 1 }) }
a <- ev(args[3]); b <- ev(args[4])
cat(sprintf("A: fn=%.12g tape=%d | B: fn=%.12g tape=%d\n", a$fn, a$tp, b$fn, b$tp))
cat(sprintf("fn rel diff %.3g, gradient max rel diff %.3g (%s)\n", abs(a$fn - b$fn) / abs(a$fn), max(abs(a$gr - b$gr)) / max(1, max(abs(a$gr))),
  if (max(abs(a$gr - b$gr)) / max(1, max(abs(a$gr))) <= 1e-10 && abs(a$fn - b$fn) / abs(a$fn) <= 1e-10) "EXACT PASS" else "EXACT FAIL"))
