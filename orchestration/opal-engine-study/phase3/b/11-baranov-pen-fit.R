# Penalised fit (model's bounds) of io-yft with catch = baranov_solve (K Newton steps) vs pope, same driver as k/fit.R stage 1.
args <- commandArgs(TRUE); .libPaths(c(args[1], .libPaths())); K <- as.integer(args[2])
options(opal.proto.dyn = "lean", opal.proto.lik = "lean", opal.proto.zero_cells = TRUE, opal.proto.sel = "batched",
        opal.proto.catch = "baranov_solve", opal.proto.baranov_steps = K)
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
invisible(capture.output(TMB::config(tmbad.sparse_hessian_compress = 1L, DLL = "RTMB")))
inp <- proto_inputs("ioyft"); po <- proto_obj(inp); nm <- names(po$par); b <- inp$bounds
L <- rep(-Inf, length(nm)); U <- rep(Inf, length(nm))
for (p in unique(nm)) { ix <- which(nm == p); bx <- which(names(b$lower) == p); if (length(bx) == length(ix)) { L[ix] <- b$lower[bx]; U[ix] <- b$upper[bx] } }
t0 <- proc.time()[[3]]; o <- nlminb(po$par, po$fn, po$gr, lower = L, upper = U, control = list(iter.max = 300, eval.max = 600)); tt <- proc.time()[[3]] - t0
r <- po$report(o$par)
cat(sprintf("baranov K=%d: penalised objective %.4f, iterations %d, %.0f s, message %s, B0 %.0f, final depletion %.4f, max grad %.2e, load %s\n", K, o$objective, o$iterations, tt, o$message, r$B0,
  tail(r$static_depletion_y, 1), max(abs(po$gr(o$par))), readLines("/proc/loadavg")))
