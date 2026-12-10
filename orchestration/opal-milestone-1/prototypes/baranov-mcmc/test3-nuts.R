# Test 3: NUTS with SparseNUTS::sample_snuts(), one catch method per process.
# Same data, seed, chains, warm-up and iterations for every method; dense
# metric from the mode's Hessian (sample_snuts optimises first). Records:
# divergences, max-treedepth hits, R-hat / ESS of SSB terminal, depletion,
# log_R0 and sel_a50[1], time per effective sample, and the catch (Newton)
# residual at every saved draw, at every warm-up draw and at a sample of all
# gradient evaluations (the leapfrog points, warm-up included).
# Rscript --no-init-file test3-nuts.R baranov_k3 [chains] [warmup] [samples]
# NUTS_METRIC=stan for Stan's diagonal adaptation (section 5 B2)
# NUTS_CORES=4 runs the chains in parallel; gradient calls are then counted
# from the sampler's leapfrog counts and the leapfrog points are not logged.
source(file.path(dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)))), "setup.R"))
suppressPackageStartupMessages({library(SparseNUTS); library(posterior)})

args <- commandArgs(TRUE)
meth <- args[1]
chains <- as.integer(args[2] %||% 4L); nwarm <- as.integer(args[3] %||% 500L)
nsamp <- as.integer(args[4] %||% 500L)
tag <- Sys.getenv("NUTS_TAG", "")
seed <- 20261210L
ncores <- as.integer(Sys.getenv("NUTS_CORES", "1"))

dat <- shark_data()
cfg <- method_cfgs[[meth]]()
obj <- shark_obj(cfg, dat)

# log every gradient evaluation (the sampler's leapfrog points)
lg <- new.env(); lg$X <- matrix(NA_real_, 0, length(obj$par)); lg$buf <- list(); lg$n <- 0L
gr0 <- obj$gr
obj$gr <- function(x = obj$par, ...) {
  lg$n <- lg$n + 1L; lg$buf[[lg$n]] <- as.numeric(x)
  gr0(x, ...)
}

# metric: "dense" (default; SNUTS dense metric from the mode's Hessian, no
# Stan metric adaptation) or "stan" (Stan's own diagonal adaptation, no
# Hessian: the set-up where parameter scales matter, brief section 5 B2).
metric <- Sys.getenv("NUTS_METRIC", "dense")
init <- "random"
if (metric == "stan") {
  # same starting points for every variant of a model: its reference mode
  # (Baranov k = 3; estimated F CV 0.05 centred) + N(0, inverse Hessian)
  est_f <- identical(cfg$catch, "estf")
  md <- readRDS(file.path(proto_dir, "cache", if (est_f) "mode-estf05_c.rds" else "mode-baranov_k3.rds"))
  set.seed(seed)
  L <- t(chol(solve(md$H)))
  init <- lapply(seq_len(chains), function(i) {
    x <- as.numeric(md$par + L %*% rnorm(length(md$par)))
    if (isTRUE(cfg$scaled)) { sc <- scale_info(); x <- (x - unlist(sc$m)) / unlist(sc$s) }
    if (est_f && isTRUE(cfg$f_nc)) {      # centred -> non-centred coordinates
      cc <- make_estf_config(cfg$catch_cv, FALSE)
      p <- relist_par(x, par0_for(cc), cfg_est(cc))
      p$F_dev <- sweep(p$F_dev, 2, p$log_Fbar) / exp(p$log_sigma_F)
      x <- unlist(p[names(p)[names(p) %in% cfg_est(cfg)]], use.names = FALSE)
    }
    x
  })
}
t0 <- proc.time()[["elapsed"]]
fit <- sample_snuts(obj, num_samples = nsamp, num_warmup = nwarm, chains = chains,
                    cores = ncores, seed = seed,
                    globals = if (ncores > 1) mget(ls(globalenv()), globalenv()) else NULL, metric = metric, init = init,
                    print = FALSE, refresh = 0)
wall <- proc.time()[["elapsed"]] - t0
# keep the raw fit outside the repository (scratch), before any post-processing
fit_dir <- Sys.getenv("NUTS_FIT_DIR", tempdir())
saveRDS(list(fit = fit, G = do.call(rbind, lg$buf), wall = wall),
        file.path(fit_dir, sprintf("fit-%s-%s%s.rds", meth, metric, tag)))

post_all <- extract_samples(fit, inc_warmup = TRUE)
sp_all <- extract_sampler_params(fit, inc_warmup = TRUE)
post <- extract_samples(fit)
sp <- extract_sampler_params(fit)
nm <- fit$par_names

# derived quantities and residual at every draw (warm-up included)
X <- as.matrix(post_all[, seq_along(nm)])
D <- t(apply(X, 1, point_diag, cfg = cfg, dat = dat))
draws <- data.frame(method = meth, chain = sp_all$chain, iter = sp_all$iteration,
                    warmup = sp_all$iteration <= nwarm,
                    divergent = sp_all$divergent__, treedepth = sp_all$treedepth__,
                    n_leapfrog = sp_all$n_leapfrog__, stepsize = sp_all$stepsize__,
                    D)
mp <- lapply(seq_len(nrow(X)), function(i) to_par(X[i, ], cfg))
draws$log_R0 <- vapply(mp, function(p) p$log_R0, 0)
draws$sel_a50_1 <- vapply(mp, function(p) p$sel_a50[1], 0)
# leapfrog points: thin to at most 3000
G <- do.call(rbind, lg$buf)
# gradient calls include sample_snuts' optimisation (small share)
if (ncores > 1 || is.null(G)) {
  n_grad <- sum(sp_all$n_leapfrog__)
  DG <- matrix(NA_real_, 1, 5, dimnames = list(NULL, c("nll", "cres", "fmax", "ssbT", "dep")))
} else {
  n_grad <- nrow(G)
  set.seed(1); keep <- sort(sample(nrow(G), min(nrow(G), 3000)))
  DG <- t(apply(G[keep, , drop = FALSE], 1, point_diag, cfg = cfg, dat = dat))
}

samp <- draws[!draws$warmup, ]
arr <- function(v) matrix(v, ncol = chains)         # iterations x chains
diag_q <- function(v) c(rhat = rhat(arr(v)), ess_bulk = ess_bulk(arr(v)), ess_tail = ess_tail(arr(v)))
qs <- c("ssbT", "dep", "log_R0", "sel_a50_1")
mon <- sapply(qs, function(q) diag_q(samp[[q]]))
cres_frac <- function(v) c(gt1e6 = mean(!is.finite(v) | v > 1e-6), gt1e3 = mean(!is.finite(v) | v > 1e-3),
                           max = max(v, na.rm = TRUE), nonfinite = mean(!is.finite(v)))
mx <- as.numeric(fit$max_treedepth %||% 10)
t_total <- sum(fit$timing$time.total)
summ <- data.frame(
  test = "3-nuts", case = sprintf("%dx(%d+%d) %s%s", chains, nwarm, nsamp, metric, tag), method = meth,
  npar = length(obj$par),
  divergent_samp = sum(samp$divergent), divergent_warm = sum(draws$divergent[draws$warmup]),
  treedepth_hits = sum(samp$treedepth >= mx), mean_leapfrog = mean(samp$n_leapfrog),
  stepsize = mean(samp$stepsize),
  rhat_max_all = max(fit$monitor$rhat, na.rm = TRUE), ess_bulk_min_all = min(fit$monitor$ess_bulk, na.rm = TRUE),
  rhat_ssbT = mon["rhat", "ssbT"], ess_ssbT = mon["ess_bulk", "ssbT"],
  rhat_dep = mon["rhat", "dep"], ess_dep = mon["ess_bulk", "dep"],
  rhat_logR0 = mon["rhat", "log_R0"], ess_logR0 = mon["ess_bulk", "log_R0"],
  rhat_sel = mon["rhat", "sel_a50_1"], ess_sel = mon["ess_bulk", "sel_a50_1"],
  time_sampler_s = t_total, wall_s = wall, n_grad = n_grad,
  s_per_ess_min = t_total / min(fit$monitor$ess_bulk, na.rm = TRUE),
  s_per_ess_dep = t_total / mon["ess_bulk", "dep"],
  ms_per_grad = 1000 * t_total / n_grad,
  cres_samp = I(list(NULL)))
summ$cres_samp <- NULL
add <- function(prefix, v) { r <- cres_frac(v); names(r) <- paste0(prefix, "_", names(r)); r }
summ <- cbind(summ, t(add("samp", samp$cres)), t(add("warm", draws$cres[draws$warmup])),
              t(add("leap", DG[, "cres"])))
summ$dep_mean <- mean(samp$dep); summ$dep_q05 <- quantile(samp$dep, 0.05); summ$dep_q95 <- quantile(samp$dep, 0.95)
summ$ssbT_mean <- mean(samp$ssbT); summ$ssbT_q05 <- quantile(samp$ssbT, 0.05); summ$ssbT_q95 <- quantile(samp$ssbT, 0.95)
summ$Fmax_leap_q99 <- quantile(DG[, "fmax"], 0.99, na.rm = TRUE)
print(t(summ))
out <- file.path(proto_dir, "cache")
saveRDS(list(summ = summ, draws = draws, leap = data.frame(DG), monitor = fit$monitor,
             timing = fit$timing), file.path(out, sprintf("nuts-%s%s%s.rds", meth, if (metric == "dense") "" else paste0("-", metric), tag)))
write.csv(summ, file.path(out, sprintf("nuts-%s%s%s.csv", meth, if (metric == "dense") "" else paste0("-", metric), tag)), row.names = FALSE)
