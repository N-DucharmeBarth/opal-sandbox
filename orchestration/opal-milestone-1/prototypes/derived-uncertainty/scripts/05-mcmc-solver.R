# MCMC follow-up: NUTS draws (solver switch off), then the in-model solver per draw vs opal_msy()'s grid.
args <- commandArgs(FALSE); src <- sub("--file=", "", args[grep("--file=", args)])
source(file.path(dirname(src), "common.R")); use_lib("local")
x <- stored_fit(); d <- x$data; par <- x$fit$opt$par; n <- d$n_age; yr <- d$n_year
r2 <- readRDS(file.path(OUT, "02-draws-path.rds")); fw <- r2$fw; u_mle <- r2$mle[["u_msy"]]
H <- readRDS(file.path(OUT, "hessian.rds"))$H; Sigma <- solve(H); Sigma <- (Sigma + t(Sigma)) / 2
mk <- function(switch, start = 0.05, umax = 1) { xx <- x
  if (switch) { xx$data$msy_switch <- 1; xx$data$msy_fleet_weights <- fw; xx$data$msy_start <- start
    xx$data$msy_nsteps <- 6; xx$data$msy_deriv <- "ad"; xx$data$msy_u_max <- umax }
  opal:::.opal_obj_make_runtime(xx) }
res <- list()
# ---- 1. sample (switch off)
o_off <- mk(0)
draws_file <- file.path(OUT, "05-draws.rds")
if (file.exists(draws_file)) { dd <- readRDS(draws_file); draws <- dd$draws; res$sample_sec <- dd$sec } else {
  t <- system.time(f <- SparseNUTS::sample_snuts(o_off, num_samples = 250, num_warmup = 250, chains = 2, cores = 2,
     init = "last.par.best", metric = "dense", skip_optimization = FALSE, Qinv = Sigma, seed = 20261217,
     refresh = 0, print = FALSE))[["elapsed"]]
  smp <- f$samples; dm <- dim(smp); cat("samples dim:", dm, "\n")
  vn <- dimnames(smp)[[3]]; keep <- match(names(par), vn)
  if (anyNA(keep)) keep <- seq_along(par)  # SparseNUTS names columns like par; fall back to order
  draws <- do.call(rbind, lapply(seq_len(dm[2]), function(ch) smp[, ch, keep]))
  colnames(draws) <- names(par); res$sample_sec <- t
  res$diag <- tryCatch(f$monitor[, c("Rhat", "ess_bulk")], error = function(e) NULL)
  saveRDS(list(draws = draws, sec = t, diag = res$diag, sampler_params = tryCatch(f$sampler_params, error = function(e) NULL)), draws_file)
}
cat(sprintf("%d draws, sampling %.0fs\n", nrow(draws), res$sample_sec))
if (!is.null(res$diag)) cat("max Rhat", max(res$diag[, 1], na.rm = TRUE), " min ess_bulk", min(res$diag[, 2], na.rm = TRUE), "\n")
# ---- 2. objective/gradient identical with switch on/off at a few draws
o_on <- mk(1, 0.05)
idx <- c(1, 100, 250, 400, 500)[seq_len(min(5, nrow(draws)))]
res$identity <- t(sapply(idx, function(i) c(draw = i, fn_diff = o_off$fn(draws[i, ]) - o_on$fn(draws[i, ]),
  gr_maxdiff = max(abs(o_off$gr(draws[i, ]) - o_on$gr(draws[i, ]))))))
print(res$identity)
# ---- 3. per-draw: solver (two starts) and grid
sel_eq <- function(rp, fleet_weights = fw) {
  sel <- matrix(rp$sel_fya[, yr, ], d$n_fishery, n); w <- matrix(rp$weight_fya_mod[, yr, ], d$n_fishery, n)
  eq <- function(u) opal:::.opal_equilibrium(u, fleet_weights, sel, w, rp$M_a, rp$spawning_potential_a, rp$alpha, rp$beta, d$n_season)
  g <- seq(0, 1, length.out = 201); y <- vapply(g, function(u) eq(u)$yield, numeric(1))
  pk <- which(y > 0 & y >= c(-Inf, head(y, -1)) & y >= c(tail(y, -1), -Inf))
  cand <- c(0, 1, vapply(pk, function(j) optimise(function(u) -eq(u)$yield, c(g[max(1, j - 1)], g[min(201, j + 1)]), tol = 1e-9)$minimum, numeric(1)))
  u <- cand[which.max(vapply(cand, function(u) eq(u)$yield, numeric(1)))]; st <- eq(u)
  c(msy = st$yield, u = u, b_msy = st$spawning, tb = tail(rp$spawning_biomass_y, 1) / st$spawning, at_bound = as.numeric(u >= 1 - 1e-7))
}
nd <- nrow(draws)
t_off <- system.time(for (i in seq_len(nd)) o_off$report(draws[i, ]))[["elapsed"]]
t_grid <- system.time(G <- t(sapply(seq_len(nd), function(i) sel_eq(o_off$report(draws[i, ])))))[["elapsed"]] - t_off
res$time <- c(report_off_per_draw = t_off / nd, grid_per_draw = t_grid / nd)
run_solver <- function(start) {
  o <- mk(1, start); tt <- system.time(R <- t(sapply(seq_len(nd), function(i) { rp <- o$report(draws[i, ])
    c(msy = rp$msy_msy, u = rp$msy_u, b_msy = rp$msy_bmsy, tb = rp$msy_terminal_b_bmsy, resid = rp$msy_resid) })))[["elapsed"]]
  list(R = R, per_draw = tt / nd) }
sol <- list(fixed_0.05 = run_solver(0.05), mle_start = run_solver(u_mle))
res$time[["report_on_per_draw_0.05"]] <- sol$fixed_0.05$per_draw; res$time[["report_on_per_draw_mle"]] <- sol$mle_start$per_draw
print(res$time)
summ <- function(v) c(mean = mean(v), sd = sd(v), q05 = unname(quantile(v, .05)), q50 = median(v), q95 = unname(quantile(v, .95)))
tabs <- list(grid = rbind(msy = summ(G[, "msy"]), u_msy = summ(G[, "u"]), tb_bmsy = summ(G[, "tb"])))
res$flags <- list(); res$agree <- list()
for (nm in names(sol)) { R <- sol[[nm]]$R
  conv <- R[, "resid"] < 1e-6; clamped <- R[, "u"] >= 1 - 1e-8 | R[, "u"] <= 1e-4 + 1e-8
  rel <- function(a, b) abs(a / b - 1)
  res$flags[[nm]] <- c(nonconverged = sum(!conv), clamped = sum(clamped), nonfinite = sum(!is.finite(R[, "msy"])),
                        grid_at_bound = sum(G[, "at_bound"] > 0))
  ok <- is.finite(R[, "msy"])
  res$agree[[nm]] <- c(max_rel_msy = max(rel(R[ok, "msy"], G[ok, "msy"])), max_rel_u = max(rel(R[ok, "u"], G[ok, "u"])),
     share_msy_gt1e6 = mean(rel(R[ok, "msy"], G[ok, "msy"]) > 1e-6), share_u_gt1e6 = mean(rel(R[ok, "u"], G[ok, "u"]) > 1e-6),
     max_rel_tb = max(rel(R[ok, "tb"], G[ok, "tb"])), median_rel_u = median(rel(R[ok, "u"], G[ok, "u"])))
  tabs[[nm]] <- rbind(msy = summ(R[, "msy"]), u_msy = summ(R[, "u"]), tb_bmsy = summ(R[, "tb"]))
  res$pbelow <- c(res$pbelow, setNames(mean(R[, "tb"] < 1), nm)) }
res$pbelow[["grid"]] <- mean(G[, "tb"] < 1)
res$tabs <- tabs; print(res$flags); print(res$agree); print(tabs); print(res$pbelow)
res$draws_sb_cor <- NULL
saveRDS(c(res, list(G = G, sol = lapply(sol, `[[`, "R"))), file.path(OUT, "05-mcmc-solver.rds"))
