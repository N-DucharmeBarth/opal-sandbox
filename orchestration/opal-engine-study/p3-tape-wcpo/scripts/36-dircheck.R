# Is the Laplace objective smooth and its gradient exact near the stage-3 iterate? Directional differences along d = -g/|g| and along the Newton step.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
STAGE <- 3L; st <- stage_setup(STAGE); { Mx <- st$M; if (st$sig_free) Mx$log_sigma_r <- NULL; p3_set_fixed(st$P, Mx) }
s <- readRDS(file.path(OUT, "31-stage3-e-ck-copy.rds")); th <- s$par; obj0 <- st_obj(st); names(th) <- names(obj0$par); pl <- obj0$env$parList(par = s$full); obj <- st_obj(st, P = pl)
f0 <- obj$fn(th); g <- obj$gr(th); d <- -g / sqrt(sum(g^2)); cat(sprintf("f0 %.6f |g| %.4g; directional derivative along -g/|g|: %.5g\n", f0, sqrt(sum(g^2)), sum(g * d)))
for (h in c(1e-4, 1e-3, 1e-2, 1e-1)) { fp <- obj$fn(th + h * d); fm <- obj$fn(th - h * d); cat(sprintf("h %.0e: f(+h) - f0 = %.6e, f(-h) - f0 = %.6e, central derivative %.5g (analytic %.5g)\n", h, fp - f0, fm - f0, (fp - fm) / (2 * h), sum(g * d))); flush.console() }
cat(sprintf("repeat f0 at th: %.9f (first %.9f)\n", obj$fn(th), f0))
