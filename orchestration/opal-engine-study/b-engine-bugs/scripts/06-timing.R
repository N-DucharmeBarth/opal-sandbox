# Timing and tape size of the objective for bundled models, with the installed opal (OPAL_LIB): MakeADFun (taping), objective, gradient.
# Median of 5 repeats after one warm-up; the machine is shared, so compare dev and fix runs made back to back.
source("/home/user/wt-b/orchestration/opal-engine-study/b-engine-bugs/scripts/00-common.R")
tm <- function(expr_f, n = 5) { expr_f(); median(replicate(n, system.time(expr_f())[[3]])) }
models <- list(
  opaka = function() { i <- opaka_quickstart_inputs(); list(data = i$data, parameters = i$parameters, map = i$map) },
  wcpo_bet_baseline = function() list(data = opal_baseline_data, parameters = opal_baseline_parameters, map = opal_baseline_map),
  io_yft_age_sf = function() { f <- suppressWarnings(opal_read(system.file("extdata", "io_yft_age_sf_fit.rds", package = "opal"), strict = FALSE)); list(data = f$data, parameters = f$fit$parameters, map = f$map) },
  io_yft_c2 = function() list(data = io_yft_data, parameters = io_yft_parameters, map = io_yft_map))
rows <- list()
for (n in names(models)) {
  m <- models[[n]]()
  build <- tm(function() suppressWarnings(RTMB::MakeADFun(func = cmb(opal_model, m$data), parameters = m$parameters, map = m$map, silent = TRUE)), n = 3)
  obj <- suppressWarnings(RTMB::MakeADFun(func = cmb(opal_model, m$data), parameters = m$parameters, map = m$map, silent = TRUE))
  p <- obj$par
  # tape size: number of operations of the forward sweep, from the AD function's size when available
  tp <- .Call(get("InfoADFunObject", asNamespace("RTMB")), obj$env$ADFun$ptr)$opstack_size   # tape operations
  rows[[n]] <- data.frame(model = n, n_par = length(p), build_s = build, fn_ms = 1000 * tm(function() obj$fn(p), 20), gr_ms = 1000 * tm(function() obj$gr(p), 20), tape_ops = tp)
  print(rows[[n]])
}
tab <- do.call(rbind, rows); write.csv(tab, file.path(OUTD, paste0("06-timing-", basename(Sys.getenv("OPAL_LIB")), ".csv")), row.names = FALSE)
