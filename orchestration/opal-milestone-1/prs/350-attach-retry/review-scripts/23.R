suppressPackageStartupMessages(library(opal, lib.loc = "/tmp/lib-fix"))
inputs <- opaka_quickstart_inputs()
re <- opal_rtmb(opal_build(opal_obj(inputs$data, inputs$parameters, inputs$map, random = "rdev_y")))
inputs$parameters$log_sigma_r <- log(1)   # informative check needs visible deviations
re <- opal_rtmb(opal_build(opal_obj(inputs$data, inputs$parameters, inputs$map, random = "rdev_y")))
set.seed(3); s <- re$simulate()
p <- re$env$last.par.best; p0 <- p; i <- which(names(p) == "rdev_y"); p[i] <- s$rdev_y
r1 <- re$report(p); r0 <- re$report(p0)
cat("names in sim:", paste(head(names(s), 12), collapse=" "), "\n")
obs <- if (!is.null(s$cpue_log_obs)) s$cpue_log_obs else log(s$cpue_data$value)
cat("cpue sim obs vs pred(sim rdev): sd resid", sd((obs - log(r1$cpue_pred)) / r1$cpue_sigma), "; vs pred(rdev 0):", sd((obs - log(r0$cpue_pred)) / r0$cpue_sigma), "\n")
