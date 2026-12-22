# Task 3: in-model Newton MSY solver (local engine copy, data switch msy_switch).
args <- commandArgs(FALSE); src <- sub("--file=", "", args[grep("--file=", args)])
source(file.path(dirname(src), "common.R")); use_lib("local")
x <- stored_fit(); d <- x$data; par <- x$fit$opt$par; n <- d$n_age
H <- readRDS(file.path(OUT, "hessian.rds"))$H
r2 <- readRDS(file.path(OUT, "02-draws-path.rds")); fw <- r2$fw; mle_grid <- r2$mle
res <- list()
build <- function(switch = 1, start = 0.05, nsteps = 6, deriv = "ad") {
  xx <- x
  if (switch) { xx$data$msy_switch <- 1; xx$data$msy_fleet_weights <- fw
    xx$data$msy_start <- start; xx$data$msy_nsteps <- nsteps; xx$data$msy_deriv <- deriv }
  tape <- system.time(o <- opal:::.opal_obj_make_runtime(xx))[["elapsed"]]
  list(o = o, tape = tape)
}
bench <- function(o) {  # mean of 3 blocks (fn: 2000 calls, gr: 300 calls), fixed-effect point
  blk <- function(f, k) median(replicate(3, system.time(for (i in 1:k) f(par))[["elapsed"]] / k)) * 1e3
  c(fn_ms = blk(o$fn, 2000), gr_ms = blk(o$gr, 300)) }
rep_msy <- function(o, label) {
  t <- system.time(s <- sdreport(o, par.fixed = par, hessian.fixed = H, getReportCovariance = FALSE))[["elapsed"]]
  sm <- summary(s, "report"); k <- sm[grep("^msy_", rownames(sm)), , drop = FALSE]
  list(sd_sec = t, est = k[, 1], se = k[, 2])
}
# ---- 1. switch off vs on: cost per evaluation, tape, sdreport
off <- build(0); on <- build(1)
b_off <- bench(off$o); b_on <- bench(on$o)
cat(sprintf("tape off %.1fs on %.1fs; fn ms %.3f/%.3f; gr ms %.2f/%.2f\n", off$tape, on$tape, b_off[1], b_on[1], b_off[2], b_on[2]))
res$cost <- data.frame(switch = c("off", "on"), tape_sec = c(off$tape, on$tape),
  fn_ms = c(b_off[1], b_on[1]), gr_ms = c(b_off[2], b_on[2]),
  fn_identical = c(NA, identical(off$o$fn(par), on$o$fn(par))),
  gr_maxdiff = c(NA, max(abs(off$o$gr(par) - on$o$gr(par)))))
s_off <- system.time(sdreport(off$o, par.fixed = par, hessian.fixed = H, getReportCovariance = FALSE))[["elapsed"]]
base <- rep_msy(on$o, "ad"); res$sdrep_sec <- c(off = s_off, on = base$sd_sec)
# ---- 2. agreement with opal_msy()'s grid at the MLE (copy in 02)
names_map <- c(msy_msy = "msy", msy_bmsy = "b_msy", msy_rmsy = "r_msy", msy_u = "u_msy", msy_terminal_b_bmsy = "terminal_b_bmsy")
res$agreement <- data.frame(quantity = names(names_map), newton = unname(base$est[names(names_map)]),
  grid = unname(mle_grid[names_map]))
res$agreement$rel_diff <- res$agreement$newton / res$agreement$grid - 1
print(res$cost); print(res$agreement)
# ---- 3. delta SE vs draws SD
dr <- r2$draws_out
res$se <- data.frame(quantity = names(names_map), delta_se = unname(base$se[names(names_map)]),
  draws_sd = apply(dr[, names_map], 2, sd))
res$se$ratio_draw_over_delta <- res$se$draws_sd / res$se$delta_se
print(res$se)
# ---- 4. steps and start (in-model)
grid <- expand.grid(start = c(0.02, 0.05, 0.2, 0.3), nsteps = c(2, 3, 4, 6, 10))
sens <- do.call(rbind, lapply(seq_len(nrow(grid)), function(i) {
  # evaluate the solver at the MLE without a 20 s retape: plain tapes on the MLE report
  NULL }))
# plain-R evaluation of the same solver at the MLE (same code path, numeric inputs)
obj_dev <- on$o; rp <- obj_dev$report(par)
yr <- d$n_year
sel <- matrix(rp$sel_fya[, yr, ], d$n_fishery, n); w <- matrix(rp$weight_fya_mod[, yr, ], d$n_fishery, n)
rest <- c(colSums(fw * sel), colSums(fw * sel * w), rp$M_a, rp$spawning_potential_a, rp$alpha, rp$beta)
tp <- opal:::msy_derivative_tapes(c(0.1, rest), n, d$n_season)
u_true <- mle_grid[["u_msy"]]
sens <- cbind(grid, u = mapply(function(s0, k) opal:::msy_newton(rest, n, d$n_season, s0, k, "ad", tp), grid$start, grid$nsteps))
sens$abs_err_vs_grid <- abs(sens$u - u_true)
res$sens <- sens; print(reshape(sens[, c("start", "nsteps", "abs_err_vs_grid")], idvar = "start", timevar = "nsteps", direction = "wide"), digits = 3)
starts <- c(0.01, 0.02, 0.05, 0.1, 0.2, 0.3, 0.4, 0.5, 0.7)
res$basin <- data.frame(start = starts, u_6 = sapply(starts, function(s0) opal:::msy_newton(rest, n, d$n_season, s0, 6, "ad", tp)),
                        u_10 = sapply(starts, function(s0) opal:::msy_newton(rest, n, d$n_season, s0, 10, "ad", tp)))
print(res$basin)
# in-model: standard errors stable across steps/start (3 retapes)
inm <- list()
for (cfg in list(list(0.05, 3), list(0.05, 6), list(0.3, 6), list(0.05, 10))) {
  b <- build(1, cfg[[1]], cfg[[2]]); r <- rep_msy(b$o, "")
  inm[[length(inm) + 1]] <- data.frame(start = cfg[[1]], nsteps = cfg[[2]], u = r$est["msy_u"], se_u = r$se["msy_u"],
     msy = r$est["msy_msy"], se_msy = r$se["msy_msy"], se_tb = r$se["msy_terminal_b_bmsy"])
}
res$inmodel <- do.call(rbind, inm); rownames(res$inmodel) <- NULL; print(res$inmodel)
# ---- 5. central-difference variant in the model
cd <- build(1, 0.05, 6, "cd"); b_cd <- bench(cd$o); r_cd <- rep_msy(cd$o, "cd")
res$cd <- list(tape = cd$tape, fn_ms = b_cd[1], gr_ms = b_cd[2], est = r_cd$est, se = r_cd$se,
               max_rel_est_diff = max(abs(r_cd$est / base$est - 1)), max_rel_se_diff = max(abs(r_cd$se / base$se - 1)))
print(res$cd[c("tape", "fn_ms", "gr_ms", "max_rel_est_diff", "max_rel_se_diff")])
# ---- 6. failure modes (plain R, same solver; grid from opal's .opal_equilibrium)
hs <- c(0.25, 0.4, 0.6, 0.8, 0.9, 0.95, 0.99, 0.999)
B0 <- rp$B0
fail <- do.call(rbind, lapply(hs, function(h) {
  ui <- opal:::get_unfished_init(B0, h, rp$M_a, rp$spawning_potential_a)
  rst <- rest; rst[length(rst) - 1] <- ui$alpha; rst[length(rst)] <- ui$beta
  eq <- function(u) tryCatch(opal:::.opal_equilibrium(u, fw, sel, w, rp$M_a, rp$spawning_potential_a, ui$alpha, ui$beta, 1)$yield, error = function(e) NA_real_)
  g <- seq(0, 1, length.out = 401); y <- vapply(g, eq, numeric(1)); y[is.na(y)] <- 0
  u_grid <- g[which.max(y)]; refined <- optimise(function(u) -eq(u), c(max(0, u_grid - 0.0025), min(1, u_grid + 0.0025)), tol = 1e-10)$minimum
  nt <- function(s0, k) tryCatch(opal:::msy_newton(rst, n, 1, s0, k, "ad", tp), error = function(e) NA_real_)
  data.frame(h = h, u_grid = refined, at_bound = u_grid >= 0.9975, yield_flatness = (max(y) - y[g == 0.5 | abs(g - 0.5) < 1e-9][1]) / max(y),
    u_newton_s05_k6 = nt(0.05, 6), u_newton_s05_k12 = nt(0.05, 12), u_newton_s2_k12 = nt(0.2, 12))
}))
res$failure_h <- fail; print(fail, digits = 4)
# concentrated old-fish fleet: weights only on the fishery with the oldest selectivity peak
old_f <- which.max(apply(sel, 1, function(v) sum(v * seq_len(n)) / sum(v)))
fw_old <- numeric(d$n_fishery); fw_old[old_f] <- 1
sel_o <- sel; w_o <- w
rest_o <- c(colSums(fw_old * sel), colSums(fw_old * sel * w), rp$M_a, rp$spawning_potential_a, rp$alpha, rp$beta)
eq_o <- function(u) opal:::.opal_equilibrium(u, fw_old, sel, w, rp$M_a, rp$spawning_potential_a, rp$alpha, rp$beta, 1)$yield
g <- seq(0, 1, length.out = 401); y <- vapply(g, eq_o, numeric(1))
res$fleet_old <- list(fishery = old_f, u_grid = g[which.max(y)], newton = sapply(c(0.05, 0.2), function(s0) opal:::msy_newton(rest_o, n, 1, s0, 12, "ad", tp)))
print(res$fleet_old)
saveRDS(res, file.path(OUT, "03-newton-solver.rds"))
