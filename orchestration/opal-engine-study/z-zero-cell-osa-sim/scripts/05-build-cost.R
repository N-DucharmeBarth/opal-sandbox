# Cost of one full-likelihood build (MakeADFun with the tape) versus a zero-cell-skipping build, patched library.
# Models: bundled io_yft_data (MN and DM) and model_inputs('io-yft') of the study (cached at /home/user/work-a/cache/io-yft-pen.rds,
# the study's penalised io-yft fit: data, parameters at the penalised optimum, map). Build = opal_rtmb(x, fresh = TRUE) (what opal_osa does)
# and bare RTMB::MakeADFun(cmb(opal_model, data)). Median of 3, tape ops counted from GetTape()$print().
Sys.setenv(Z_LIB = "/home/user/z-lib-patched")
source("/home/user/wt-z/orchestration/opal-engine-study/z-zero-cell-osa-sim/scripts/00-common.R")
nops <- function(obj) { tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); n <- length(readLines(tf)) - 1; unlink(tf); n }
med <- function(f, n = 3) median(replicate(n, system.time(f())[[3]]))
mi <- readRDS("/home/user/work-a/cache/io-yft-pen.rds")
cat("io-yft study model: lf_switch", mi$data$lf_switch, " lf rows", length(mi$data$lf_n), " cells", length(mi$data$lf_obs_flat), " zero ints", sum(mi$data$lf_obs_ints == 0), " npar", length(unlist(mi$parameters)), "\n")
models <- list(`io_yft_data MN` = list(data = case_data("MN"), par = io_yft_parameters, map = io_yft_map),
               `io_yft_data DM` = list(data = case_data("DM"), par = io_yft_parameters, map = io_yft_map),
               `study io-yft (model_inputs)` = list(data = mi$data, par = mi$parameters, map = mi$map))
res <- list()
for (nm in names(models)) { m <- models[[nm]]; r <- list()
  for (skip in c(FALSE, TRUE)) { options(opal.skip_zero_cells = skip)
    mk <- function() RTMB::MakeADFun(func = cmb(opal_model, m$data), parameters = m$par, map = m$map, silent = TRUE)
    r[[if (skip) "skip" else "full"]] <- list(build_sec = med(mk), ops = nops(mk())) }
  x <- suppressMessages(suppressWarnings(opal_obj(m$data, m$par, m$map)))
  for (skip in c(FALSE, TRUE)) { options(opal.skip_zero_cells = skip)
    r[[paste0("rtmb_", if (skip) "skip" else "full")]] <- med(function() opal_rtmb(x, fresh = TRUE)) }
  res[[nm]] <- r; cat(nm, "\n"); str(r, give.attr = FALSE); flush.console() }
saveRDS(res, file.path(OUT, "05-build-cost.rds"))
