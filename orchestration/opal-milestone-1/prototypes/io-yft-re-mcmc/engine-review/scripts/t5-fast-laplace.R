# Bounded experiment (not a refit by the measured route): Laplace fit from the same warm start as 02b with
# (1) inner solve by chord Newton on the cached Cholesky factor (one Hessian per objective call),
# (2) outer optimiser preconditioned by the fixed-effect covariance of the penalised fit. Stops at 40 gradient calls.
source("/home/user/work/s/00-setup.R"); suppressPackageStartupMessages(library(Matrix))
O <- "/home/user/work/s/out"; w <- readRDS(file.path(O, "02b-re-warm.rds")); sdr <- readRDS(file.path(O, "02b-re-warm-sd.rds"))
fx <- readRDS(file.path(O, "01-fit-fixed.rds"))$fit; objf <- opal_rtmb(fx, fresh = TRUE); pl <- objf$env$parList(par = objf$env$last.par.best); rm(objf)
x <- suppressMessages(opal_obj(suppressWarnings(opal_setup(make_cfg_re()))))
for (n in intersect(names(pl), names(x$parameters))) if (length(pl[[n]]) == length(x$parameters[[n]])) x$parameters[[n]] <- pl[[n]]
x$parameters$log_sigma_r <- log(0.6)
obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = x$random, silent = TRUE)
env <- obj$env; r <- env$random; n <- length(r); th0 <- obj$par
Hj <- readRDS("/home/user/work/out/t1-H.rds"); V <- solve(Hj$H); fixj <- which(Hj$names != "rdev_y")
S <- diag(0.1^2, length(th0)); ix <- which(names(th0) != "log_sigma_r"); S[ix, ix] <- V[fixj, fixj]; L <- t(chol(S))
st <- new.env(); st$p <- env$last.par; st$p[-r] <- th0; st$R <- NULL; st$nH <- 0; st$nf <- 0; st$ng <- 0; st$trace <- NULL; st$best <- Inf; t00 <- proc.time()[[3]]
Hfun <- function(p) { st$nH <- st$nH + 1; as.matrix(forceSymmetric(env$spHess(p, random = TRUE), "L")) }
pdchol <- function(H) { lam <- 0; repeat { R <- tryCatch(chol(H + diag(lam, nrow(H))), error = function(e) NULL); if (!is.null(R)) return(R); lam <- if (lam == 0) 1e-2 * mean(diag(H)) else 10 * lam } }
lap <- function(th) { p <- st$pbest %||% st$p; p[-r] <- th
  if (is.null(st$R)) st$R <- pdchol(Hfun(p))
  R <- st$R; since <- 0; fresh <- FALSE; fc <- as.numeric(env$f(p, order = 0)); if (!is.finite(fc)) return(NaN)
  for (it in 1:500) { g <- env$f(p, order = 1)[r]; mg <- max(abs(g)); if (!is.finite(mg)) return(NaN); if (mg < 1e-8) break
    d <- -backsolve(R, forwardsolve(t(R), g)); t <- 1; ok <- FALSE
    while (t > 1e-3) { q <- p; q[r] <- p[r] + t * d; fq <- as.numeric(env$f(q, order = 0)); if (is.finite(fq) && fq <= fc + 1e-4 * t * sum(g * d)) { ok <- TRUE; break }; t <- t / 2 }
    if (ok) { p <- q; fc <- fq; since <- since + 1 }
    if (!ok && (fresh || mg < 1e-6)) break                                   # at rounding level of the joint objective
    fresh <- FALSE
    if (!ok || t < 1 || since >= 12) { R <- pdchol(Hfun(p)); since <- 0; fresh <- TRUE }   # damped or slow: refresh the factor (true Newton step next)
  }
  Rn <- tryCatch(chol(Hfun(p)), error = function(e) NULL); if (is.null(Rn)) return(NaN)
  g <- env$f(p, order = 1)[r]; q <- p; q[r] <- p[r] - backsolve(Rn, forwardsolve(t(Rn), g)); if (isTRUE(as.numeric(env$f(q, order = 0)) <= fc)) p <- q
  v <- as.numeric(env$f(p, order = 0)) + sum(log(diag(Rn))) - 0.5 * n * log(2 * pi)
  st$plast <- p; st$Rlast <- Rn; if (is.finite(v) && v < st$best) { st$best <- v; st$pbest <- p; st$R <- Rn }
  v }
fn <- function(z) { st$nf <- st$nf + 1; lap(th0 + as.numeric(L %*% z)) }
gr <- function(z) { th <- th0 + as.numeric(L %*% z); st$ng <- st$ng + 1
  if (is.null(st$plast) || any(st$plast[-r] != th)) lap(th)
  env$last.par.best[] <- st$plast; env$last.par[] <- st$plast; env$value.best <- Inf
  g <- as.numeric(obj$gr(th)); el <- proc.time()[[3]] - t00
  st$trace <- rbind(st$trace, c(ng = st$ng, nf = st$nf, nH = st$nH, sec = el, best = st$best, maxgr = max(abs(g)), log_sigma_r = th[names(th0) == "log_sigma_r"]))
  cat(sprintf("gr %d fn %d H %d  %.0f s  best %.4f  maxgr %.3g  sigma_r %.4f\n", st$ng, st$nf, st$nH, el, st$best, max(abs(g)), exp(th[names(th0) == "log_sigma_r"]))); flush.console()
  if (st$ng >= 25) stop("budget") 
  as.numeric(t(L) %*% g) }
o <- tryCatch(nlminb(rep(0, length(th0)), fn, gr, control = list(iter.max = 200, eval.max = 400)), error = function(e) conditionMessage(e))
thb <- st$pbest[-r]; sef <- sqrt(diag(sdr$sd$cov.fixed))
cat("result:", if (is.list(o)) paste(o$message, o$iterations) else o, " best", st$best, " reference 12429.2609; max |theta - ref| / SE:", max(abs(thb - w$opt$par) / sef), " sigma_r", exp(thb[2]), "\n")
saveRDS(list(trace = st$trace, best = st$best, par = thb, o = o), "/home/user/work/out/t5-fast-laplace.rds")
# quiet single-call timings of the current route for the baseline
reset <- function(p) { env$last.par.best[] <- p; env$last.par[] <- p; env$value.best <- Inf }
full <- sdr$par; th <- w$opt$par; set.seed(3); z <- rnorm(length(th)); p2 <- th + 0.3 * sef * z
tH <- sapply(1:3, function(i) { p <- full; p[r] <- p[r] + rnorm(n, 0, 1e-4); system.time(env$spHess(p, random = TRUE))[[3]] })
reset(full); tf <- system.time(obj$fn(p2))[[3]]; tg <- system.time(obj$gr(p2))[[3]]
reset(full); tf1 <- system.time(obj$fn(th + 0.03 * sef * z))[[3]]
cat("quiet: spHess s", tH, "; TMB fn at 0.3 SE step", tf, "s; gr after it", tg, "s; fn at 0.03 SE step", tf1, "s\n")
saveRDS(list(trace = st$trace, best = st$best, par = thb, o = o, quiet = list(spHess = tH, fn = tf, gr = tg, fn_small = tf1)), "/home/user/work/out/t5-fast-laplace.rds")
