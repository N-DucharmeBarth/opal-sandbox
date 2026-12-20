# Worker D: one Newton polish of a capped or stopped Laplace fit (fit.R's saved best point), with one
# finite-difference Hessian of the Laplace gradient (optimHess), reused for pdHess (eigenvalues > 0).
#   Rscript --no-init-file polish.R <lib> <model> <label> [opt=val ...]     (reads/writes output/fit-<model>-<label>.rds)
# Environment as fit.R (K_SIGMA, K_RDEV_MAP); the Laplace data are re-stamped with the Laplace map (H1).
args <- commandArgs(TRUE)
lib <- args[1]; model <- args[2]; label <- args[3]
.libPaths(c(lib, .libPaths()))
for (a in args[-(1:3)]) {
  kv <- strsplit(a, "=", fixed = TRUE)[[1]]
  v <- if (kv[2] %in% c("TRUE", "FALSE")) as.logical(kv[2]) else kv[2]
  do.call(options, stats::setNames(list(v), paste0("opal.proto.", kv[1])))
}
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
D_DIR <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d"
now <- function() proc.time()[[3]]; load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
proto_compress()
f_in <- file.path(D_DIR, "output", sprintf("fit-%s-%s.rds", model, label)); prev <- readRDS(f_in)
inp <- proto_inputs(model); sig_free <- Sys.getenv("K_SIGMA", "free") != "map"
M <- inp$map; if (sig_free) M$log_sigma_r <- NULL
d <- inp$data; if (!is.null(d$opal_proto)) { d$opal_proto <- NULL; d <- opal:::opal_proto_stamp_data(d, M, inp$parameters) }
re <- intersect(c("rdev_z", "rdev_y"), names(inp$parameters))[1]
orr <- RTMB::MakeADFun(func = cmb(opal_model, d), parameters = inp$parameters, map = M, random = re, silent = TRUE)
p0 <- prev$best$par; stopifnot(identical(names(p0), names(orr$par)))
res <- prev$res; res$polish_from <- "best point of the saved trace"; res$load_polish_start <- load1()
f0 <- orr$fn(p0); g0 <- as.numeric(orr$gr(p0)); res$maxgrad_before <- max(abs(g0)); res$objective_before <- f0
t0 <- now(); H <- optimHess(p0, orr$fn, orr$gr); res$hessian_s <- now() - t0; H <- (H + t(H)) / 2
ev <- eigen(H, symmetric = TRUE, only.values = TRUE)$values; res$hess_min_eig <- min(ev); res$hess_max_eig <- max(ev)
step <- tryCatch(solve(H, g0), error = function(e) NULL); par_fin <- p0; f_fin <- f0; res$newton_accepted <- FALSE
if (!is.null(step)) for (lam in c(1, 0.5, 0.25)) {
  p1 <- p0 - lam * step; f1 <- orr$fn(p1)
  if (is.finite(f1) && f1 <= f0 + 1e-8) { par_fin <- p1; f_fin <- f1; res$newton_accepted <- TRUE; res$newton_lambda <- lam; break }
}
gf <- as.numeric(orr$gr(par_fin)); res$final_objective <- f_fin; res$final_maxgrad <- max(abs(gf))
res$pdHess <- all(ev > 0)   # Hessian of the Laplace objective at the start point of the step (the step is small)
rep <- orr$report(orr$env$last.par.best)
res$B0 <- rep$B0; res$depletion_final <- utils::tail(rep$spawning_biomass_y / rep$B0, 1)
res$sigma_r <- exp(orr$env$parList(par_fin)$log_sigma_r); res$sigma_r_constant <- "log_sigma_r" %in% names(d$opal_proto$fixed_values)
res$converged <- isTRUE(res$final_maxgrad < 1e-3) && isTRUE(res$pdHess); res$load_polish_end <- load1()
saveRDS(list(res = res, par = par_fin, trace = prev$trace, best = prev$best, H = H), sub("\\.rds$", "-polished.rds", f_in))
print(t(as.data.frame(res[!vapply(res, is.list, TRUE)])))
