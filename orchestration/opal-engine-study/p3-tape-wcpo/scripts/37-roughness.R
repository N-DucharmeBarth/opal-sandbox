# Where does the roughness of the Laplace objective come from? Along d = -g/|g| from the stage-3 iterate, split the Laplace objective into
# (a) joint nll at the new fixed effects with the random effects held at their conditional modes at the iterate,
# (b) joint nll at the re-solved modes, (c) 0.5 * log det of the inner Hessian, (d) the penalised (joint, rdev free) nll re-optimised? (not done). Also the largest harvest rate.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
st <- stage_setup(3L); p3_set_fixed(st$P, st$M); s <- readRDS(file.path(OUT, "31-stage3-e-ck-copy.rds")); obj0 <- st_obj(st); th <- s$par; names(th) <- names(obj0$par)
pl <- obj0$env$parList(par = s$full); obj <- st_obj(st, P = pl); f0 <- obj$fn(th); g <- obj$gr(th); d <- -g / sqrt(sum(g^2)); r <- obj$env$random
full0 <- obj$env$last.par.best; nf <- length(full0) - length(r)
cat("top gradient components:\n"); nm <- opal:::.opal_expand_parameter_names(names(th)); print(round(g[order(-abs(g))[1:5]], 3)); print(nm[order(-abs(g))[1:5]])
row <- function(h) { thh <- th + h * d; f <- tryCatch(obj$fn(thh), error = function(e) NaN); fl <- obj$env$last.par
  ja <- obj$env$f(replace(full0, -r, thh)); jb <- obj$env$f(fl)
  Hr <- as.matrix(forceSymmetric(obj$env$spHess(fl, random = TRUE), "L")); ev <- eigen(Hr, symmetric = TRUE, only.values = TRUE)$values; ld <- 0.5 * sum(log(ev))
  rep <- obj$report(fl); hmax <- max(rep$hrate_ysa); cat(sprintf("h %+.0e: Laplace %.4f | joint, old modes %.4f | joint, new modes %.4f | 0.5 logdet %.4f | min eig %.3f | max harvest rate %.3f | max|dmode| %.3f\n", h, f, ja, jb, ld, min(ev), hmax, max(abs(fl[r] - full0[r])))); flush.console() }
for (h in as.numeric(strsplit(Sys.getenv("H_LIST", "0,3e-3,-3e-3,1e-2,-1e-2,3e-2"), ",")[[1]])) row(h)
