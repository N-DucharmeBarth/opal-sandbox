# P3a step 1: smallest eigenvalues/eigenvectors of the inner (random-effect) Hessian at W's start (penalised point, Laplace objective) and (d) end point;
# fixed-effect Schur complement at the penalised optimum.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
pen <- readRDS(file.path(WIN, "11-pen-summary.rds")); post <- readRDS(file.path(WIN, "11-laplace-d-post.rds"))
cat("data steps: cpue", range(D0$cpue_data$year), " n cpue", nrow(D0$cpue_data), " lf steps", range(D0$lf_year), " wf", range(D0$wf_year), "\n")
res <- list()
inner <- function(P, th = NULL, full = NULL, tag) {
  obj <- re_obj(P); if (!is.null(th)) obj$fn(th) else obj$fn(obj$par)
  fl <- obj$env$last.par.best; r <- obj$env$random
  Hr <- as.matrix(forceSymmetric(obj$env$spHess(fl, random = TRUE), "L")); e <- eigen(Hr, symmetric = TRUE)
  n <- length(e$values); k <- n:(n - 4)
  cat(sprintf("== %s: RE Hessian eig min %.4g max %.4g cond %.3g\n", tag, min(e$values), max(e$values), max(e$values) / min(e$values)))
  for (j in k) { v <- e$vectors[, j]; ord <- order(-abs(v))[1:6]
    cat(sprintf(" eig %.4g | top: %s | blocks(|v|>0.1): %s | last-8 share %.2f first-52 share %.2f\n", e$values[j], paste(sprintf("%s %.2f", qlab(ord), v[ord]), collapse = ", "), blocks(v), sum(v[(n - 7):n]^2), sum(v[1:52]^2))) }
  list(values = e$values[k], vectors = e$vectors[, k], all_values = e$values, rdev = fl[r], th = obj$par, obj = NULL)
}
res$start <- inner(pen$parameters, tag = "start (penalised point)")
# (d) end point: rebuild at the end fixed effects with stored conditional modes as the inner start
obj0 <- re_obj(pen$parameters); pl <- obj0$env$parList(par = post$full); pl$rdev_y <- post$full[obj0$env$random]
res$d_end <- inner(pl, th = post$par, tag = "(d) end point")
# Schur at the penalised optimum, fixed effects (everything except rdev_y)
oj <- pen_obj(pen$parameters, M0); H <- oj$he(oj$par); H <- (H + t(H)) / 2; u <- which(names(oj$par) == "rdev_y")
S <- H[-u, -u] - H[-u, u] %*% solve(H[u, u], H[u, -u]); S <- (S + t(S)) / 2
nm <- opal:::.opal_expand_parameter_names(names(oj$par))[-u]; es <- eigen(S, symmetric = TRUE); n <- length(es$values)
cat(sprintf("== Schur (penalised optimum, %d fixed effects): eig %.4g .. %.4g cond %.3g\n", n, min(es$values), max(es$values), max(es$values) / min(es$values)))
Sres <- list()
for (j in n:(n - 6)) { v <- es$vectors[, j]; ord <- order(-abs(v))[1:4]; cat(sprintf(" eig %.4g | %s\n", es$values[j], paste(sprintf("%s %.2f", nm[ord], v[ord]), collapse = ", "))) }
# also joint Hessian incl rdev: smallest eigs
eh <- eigen(H, symmetric = TRUE, only.values = TRUE)$values; cat("joint Hessian (incl rdev) min eig", min(eh), "\n")
res$schur <- list(values = es$values, vectors = es$vectors, names = nm)
saveRDS(res, file.path(OUT, "31-eigen.rds"))
