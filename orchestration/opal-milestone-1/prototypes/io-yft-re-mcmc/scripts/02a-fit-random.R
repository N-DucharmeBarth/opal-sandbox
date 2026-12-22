# Task 2: recruitment deviations random (Laplace), sigma_R estimated.
source("/home/user/work/s/00-setup.R")
setup <- suppressWarnings(opal_setup(make_cfg_re()))
ns <- as.integer(Sys.getenv("NEWTON", "0"))
t <- system.time(fit <- tryCatch(suppressWarnings(opal_fit(opal_obj(setup), newton_steps = ns)), error = function(e) e))
cat("fit wall s:", t[["elapsed"]], "\n")
if (inherits(fit, "error")) { cat("ERROR:", conditionMessage(fit), "\n"); saveRDS(fit, file.path(OUT, "02-fit-random-error.rds")) } else {
saveRDS(list(fit = fit, sec = t[["elapsed"]]), file.path(OUT, "02-fit-random.rds"))
print(opal_check(fit)) }
