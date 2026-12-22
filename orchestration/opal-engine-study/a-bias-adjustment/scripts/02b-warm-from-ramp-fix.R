# epo-bet "full-fix" refit warm-started at the "ramp-fix" optimum (the first full-fix run, started from the penalised optimum, was lost to a container restart
# after 2916 s at objective 6198.2467). Saves output/02-epo-bet-full-fix.rds (variant label "full-fix", warm = TRUE).
source("/home/user/wt-a/orchestration/opal-engine-study/a-bias-adjustment/scripts/02-lib.R")
nm <- "epo-bet"; m <- model_inputs(nm); d <- m$data; d$bias_adj_y <- rep(1, length(d$bias_adj_y))
rf <- readRDS(file.path(OUT, "02-epo-bet-ramp-fix.rds"))
o0 <- re_obj(m, data = d, fix_sigma = TRUE); m$parameters <- o0$env$parList(par = rf$full)   # fixed effects and rdev_y modes of the ramp-fix optimum
res <- fit_laplace(m, data = d, cap = 2700, tag = "epo-bet full-fix warm", fix_sigma = TRUE)
obj <- re_obj(m, data = d, fix_sigma = TRUE); obj$fn(res$par); par <- obj$env$last.par.best
res$qty <- qty(obj, par, d, nm); res$model <- nm; res$variant <- "full-fix"; res$warm <- "from 02-epo-bet-ramp-fix.rds"; res$rdev <- obj$env$parList(par = par)$rdev_y
saveRDS(res, file.path(OUT, "02-epo-bet-full-fix.rds")); cat("DONE", res$sec, res$ng, res$objective, res$maxgr_final, "\n")
