# Cap forms under A's random state (state = "random": log N is a parameter), opakapaka, joint level.
# Rscript --no-init-file 08-state-space.R <lib with A and B merged>
# The Laplace inner solve of A's state on opakapaka runs out of memory in this container (3,344 random effects, the fn
# is NaN at the start for state = "random" with catch = "pope", and MakeADHessObject fails with bad_alloc); so the cap is
# tested where the inner solve would use it: the joint objective and gradient with the states as free parameters,
#  (1) slack: each cap form against catch = "pope" (exact: <= 1e-10 relative),
#  (2) trial states below what the catch needs: all logN shifted by s (s < 0 = a stock that cannot supply the catch),
#  (3) cap binding through log_B0 - d.
args <- commandArgs(TRUE); .libPaths(c(args[1], .libPaths()))
options(opal.proto.state = "random", opal.proto.dyn = "walk")
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
TMB::config(tmbad.sparse_hessian_compress = 0L, DLL = "RTMB")
forms <- c("pope", "pope_cap_full", "pope_cap_survivors", "pope_cap_softmin", "pope_cap_scalar")
cases <- list(list(d = 0, s = 0), list(d = 0, s = -1), list(d = 0, s = -2), list(d = 0, s = -3), list(d = 0, s = -4), list(d = 0, s = -5), list(d = 0, s = -7), list(d = -1, s = 0), list(d = -1.5, s = 0))
rows <- list(); base <- list()
for (fm in forms) {
  options(opal.proto.catch = fm)
  inp <- proto_inputs("opaka"); inp <- opal:::opal_proto_state_setup(inp)
  oj <- RTMB::MakeADFun(func = cmb(opal_model, inp$data), parameters = inp$parameters, map = inp$map, random = NULL, silent = TRUE)
  p0 <- oj$par; ib <- which(names(p0) == "log_B0"); iN <- which(names(p0) == "logN_ta")
  for (cs in cases) {
    p <- p0; p[ib] <- p0[ib] + cs$d; p[iN] <- p0[iN] + cs$s
    f <- tryCatch(as.numeric(oj$fn(p)), error = function(e) NaN)
    g <- tryCatch(as.numeric(oj$gr(p)), error = function(e) rep(NaN, length(p)))
    r <- tryCatch(oj$report(p), error = function(e) NULL)
    key <- paste(cs$d, cs$s)
    if (fm == "pope") base[[key]] <- list(f = f, g = g)
    b <- base[[key]]
    rows[[length(rows) + 1]] <- data.frame(form = fm, d_logB0 = cs$d, shift_logN = cs$s, objective = f, n_nonfinite_grad = sum(!is.finite(g)),
      fn_rel_vs_pope = if (fm == "pope") NA else abs(f - b$f) / abs(b$f), gr_rel_vs_pope = if (fm == "pope") NA else max(abs(g - b$g)) / max(1, max(abs(b$g))),
      max_hrate = if (is.null(r)) NA else max(r$hrate_ysa), min_number = if (is.null(r)) NA else min(r$number_ysa),
      n_neg = if (is.null(r)) NA else sum(r$number_ysa < 0), lp_penalty = if (is.null(r)) NA else as.numeric(r$lp_penalty))
  }
}
tab <- do.call(rbind, rows); options(width = 220, digits = 5); print(tab, row.names = FALSE)
write.csv(tab, "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/b/output/08-state-space-joint-opaka.csv", row.names = FALSE)
