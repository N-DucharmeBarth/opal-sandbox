# The Laplace objective rises by 0.29 between h = +1e-3 and +3e-3 along -g, but follows the gradient on the -h side. Is it the inner solve (not converged), a different inner mode, or the log det?
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
st <- stage_setup(3L); p3_set_fixed(st$P, st$M); s <- readRDS(file.path(OUT, "31-stage3-e-ck-copy.rds")); obj0 <- st_obj(st); th <- s$par; names(th) <- names(obj0$par)
pl <- obj0$env$parList(par = s$full); obj <- st_obj(st, P = pl); f0 <- obj$fn(th); g <- obj$gr(th); d <- -g / sqrt(sum(g^2)); r <- obj$env$random
info <- function(lab) { fl <- obj$env$last.par; gr_in <- obj$env$f(fl, order = 1)[r]; Hr <- as.matrix(forceSymmetric(obj$env$spHess(fl, random = TRUE), "L")); ev <- eigen(Hr, symmetric = TRUE, only.values = TRUE)$values
  cat(sprintf("%s: inner max|grad| %.2e, 0.5 logdet %.4f, joint %.4f, min eig %.4f\n", lab, max(abs(gr_in)), 0.5 * sum(log(ev)), obj$env$f(fl), min(ev))); flush.console() }
for (h in c(1e-3, 2e-3, 3e-3)) { f1 <- obj$fn(th + h * d); cat(sprintf("h %.0e first call: Laplace %.4f (%.4f vs slope-predicted %.4f)\n", h, f1, f1 - f0, -sqrt(sum(g^2)) * h)); info("   after 1st"); f2 <- obj$fn(th + h * d); cat(sprintf("   repeat call: Laplace %.4f\n", f2)); info("   after 2nd") }
