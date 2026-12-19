# Step 1: penalised fit of opal_baseline with the SC22 bounds (as worker W's 11-pen-fit.R), saved to scratch.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p4-wcpo-mcmc/scripts/12-common.R")
cat("load at start", load1(), " opal", format(packageVersion("opal")), " skip", getOption("opal.skip_zero_cells"), "\n")
x <- suppressMessages(suppressWarnings(opal_obj(opal_baseline_data, opal_baseline_parameters, opal_baseline_map, bounds = opal_baseline_bounds)))
cat("n active:", length(opal_rtmb(x)$par), "\n")
t <- system.time(fit <- suppressWarnings(opal_fit(x, newton_steps = 5L, check = FALSE, verbose = 1L)))
cat("penalised fit s:", t[["elapsed"]], " load", load1(), " RSS MB", hwm_mb(), "\n")
str(fit$fit, max.level = 1, give.attr = FALSE)
saveRDS(list(fit = fit, sec = t[["elapsed"]], load = load1()), file.path(SCR, "12-pen-fit-full.rds"))
