# Penalised fits (recruitment deviations as parameters, sigma_R fixed) for each model; cached in /home/user/work/s/cache.
source("/home/user/opal-sandbox/orchestration/opal-milestone-1/prototypes/engine-validation/scripts/00-common.R")
nm <- commandArgs(TRUE)[1]; t <- system.time(m <- model_inputs(nm)); o <- pen_obj(m)
cat(nm, "build+fit s:", t[["elapsed"]], " fit_sec", m$fit_sec %||% NA, " npar", length(o$par), " fn", o$fn(o$par), " maxgr", max(abs(o$gr(o$par))), "\n")
H <- o$he(o$par); ev <- eigen((H+t(H))/2, only.values = TRUE)$values; cat(" min Hessian eig", min(ev), "\n")
