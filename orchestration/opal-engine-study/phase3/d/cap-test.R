# Worker D: the cap at infeasible points on the io-yft prefix T = 64 (the cells' shifts are not infeasible there:
# the early series is lightly fished). Random state: every log N shifted by d; deterministic: log_B0 shifted by d.
# catch pope vs pope_cap_scalar, dyn lean vs ops, lik lean (the tape diet as in the cells).
.libPaths(c("/home/user/lib-proto", .libPaths()))
suppressMessages({library(opal); library(RTMB)})
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a/common.R")
rows <- list()
for (state in c("random", "deterministic")) for (catch in c("pope", "pope_cap_scalar")) for (dyn in c("lean", "ops")) {
  options(opal.proto.fixed = TRUE, opal.proto.sel = "batched", opal.proto.zero_cells = TRUE, opal.proto.lik = "lean",
          opal.proto.dyn = dyn, opal.proto.catch = catch)
  set_compress(state == "deterministic")
  inp <- state_inputs("trunc64", state); ob <- state_obj(inp, FALSE); th <- ob$par
  for (d in if (state == "random") c(0, -6, -8, -10) else c(0, -3, -4, -5)) {
    t2 <- th; k <- if (state == "random") grepl("^logN_ta", names(th)) else names(th) == "log_B0"; t2[k] <- th[k] + d
    f <- tryCatch(ob$fn(t2), error = function(e) NA); g <- tryCatch(as.numeric(ob$gr(t2)), error = function(e) NA)
    rp <- tryCatch(ob$report(t2), error = function(e) NULL)
    N <- rp$number_ysa
    rows[[length(rows) + 1]] <- data.frame(state, catch, dyn, shift = d, fn = f, fn_finite = is.finite(f),
      gr_nonfinite = sum(!is.finite(g)), max_h = if (is.null(rp$hrate_ysa)) NA else max(rp$hrate_ysa),
      neg_numbers = if (is.null(N)) NA else sum(N < 0), penalty = if (is.null(rp$lp_penalty)) NA else sum(rp$lp_penalty))
  }
}
out <- do.call(rbind, rows); print(out, digits = 4)
write.csv(out, "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d/output/cap-test.csv", row.names = FALSE)
