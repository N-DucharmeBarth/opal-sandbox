# Step 1 (rerun with the SC22 bounds opal_baseline_bounds): penalised fit of opal_baseline (warm start for the Laplace fit). opal_fit() of the bundled opal_obj, 2 passes + 5 Newton steps, no opal_check.
source("/home/user/wt-w/orchestration/opal-engine-study/w-wcpo-levers/scripts/11-common.R")
cat("load at start", load1(), " opal", format(packageVersion("opal")), " zero-cell skip", getOption("opal.skip_zero_cells"), "\n")
x <- suppressMessages(suppressWarnings(opal_obj(opal_baseline_data, opal_baseline_parameters, opal_baseline_map, bounds = opal_baseline_bounds)))
cat("n parameters (active):", length(opal_rtmb(x)$par), " bounds layout n:", length(x$bounds$lower), "\n")
t <- system.time(fit <- suppressWarnings(opal_fit(x, newton_steps = 5L, check = FALSE, verbose = 1L)))
cat("penalised fit s:", t[["elapsed"]], " load at end", load1(), " peak RSS MB", hwm_mb(), "\n")
str(fit$fit, max.level = 2, give.attr = FALSE, list.len = 30)
saveRDS(list(fit = fit, sec = t[["elapsed"]], load = load1()), file.path(OUT, "11-pen-fit-full.rds"))
