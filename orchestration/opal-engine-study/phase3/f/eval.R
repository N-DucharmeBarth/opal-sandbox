# F: child of exact.R: objective, gradient, ADREPORT values (dynamic depletion), the objective at an infeasible point and a
# simulate() call, for one library and one set of options. Args: <lib> <out.rds> <model> [option=value ...]
# Env: F_SELSTEP=1 per-step selectivity (C's sel_mult_fya); F_SDREP=0 skips the ADREPORT values.
args <- commandArgs(TRUE)
.libPaths(c(args[1], .libPaths()))
for (a in args[-(1:3)]) {
  kv <- strsplit(a, "=", fixed = TRUE)[[1]]
  v <- if (kv[2] %in% c("TRUE", "FALSE")) as.logical(kv[2]) else if (!is.na(suppressWarnings(as.numeric(kv[2])))) as.numeric(kv[2]) else kv[2]
  do.call(options, stats::setNames(list(v), paste0("opal.proto.", kv[1])))
}
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
invisible(capture.output(TMB::config(tmbad.sparse_hessian_compress = 1L, DLL = "RTMB")))
model <- args[3]
inp <- proto_inputs(model)
if (Sys.getenv("F_SELSTEP", "0") == "1") {
  d <- inp$data; fy <- seq_len(d$n_year); mult <- array(1, c(d$n_fishery, d$n_year, d$n_age))
  for (f in seq_len(d$n_fishery)) for (a in seq_len(d$n_age)) mult[f, , a] <- 1 + 0.2 * sin(2 * pi * fy / 40 + f) * (a / d$n_age)
  inp$data$sel_mult_fya <- mult
}
ob <- proto_obj(inp)
out <- list(model = model, proto = inp$data$opal_proto)
out$fn <- ob$fn(ob$par); out$gr <- as.numeric(ob$gr(ob$par)); out$par_names <- names(ob$par)
if (Sys.getenv("F_SDREP", "1") == "1") {
  sd <- suppressWarnings(RTMB::sdreport(ob, par.fixed = ob$par, hessian.fixed = diag(length(ob$par)), getReportCovariance = FALSE))
  out$adrep <- summary(sd, "report")[, 1]
  out$adrep_names <- rownames(summary(sd, "report"))
}
# infeasible point: log_B0 - 1.5 (D's cap check)
th <- ob$par; th[names(th) == "log_B0"] <- th[names(th) == "log_B0"] - 1.5
out$inf_fn <- tryCatch(ob$fn(th), error = function(e) NA_real_)
out$inf_gr <- tryCatch(as.numeric(ob$gr(th)), error = function(e) NA_real_)
out$sim_ok <- tryCatch({ s <- ob$simulate(ob$par); length(s) > 0 }, error = function(e) paste("ERROR", conditionMessage(e)))
rp <- tryCatch(ob$report(ob$par), error = function(e) NULL)
if (!is.null(rp)) { out$catch_pred_ysf <- rp$catch_pred_ysf; out$ssb <- rp$spawning_biomass_y; out$dyn_depl <- rp$dynamic_depletion_y }
cat(sprintf("%s: fn %.15g |g|max %.6g inf_fn %.6g nonfinite_inf_gr %d sim %s load %s\n", model, out$fn, max(abs(out$gr)), out$inf_fn,
    sum(!is.finite(out$inf_gr)), out$sim_ok, strsplit(readLines("/proc/loadavg"), " ")[[1]][1]))
saveRDS(out, args[2])
