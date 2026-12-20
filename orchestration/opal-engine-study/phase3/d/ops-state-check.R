.libPaths(c("/home/user/lib-d3", .libPaths()))
suppressMessages({library(opal); library(RTMB)})
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a/common.R")
options(opal.proto.fixed = TRUE, opal.proto.sel = "batched", opal.proto.zero_cells = TRUE)
one <- function(dyn) {
  options(opal.proto.dyn = dyn)
  inp <- state_inputs("trunc32", "random")
  ob <- state_obj(inp, FALSE)
  r <- ob$report(ob$par)
  nm <- names(r)[sapply(r, function(z) is.numeric(z) && length(z) == 1)]
  list(fn = ob$fn(ob$par), sc = unlist(r[nm]), N = r$number_ysa, sb = r$spawning_biomass_y, logN = inp$parameters$logN_ta)
}
a <- one("walk"); b <- one("ops")
cat("fn", a$fn, b$fn, "\n")
k <- intersect(names(a$sc), names(b$sc)); d <- a$sc[k] - b$sc[k]; print(cbind(walk = a$sc[k], ops = b$sc[k])[abs(d) > 1e-8 * pmax(1, abs(a$sc[k])), , drop = FALSE])
cat("max |logN walk - ops| (setup start values):", max(abs(a$logN - b$logN)), "\n")
print(a$logN[1:3, 1:5]); print(b$logN[1:3, 1:5])
