# Test 4: mitigation for Baranov's failure mode. Tests 1-2 show the truncated
# Newton solve is accurate wherever the catch is feasible; it fails (NaN)
# where the catch exceeds what the population can supply, for any k. The
# mitigation: a smooth cap on each Newton iterate of log F (softmin with
# log Fcap, sharpness s; inactive below the cap to ~exp(-s * distance)) and
# a lognormal penalty (CV 0.05) on the unmet catch, so the objective stays
# finite and pulls the sampler or optimiser back to feasible values.
# Evaluated at test 2's draws (same seed) for k = 3 and 6; gradients
# (taped objective) at every uniform draw.
# Rscript --no-init-file test4-mitigation.R
source(file.path(dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)))), "setup.R"))

dat <- shark_data()
ndraw <- as.integer(Sys.getenv("NDRAW", "500"))
FCAP <- 2; SHARP <- 10; CVPEN <- 0.05

pen_env <- new.env()
baranov_solve_cap <- function(N0, bio, cfg, Ct, k) {
  softmin <- function(x) log(FCAP) - log1p(exp(SHARP * (log(FCAP) - x))) / SHARP  # smooth min(x, log Fcap)
  nA <- cfg$nA; P <- cfg$P; sx <- cfg$ptab$sex; nF <- cfg$nF
  Mv <- rep(bio$M[sx], each = nA)
  S <- lapply(seq_len(nF), function(f) as.vector(bio$sel[[1]][[f]][, sx, drop = FALSE]))
  SW <- lapply(seq_len(nF), function(f) as.vector(bio$selw[[1]][[f]][, sx, drop = FALSE]))
  n0 <- as.vector(N0)
  Smat <- acbind(S)
  vb <- do.call(c, lapply(seq_len(nF), function(f) sum(SW[[f]] * n0 * exp(-0.5 * Mv))))
  x <- softmin(log(Ct / vb))
  lC <- log(Ct)
  for (it in seq_len(k)) {
    Fv <- exp(x)
    Z <- Mv + as.vector(kmul(Smat, mat(Fv, nF, 1L), cfg$atomic))
    eZ <- exp(-Z)
    Gz <- (1 - eZ) / Z
    Gp <- (eZ * (1 + Z) - 1) / Z^2
    B <- do.call(c, lapply(seq_len(nF), function(f) sum(SW[[f]] * n0 * Gz)))
    Q <- acbind(lapply(seq_len(nF), function(f) SW[[f]] * n0 * Gp))
    K <- kmul(t(Q), Smat, cfg$atomic)
    J <- diag(nF) + K * mat(rep(1 / B, nF) * rep(Fv, each = nF), nF, nF)
    r <- x + log(B) - lC
    x <- softmin(x - as.vector(solve(J, r)))
  }
  Fv <- exp(x)
  Z <- Mv + as.vector(kmul(Smat, mat(Fv, nF, 1L), cfg$atomic))
  Gz <- (1 - exp(-Z)) / Z
  pc <- do.call(c, lapply(seq_len(nF), function(f) Fv[f] * sum(SW[[f]] * n0 * Gz)))
  sdl <- sqrt(log(1 + CVPEN^2))
  pen_env$pen <- pen_env$pen - sum(dnorm(log(pc), log(Ct), sdl, log = TRUE))
  list(F = Fv, Z = Z, Gz = Gz, pc = pc, S = S, SW = SW)
}
run_catch_capped <- local({
  f <- run_catch
  e <- new.env(parent = globalenv()); e$baranov_solve <- baranov_solve_cap
  environment(f) <- e
  function(par, dat, cfg, report = FALSE) {
    pen_env$pen <- 0
    r <- f(par, dat, cfg, report)
    if (report) { r$nll <- r$nll + pen_env$pen; r } else r + pen_env$pen
  }
})
diag_cap <- function(x, cfg) {
  p <- to_par(x, cfg)
  r <- tryCatch(suppressWarnings(run_catch_capped(p, dat, cfg, report = TRUE)), error = function(e) NULL)
  if (is.null(r)) return(c(nll = NA, cres = NA, fmax = NA, dep = NA))
  c(nll = r$nll, cres = max(abs(r$cerr)), fmax = max(r$fmax),
    dep = r$ssb[cfg$nT] / biology(p, cfg)$S0)
}

# test 2's draws (same construction and seed as test2-residual-map.R)
md <- readRDS(file.path(proto_dir, "cache", "mode-baranov_k3.rds"))
set.seed(20261210)
L <- t(chol(solve(md$H)))
z <- matrix(rnorm(ndraw * length(md$par)), length(md$par))
nm <- names(md$par); lo <- hi <- md$par
lo[nm == "log_R0"] <- log(1000) - 2;  hi[nm == "log_R0"] <- log(1000) + 2
lo[nm == "rec_dev"] <- -1.8;           hi[nm == "rec_dev"] <- 1.8
lo[nm == "sel_a50"] <- 40;             hi[nm == "sel_a50"] <- 250
lo[nm == "sel_log_slope"] <- log(0.02); hi[nm == "sel_log_slope"] <- log(1)
lo[nm == "log_q"] <- md$par[nm == "log_q"] - 3; hi[nm == "log_q"] <- md$par[nm == "log_q"] + 3
draws <- list(mvn_x1 = t(md$par + L %*% z), mvn_x3 = t(md$par + 3 * L %*% z),
              uniform = t(sapply(seq_len(ndraw), function(i) runif(length(lo), lo, hi))))

rows <- list()
for (k in c(3L, 6L)) {
  cfg <- method_cfgs[[paste0("baranov_k", k)]]()
  plain <- run_catch(to_par(md$par, cfg), dat, cfg)
  capd <- run_catch_capped(to_par(md$par, cfg), dat, cfg)
  # the penalty is a constant where the catch is met: compare nll differences
  pen0 <- -cfg$nT * cfg$nF * dnorm(0, 0, sqrt(log(1 + CVPEN^2)), log = TRUE)
  obj <- MakeADFun(function(p) run_catch_capped(p, dat, cfg), par0_for(cfg),
                   map = shark_map(par0_for(cfg), cfg_est(cfg)), silent = TRUE)
  g_mode <- as.vector(obj$gr(md$par))
  for (dn in names(draws)) {
    D <- t(apply(draws[[dn]], 1, diag_cap, cfg = cfg))
    gfin <- if (dn == "uniform") mean(apply(draws[[dn]], 1, function(x)
      all(is.finite(tryCatch(obj$gr(x), error = function(e) NA))))) else NA
    cres <- ifelse(is.finite(D[, "cres"]), D[, "cres"], Inf)
    rows[[length(rows) + 1]] <- data.frame(test = "4-mitigation", case = dn,
      method = sprintf("baranov_k%d_cap%g", k, FCAP), n = nrow(D),
      frac_cres_gt_1e6 = mean(cres > 1e-6), frac_cres_gt_1e3 = mean(cres > 1e-3),
      frac_cres_gt_1e1 = mean(cres > 0.1), frac_nonfinite = mean(!is.finite(D[, "nll"])),
      frac_grad_finite = gfin, median_cres = median(cres),
      max_F_q99 = unname(quantile(D[, "fmax"], 0.99, na.rm = TRUE)),
      nll_shift_at_mode = capd - plain - pen0, maxgrad_at_mode = max(abs(g_mode)))
    cat(k, dn, "done\n")
  }
}
out <- do.call(rbind, rows)
print(out, digits = 3)
write.csv(out, file.path(proto_dir, "test4.csv"), row.names = FALSE)
