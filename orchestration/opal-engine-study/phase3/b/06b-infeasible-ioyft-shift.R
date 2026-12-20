# io-yft at the Laplace optimum of the baseline fit with rdev = 0 and log_B0 lowered by d (making the catch infeasible).
# Rscript --no-init-file 06b-infeasible-ioyft-shift.R <proto-lib> <fit.rds>   (env DS, FORMS; LAPLACE=<d> runs the Laplace inner start from rdev = 0 at that shift)
args <- commandArgs(TRUE); .libPaths(c(args[1], .libPaths())); fit <- readRDS(args[2]); th <- fit$par
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
invisible(capture.output(TMB::config(tmbad.sparse_hessian_compress = 1L, DLL = "RTMB")))
forms <- list(dev = c("loop", "pope"), full = c("walk", "pope_cap_full"), survivors = c("walk", "pope_cap_survivors"),
              softmin = c("walk", "pope_cap_softmin"), scalar = c("walk", "pope_cap_scalar"), baranov = c("walk", "baranov_solve"))
if (nzchar(Sys.getenv("FORMS"))) forms <- forms[strsplit(Sys.getenv("FORMS"), ",")[[1]]]
ds <- as.numeric(strsplit(Sys.getenv("DS", "0,-0.3,-0.6,-0.9,-1.2"), ",")[[1]]); lap <- as.numeric(Sys.getenv("LAPLACE", "NA"))
rows <- list()
for (fm in names(forms)) {
  options(opal.proto.dyn = forms[[fm]][1], opal.proto.catch = forms[[fm]][2])
  inp <- proto_inputs("ioyft"); oj <- proto_obj(inp); p0 <- oj$par; nm <- names(p0); u <- which(nm == "rdev_y"); ib <- which(nm == "log_B0")
  p0[-u] <- th[match(nm[-u], names(th))]; p0[u] <- 0
  if (is.finite(lap)) { orr <- proto_obj(inp, random = TRUE, keep_sigma_map = FALSE); env <- orr$env; rr <- env$random }
  for (d in ds) {
    p <- p0; p[ib] <- p[ib] + d
    f <- tryCatch(as.numeric(oj$fn(p)), error = function(e) NaN); g <- tryCatch(as.numeric(oj$gr(p)), error = function(e) rep(NaN, length(p)))
    r <- tryCatch(oj$report(p), error = function(e) NULL)
    fl <- NA; tl <- NA
    if (is.finite(lap) && d == lap) {
      thl <- th; thl[names(thl) == "log_B0"] <- thl[names(thl) == "log_B0"] + d
      env$last.par.best[rr] <- 0; env$last.par[rr] <- 0; env$value.best <- Inf
      t0 <- proc.time()[[3]]; fl <- tryCatch(as.numeric(orr$fn(thl)), error = function(e) NaN); tl <- proc.time()[[3]] - t0
    }
    rows[[length(rows) + 1]] <- data.frame(form = fm, d_logB0 = d, joint_obj = f, n_nonfinite_grad = sum(!is.finite(g)),
      max_hrate = if (is.null(r)) NA else max(r$hrate_ysa), n_neg = if (is.null(r)) NA else sum(r$number_ysa < 0),
      min_number = if (is.null(r)) NA else min(r$number_ysa), lp_penalty = if (is.null(r)) NA else as.numeric(r$lp_penalty),
      laplace_from_rdev0 = fl, laplace_s = tl, load = as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1]))
    print(rows[[length(rows)]], row.names = FALSE)
  }
}
write.csv(do.call(rbind, rows), sprintf("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/b/output/06b-infeasible-ioyft-shift%s.csv", Sys.getenv("TAG", "")), row.names = FALSE)
