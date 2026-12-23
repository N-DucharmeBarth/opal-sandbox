# Gradient check at the converged stage-3 (d) point: central differences of the Laplace objective at h = 1e-3, 1e-4, 1e-5 on the largest-curvature-sensitive components.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
st <- stage_setup(3L); p3_set_fixed(st$P, st$M); s <- readRDS(file.path(OUT, "31-stage3-d-final-state.rds")); obj0 <- st_obj(st); th <- s$par; names(th) <- names(obj0$par)
pl <- obj0$env$parList(par = s$full); obj <- st_obj(st, P = pl); f0 <- obj$fn(th); g <- obj$gr(th); nm <- opal:::.opal_expand_parameter_names(names(th)); cat(sprintf("f0 %.9f, max|g| %.3g\n", f0, max(abs(g))))
for (k in match(c("par_sel[1]", "log_B0"), nm)) for (h in c(1e-3, 1e-4, 1e-5)) { tp <- th; tm <- th; tp[k] <- tp[k] + h; tm[k] <- tm[k] - h; fp <- obj$fn(tp); fm <- obj$fn(tm)
  cat(sprintf("%s h=%.0e: analytic %.5g, central difference %.5g (f+ - f0 = %.3e, f- - f0 = %.3e)\n", nm[k], h, g[k], (fp - fm) / (2 * h), fp - f0, fm - f0)); flush.console() }
