.libPaths(c(commandArgs(TRUE)[1], .libPaths()))
suppressMessages({library(opal); library(RTMB)})
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a/common.R")
options(opal.proto.fixed = TRUE, opal.proto.sel = "batched", opal.proto.zero_cells = TRUE, opal.proto.lik = "lean", opal.proto.dyn = "ops", opal.proto.catch = "pope_cap_scalar", opal.proto.state = "random")
set_compress(FALSE)
one <- function(map) {
  options(opal.proto.rdev = if (map == "none") "step" else "matrix")
  inp <- base_inputs("trunc32"); M <- inp$map; M$log_sigma_r <- NULL; inp$map <- M   # sigma_R free: its gradient shows the prior bookkeeping
  if (map != "none") { ny <- inp$data$n_year; Mm <- if (map == "identity") diag(ny) else opal:::opal_proto_rdev_map_year((seq_len(ny) - 1L) %/% 4L); inp <- opal:::opal_proto_rdev_setup(inp, Mm) }
  inp <- opal:::opal_proto_state_setup(inp, log_sigma_N = log(0.1))
  inp$data <- opal:::opal_proto_stamp_data(inp$data, inp$map, inp$parameters)
  ob <- state_obj(inp, FALSE); g <- ob$gr(ob$par)
  list(fn = ob$fn(ob$par), names = names(ob$par), g = setNames(as.numeric(g), names(ob$par)), ob = ob)
}
r <- lapply(c(none = "none", identity = "identity", year4 = "year4"), one)
for (k in names(r)) cat(sprintf("%-8s fn %.10f  n_par %d  rdev params %d  dfn/dlog_sigma_r %.10g\n", k, r[[k]]$fn, length(r[[k]]$names), sum(grepl("rdev", r[[k]]$names)), r[[k]]$g["log_sigma_r"]))

if (identical(r$none$names, r$year4$names)) {
  th <- r$none$ob$par
  cat(sprintf("year4 evaluated at the no-map parameters: fn %.10f (no map %.10f), max |gradient difference| %.3g\n",
      r$year4$ob$fn(th), r$none$ob$fn(th), max(abs(r$year4$ob$gr(th) - r$none$ob$gr(th)))))
}
ra <- r$none$ob$report(th); rb <- r$year4$ob$report(th)
for (k in c("lp_rec", "lp_rec_w", "lp_init_rec", "lp_state", "lp_penalty", "lp_prior")) if (!is.null(ra[[k]])) cat(k, ra[[k]], rb[[k]], "\n")
nm <- names(ra)[sapply(names(ra), function(k) is.numeric(ra[[k]]) && length(ra[[k]]) == 1 && !is.null(rb[[k]]) && abs(ra[[k]] - rb[[k]]) > 1e-9)]
print(nm)
