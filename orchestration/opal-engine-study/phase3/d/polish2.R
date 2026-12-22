# Worker D (polish2: bounds-aware): one Newton polish of a capped or stopped Laplace fit (fit.R's saved best point), with one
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
# bounds as fit.R (model bounds; sigma_R in [log 0.1, log 2])
nm <- names(p0); L <- rep(-Inf, length(nm)); U <- rep(Inf, length(nm)); b <- inp$bounds
if (!is.null(b) && !is.null(b$lower)) for (q in unique(nm)) { i <- which(nm == q); j <- which(names(b$lower) == q); if (length(i) == length(j)) { L[i] <- b$lower[j]; U[i] <- b$upper[j] } }
L[nm == "log_sigma_r"] <- log(0.1); U[nm == "log_sigma_r"] <- log(2)
proj <- function(p, g) { lo <- abs(p - L) < 1e-6 & g > 0; up <- abs(p - U) < 1e-6 & g < 0; g[lo | up] <- 0; g }
res <- prev$res; res$polish_from <- "best point of the saved trace"; res$load_polish_start <- load1()
f0 <- orr$fn(p0); g0 <- as.numeric(orr$gr(p0)); res$maxgrad_before <- max(abs(g0)); res$objective_before <- f0
gp0 <- proj(p0, g0); free <- gp0 != 0 | (abs(p0 - L) >= 1e-6 & abs(p0 - U) >= 1e-6)
res$at_bound <- paste(nm[!free], which(!free), collapse = ","); res$maxgrad_free_before <- max(abs(gp0))
res$maxgrad_param <- nm[which.max(abs(g0))]
t0 <- now(); H <- optimHess(p0, orr$fn, orr$gr); res$hessian_s <- now() - t0; H <- (H + t(H)) / 2
Hf <- H[free, free, drop = FALSE]
ev <- eigen(Hf, symmetric = TRUE, only.values = TRUE)$values; res$hess_min_eig <- min(ev); res$hess_max_eig <- max(ev)
step <- rep(0, length(p0)); sf <- tryCatch(solve(Hf, g0[free]), error = function(e) NULL); if (!is.null(sf)) step[free] <- sf
par_fin <- p0; f_fin <- f0; res$newton_accepted <- FALSE
if (!is.null(sf)) for (lam in c(1, 0.5, 0.25)) {
  p1 <- pmin(pmax(p0 - lam * step, L), U); f1 <- orr$fn(p1)
  if (is.finite(f1) && f1 <= f0 + 1e-8) { par_fin <- p1; f_fin <- f1; res$newton_accepted <- TRUE; res$newton_lambda <- lam; break }
}
gf <- as.numeric(orr$gr(par_fin)); res$final_objective <- f_fin; res$final_maxgrad_all <- max(abs(gf))
res$final_maxgrad <- max(abs(proj(par_fin, gf)))   # projected: parameters at a bound with the gradient pointing outwards excluded
res$pdHess <- all(ev > 0)   # Hessian of the free parameters at the start point of the step (the step is small)
rep <- orr$report(orr$env$last.par.best)
res$B0 <- rep$B0; res$depletion_final <- utils::tail(rep$spawning_biomass_y / rep$B0, 1)
res$sigma_r <- exp(orr$env$parList(par_fin)$log_sigma_r); res$sigma_r_constant <- "log_sigma_r" %in% names(d$opal_proto$fixed_values)
res$converged <- isTRUE(res$final_maxgrad < 1e-3) && isTRUE(res$pdHess); res$load_polish_end <- load1()
saveRDS(list(res = res, par = par_fin, trace = prev$trace, best = prev$best, H = H), sub("\\.rds$", "-polished2.rds", f_in))
print(t(as.data.frame(res[!vapply(res, is.list, TRUE)])))
