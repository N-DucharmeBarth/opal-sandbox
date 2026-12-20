# Baranov: Newton steps needed. Rscript --no-init-file 04-baranov-steps.R <proto-lib> <model: opaka|ioyft|wcpo>
# For K = 0..8 Newton steps (K = 0 is Pope's F in the Baranov equation): max and median relative catch residual
# |Chat - C| / C over the data range (cells with C > 0), objective, penalty.
args <- commandArgs(TRUE); .libPaths(c(args[1], .libPaths())); model <- args[2]
options(opal.proto.dyn = "walk", opal.proto.catch = "baranov_solve")
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
invisible(capture.output(TMB::config(tmbad.sparse_hessian_compress = 1L, DLL = "RTMB")))
rows <- list()
for (K in as.integer(strsplit(Sys.getenv("K_LIST", "0,1,2,3,4,5,6,7,8"), ",")[[1]])) {
  options(opal.proto.baranov_steps = K)
  inp <- proto_inputs(model); ob <- proto_obj(inp); p <- ob$par
  f <- as.numeric(ob$fn(p)); r <- ob$report(p); C <- inp$data$catch_obs_ysf
  fy <- inp$data$first_yr_catch - inp$data$first_yr + 1
  res <- abs(r$catch_pred_ysf - C) / pmax(C, 1e-300); res <- res[C > 0 & array(seq_len(dim(C)[1]) >= fy, dim(C))]
  tg <- system.time(for (i in 1:3) ob$gr(p))[[3]] / 3
  tp <- { tf <- tempfile(); sink(tf); RTMB::GetTape(ob)$print(); sink(); n <- length(readLines(tf)) - 1; unlink(tf); n }
  rows[[length(rows) + 1]] <- data.frame(model = model, K = K, objective = f, resid_max = max(res), resid_median = median(res), resid_p99 = quantile(res, 0.99),
    max_hrate = max(r$hrate_ysa), lp_penalty = as.numeric(r$lp_penalty), tape = tp, grad_s = tg, load = as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1]))
  print(rows[[length(rows)]], row.names = FALSE)
}
write.csv(do.call(rbind, rows), sprintf("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/b/output/04-baranov-steps-%s.csv", model), row.names = FALSE)
