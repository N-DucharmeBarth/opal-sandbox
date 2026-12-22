# Collect everything into output/11-summary.rds / 11-summary.md-tables and the figure inputs. Run when the machine is idle.
source("/home/user/wt-w/orchestration/opal-engine-study/w-wcpo-levers/scripts/11-common.R")
S <- list()
pen <- readRDS(file.path(OUT, "11-pen-summary.rds")); P <- pen$parameters
# penalised fit: projected gradient, quantities (the stored SC22 fit is the same point: objective 4087.164083, sigma_R 0.6 fixed)
po <- pen_obj(P, M0); th <- po$par; g <- po$gr(th); nm <- opal:::.opal_expand_parameter_names(names(th)); bb <- opal_baseline_bounds
atb <- (th <= bb$lower + 1e-8 & g > 0) | (th >= bb$upper - 1e-8 & g < 0); gproj <- g; gproj[atb] <- 0
S$pen <- list(objective = po$fn(th), maxgr_raw = max(abs(g)), maxgr_proj = max(abs(gproj)), n_at_bound = sum(th <= bb$lower + 1e-8 | th >= bb$upper - 1e-8), at_bound = nm[th <= bb$lower + 1e-8 | th >= bb$upper - 1e-8], sec = pen$sec)
rp <- po$report(th); S$pen$B0 <- rp$B0; S$pen$sigma_R <- rp$sigma_r; S$pen$terminal_ssb <- tail(rp$spawning_biomass_y, 1); S$pen$depletion <- S$pen$terminal_ssb / rp$B0
msy_at <- function(rep) { d <- D0; catch <- apply(d$catch_obs_ysf, 3, sum, na.rm = TRUE); fw <- catch / sum(catch); year <- d$n_year
  sel <- matrix(rep$sel_fya[, year, ], d$n_fishery, d$n_age); weight <- matrix(rep$weight_fya_mod[, year, ], d$n_fishery, d$n_age)
  eq <- function(u) opal:::.opal_equilibrium(u, fw, sel, weight, rep$M_a, rep$spawning_potential_a, rep$alpha, rep$beta, d$n_season)
  grid <- seq(0, 1, length.out = 201); y <- vapply(grid, function(u) eq(u)$yield, numeric(1)); k <- which.max(y)
  um <- optimise(function(u) -eq(u)$yield, grid[c(max(1, k - 1), min(201, k + 1))], tol = 1e-9)$minimum; s <- eq(um)
  c(msy = s$yield, b_msy = s$spawning, u_msy = um, terminal_b_bmsy = tail(rep$spawning_biomass_y, 1) / s$spawning) }
S$pen$msy <- msy_at(rp)
# trajectories
d <- read.csv(file.path(OUT, "11-laplace-d-trajectory.csv")); dd <- read.csv(file.path(OUT, "11-default-driver-trajectory.csv"))
S$traj_d <- d; S$traj_default <- dd; def <- readRDS(file.path(OUT, "11-default-driver.rds"))
dp <- if (file.exists(file.path(OUT, "11-laplace-dprime-trajectory.csv"))) read.csv(file.path(OUT, "11-laplace-dprime-trajectory.csv")) else NULL; S$traj_dprime <- dp
# distance of the default driver's end point from attempt-1's last iterate, in SE units (SE = sqrt diag of the inverse joint Hessian of the penalised fit)
obj <- re_obj(P); se <- scale_se(P, obj); ck <- readRDS(file.path(OUT, "11-laplace-d-attempt1-checkpoint.rds")); pd_end <- readRDS(file.path(OUT, "11-default-driver-checkpoint.rds"))$par
S$dist_default_to_d_end <- list(max_se = max(abs(pd_end - ck$par) / se), median_se = median(abs(pd_end - ck$par) / se), n_gt_1se = sum(abs(pd_end - ck$par) / se > 1), obj_default = tail(dd$objective_best, 1), obj_d_end = tail(d$objective_best, 1))
S$dist_d_end_to_pen <- list(max_se = max(abs(ck$par - obj$par) / se), n_gt_1se = sum(abs(ck$par - obj$par) / se > 1), names = opal:::.opal_expand_parameter_names(names(obj$par))[order(-abs(ck$par - obj$par) / se)[1:6]], vals = sort(abs(ck$par - obj$par) / se, decreasing = TRUE)[1:6])
S$se <- se
saveRDS(S, file.path(OUT, "11-summary-raw.rds")); str(S[c("pen", "dist_default_to_d_end", "dist_d_end_to_pen")])
