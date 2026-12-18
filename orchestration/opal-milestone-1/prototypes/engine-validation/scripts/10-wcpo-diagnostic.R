# WCPO bigeye (opal_baseline) diagnostic: big tape, ill-conditioning or bad start? Run alone.
source("/home/user/opal-sandbox/orchestration/opal-milestone-1/prototypes/engine-validation/scripts/00-common.R")
P <- opal_baseline_parameters; M <- opal_baseline_map; D <- opal_baseline_data
cat("load at start", load1(), "\n")
oj <- RTMB::MakeADFun(func = cmb(opal_model, D), parameters = P, map = M, silent = TRUE)
cat("joint objective at stored parameters:", format(oj$fn(oj$par), digits = 10), " (expected 4087.164083); n active", length(oj$par), "\n")
# 5. harvest rates
rp <- oj$report(oj$par); for (n in grep("hrate", names(rp), value = TRUE)) cat(n, "dim", dim(rp[[n]]), " max", max(rp[[n]]), " n > 1:", sum(rp[[n]] > 1), " n > 0.99:", sum(rp[[n]] > 0.99), "\n")
cat("spawning biomass min/max:", range(rp$spawning_biomass_y), " B0", rp$B0, "\n")
# tape size
tf <- tempfile(); sink(tf); RTMB::GetTape(oj)$print(); sink(); cat("tape lines:", length(readLines(tf)) - 1, "\n")
cat("joint gradient ms:", 1000 * median(replicate(20, system.time(oj$gr(oj$par + rnorm(length(oj$par), 0, 1e-8)))[[3]])), "\n")
# 1. RE object starting values
R <- P; mp <- M; mp$log_sigma_r <- NULL
ob <- RTMB::MakeADFun(func = cmb(opal_model, D), parameters = R, map = mp, random = "rdev_y", silent = TRUE); env <- ob$env; r <- env$random
cat("RE start: n random", length(r), " random start range", range(env$last.par.best[r]), " equals stored rdev_y:", isTRUE(all.equal(unname(env$last.par.best[r]), unname(P$rdev_y))), " stored range", range(P$rdev_y), "\n")
# 2. timing: first Hessian (tapes), second, then plain-Newton fn and gr
p0 <- env$last.par.best
t1 <- system.time(Hr <- env$spHess(p0, random = TRUE))[[3]]; t2 <- system.time(Hr <- env$spHess(p0 + 1e-9, random = TRUE))[[3]]; cat("inner Hessian (RE block): first (tapes)", t1, "s; second", t2, "s\n")
tf1 <- system.time(v <- ob$fn(ob$par))[[3]]; cat("plain Newton: Laplace objective at stored start", format(v, digits = 10), tf1, "s (includes inner solve)\n")
tg <- system.time(g <- ob$gr(ob$par))[[3]]; cat("outer gradient (after fn):", tg, "s; max|gr|", max(abs(g)), "\n")
tf2 <- system.time(v2 <- ob$fn(ob$par * 1.0005))[[3]]; cat("fn at a 0.05% step:", v2, tf2, "s\n")
# 3. inner Newton iterations: count via the inner trace
env$inner.control$trace <- 1
out <- capture.output(v3 <- ob$fn(ob$par * 1.001)); cat("inner trace lines for fn at 0.1% step:", length(out), "\n"); print(head(out, 3)); print(tail(out, 3))
# chord (variant c) inner solve with a 50-iteration cap, counting iterations and Hessians
Hfun <- function(p) as.matrix(forceSymmetric(env$spHess(p, random = TRUE), "L"))
pd <- function(H) { lam <- 0; repeat { R <- tryCatch(chol(H + diag(lam, nrow(H))), error = function(e) NULL); if (!is.null(R)) return(R); lam <- if (lam == 0) 1e-2 * mean(diag(H)) else 10 * lam } }
chord <- function(p, cap = 50) { nH <- 0; Rf <- tryCatch(pd(Hfun(p)), error = function(e) NULL); if (is.null(Rf)) return(list(it = 0, nH = 1, mg = NA, conv = NA, hist = NULL)); nH <- 1; fc <- as.numeric(env$f(p, order = 0)); since <- 0; hist <- NULL
  for (it in 1:cap) { g <- env$f(p, order = 1)[r]; mg <- max(abs(g)); hist <- c(hist, mg); if (!is.finite(mg)) return(list(it = it - 1, nH = nH, mg = mg, conv = NA, hist = hist)); if (mg < 1e-8) return(list(it = it - 1, nH = nH, mg = mg, conv = TRUE, hist = hist))
    d <- -backsolve(Rf, forwardsolve(t(Rf), g)); t <- 1; ok <- FALSE
    while (t > 1e-3) { q <- p; q[r] <- p[r] + t * d; fq <- as.numeric(env$f(q, order = 0)); if (is.finite(fq) && fq <= fc + 1e-4 * t * sum(g * d)) { ok <- TRUE; break }; t <- t / 2 }
    if (ok) { p <- q; fc <- fq; since <- since + 1 }
    if (!ok || t < 1 || since >= 12) { Rf <- pd(Hfun(p)); nH <- nH + 1; since <- 0 } }
  list(it = cap, nH = nH, mg = max(abs(env$f(p, order = 1)[r])), conv = FALSE, hist = hist) }
p1 <- p0; p1[-r] <- p1[-r] * 1.001; tc <- system.time(cc <- chord(p1))[[3]]; cat("chord inner solve (cap 50) from the stored modes at a 0.1% step: iterations", cc$it, " Hessians", cc$nH, " converged", cc$conv, " final max grad", cc$mg, " time", tc, "s\n"); print(signif(cc$hist, 3))
# cold start for comparison: rdev = 0
cat("joint objective at rdev = 0 (stored fixed effects):", format(as.numeric(env$f(replace(p1, r, 0), order = 0)), digits = 8), "\n"); p2 <- p1; p2[r] <- 0; tc0 <- system.time(cc0 <- chord(p2, 50))[[3]]; cat("chord from rdev = 0: iterations", cc0$it, " Hessians", cc0$nH, " converged", cc0$conv, " final max grad", cc0$mg, " time", tc0, "s\n")
# 4. RE Hessian at the mode: eigenvalues
ob$fn(ob$par); pm <- env$last.par.best; Hr <- Hfun(pm); ev <- eigen(Hr, symmetric = TRUE, only.values = TRUE)$values
cat("RE Hessian at the (stored-start) mode: eigenvalues min", min(ev), " max", max(ev), " condition", max(ev) / min(ev), " n < 1/sigma^2 (=", 1 / exp(2 * pm[names(pm) == "log_sigma_r"][1]), "):", sum(ev < 1 / exp(2 * P$log_sigma_r)), "\n")
# fixed-effect Hessian of the penalised fit (joint H at the penalised optimum, then Schur complement for the fixed effects)
m <- model_inputs("wcpo-bet"); po <- pen_obj(m); H <- po$he(po$par); H <- (H + t(H)) / 2; u <- which(names(po$par) == "rdev_y")
Hs <- H[-u, -u] - H[-u, u] %*% solve(H[u, u], H[u, -u]); Hs <- (Hs + t(Hs)) / 2; nmf <- opal:::.opal_expand_parameter_names(names(po$par))[-u]
for (nm in c("joint Hessian", "fixed-effect Schur complement", "fixed-effect block of joint H (rdev held)")) { X <- switch(nm, "joint Hessian" = H, "fixed-effect Schur complement" = Hs, H[-u, -u]); e <- eigen(X, symmetric = TRUE); cat(sprintf("%s: eigenvalues %.3g .. %.3g, condition %.3g\n", nm, min(e$values), max(e$values), max(e$values) / min(e$values)))
  if (nm != "joint Hessian") { k <- order(e$values)[1:5]; nn <- if (nm == "fixed-effect Schur complement" || TRUE) nmf; for (j in k) { l <- e$vectors[, j]; o <- order(-abs(l))[1:4]; cat(sprintf("  eig %.3g: %s\n", e$values[j], paste(sprintf("%s %.2f", nn[o], l[o]), collapse = ", "))) } } }
cat("penalised optimum (my fit) objective", po$fn(po$par), " max gr", max(abs(po$gr(po$par))), "\n")
