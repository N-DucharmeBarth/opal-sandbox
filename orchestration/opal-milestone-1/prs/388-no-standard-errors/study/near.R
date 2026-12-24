# Q1 of #388, the region the threshold choice rests on. Points pushed off the
# optimum in 8 random directions (seeds 1-8), scaled to reach a distance of
# about 0.003, 0.01, 0.03 and 0.06: no refits, one Hessian each.
# Run: Rscript --no-init-file near.R <out folder> <model>
suppressMessages(pkgload::load_all("/home/user/opal", quiet = TRUE))
q <- function(x) suppressWarnings(suppressMessages(x))
a <- commandArgs(TRUE); out <- a[1]; m <- a[2]
cases <- "/home/user/opal-sandbox/case-studies"
# A point `p` of the fit `x`: distance, held parameters and standard errors.
at <- function(x, obj, p) {
  g <- as.vector(obj$gr(p)); H <- as.matrix(.opal_fit_hessian(obj, p))
  held <- .opal_kkt_held(p, g, x$bounds$lower, x$bounds$upper)
  f <- !held
  pd <- isTRUE(tryCatch(.opal_hessian_pd(H[f, f, drop = FALSE])$positive, error = function(e) FALSE))
  se <- rep(NA_real_, length(p))
  if (pd) se[f] <- suppressWarnings(sqrt(diag(solve(H[f, f, drop = FALSE]))))
  report <- structure(list(gradient.fixed = g), opal_hessian = H)
  d <- if (pd) .opal_estimates_distance(list(fit = list(opt = list(par = p)), bounds = x$bounds),
                                        report)$distance else NA_real_
  list(p = p, se = se, held = sum(held), pd = pd, dist = d, grad = max(abs(g[f])))
}
show <- function(label, z, ref) {
  k <- ref$free
  r <- z$se[k] / ref$se[k]; r <- r[is.finite(r)]
  cat(sprintf("%-14s %-22s grad %8.2g | %s | held %d | dist %8.2g | true %8.2g | se %s\n",
    m, label, z$grad, if (z$pd) "PD    " else "not PD", z$held, z$dist,
    max(abs(z$p - ref$p)[k] / ref$se[k]),
    if (length(r)) sprintf("%.3g-%.3g (%d%% >1.1x off)", min(r), max(r),
                           round(100 * mean(r > 1.1 | r < 1 / 1.1))) else "-"))
  flush(stdout())
}
get <- function(n) { e <- new.env(); utils::data(list = n, package = "opal", envir = e); e[[n]] }
ext <- function(f) q(opal_read(system.file("extdata", f, package = "opal")))
stored <- function(case, file = paste0(case, "-opal-fits.rds")) {
  readRDS(file.path(cases, case, "vignettes/data", file))
}

x <- switch(m,
  `io-yft-age` = ext("io_yft_age_sf_fit.rds"),
  baseline = q(opal_fit(opal_build(opal_obj(get("opal_baseline_data"), get("opal_baseline_parameters"),
    get("opal_baseline_map"), bounds = get("opal_baseline_bounds"))), check = FALSE)),
  { p <- strsplit(m, ":")[[1]]; stored(p[1])[[p[2]]] })
obj <- q(opal_rtmb(x, fresh = TRUE))
lower <- x$bounds$lower; upper <- x$bounds$upper
best <- x$fit$opt$par
for (i in 1:5) {
  g <- as.vector(obj$gr(best)); H <- as.matrix(.opal_fit_hessian(obj, best))
  f <- !.opal_kkt_held(best, g, lower, upper)
  if (max(abs(g[f])) < 1e-7) break
  new <- best; new[f] <- pmin(pmax(best[f] - solve(H[f, f], g[f]), lower[f]), upper[f])
  if (!isTRUE(obj$fn(new) <= obj$fn(best) + 1e-6)) break
  best <- new
}
ref <- at(x, obj, best); k <- is.finite(ref$se)
for (target in c(0.003, 0.01, 0.03, 0.06)) {
  ratios <- dist <- numeric(); notpd <- 0L
  for (seed in 1:8) {
    set.seed(seed)
    z <- rnorm(sum(k))
    p <- best
    p[k] <- pmin(pmax(best[k] + target / max(abs(z)) * ref$se[k] * z, lower[k]), upper[k])
    a <- at(x, obj, p)
    if (!a$pd) { notpd <- notpd + 1L; next }
    ratios <- c(ratios, (a$se / ref$se)[k & is.finite(a$se)]); dist <- c(dist, a$dist)
    cat(sprintf("%-12s target %5.3f seed %d dist %.4f se %.4f-%.4f\n", m, target, seed, a$dist,
                min(a$se[k] / ref$se[k], na.rm = TRUE), max(a$se[k] / ref$se[k], na.rm = TRUE)))
    flush(stdout())
  }
  if (length(ratios)) cat(sprintf(
    "SUMMARY %-12s target %5.3f: dist %.4f-%.4f | worst %.3f / %.3f | 95%% %.3f-%.3f | >5%% off %.2f%% | >10%% off %.2f%% | not PD %d of 8\n",
    m, target, min(dist), max(dist), min(ratios), max(ratios), quantile(ratios, 0.025),
    quantile(ratios, 0.975), 100 * mean(ratios > 1.05 | ratios < 1 / 1.05),
    100 * mean(ratios > 1.1 | ratios < 1 / 1.1), notpd))
  else cat(sprintf("SUMMARY %-12s target %5.3f: not PD 8 of 8\n", m, target))
  flush(stdout())
}
