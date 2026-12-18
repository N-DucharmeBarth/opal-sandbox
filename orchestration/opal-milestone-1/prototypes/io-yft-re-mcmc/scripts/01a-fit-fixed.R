# Task 1: fixed-effect fit (recruitment deviations penalised), 1a route, defaults.
source("/home/user/work/s/00-setup.R")
OUT <- "/home/user/work/s/out"
setup <- suppressWarnings(opal_setup(cfg1))
t <- system.time(fit <- suppressWarnings(opal_fit(opal_obj(setup), newton_steps = 5L)))
cat("fit wall s:", t[["elapsed"]], "\n")
saveRDS(list(fit = fit, sec = t[["elapsed"]]), file.path(OUT, "01-fit-fixed.rds"))
print(opal_check(fit))
