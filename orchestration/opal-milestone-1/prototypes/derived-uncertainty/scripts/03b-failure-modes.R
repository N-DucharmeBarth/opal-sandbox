# Task 3 (cont.): failure modes of the Newton solver, plain R with the same tapes.
args <- commandArgs(FALSE); src <- sub("--file=", "", args[grep("--file=", args)])
source(file.path(dirname(src), "common.R")); use_lib("local")
x <- stored_fit(); d <- x$data; par <- x$fit$opt$par; n <- d$n_age; yr <- d$n_year
fw <- readRDS(file.path(OUT, "02-draws-path.rds"))$fw
rp <- opal_rtmb(x, fresh = TRUE)$report(par)
sel0 <- matrix(rp$sel_fya[, yr, ], d$n_fishery, n); w <- matrix(rp$weight_fya_mod[, yr, ], d$n_fishery, n)
mk <- function(scale = 1, h = NULL) {
  sel <- sel0 * scale; alpha <- rp$alpha; beta <- rp$beta
  if (!is.null(h)) { ui <- opal:::get_unfished_init(rp$B0, h, rp$M_a, rp$spawning_potential_a); alpha <- ui$alpha; beta <- ui$beta }
  list(sel = sel, alpha = alpha, beta = beta,
       rest = c(colSums(fw * sel), colSums(fw * sel * w), rp$M_a, rp$spawning_potential_a, alpha, beta))
}
tp <- opal:::msy_derivative_tapes(c(0.1, mk()$rest), n, 1)
run <- function(label, m) {
  eq <- function(u) tryCatch(opal:::.opal_equilibrium(u, fw, m$sel, w, rp$M_a, rp$spawning_potential_a, m$alpha, m$beta, 1)$yield, error = function(e) NA_real_)
  g <- seq(0, 1, length.out = 401); y <- vapply(g, eq, numeric(1)); y[is.na(y)] <- 0
  ug <- g[which.max(y)]
  nt <- function(s0, k) tryCatch(opal:::msy_newton(m$rest, n, 1, s0, k, "ad", tp), error = function(e) NA_real_)
  smax <- max(colSums(fw * m$sel))   # survival (1 - u * s_a) must stay >= 0: u < 1/smax
  data.frame(case = label, u_grid_in_0_1 = ug, grid_at_upper_bound = ug >= 0.9975, u_valid_below = 1 / smax,
    newton_s05_k6 = nt(0.05, 6), newton_s05_k20 = nt(0.05, 20), newton_s2_k20 = nt(0.2, 20))
}
out <- rbind(run("MLE", mk()), run("selectivity x0.5", mk(0.5)), run("selectivity x0.2", mk(0.2)),
             run("selectivity x0.05", mk(0.05)), run("steepness 0.21", mk(h = 0.21)),
             run("steepness 0.999", mk(h = 0.999)), run("steepness 0.999, sel x0.2", mk(0.2, 0.999)))
print(out, digits = 4); saveRDS(out, file.path(OUT, "03b-failure-modes.rds"))
