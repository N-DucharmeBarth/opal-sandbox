# Task 2: Laplace fit of one model with its own ramp ("ramp") or bias_adj_y = 1 ("full"); saves output/02-<model>-<variant>.rds
# usage: Rscript 02-re-fit.R <model> <ramp|full>[-fix] [cap_seconds]; "-fix": sigma_R held at the model's value (isolates the bias adjustment)
source("/home/user/wt-a/orchestration/opal-engine-study/a-bias-adjustment/scripts/02-lib.R")
a <- commandArgs(TRUE); nm <- a[1]; v <- a[2]; cap <- if (length(a) > 2) as.numeric(a[3]) else 3600
fx <- grepl("-fix$", v); m <- model_inputs(nm); d <- m$data; if (startsWith(v, "full")) d$bias_adj_y <- rep(1, length(d$bias_adj_y))
res <- fit_laplace(m, data = d, cap = cap, tag = paste(nm, v), fix_sigma = fx)
obj <- re_obj(m, data = d, fix_sigma = fx); obj$fn(res$par); par <- obj$env$last.par.best
res$qty <- qty(obj, par, d, nm); res$model <- nm; res$variant <- v; res$rdev <- obj$env$parList(par = par)$rdev_y
saveRDS(res, file.path(OUT, sprintf("02-%s-%s.rds", nm, v)))
cat(sprintf("DONE %s %s finished=%s sec=%.0f ng=%d obj=%.4f maxgr=%.3g\n", nm, v, res$finished, res$sec, res$ng, res$objective, res$maxgr_final)); print(res$qty)
