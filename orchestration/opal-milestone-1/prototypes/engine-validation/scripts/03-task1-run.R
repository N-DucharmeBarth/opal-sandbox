# Task 1: run one variant (a|b|c) on one model; saves output/t1-<model>-<variant>.rds
source("/home/user/opal-sandbox/orchestration/opal-milestone-1/prototypes/engine-validation/scripts/02-laplace-lib.R")
a <- commandArgs(TRUE); nm <- a[1]; v <- a[2]; cap <- if (length(a) > 2) as.numeric(a[3]) else 5400
m <- model_inputs(nm); cat("model", nm, "variant", v, "load at start", load1(), "\n")
tb <- system.time(o <- re_obj(m))[[3]] ; cat("build s", tb, " RE objective at start", o$fn(o$par), "\n")
# quiet joint gradient time of the penalised model (cost scale of the model)
po <- pen_obj(m); gms <- 1000 * median(replicate(30, system.time(po$gr(po$par + rnorm(length(po$par), 0, 1e-8)))[[3]]))
res <- switch(v, a = fit_a(m, cap), b = fit_b(m), c = fit_c(m), d = fit_d(m, cap)); res$model <- nm; res$build_sec <- tb; res$pen_gr_ms <- gms; res$n_random <- length(o$env$random); res$n_fixed <- length(o$par)
saveRDS(res, file.path(OUT, sprintf("t1-%s-%s.rds", nm, v)))
cat(sprintf("DONE %s %s finished=%s sec=%.0f iter=%s ng=%d nf=%d obj=%.6f load=%.1f\n", nm, v, res$finished, res$sec, res$iter, res$ng, res$nf, res$objective, res$load))
