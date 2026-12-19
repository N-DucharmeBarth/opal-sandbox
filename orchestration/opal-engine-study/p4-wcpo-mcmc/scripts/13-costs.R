# Step 3: costs of the joint objective at the penalised fit: gradient (median of 20), Hessian, tape lines; priors/bounds listing.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p4-wcpo-mcmc/scripts/12-common.R")
f <- readRDS(file.path(SCR, "12-pen-fit-full.rds"))$fit
t0 <- proc.time()[[3]]; obj <- RTMB::MakeADFun(func = cmb(opal_model, D0), parameters = f$fit$parameters, map = M0, silent = TRUE); tb <- proc.time()[[3]] - t0
th <- f$fit$last_par_best; cat("build s", tb, " n par", length(obj$par), " identical names:", identical(names(th), names(obj$par)), "\n")
cat("fn", obj$fn(th), " max|gr|", max(abs(obj$gr(th))), "\n")
tg <- replicate(20, system.time(obj$gr(th))[[3]]); tf <- replicate(20, system.time(obj$fn(th))[[3]])
cat(sprintf("gradient s: median %.4f (min %.4f max %.4f); fn s median %.4f; load %.2f\n", median(tg), min(tg), max(tg), median(tf), load1()))
th0 <- th; tH <- system.time(H <- obj$he(th0))[[3]]; H <- (H + t(H)) / 2; ev <- eigen(H, symmetric = TRUE, only.values = TRUE)$values
cat(sprintf("Hessian s %.2f; eig range %.3g .. %.3g; n neg %d; cond %.3g; load %.2f\n", tH, min(ev), max(ev), sum(ev <= 0), max(ev) / abs(min(ev)), load1()))
cat("tape lines", tape_lines(obj), " RSS MB", hwm_mb(), "\n")
b <- opal_baseline_bounds; nm <- names(th); grp <- nm
# bounds: layout in opal_baseline_bounds (named by active parameter)
cat("bounds names head:", head(names(b$lower)), " n", length(b$lower), "\n")
saveRDS(list(build = tb, gr = tg, fn = tf, he = tH, eig = ev, tape = tape_lines(obj)), file.path(OUT, "13-costs.rds"))
saveRDS(list(H = H, th = th), file.path(SCR, "13-hessian.rds"))
