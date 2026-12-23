# Task 2: draws path. Per-draw MSY (copy of opal_msy()'s per-draw body), Hessian-based draws.
args <- commandArgs(FALSE); src <- sub("--file=", "", args[grep("--file=", args)])
source(file.path(dirname(src), "common.R")); use_lib("dev")   # unmodified dev
set.seed(20261217)
x <- stored_fit(); par <- x$fit$opt$par; d <- x$data
H <- readRDS(file.path(OUT, "hessian.rds"))$H
ev <- eigen(H, symmetric = TRUE); stopifnot(all(ev$values > 0))
cat("Hessian min/max eigenvalue:", min(ev$values), max(ev$values), "\n")
Sigma <- ev$vectors %*% (t(ev$vectors) / ev$values)       # solve(H)
Lc <- t(chol((Sigma + t(Sigma)) / 2))
obj <- opal_rtmb(x, fresh = TRUE)
# fleet weights: share of the last 40 time steps' catch (numbers), a stated, arbitrary choice
fw <- apply(d$catch_obs_ysf[(d$n_year - 39):d$n_year, , , drop = FALSE], 3, sum); fw <- fw / sum(fw)
cat("fleet weights >0.01:", paste(which(fw > 0.01), round(fw[fw > 0.01], 3), collapse = "; "), "\n")
year <- d$n_year; u_max <- 1; grid_size <- 201L
msy_from_report <- function(report, fleet_weights = fw) {
  sel <- matrix(report$sel_fya[, year, ], d$n_fishery, d$n_age)
  weight <- matrix(report$weight_fya_mod[, year, ], d$n_fishery, d$n_age)
  eq <- function(u) opal:::.opal_equilibrium(u, fleet_weights, sel, weight, report$M_a,
    report$spawning_potential_a, report$alpha, report$beta, d$n_season)
  grid <- seq(0, u_max, length.out = grid_size)
  yield <- vapply(grid, function(u) eq(u)$yield, numeric(1))
  peaks <- which(yield > 0 & yield >= c(-Inf, head(yield, -1L)) & yield >= c(tail(yield, -1L), -Inf))
  cand <- c(0, u_max, vapply(peaks, function(j) optimise(function(u) -eq(u)$yield,
    c(grid[max(1L, j - 1L)], grid[min(grid_size, j + 1L)]), tol = 1e-9)$minimum, numeric(1)))
  u <- cand[which.max(vapply(cand, function(u) eq(u)$yield, numeric(1)))]
  st <- eq(u); terminal <- tail(report$spawning_biomass_y, 1L)
  c(msy = st$yield, b_msy = st$spawning, r_msy = st$recruitment, u_msy = u,
    depletion_msy = st$spawning / report$B0, terminal_b_bmsy = terminal / st$spawning,
    terminal_b = terminal, b0 = report$B0, upper = abs(u - u_max) < 1e-7)
}
# the MLE point
t_mle <- system.time(rep_mle <- obj$report(par))[["elapsed"]]
t_msy_mle <- system.time(mle <- msy_from_report(rep_mle))[["elapsed"]]
cat(sprintf("MLE: report %.3fs, MSY search %.3fs\n", t_mle, t_msy_mle)); print(round(mle, 4))
run_draws <- function(n) {
  Z <- matrix(rnorm(n * length(par)), n); draws <- sweep(Z %*% t(Lc), 2, par, "+")
  colnames(draws) <- names(par)
  tt <- system.time({
    sb <- matrix(NA_real_, n, d$n_year + 1); dep <- sb; out <- matrix(NA_real_, n, length(mle))
    for (i in seq_len(n)) {
      rp <- obj$report(draws[i, ]); out[i, ] <- msy_from_report(rp)
      sb[i, ] <- rp$spawning_biomass_y; dep[i, ] <- rp$static_depletion_y
    }
  })[["elapsed"]]
  colnames(out) <- names(mle)
  list(n = n, sec = tt, out = out, sb = sb, dep = dep)
}
r200 <- run_draws(200); cat(sprintf("200 draws: %.1fs (%.3fs/draw)\n", r200$sec, r200$sec / 200))
r1000 <- run_draws(1000); cat(sprintf("1000 draws: %.1fs (%.3fs/draw)\n", r1000$sec, r1000$sec / 1000))
summ <- function(r) {
  o <- as.data.frame(r$out)
  q <- function(v) c(mean = mean(v), sd = sd(v), q05 = unname(quantile(v, .05)), q50 = median(v), q95 = unname(quantile(v, .95)))
  tab <- rbind(msy = q(o$msy), b_msy = q(o$b_msy), u_msy = q(o$u_msy), terminal_b_bmsy = q(o$terminal_b_bmsy))
  list(table = tab, p_below = mean(o$terminal_b_bmsy < 1), n_upper = sum(o$upper > 0),
       n_nonfinite = sum(!is.finite(o$terminal_b_bmsy)))
}
s200 <- summ(r200); s1000 <- summ(r1000)
print(round(s1000$table, 4)); cat("P(B<Bmsy) 200:", s200$p_below, " 1000:", s1000$p_below, "\n")
# delta-method SEs vs draw SDs for a few years (stock series)
ob <- sdreport(obj, par.fixed = par, hessian.fixed = H, getReportCovariance = FALSE)
sdv <- summary(ob, "report"); nm <- rownames(sdv)
yrs <- c(1, 64, 128, 192, 256, 257)
cmp <- do.call(rbind, lapply(yrs, function(y) {
  i1 <- which(nm == "spawning_biomass_y")[y]; i2 <- which(nm == "static_depletion_y")[y]
  data.frame(index = y, sb_mle = sdv[i1, 1], sb_delta_se = sdv[i1, 2], sb_draw_sd = sd(r1000$sb[, y]),
    sb_draw_mean = mean(r1000$sb[, y]), dep_delta_se = sdv[i2, 2], dep_draw_sd = sd(r1000$dep[, y]))
}))
cmp$ratio_sb <- cmp$sb_draw_sd / cmp$sb_delta_se; cmp$ratio_dep <- cmp$dep_draw_sd / cmp$dep_delta_se
print(cmp)
saveRDS(list(mle = mle, t_mle = t_mle, t_msy_mle = t_msy_mle, fw = fw, r200 = r200[c("n", "sec")],
  r1000 = r1000[c("n", "sec")], s200 = s200, s1000 = s1000, cmp = cmp,
  draws_out = r1000$out, sb_sd = apply(r1000$sb, 2, sd), dep_sd = apply(r1000$dep, 2, sd),
  delta_sb_se = sdv[nm == "spawning_biomass_y", 2], delta_dep_se = sdv[nm == "static_depletion_y", 2]),
  file.path(OUT, "02-draws-path.rds"))
