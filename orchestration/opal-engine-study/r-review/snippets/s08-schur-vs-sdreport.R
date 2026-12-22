# Claim 8: SE of the fixed effects at the io-yft Laplace optimum from the Schur complement of the joint Hessian
# (H_tt - H_tu H_uu^-1 H_ut, i.e. the theta-block of the inverse joint Hessian at (theta*, u-hat)) against sdreport's
# Laplace-marginal Hessian (stored, 02b-re-warm-sd.rds) and the NUTS posterior SD of the same model.
source("00-common.R")
s <- readRDS(file.path(IO, "02b-re-warm-sd.rds")); sd <- s$sd; full <- s$par
m <- io_pen(); map <- m$map; map$log_sigma_r <- NULL
oj <- RTMB::MakeADFun(func = cmb(opal_model, m$data), parameters = m$parameters, map = map, silent = TRUE)
stopifnot(length(oj$par) == length(full)); t <- system.time(H <- oj$he(full))[[3]]; H <- (H + t(H)) / 2
V <- solve(H); fx <- which(names(oj$par) != "rdev_y"); se_schur <- sqrt(diag(V)[fx])
se_sdr <- sqrt(diag(sd$cov.fixed)); nm <- opal:::.opal_expand_parameter_names(names(sd$par.fixed))
x <- readRDS(file.path(IO, "03-mcmc-random-dense.rds"))$res; S <- x$samples[-seq_len(x$warmup), , , drop = FALSE]
se_nuts <- sapply(nm, function(v) { j <- match(v, dimnames(S)[[3]]); if (is.na(j)) NA else sd(as.vector(S[, , j])) })
r <- se_schur / se_sdr
cat(sprintf("joint Hessian %.0f s; ratio Schur/sdreport SE over %d fixed effects: median %.3f, range %.3f-%.3f\n", t, length(r), median(r), min(r), max(r)))
k <- order(-abs(log(r)))[1:6]
print(data.frame(par = nm[k], se_schur = signif(se_schur[k], 4), se_sdreport = signif(se_sdr[k], 4), se_nuts = signif(se_nuts[k], 4), ratio = round(r[k], 3)), row.names = FALSE)
i <- match("log_B0", nm); cat(sprintf("log_B0: Schur %.4f sdreport %.4f NUTS %.4f\n", se_schur[i], se_sdr[i], se_nuts[i]))
