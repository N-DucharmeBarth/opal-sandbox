# Task 1: objective, gradient, OSA (opal_osa) and simulated data at the optimum for one library/option setting.
# Usage: Z_LIB=<lib> Z_SKIP=TRUE|FALSE Z_TAG=<tag> R --no-init-file -f 02-compare.R   (one core; ~10-15 min per setting)
source("/home/user/wt-z/orchestration/opal-engine-study/z-zero-cell-osa-sim/scripts/00-common.R")
TAG <- Sys.getenv("Z_TAG"); stopifnot(nzchar(TAG))
out <- list(tag = TAG, lib = LIB, skip = SKIP, sha = tryCatch(utils::packageDescription("opal")$RemoteSha, error = function(e) NA))
for (cs in CASES) {
  o <- readRDS(file.path(CACHE, paste0("opt-", cs, ".rds")))
  x <- build_x(cs)
  x <- opal_attach_fit(x, opt = list(par = o$par, objective = o$objective, convergence = 0L, message = "fixed"), check = FALSE)
  obj <- opal_rtmb(x, fresh = TRUE); p <- obj$par
  set.seed(2); q <- p + rnorm(length(p), 0, 0.02)
  r <- list(par = p, fn_p = obj$fn(p), gr_p = obj$gr(p), fn_q = obj$fn(q), gr_q = obj$gr(q))
  # OSA through opal's own function (fixed-effect fit: exact conditional CDF; the tape is not used)
  r$osa_msg <- character()
  t <- system.time(osa <- withCallingHandlers(opal_osa(x, seed = 123L, name = "osa"), message = function(m) { r$osa_msg <<- c(r$osa_msg, conditionMessage(m)); invokeRestart("muffleMessage") }))[[3]]
  res <- opal_derived(osa, "osa")
  r$osa <- res$residuals[, c("type", "fishery", "row", "bin", "residual", "include", "reason", "family")]; r$osa_summary <- res$summary; r$osa_sec <- t
  # Simulation: opal 361e3e9 exports no observation simulator (see results.md); the only path is the RTMB object that opal_rtmb() returns.
  set.seed(7); sim <- obj$simulate(p); r$sim_names <- names(sim)
  r$sim <- sim[intersect(c("lf_obs_flat", "lf_obs_ints", "lf_obs_prop", "cpue_log_obs"), names(sim))]
  r$obj_report <- obj$report(p)[c("lf_pred")]
  out[[cs]] <- r; cat(cs, "fn", r$fn_p, "osa", t, "s\n"); flush.console()
}
saveRDS(out, file.path(OUT, paste0("02-compare-", TAG, ".rds")))
