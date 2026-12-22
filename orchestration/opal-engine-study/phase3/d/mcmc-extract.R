# Worker D: leapfrog steps, tree depth, divergences, step size, R-hat and ESS from the saved opal_mcmc() result.
.libPaths(c("/home/user/lib-d3", .libPaths())); suppressMessages(library(opal))
m <- readRDS("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d/output/mcmc-ioyft-rec150-object.rds")
find_sp <- function(z, depth = 0) {
  if (depth > 5 || !is.list(z)) return(NULL)
  if (!is.null(z$sampler_params)) return(z)
  for (k in names(z)) { r <- find_sp(z[[k]], depth + 1); if (!is.null(r)) return(r) }
  NULL
}
f <- find_sp(m); stopifnot(!is.null(f))
nw <- 150
post <- lapply(f$sampler_params, function(s) s[(nw + 1):nrow(s), , drop = FALSE])
warm <- lapply(f$sampler_params, function(s) s[1:nw, , drop = FALSE])
cat("leapfrog per iteration (sampling), by chain:", sapply(post, function(s) mean(s[, "n_leapfrog__"])), "\n")
cat("leapfrog per iteration (warm-up), by chain:", sapply(warm, function(s) mean(s[, "n_leapfrog__"])), "\n")
cat("tree depth (sampling), by chain:", sapply(post, function(s) mean(s[, "treedepth__"])), "\n")
cat("divergent (sampling):", sum(sapply(post, function(s) sum(s[, "divergent__"]))), "\n")
cat("step size:", sapply(post, function(s) s[1, "stepsize__"]), "\n")
mon <- f$monitor
if (!is.null(mon)) {
  cat("R-hat max", max(mon$Rhat), "median", median(mon$Rhat), "; bulk ESS min", min(mon$Bulk_ESS), "median", median(mon$Bulk_ESS), "\n")
  i <- order(-mon$Rhat)[1:3]; print(mon[i, c("variable", "Rhat", "Bulk_ESS", "Tail_ESS")])
}
cat("time per chain (s):", if (!is.null(f$time.total)) f$time.total else NA, "\n"); cat("metric:", f$metric %||% NA, "\n")
