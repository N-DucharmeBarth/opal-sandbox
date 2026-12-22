# Claim 5: Laplace objective at the stored Laplace optimum theta* with the inner solve started at 0 and at the penalised
# deviations; dynamics at theta* with all deviations 0 (harvest rate, negative numbers). Also density of the random-effect
# Hessian at the optimum (claim 12).
source("00-common.R")
m <- io_pen(); re <- readRDS(file.path(IO, "02b-re-warm.rds")); th <- re$opt$par
p <- m$parameters; map <- m$map; map$log_sigma_r <- NULL   # sigma_R free as in the run
pen_rdev <- p$rdev_y
# joint (no random) object at theta*, deviations 0: dynamics diagnostics
p0 <- p; p0$rdev_y[] <- 0
dd <- m$data; dd$lf_switch <- 0L; dd$cpue_switch <- 0L   # dynamics only (with the compositions on, ddirmult stops on non-positive alpha)
oj <- RTMB::MakeADFun(func = cmb(opal_model, dd), parameters = p0, map = map, silent = TRUE)
ojf <- RTMB::MakeADFun(func = cmb(opal_model, m$data), parameters = p0, map = map, silent = TRUE)
nm <- names(oj$par); pj <- oj$par; for (k in unique(names(th))) pj[nm == k] <- th[names(th) == k]
pj[nm == "rdev_y"] <- 0
cat("full joint objective at theta*, rdev = 0:", tryCatch(format(ojf$fn(pj)), error = function(e) paste("error:", conditionMessage(e))), "\n")
r <- oj$report(pj); cat(sprintf("theta*, rdev = 0 (dynamics only): joint objective %s; max hrate_ysa %.3f; negative numbers %d; min spawning biomass %.4g; lp_penalty %.4g\n",
  format(oj$fn(pj)), max(r$hrate_ysa), sum(r$number_ysa < 0), min(r$spawning_biomass_y), r$lp_penalty))
pj2 <- pj; pj2[nm == "rdev_y"] <- pen_rdev; r2 <- oj$report(pj2)
cat(sprintf("theta*, penalised rdev (dynamics only): joint objective %.4f; full %.4f; max hrate_ysa %.3f; negatives %d\n", oj$fn(pj2), ojf$fn(pj2), max(r2$hrate_ysa), sum(r2$number_ysa < 0)))
# Laplace objective at theta*, inner start 0 and at the penalised deviations
for (st in c("zero", "penalised")) {
  pp <- p; pp$rdev_y[] <- if (st == "zero") 0 else pen_rdev
  t <- system.time({ob <- RTMB::MakeADFun(func = cmb(opal_model, m$data), parameters = pp, map = map, random = "rdev_y", silent = TRUE)
                    v <- tryCatch(ob$fn(th), error = function(e) conditionMessage(e))})[[3]]
  cat(sprintf("Laplace objective at theta*, inner start %s: %s (%.0f s incl. build)\n", st, format(v, digits = 12), t))
  if (st == "penalised") {
    t <- system.time(Hs <- ob$env$spHess(ob$env$last.par, random = TRUE))[[3]]
    n <- nrow(Hs); nnz <- Matrix::nnzero(Matrix::tril(Hs))
    cat(sprintf("random-effect Hessian at theta*, u-hat: n %d, non-zeros in lower triangle %d of %d (%.1f%%), %.0f s\n", n, nnz, n * (n + 1) / 2, 100 * nnz / (n * (n + 1) / 2), t))
    Hd <- as.matrix(Hs); Hd <- Hd + t(Hd) - diag(diag(Hd)); a <- abs(Hd) / sqrt(outer(diag(Hd), diag(Hd)))
    cat(sprintf("share of |correlation-scaled| entries above 1e-3: %.1f%%, above 1e-2: %.1f%%\n", 100 * mean(a > 1e-3), 100 * mean(a > 1e-2)))
  }
}
