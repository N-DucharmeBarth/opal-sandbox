# Laplace objective, inner Hessian minimum eigenvalue and 0.5 log det as a function of sigma_R, other fixed effects at the penalised optimum (stage-1 set-up, terminal deviations 0).
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
st <- stage_setup(1L); Mx <- st$M; Mx$log_sigma_r <- NULL; p3_set_fixed(st$P, Mx); obj <- st_obj(st); th <- obj$par; r <- obj$env$random; k <- which(names(th) == "log_sigma_r")
cat("sigma_R scan (m): sigma_R | Laplace objective | 0.5 logdet | min inner eig | inner |grad|\n")
for (sg in c(0.6, 0.65, 0.7, 0.75, 0.8, 0.9, 1.0)) { t2 <- th; t2[k] <- log(sg); f <- tryCatch(obj$fn(t2), error = function(e) NaN); fl <- obj$env$last.par
  Hr <- as.matrix(forceSymmetric(obj$env$spHess(fl, random = TRUE), "L")); ev <- eigen(Hr, symmetric = TRUE, only.values = TRUE)$values; gi <- max(abs(obj$env$f(fl, order = 1)[r]))
  cat(sprintf("%.2f | %.4f | %.4f | %.4f | %.1e   (1/sigma^2 = %.3f)\n", sg, f, 0.5 * sum(log(abs(ev))), min(ev), gi, 1 / sg^2)); flush.console() }
