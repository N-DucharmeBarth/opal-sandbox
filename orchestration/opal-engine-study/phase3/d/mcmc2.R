# Worker D: short MCMC pilot with the recommended combination through opal_mcmc() (SparseNUTS), started from a
# Laplace fit of fit.R (sigma_R free, rdev_y random; laplace = FALSE: the joint density is sampled).
#   Rscript --no-init-file mcmc.R <lib> <model> <fit-label> <label> <num_samples> <num_warmup> [opt=val ...]
args <- commandArgs(TRUE)
lib <- args[1]; model <- args[2]; fit_label <- args[3]; label <- args[4]
ns <- as.integer(args[5]); nw <- as.integer(args[6]); opts <- args[-(1:6)]
.libPaths(c(lib, .libPaths()))
for (a in opts) {
  kv <- strsplit(a, "=", fixed = TRUE)[[1]]
  v <- if (kv[2] %in% c("TRUE", "FALSE")) as.logical(kv[2]) else kv[2]
  do.call(options, stats::setNames(list(v), paste0("opal.proto.", kv[1])))
}
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
D_DIR <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d"
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
now <- function() proc.time()[[3]]
compress <- proto_compress()
fit <- readRDS(file.path(D_DIR, "output", sprintf("fit-%s-%s.rds", model, fit_label)))
inp <- proto_inputs(model); M <- inp$map; M$log_sigma_r <- NULL
x <- opal_obj(inp$data, parameters = inp$parameters, map = M, random = "rdev_y")
opt <- list(par = fit$par, objective = fit$res$final_objective, convergence = 0L)
x <- opal_attach_fit(x, opt, check = FALSE)
ob <- opal_rtmb(x)
res <- list(model = model, label = label, options = paste(opts, collapse = ";"), num_samples = ns, num_warmup = nw,
            lib_sha = system2("git", c("-C", "/home/user/opal", "rev-parse", "--short", "HEAD"), stdout = TRUE),
            runtime_proto = if (is.null(ob$opal_proto)) "none" else paste(names(ob$opal_proto), ob$opal_proto, sep = "=", collapse = ";"),
            load_start = load1())
# joint gradient cost (all parameters, the sampler's density)
oj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = ob$env$parList(ob$env$last.par.best), map = M, silent = TRUE)
res$joint_grad_s <- median(sapply(1:5, function(i) system.time(oj$gr(oj$par))[[3]])); res$n_par <- length(oj$par); rm(oj)
t0 <- now()
m <- tryCatch(opal_mcmc(x, check = FALSE, chains = 2, cores = 2, num_samples = ns, num_warmup = nw, seed = 1, laplace = FALSE),
              error = function(e) e)
res$mcmc_s <- now() - t0; res$load_end <- load1()
if (inherits(m, "error")) { res$error <- conditionMessage(m); print(res); quit(status = 0) }
saveRDS(m, file.path(D_DIR, "output", sprintf("mcmc-%s-%s-object.rds", model, label)))
fitm <- NULL
for (cand in list(m$mcmc$fit, m$mcmc, m$fit$mcmc, m$derived$mcmc, m$mcmc$sampler)) if (!is.null(cand) && !is.character(cand)) { fitm <- cand; break }
if (is.null(fitm)) { cat("structure of the result:\n"); str(m, max.level = 2) }
res$class <- paste(class(fitm), collapse = ",")
sp <- tryCatch(fitm$sampler_params %||% fitm$fit$sampler_params, error = function(e) NULL)
if (!is.null(sp)) {
  post <- lapply(sp, function(s) s[(nw + 1):nrow(s), , drop = FALSE])
  res$leapfrog_mean <- mean(unlist(lapply(post, function(s) s[, "n_leapfrog__"])))
  res$treedepth_mean <- mean(unlist(lapply(post, function(s) s[, "treedepth__"])))
  res$divergent <- sum(unlist(lapply(post, function(s) s[, "divergent__"])))
  res$stepsize <- paste(signif(sapply(post, function(s) s[1, "stepsize__"]), 3), collapse = ",")
}
mon <- tryCatch(fitm$monitor %||% fitm$fit$monitor, error = function(e) NULL)
if (!is.null(mon)) {
  res$rhat_max <- max(mon$Rhat, na.rm = TRUE); res$rhat_median <- median(mon$Rhat, na.rm = TRUE)
  res$ess_bulk_min <- min(mon$Bulk_ESS, na.rm = TRUE); res$ess_bulk_median <- median(mon$Bulk_ESS, na.rm = TRUE)
  res$rhat_worst <- mon$variable[which.max(mon$Rhat)]
}
res$s_per_iter <- res$mcmc_s / (ns + nw)
saveRDS(list(res = res, mon = mon), file.path(D_DIR, "output", sprintf("mcmc-%s-%s.rds", model, label)))
print(t(as.data.frame(res)))
