# Diagnostic: analytic vs central-difference Laplace gradient at the warm start (and at the attempt-1 end point if W_END=1), on the 2 largest components.
source("/home/user/wt-w/orchestration/opal-engine-study/w-wcpo-levers/scripts/11-common.R")
pen <- readRDS(file.path(OUT, "11-pen-summary.rds")); obj <- re_obj(pen$parameters); b <- re_bounds(obj)
th <- obj$par; nm <- opal:::.opal_expand_parameter_names(names(th))
g <- obj$gr(th); k <- order(-abs(g))[1:2]; cat("warm start: top gradient components\n"); print(round(g[order(-abs(g))[1:6]], 3)); print(nm[order(-abs(g))[1:6]])
for (j in k) { for (h in c(1e-3, 1e-4)) { tp <- th; tm <- th; tp[j] <- tp[j] + h; tm[j] <- tm[j] - h; fp <- obj$fn(tp); fm <- obj$fn(tm); cat(sprintf("%s h=%g: analytic %.4f central diff %.4f (fp-fm = %.5f)\n", nm[j], h, g[j], (fp - fm) / (2 * h), fp - fm)); flush.console() } }
