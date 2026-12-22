# Gemini B2: the reciprocal form of the harvest-rate cap against the form it replaces.
# ENGINE-SPEC section 5, R26 to R29, R53. Usage: OPAL=<opal checkout> Rscript --no-init-file cap.R
suppressMessages(library(RTMB))
lsa <- function(a, b) pmax(a, b) + log1p(exp(-abs(a - b)))
old <- function(h, eps) (1 - eps * lsa((1 - h) / eps, log(2)) + 1e-12) / (h + 1e-12)
new <- function(h, eps) { hlim <- 1 - eps * log(2); 1 / (1 + eps * lsa(0, (h / hlim - 1) / eps)) }
cat("1. The factor, and the largest rate after the cap (hmax x cap)\n")
for (eps in c(0.001, 0.02)) {
  h <- c(0.5, 0.6, 0.7, 0.8, 0.9, 0.95, 0.96, 0.98, 0.99, 0.995, 1, 1.005, 1.01, 1.02, 1.05, 1.2, 2, 10)
  cat("eps", eps, " hlim", 1 - eps * log(2), "\n")
  print(data.frame(hmax = h, cut_old = signif(1 - old(h, eps), 3), cut_new = signif(1 - new(h, eps), 3),
    rate_old = h * old(h, eps), rate_new = h * new(h, eps), new_minus_old = signif(h * (new(h, eps) - old(h, eps)), 3)), row.names = FALSE, digits = 7)
  g <- seq(0, 5, 1e-5); d <- g * (new(g, eps) - old(g, eps)); i <- which.max(abs(d))
  cat(sprintf("largest difference of the rate %.3g at hmax %.4f\n", d[i], g[i]))
}
cat("\n2. First hmax at which the factor differs from 1 by more than ...\n")
for (sharp in c(1000, 50, 20)) for (tol in c(1e-16, 1e-10, 1e-6)) {
  g <- seq(0, 1, 1e-5); cat(sprintf("sharpness %4d, %g: %.3f\n", sharp, tol, g[which(1 - new(g, 1 / sharp) > tol)[1]])) }
cat("\n3. Small and large rates: factor, and 1 - hmax x cap (the share that survives)\n")
for (sharp in c(1000, 50, 20)) for (h in c(0, 1e-13, 1e-10, 0.5, 1, 1e13, 1e17, 1e200))
  cat(sprintf("sharpness %4d hmax %6.0e  old %.8g  new %.8g  survives %.4g\n", sharp, h, old(h, 1 / sharp), new(h, 1 / sharp), 1 - h * new(h, 1 / sharp)))
set.seed(1)
neg <- function(s, eps) sum(replicate(500, { N <- exp(rnorm(10)); S <- runif(10); S <- S / max(S) * runif(1, 0.5, 1)
  H <- s * S; min(N * (1 - H * new(max(H), eps))) <= 0 }))
cat("\n4. States of 500 with a number at or below 0 after the event\n")
for (sharp in c(1000, 50, 20)) for (s in c(1, 1e13, 1e200)) cat("sharpness", sharp, "hmax up to", s, ":", neg(s, 1 / sharp), "\n")
cat("\n5. On the tape: sum(1 - H * cap) for three ages, value, gradient on log hmax, central difference\n")
for (sharp in c(1000, 20)) for (h in c(0, 1e-13, 0.99, 1.2, 1e13, 1e200)) { eps <- 1 / sharp
  f <- function(p) { H <- p$x * c(0.2, 0.7, 1) * max(h, 1e-300); hm <- max(H)
    sum(1 - H / (1 + eps * RTMB::logspace_add(0, (hm / (1 - eps * log(2)) - 1) / eps))) }
  o <- MakeADFun(f, list(x = 1), silent = TRUE)
  cat(sprintf("sharpness %4d hmax %6.0e  %.7g  %.4g  %.4g\n", sharp, h, o$fn(1), o$gr(1), (o$fn(1 + 1e-6) - o$fn(1 - 1e-6)) / 2e-6)) }

cat("\n6. The walk of 4.2 with the new form against opal_model() (three bundled models, start values)\n")
suppressMessages(pkgload::load_all(Sys.getenv("OPAL"), quiet = TRUE)); options(warn = -1)
walk <- function(nm, d, p, m, b0 = 0) {
  p$log_B0 <- p$log_B0 + b0
  r <- RTMB::MakeADFun(function(q) opal_model(q, d), p, map = m, silent = TRUE)$report()
  n <- d$n_year; ns <- d$n_season; A <- d$n_age; C <- d$catch_obs_ysf
  M <- if (length(d$M) == A) d$M else r$M_a; Sel <- r$sel_fya; W <- r$weight_fya_mod
  sr <- exp(p$log_sigma_r); spawn <- r$spawning_potential_a; h <- exp(p$log_h); B0 <- exp(p$log_B0)
  surv <- cumprod(c(1, exp(-M[-A]))); surv[A] <- surv[A] / (1 - exp(-M[A])); R0 <- B0 / sum(spawn * surv)
  al <- 4 * h * R0 / (5 * h - 1); be <- B0 * (1 - h) / (5 * h - 1)
  b <- if (is.null(d$bias_adj_y)) rep(1, n) else d$bias_adj_y; fy <- d$first_yr_catch - d$first_yr + 1
  rec <- function(S, rr, b) al * S / (be + S) * exp(rr - b * 0.5 * sr^2)
  N <- r$number_ysa[1, 1, ]; SB <- sum(N * spawn); NN <- array(0, c(n + 1, ns, A)); ca <- array(0, c(d$n_fishery, n, A)); hs <- caps <- NULL; mn <- Inf
  for (y in 1:n) {
    for (s in 1:ns) { NN[y, s, ] <- N; f <- which(C[y, s, ] > 0)
      if (y >= fy && length(f)) {
        w <- t(sapply(f, function(j) if (d$catch_units_f[j] == 1) W[j, y, ] else rep(1, A))); S <- matrix(Sel[f, y, ], length(f))
        u <- C[y, s, f] / (colSums(t(S * w) * N) + 1e-6); H <- colSums(u * S); k <- new(max(H), 0.001); hs <- c(hs, max(H)); caps <- c(caps, k)
        ca[f, y, ] <- ca[f, y, ] + u * k * S * rep(N, each = length(f)); N <- N * (1 - H * k) }
      N <- N * exp(-M / ns) }
    N <- c(0, N[1:(A - 2)], N[A - 1] + N[A]); SB <- c(SB, sum(N * spawn)); N[1] <- rec(SB[y + 1], p$rdev_y[y], b[y]); mn <- min(mn, N) }
  NN[n + 1, 1, ] <- N; rel <- function(a, b) { i <- b != 0; max(abs(a - b)[i] / abs(b)[i]) }
  cat(sprintf("%-13s log B0 %+.0f: hmax %.2g to %.3g, factors that are not 1: %d of %d, smallest number %.2g", nm, b0, min(hs), max(hs), sum(caps != 1), length(caps), mn))
  if (b0 == 0) cat(sprintf("\n   relative difference: SB %.1e, numbers %.1e, catch at age %.1e", rel(SB, r$spawning_biomass_y), rel(NN, r$number_ysa), rel(ca, r$catch_pred_fya)))
  cat("\n")
}
e <- new.env(); for (x in list.files(file.path(Sys.getenv("OPAL"), "data"), full.names = TRUE)) load(x, e)
q <- opaka_quickstart_inputs()
for (b0 in c(0, -3)) { walk("opakapaka", q$data, q$parameters, q$map, b0)
  walk("io_yft", e$io_yft_data, e$io_yft_parameters, e$io_yft_map, b0)
  walk("opal_baseline", e$opal_baseline_data, e$opal_baseline_parameters, e$opal_baseline_map, b0) }
