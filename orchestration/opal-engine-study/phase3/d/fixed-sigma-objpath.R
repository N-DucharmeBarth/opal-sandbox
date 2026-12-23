.libPaths(c("/home/user/lib-d3", .libPaths()))
options(opal.proto.fixed = TRUE, opal.proto.sel = "batched", opal.proto.zero_cells = TRUE, opal.proto.lik = "lean", opal.proto.dyn = "ops", opal.proto.catch = "pope_cap_scalar")
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
inp <- proto_inputs("ioyft"); M <- inp$map; M$log_sigma_r <- NULL
which_data <- commandArgs(TRUE)[1]
d <- inp$data; if (which_data == "unstamped") d$opal_proto <- NULL
x <- opal_obj(d, parameters = inp$parameters, map = M, random = "rdev_y"); cat("opal_obj ok\n")
rd <- opal:::.opal_runtime_data(x$data, x$map, x$parameters); cat("runtime data: sigma constant:", "log_sigma_r" %in% names(rd$opal_proto$fixed_values), "\n")
