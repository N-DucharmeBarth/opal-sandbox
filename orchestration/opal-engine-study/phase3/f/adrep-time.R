# F: what the unfished trajectory costs when the ADREPORTs are read (sdreport on the joint objective with the identity Hessian:
# builds the ADREPORT tape and its Jacobian): time and ADREPORT rows, dyn_skip0 FALSE against TRUE. Args: <lib> <model> <skip0>
args <- commandArgs(TRUE); .libPaths(c(args[1], .libPaths()))
for (o in c("fixed=TRUE", "sel=batched", "zero_cells=TRUE", "lik=lean", "dyn=ops", "catch=pope_cap_scalar", paste0("dyn_skip0=", args[3]))) {
  kv <- strsplit(o, "=")[[1]]; v <- if (kv[2] %in% c("TRUE", "FALSE")) as.logical(kv[2]) else kv[2]; do.call(options, setNames(list(v), paste0("opal.proto.", kv[1]))) }
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
inp <- proto_inputs(args[2]); ob <- proto_obj(inp)
t0 <- proc.time()[[3]]
sd <- RTMB::sdreport(ob, par.fixed = ob$par, hessian.fixed = diag(length(ob$par)))
t1 <- proc.time()[[3]] - t0
s <- summary(sd, "report")
cat(sprintf("model %s dyn_skip0 %s: sdreport %.1f s, ADREPORT rows %d, dynamic_depletion rows %d, load %s\n", args[2], args[3], t1, nrow(s),
            sum(rownames(s) == "dynamic_depletion_y"), strsplit(readLines("/proc/loadavg"), " ")[[1]][1]))
