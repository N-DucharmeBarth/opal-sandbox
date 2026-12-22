# io-yft at its Laplace optimum with recruitment deviations at 0 (the #351/#350 case), per form.
# Rscript --no-init-file 06-infeasible-ioyft.R <proto-lib> <fit.rds from k/fit.R>
# (1) joint objective with rdev = 0: objective, max harvest rate, negative numbers, penalty (plain walk reports);
# (2) Laplace objective from the inner start rdev = 0 (the #350 attach start) vs from the modes: finite? time.
args <- commandArgs(TRUE); .libPaths(c(args[1], .libPaths())); fit <- readRDS(args[2])
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
invisible(capture.output(TMB::config(tmbad.sparse_hessian_compress = 1L, DLL = "RTMB")))
th <- fit$par
forms <- list(dev = c("loop", "pope"), pope = c("walk", "pope"), full = c("walk", "pope_cap_full"), survivors = c("walk", "pope_cap_survivors"),
              softmin = c("walk", "pope_cap_softmin"), scalar = c("walk", "pope_cap_scalar"), baranov = c("walk", "baranov_solve"))
only <- Sys.getenv("FORMS", ""); if (nzchar(only)) forms <- forms[strsplit(only, ",")[[1]]]
rows <- list()
for (fm in names(forms)) {
  options(opal.proto.dyn = forms[[fm]][1], opal.proto.catch = forms[[fm]][2])
  inp <- proto_inputs("ioyft")
  oj <- proto_obj(inp)                                  # joint
  p <- oj$par; nm <- names(p); u <- which(nm == "rdev_y"); stopifnot(length(u) > 0)
  p[-u] <- th[match(nm[-u], names(th))]; p[u] <- 0
  f0 <- tryCatch(as.numeric(oj$fn(p)), error = function(e) NaN)
  r <- tryCatch(oj$report(p), error = function(e) NULL)
  orr <- proto_obj(inp, random = TRUE, keep_sigma_map = FALSE); env <- orr$env; rr <- env$random
  stopifnot(identical(names(orr$par), names(th)))
  env$last.par.best[rr] <- 0; env$last.par[rr] <- 0; env$value.best <- Inf
  t0 <- proc.time()[[3]]; fl0 <- tryCatch(as.numeric(orr$fn(th)), error = function(e) NaN); tl0 <- proc.time()[[3]] - t0
  rows[[fm]] <- data.frame(form = fm, joint_obj_rdev0 = f0, max_hrate = if (is.null(r)) NA else max(r$hrate_ysa),
    n_neg = if (is.null(r)) NA else sum(r$number_ysa < 0), min_number = if (is.null(r)) NA else min(r$number_ysa),
    lp_penalty = if (is.null(r)) NA else as.numeric(r$lp_penalty), laplace_from_rdev0 = fl0, laplace_from_rdev0_s = tl0,
    load = as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1]))
  print(rows[[fm]], row.names = FALSE)
}
tab <- do.call(rbind, rows)
write.csv(tab, "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/b/output/06-infeasible-ioyft.csv", row.names = FALSE)
