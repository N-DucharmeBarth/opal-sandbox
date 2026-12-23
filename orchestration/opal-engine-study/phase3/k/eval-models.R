# Child of identity.R: evaluate objective and gradient of the identity models
# with one library. Args: <lib> <out.rds> [option=value ...] (opal.proto.* names
# without the prefix; values parsed as logical / character).
args <- commandArgs(TRUE)
.libPaths(c(args[1], .libPaths()))
for (a in args[-(1:2)]) {
  kv <- strsplit(a, "=", fixed = TRUE)[[1]]
  v <- if (kv[2] %in% c("TRUE", "FALSE")) as.logical(kv[2]) else kv[2]
  do.call(options, stats::setNames(list(v), paste0("opal.proto.", kv[1])))
}
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
invisible(capture.output(TMB::config(tmbad.sparse_hessian_compress = 1L, DLL = "RTMB")))
res <- list()
for (nm in strsplit(Sys.getenv("K_MODELS", "opaka,ioyft,wcpo"), ",")[[1]]) {
  inp <- proto_inputs(nm)
  ob <- proto_obj(inp)
  f <- ob$fn(ob$par); g <- ob$gr(ob$par)
  res[[nm]] <- list(fn = f, gr = as.numeric(g), par_names = names(ob$par), proto = inp$data$opal_proto,
                    sha = tryCatch(utils::packageDescription("opal", lib.loc = args[1])$RemoteSha %||% NA, error = function(e) NA))
  cat(sprintf("%s: objective %.12g, |g|max %.6g\n", nm, f, max(abs(g))))
}
saveRDS(res, args[2])
