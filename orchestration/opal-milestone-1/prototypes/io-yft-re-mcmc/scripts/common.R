# Summaries shared by tasks 1-3. Quantities: B0, R0, terminal depletion (static, step n+1),
# recruitment deviations (years 1, 64, 128, 192, 256 + mean), MSY quantities via opal_msy().
fleet_weights <- function(fit) { d <- fit$data; n <- dim(d$catch_obs_ysf)[1]
  w <- apply(d$catch_obs_ysf[(n - 39):n, , , drop = FALSE], 3, sum, na.rm = TRUE); w / sum(w) }
rdev_idx <- c(1, 64, 128, 192, 256)
# point summary from a parameter vector (fixed-effect fit: object$env$last.par.best)
quantities <- function(fit, obj, par) {
  rep <- obj$report(par); pl <- obj$env$parList(par = par)
  c(B0 = rep$B0, R0 = rep$R0, sigma_r = rep$sigma_r,
    depl_term = tail(rep$static_depletion_y, 1), dyn_depl_term = tail(rep$dynamic_depletion_y, 1),
    SB_term = tail(rep$spawning_biomass_y, 1),
    setNames(pl$rdev_y[rdev_idx], paste0("rdev_", rdev_idx)), rdev_mean = mean(pl$rdev_y),
    rdev_sd = sd(pl$rdev_y))
}
msy_at <- function(fit, obj, par, fw, grid_size = 201L) {
  rep <- obj$report(par); d <- fit$data; year <- d$n_year
  sel <- matrix(rep$sel_fya[, year, ], d$n_fishery, d$n_age); weight <- matrix(rep$weight_fya_mod[, year, ], d$n_fishery, d$n_age)
  eq <- function(u) opal:::.opal_equilibrium(u, fw, sel, weight, rep$M_a, rep$spawning_potential_a, rep$alpha, rep$beta, d$n_season)
  grid <- seq(0, 1, length.out = grid_size); y <- vapply(grid, function(u) eq(u)$yield, numeric(1))
  pk <- which(y > 0 & y >= c(-Inf, head(y, -1)) & y >= c(tail(y, -1), -Inf))
  cand <- c(0, 1, vapply(pk, function(j) optimise(function(u) -eq(u)$yield, c(grid[max(1, j - 1)], grid[min(grid_size, j + 1)]), tol = 1e-9)$minimum, numeric(1)))
  u <- cand[which.max(vapply(cand, function(u) eq(u)$yield, numeric(1)))]; s <- eq(u)
  c(msy = s$yield, b_msy = s$spawning, u_msy = u, r_msy = s$recruitment,
    term_b_bmsy = tail(rep$spawning_biomass_y, 1) / s$spawning)
}
qs <- function(x) { x <- x[is.finite(x)]; c(mean = mean(x), sd = sd(x), q05 = unname(quantile(x, .05)), q50 = unname(quantile(x, .5)), q95 = unname(quantile(x, .95)), n = length(x)) }
