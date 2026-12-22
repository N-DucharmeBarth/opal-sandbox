# Combine the Hessian columns, take a Newton step with backtracking, write the next state. env: S3_STAGE, FROM, IT, NW
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
STAGE <- as.integer(Sys.getenv("S3_STAGE", "3")); IT <- Sys.getenv("IT", "1"); NW <- as.integer(Sys.getenv("NW", "3")); FROM <- Sys.getenv("FROM")
st <- stage_setup(STAGE); { Mx <- st$M; if (st$sig_free) Mx$log_sigma_r <- NULL; p3_set_fixed(st$P, Mx) }
s <- readRDS(FROM); th <- s$par; obj0 <- st_obj(st); names(th) <- names(obj0$par); b <- st_bounds(st, obj0); n <- length(th)
ps <- lapply(seq_len(NW), function(w) readRDS(file.path(OUT, sprintf("35-H-it%s-w%d.rds", IT, w)))); H <- matrix(NA_real_, n, n); for (p in ps) H[, p$cols] <- p$H
g <- ps[[1]]$g0; f <- ps[[1]]$f0; H <- (H + t(H)) / 2
free <- !((th <= b$lower + 1e-8 & g > 0) | (th >= b$upper - 1e-8 & g < 0)); ev <- eigen(H[free, free], symmetric = TRUE)$values
cat(sprintf("it %s: f %.6f, max|g| %.4g; outer Hessian (free %d) eig %.4g .. %.4g, positive definite: %s\n", IT, f, max(abs(g[free])), sum(free), min(ev), max(ev), all(ev > 0)))
Hf <- H[free, free]; e <- eigen(Hf, symmetric = TRUE); lamH <- pmax(abs(e$values), 1e-3 * max(abs(e$values)))   # |H| if indefinite
gf <- (t(e$vectors) %*% g[free])[, 1]
# Levenberg-Marquardt: p = -V (lam + mu)^-1 V'g, mu chosen so that the largest parameter change is at most DELTA
step_for <- function(delta) { f_ <- function(mu) { pf <- -(e$vectors %*% (gf / (lamH + mu)))[, 1]; max(abs(pf)) }
  mu <- if (f_(0) <= delta) 0 else uniroot(function(m) f_(m) - delta, c(0, 1e6), tol = 1e-8)$root; p <- numeric(n); p[free] <- -(e$vectors %*% (gf / (lamH + mu)))[, 1]; list(p = p, mu = mu) }
pst <- obj0$env$parList(par = s$full); obj <- st_obj(st, P = pst); ok <- FALSE
for (delta in c(1, 0.3, 0.1, 0.03, 0.01)) { sp <- step_for(delta); thn <- pmin(pmax(th + sp$p, b$lower), b$upper); fn1 <- tryCatch(obj$fn(thn), error = function(e) NaN)
  cat(sprintf("  trust radius %.3g (mu %.3g): f %.6f (%.3e), predicted %.3e\n", delta, sp$mu, fn1, fn1 - f, sum(g * sp$p) + 0.5 * sum(sp$p * (H %*% sp$p)))); flush.console()
  if (is.finite(fn1) && fn1 < f) { ok <- TRUE; a <- delta; break } }
if (!ok) { cat("no decrease\n"); thn <- th; fn1 <- f }
g1 <- obj$gr(thn); gp <- proj_grad(g1, thn, b); cat(sprintf("after step: f %.6f, max|g| %.4g\n", fn1, max(abs(gp))))
saveRDS(list(par = thn, full = obj$env$last.par.best, f = fn1, g = g1, maxgr = max(abs(gp)), H = H, H_eig = ev, step = a, it = IT), file.path(OUT, sprintf("35-state-it%s.rds", IT)))
