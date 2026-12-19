# Finite-difference Hessian of the Laplace gradient, columns split over NW worker processes (embarrassingly parallel).
# env: S3_STAGE, FROM (state rds with $par and $full), IT, W (1..NW), NW
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
STAGE <- as.integer(Sys.getenv("S3_STAGE", "3")); IT <- Sys.getenv("IT", "1"); W_ <- as.integer(Sys.getenv("W", "1")); NW <- as.integer(Sys.getenv("NW", "3")); FROM <- Sys.getenv("FROM")
st <- stage_setup(STAGE); { Mx <- st$M; if (st$sig_free) Mx$log_sigma_r <- NULL; p3_set_fixed(st$P, Mx) }
s <- readRDS(FROM); th <- s$par; obj0 <- st_obj(st); names(th) <- names(obj0$par); pl <- obj0$env$parList(par = s$full); obj <- st_obj(st, P = pl); b <- st_bounds(st, obj)
n <- length(th); t0 <- now(); f0 <- obj$fn(th); g0 <- obj$gr(th); cat(sprintf("worker %d/%d it %s: f %.6f max|g| %.4g [%.0f s]\n", W_, NW, IT, f0, max(abs(g0)), now() - t0))
hh <- if (nzchar(Sys.getenv("HSTEP"))) rep(as.numeric(Sys.getenv("HSTEP")), length(th)) else pmax(1e-4, 1e-4 * abs(th)); cols <- which((seq_len(n) - 1L) %% NW == (W_ - 1L)); H <- matrix(NA_real_, n, length(cols))
CENTRAL <- Sys.getenv("CENTRAL", "0") == "1"
for (k in seq_along(cols)) { i <- cols[k]; tp <- th; tp[i] <- tp[i] + hh[i]; if (tp[i] > b$upper[i]) { tp[i] <- th[i] - hh[i]; sg <- -1 } else sg <- 1
  if (CENTRAL && th[i] - hh[i] >= b$lower[i] && th[i] + hh[i] <= b$upper[i]) { tm <- th; tm[i] <- tm[i] - hh[i]; tp <- th; tp[i] <- tp[i] + hh[i]; obj$fn(tp); gp_ <- obj$gr(tp); obj$fn(tm); gm_ <- obj$gr(tm); H[, k] <- (gp_ - gm_) / (2 * hh[i]) }
  else { obj$fn(tp); gi <- obj$gr(tp); H[, k] <- (gi - g0) / (sg * hh[i]) }
  cat(sprintf("  column %d [%.0f s]\n", i, now() - t0)); flush.console() }
saveRDS(list(cols = cols, H = H, g0 = g0, f0 = f0, th = th), file.path(OUT, sprintf("35-H-it%s-w%d.rds", IT, W_)))
