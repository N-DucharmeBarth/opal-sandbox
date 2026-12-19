# P3a step 2: Laplace fit of WCPO bigeye, stage S3_STAGE (1: terminal rdev -> 0; 2: + flat par_sel fixed; 3: + sigma_R fixed 0.6), driver S3_DRIVER (d = nlminb scale 1/SE, default = unscaled).
# Warm start at the penalised fit (W). One CSV row per gradient call; checkpoint after each. Cap S3_CAP s.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
STAGE <- as.integer(Sys.getenv("S3_STAGE", "1")); DRV <- Sys.getenv("S3_DRIVER", "d"); CAP <- as.numeric(Sys.getenv("S3_CAP", "3600"))
TAG <- sprintf("31-stage%d-%s", STAGE, DRV)
st <- stage_setup(STAGE); { Mx <- st$M; if (st$sig_free) Mx$log_sigma_r <- NULL; p3_set_fixed(st$P, Mx) }; obj <- st_obj(st); th0 <- obj$par; b <- st_bounds(st, obj)
if (nzchar(Sys.getenv("S3_RESUME"))) { ck <- readRDS(Sys.getenv("S3_RESUME")); th0 <- ck$par; names(th0) <- names(obj$par); obj <- st_obj(st, P = obj$env$parList(par = ck$full)); TAG <- paste0(TAG, "-resumed"); cat("resuming from", Sys.getenv("S3_RESUME"), "at", ck$ng, "gradient calls\n") }
stopifnot(all(th0 >= b$lower - 1e-8 & th0 <= b$upper + 1e-8)); th0 <- pmin(pmax(th0, b$lower), b$upper)
se <- if (DRV %in% c("d", "e")) st_scale_se(st, obj) else NULL
cat(sprintf("%s: stage %d driver %s cap %.0f s; n outer %d, n random %d, terminal rdev fixed %d, par_sel fixed %s, sigma_R free %s; load %.2f\nSE range %s\n", TAG, STAGE, DRV, CAP, length(th0), length(obj$env$random), length(st$term), paste(st$dsel, collapse = ","), st$sig_free, load1(), paste(signif(range(se %||% NA), 3), collapse = " .. ")))
csv <- file.path(OUT, paste0(TAG, "-trajectory.csv")); unlink(csv)
t0 <- now(); ng <- 0L; nf <- 0L; lastf <- NA_real_; capped <- FALSE
chk <- function() if (now() - t0 > CAP) { capped <<- TRUE; stop("cap") }
fn <- function(p) { chk(); nf <<- nf + 1L; lastf <<- obj$fn(p); lastf }
gr <- function(p) { chk(); ng <<- ng + 1L; g <- obj$gr(p); gp <- proj_grad(g, p, b)
  row <- data.frame(ng = ng, nf = nf, sec = round(now() - t0, 1), objective_last_fn = lastf, objective_best = obj$env$value.best, maxgr = max(abs(g)), maxgr_proj = max(abs(gp)),
                    log_sigma_r = if (st$sig_free) p[names(p) == "log_sigma_r"] else log(0.6), load = load1(), rss_mb = round(rss_mb()))
  write.table(row, csv, sep = ",", row.names = FALSE, col.names = !file.exists(csv), append = file.exists(csv))
  saveRDS(list(par = p, full = obj$env$last.par.best, ng = ng, sec = now() - t0), file.path(OUT, paste0(TAG, "-checkpoint.rds")))
  cat(sprintf("%s gr %d fn %d %.0fs obj %.6f best %.6f maxgr %.3g proj %.3g sigma_R %.4f\n", TAG, ng, nf, now() - t0, lastf, obj$env$value.best, max(abs(g)), max(abs(gp)), exp(row$log_sigma_r))); flush.console(); g }
ctl <- list(iter.max = 500, eval.max = 1000, trace = 1)
# driver (e): projected quasi-Newton, BFGS on the Hessian started at the Schur complement of the penalised joint Hessian (curvature of the same parameters), backtracking line search
quasi_newton <- function(th, lower, upper, maxit = 200L) {
  n <- length(th); nm <- names(th); ix <- which(nm != "log_sigma_r")
  po <- st_pen_obj(st); Hj <- po$he(po$par); Hj <- (Hj + t(Hj)) / 2; u <- which(names(po$par) == "rdev_y")
  S <- Hj[-u, -u] - Hj[-u, u] %*% solve(Hj[u, u], Hj[u, -u]); S <- (S + t(S)) / 2
  H <- diag(100, n); H[ix, ix] <- S; ev <- eigen(H, symmetric = TRUE); ev$values <- pmax(ev$values, 1e-3 * max(ev$values) * 1e-3, 1e-6); H <- ev$vectors %*% (ev$values * t(ev$vectors))
  cat(sprintf("(e) initial Hessian eig %.3g .. %.3g\n", min(ev$values), max(ev$values)))
  f <- fn(th); g <- gr(th)
  for (it in seq_len(maxit)) {
    act <- (th <= lower + 1e-10 & g > 0) | (th >= upper - 1e-10 & g < 0); free <- !act
    if (max(abs(g[free])) < 1e-3) { cat("(e) projected gradient < 1e-3\n"); break }
    p <- numeric(n); p[free] <- -solve(H[free, free], g[free])
    a <- 1; if (any(p != 0)) { amax <- min(c(Inf, ifelse(p > 0, (upper - th) / p, ifelse(p < 0, (lower - th) / p, Inf))[free & p != 0])); a <- min(1, max(amax, 0) ) ; if (!is.finite(a) || a <= 0) a <- 1 }
    ok <- FALSE
    for (ls in 1:8) { thn <- pmin(pmax(th + a * p, lower), upper); fnw <- tryCatch(fn(thn), error = function(e) NaN)
      if (is.finite(fnw) && fnw <= f + 1e-4 * sum(g * (thn - th))) { ok <- TRUE; break }; a <- a / 2 }
    if (!ok) { cat("(e) line search failed\n"); break }
    gn <- gr(thn); s <- thn - th; y <- gn - g; sHs <- sum(s * (H %*% s)); ys <- sum(y * s)
    if (ys < 0.2 * sHs) { th_ <- 0.8 * sHs / (sHs - ys); y <- th_ * y + (1 - th_) * (H %*% s)[, 1]; ys <- sum(y * s) }
    Hs <- (H %*% s)[, 1]; H <- H - tcrossprod(Hs) / sHs + tcrossprod(y) / ys
    cat(sprintf("(e) it %d step %.3g f %.6f -> %.6f\n", it, a, f, fnw)); th <- thn; f <- fnw; g <- gn; flush.console()
  }
  list(par = th, objective = f, convergence = 0L, iterations = it, evaluations = c(nf, ng), message = "quasi-Newton end", gradient = g)
}
o <- tryCatch(if (DRV == "e") quasi_newton(th0, b$lower, b$upper) else NULL, error = function(e) conditionMessage(e))
if (is.null(o)) o <- tryCatch(if (DRV == "d") nlminb(th0, fn, gr, lower = b$lower, upper = b$upper, scale = 1 / se, control = ctl) else nlminb(th0, fn, gr, lower = b$lower, upper = b$upper, control = ctl), error = function(e) conditionMessage(e))
fin <- is.list(o); sec <- now() - t0
cat("finished:", fin, " capped:", capped, " sec", sec, " gradient calls", ng, " fn calls", nf, "\n"); if (fin) print(o[c("objective", "convergence", "iterations", "evaluations", "message")]) else print(o)
par <- if (fin) o$par else readRDS(file.path(OUT, paste0(TAG, "-checkpoint.rds")))$par
saveRDS(list(stage = STAGE, driver = DRV, finished = fin, capped = capped, sec = sec, iterations = if (fin) o$iterations else NA, convergence = if (fin) o$convergence else NA,
             message = if (fin) o$message else o, objective = if (fin) o$objective else lastf, par = par, full = obj$env$last.par.best, ng = ng, nf = nf, load_end = load1(), hwm_mb = hwm_mb(),
             names = names(th0), bounds = b, se_scale = se), file.path(OUT, paste0(TAG, ".rds")))
