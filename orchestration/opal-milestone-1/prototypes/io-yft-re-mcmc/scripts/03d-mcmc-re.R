# Task 3 for the RE model: joint NUTS (random effects sampled, sigma_R free) from the Laplace optimum; metric from the joint Hessian there.
# args: metric chains warmup draws seed
a <- commandArgs(TRUE); metric <- a[1]; chains <- as.integer(a[2]); warm <- as.integer(a[3]); ndraw <- as.integer(a[4]); seed <- as.integer(a[5])
source("/home/user/work/s/00-setup.R")
w <- readRDS(file.path(OUT, "02b-re-warm.rds"))
fx <- readRDS(file.path(OUT, "01-fit-fixed.rds"))$fit; objf <- opal_rtmb(fx, fresh = TRUE); pl <- objf$env$parList(par = objf$env$last.par.best)
x <- opal_obj(suppressWarnings(opal_setup(make_cfg_re())))
for (n in intersect(names(pl), names(x$parameters))) if (length(pl[[n]]) == length(x$parameters[[n]])) x$parameters[[n]] <- pl[[n]]
obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = x$random, silent = TRUE)
f <- obj$fn(w$opt$par); cat("Laplace objective at optimum:", f, "\n")
pj <- obj$env$parList(par = obj$env$last.par.best)   # fixed optimum + conditional modes of rdev_y
obj2 <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = pj, map = x$map, random = NULL, silent = TRUE)
cat("joint n par:", length(obj2$par), " joint max gr at (fixed opt, cond. modes):", max(abs(obj2$gr(obj2$par))), "\n")
th <- system.time(H <- obj2$he(obj2$par)); H <- (H + t(H)) / 2; ev <- eigen(H, only.values = TRUE)$values
cat("joint Hessian s:", th[[3]], " eigen range:", range(ev), " n negative:", sum(ev <= 0), "\n")
if (any(ev <= 1e-6)) { e <- eigen(H); H <- e$vectors %*% diag(pmax(abs(e$values), 1e-3)) %*% t(e$vectors) }
Qinv <- solve(H); Qinv <- (Qinv + t(Qinv)) / 2
t <- system.time(res <- SparseNUTS::sample_snuts(obj2, num_samples = ndraw, num_warmup = warm, chains = chains, cores = min(chains, 4),
  init = "last.par.best", metric = metric, skip_optimization = TRUE, Qinv = Qinv, laplace = FALSE, seed = seed, refresh = 0, print = FALSE, skip_monitor = FALSE))
cat("wall s:", t[["elapsed"]], "\n")
saveRDS(list(res = res, sec = t[["elapsed"]], metric = metric, chains = chains, warm = warm, ndraw = ndraw, eig = range(ev)), file.path(OUT, sprintf("03-mcmc-random-%s.rds", metric)))
print(summary(as.data.frame(res$monitor)[, c("rhat", "ess_bulk", "ess_tail")]))
