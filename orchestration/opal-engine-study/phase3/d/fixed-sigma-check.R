# Worker D: K's fit driver frees log_sigma_r for the Laplace stage after the data were stamped with fixed = TRUE.
# Is sigma_R then still a constant inside the model (zero gradient)? And after re-stamping with the Laplace map?
.libPaths(c("/home/user/lib-d3", .libPaths()))
options(opal.proto.fixed = TRUE, opal.proto.sel = "batched", opal.proto.zero_cells = TRUE, opal.proto.lik = "lean", opal.proto.dyn = "ops", opal.proto.catch = "pope_cap_scalar")
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
inp <- proto_inputs("ioyft")
cat("log_sigma_r in the stamped constants:", "log_sigma_r" %in% names(inp$data$opal_proto$fixed_values), "\n")
M <- inp$map; M$log_sigma_r <- NULL
g_at <- function(data, ls) {
  P <- inp$parameters; P$log_sigma_r <- ls
  ob <- RTMB::MakeADFun(func = cmb(opal_model, data), parameters = P, map = M, silent = TRUE)
  c(fn = ob$fn(ob$par), dsig = as.numeric(ob$gr(ob$par))[names(ob$par) == "log_sigma_r"])
}
d0 <- inp$data; d0$opal_proto <- NULL
d_re <- opal:::opal_proto_stamp_data(d0, M, inp$parameters)
print(rbind(stamped_before = c(g_at(inp$data, log(0.6)), g_at(inp$data, log(0.9))),
            restamped = c(g_at(d_re, log(0.6)), g_at(d_re, log(0.9)))))
