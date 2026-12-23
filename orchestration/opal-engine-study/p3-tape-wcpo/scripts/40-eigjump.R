# Which part of the inner Hessian changes between h = 2e-3 and 3e-3 along -g (the jump of 0.5 log det by 0.27)? Compare the diagonal and the eigenvalues.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
st <- stage_setup(3L); p3_set_fixed(st$P, st$M); s <- readRDS(file.path(OUT, "31-stage3-e-ck-copy.rds")); obj0 <- st_obj(st); th <- s$par; names(th) <- names(obj0$par)
pl <- obj0$env$parList(par = s$full); obj <- st_obj(st, P = pl); f0 <- obj$fn(th); g <- obj$gr(th); d <- -g / sqrt(sum(g^2)); r <- obj$env$random; ti <- seq_len(D0$n_year)[-st$term]
get <- function(h) { obj$fn(th + h * d); fl <- obj$env$last.par; Hr <- as.matrix(forceSymmetric(obj$env$spHess(fl, random = TRUE), "L")); list(H = Hr, mode = fl[r]) }
A <- get(2e-3); B <- get(3e-3)
dH <- B$H - A$H; cat(sprintf("max|dH| %.4g, Frobenius %.4g; diag change: max %.4g at %s\n", max(abs(dH)), sqrt(sum(dH^2)), max(abs(diag(dH))), qlab(ti[which.max(abs(diag(dH)))])))
dd <- diag(dH); o <- order(-abs(dd))[1:8]; cat("largest diagonal changes (quarter, H_A, H_B):\n"); print(data.frame(q = qlab(ti[o]), A = diag(A$H)[o], B = diag(B$H)[o], d = dd[o]))
cat("mode change: max", max(abs(B$mode - A$mode)), " at", qlab(ti[which.max(abs(B$mode - A$mode))]), "\n")
ea <- eigen(A$H, symmetric = TRUE, only.values = TRUE)$values; eb <- eigen(B$H, symmetric = TRUE, only.values = TRUE)$values
cat(sprintf("0.5 logdet A %.4f B %.4f; sum of log eigenvalue changes by rank: largest +%.4f (rank %d, %.4g -> %.4g)\n", 0.5 * sum(log(ea)), 0.5 * sum(log(eb)), max(0.5 * (log(eb) - log(ea))), which.max(log(eb) - log(ea)), ea[which.max(log(eb) - log(ea))], eb[which.max(log(eb) - log(ea))]))
cat("log det change from the diagonal alone:", 0.5 * (sum(log(diag(B$H))) - sum(log(diag(A$H)))), "\n")
