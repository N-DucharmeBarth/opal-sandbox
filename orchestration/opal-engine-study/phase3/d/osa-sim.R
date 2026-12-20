# Worker D: opal_osa() and simulate() + one refit through opal's own object path (opal_obj -> opal_rtmb ->
# opal_attach_fit -> opal_osa), with the options stamped by .opal_runtime_data().
#   Rscript --no-init-file osa-sim.R <lib> <model> <label> [opt=val ...]
# model: trunc<n> (io-yft prefix; OSA of every observation with rdev_y random costs one inner solve per
# observation, so a prefix is the "subset"). rdev_y random, sigma_R as the model's map.
args <- commandArgs(TRUE)
lib <- args[1]; model <- args[2]; label <- args[3]; opts <- args[-(1:3)]
.libPaths(c(lib, .libPaths()))
D_DIR <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d"
suppressMessages({library(opal); library(RTMB); library(Matrix)})
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a/common.R")
for (a in opts) {
  kv <- strsplit(a, "=", fixed = TRUE)[[1]]
  v <- if (kv[2] %in% c("TRUE", "FALSE")) as.logical(kv[2]) else kv[2]
  do.call(options, stats::setNames(list(v), paste0("opal.proto.", kv[1])))
}
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
now <- function() proc.time()[[3]]
set_compress(TRUE)
inp <- base_inputs(model)
res <- list(model = model, label = label, options = paste(opts, collapse = ";"),
            lib_sha = system2("git", c("-C", "/home/user/opal", "rev-parse", "--short", "HEAD"), stdout = TRUE), load_start = load1())
fit_x <- function(data) {
  x <- opal_obj(data, parameters = inp$parameters, map = inp$map, random = "rdev_y")
  ob <- opal_rtmb(x)
  t0 <- now(); o <- nlminb(ob$par, ob$fn, ob$gr, control = list(iter.max = 300, eval.max = 600)); el <- now() - t0
  o$convergence <- o$convergence; names(o$par) <- names(ob$par)
  g <- max(abs(ob$gr(o$par)))
  x <- opal_attach_fit(x, o, check = FALSE)
  rep <- ob$report(ob$env$last.par.best)
  list(x = x, opt = o, maxgrad = g, time = el, B0 = rep$B0, dep = utils::tail(rep$spawning_biomass_y / rep$B0, 1),
       proto = data$opal_proto %||% x$data$opal_proto)
}
`%||%` <- function(a, b) if (is.null(a)) b else a
f1 <- fit_x(inp$data)
res$fit_objective <- f1$opt$objective; res$fit_iter <- f1$opt$iterations; res$fit_maxgrad <- f1$maxgrad; res$fit_s <- f1$time
res$B0 <- f1$B0; res$dep <- f1$dep
ob1 <- opal_rtmb(f1$x); res$runtime_proto <- if (is.null(ob1$opal_proto)) "none" else paste(names(ob1$opal_proto), collapse = ",")
# OSA (full purpose inside .opal_residual_result)
t0 <- now(); osa <- tryCatch(opal_osa(f1$x), error = function(e) e); res$osa_s <- now() - t0; res$osa_load <- load1()
tab <- NULL
if (inherits(osa, "error")) res$osa <- paste("ERROR", conditionMessage(osa)) else {
  tab <- osa$derived$osa$value %||% osa$derived$osa %||% NULL
  if (!is.data.frame(tab)) { dd <- tryCatch(opal_estimates(osa), error = function(e) NULL); tab <- NULL }
  res$osa <- "ok"
}
# simulate() under the full build purpose, at the fit, then one refit of the simulated data
old <- options(opal.proto.purpose = "full")
d_full <- opal:::opal_proto_stamp_data(inp$data, inp$map, inp$parameters)
of <- RTMB::MakeADFun(func = cmb(opal_model, d_full), parameters = ob1$env$parList(ob1$env$last.par.best), map = inp$map, silent = TRUE)
options(old)
set.seed(11); sim <- tryCatch(of$simulate(), error = function(e) e)
if (inherits(sim, "error")) res$simulate <- paste("ERROR", conditionMessage(sim)) else {
  res$simulate <- paste(names(sim)[names(sim) %in% c("cpue_log_obs", "lf_obs_flat", "lf_obs_ints", "lf_obs_prop")], collapse = ",")
  d2 <- inp$data
  cd <- d2$cpue_data; if (!is.null(sim$cpue_log_obs)) { cd$value <- exp(sim$cpue_log_obs); d2$cpue_data <- cd }
  if (!is.null(sim$lf_obs_flat)) d2$lf_obs_flat <- sim$lf_obs_flat
  if (!is.null(sim$lf_obs_ints)) d2$lf_obs_ints <- sim$lf_obs_ints
  f2 <- fit_x(d2)
  res$refit_objective <- f2$opt$objective; res$refit_iter <- f2$opt$iterations; res$refit_maxgrad <- f2$maxgrad
  res$refit_s <- f2$time; res$refit_B0 <- f2$B0; res$refit_dep <- f2$dep
}
res$load_end <- load1()
saveRDS(list(res = res, osa = if (inherits(osa, "error")) NULL else osa, sim = if (inherits(sim, "error")) NULL else sim[c("cpue_log_obs", "lf_obs_flat")]),
        file.path(D_DIR, "output", sprintf("osa-sim-%s-%s.rds", model, label)))
print(t(as.data.frame(res)))
