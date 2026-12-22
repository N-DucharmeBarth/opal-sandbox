# Step 7: simulation with recursive process error (purpose "full"), refit of one simulated data set, OSA on a subset.
# Rscript 07-simulate.R <model>   (opaka default)
args <- commandArgs(TRUE); model <- if (length(args)) args[1] else "opaka"
.libPaths(c("/home/user/lib-proto", .libPaths()))
A <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a"
source(file.path(A, "common.R"))
set_compress(FALSE)
set.seed(123)
options(opal.proto.purpose = "full")
inp <- state_inputs(model, "random", log_sigma_N = log(0.1), init_sd = 0.3)
o <- state_obj(inp, FALSE)   # joint object: states are parameters (no simref), so report() and simulate() take them as given
n_row <- inp$data$n_year * inp$data$n_season + 1L; n_age <- inp$data$n_age
par0 <- o$par
logN_idx <- grep("^logN", names(o$par))  # column-major [n_row, n_age]
# the mode of the random effects is irrelevant: states are drawn recursively from the model's own prior hooks
draw <- function(par_full, truth_fixed = NULL) {
  logN <- matrix(par_full[logN_idx], n_row, n_age)
  for (k in seq_len(n_row)) {
    pf <- par_full; pf[logN_idx] <- logN
    rep <- o$report(pf)
    logN[k, ] <- rnorm(n_age, rep$mu_ta[k, ], rep$sd_ta[k, ])
  }
  logN
}
t_sim <- system.time(logN <- draw(par0))[3]
par_true <- par0; par_true[logN_idx] <- logN
# observations from the model given the simulated states (OBS-marked data replaced by draws)
sim <- o$simulate(par_true)
cat("simulated objects:", paste(names(sim), collapse = ", "), "\n")
rep_true <- o$report(par_true)
N <- rep_true$number_ysa; sp <- as.numeric(rep_true$spawning_potential_a); ny <- inp$data$n_year
B0_true <- exp(par_true[names(par_true) == "log_B0"]); ssb_true <- sapply(seq_len(ny), function(y) sum(N[y, 1, ] * sp))
cat(sprintf("sim: %.1f s for %d state rows; true B0 %.4g, final depletion %.3f, min depletion %.3f\n", t_sim, n_row, B0_true, ssb_true[ny] / B0_true, min(ssb_true / B0_true)))
# data with the simulated observations
d2 <- base_inputs(model)
cd <- d2$data$cpue_data; if (!is.null(sim$cpue_log_obs)) { cd$value <- exp(sim$cpue_log_obs); d2$data$cpue_data <- cd }
if (!is.null(sim$lf_obs_flat)) d2$data$lf_obs_flat <- sim$lf_obs_flat
saveRDS(list(logN = logN, par_true = par_true, ssb_true = ssb_true, B0_true = B0_true, sim = sim), file.path(A, "output", paste0("sim-", model, ".rds")))
# refit: states started at the deterministic trajectory of the (unperturbed) input parameters, fixed effects perturbed
options(opal.proto.purpose = "estimation", opal.proto.fixed = (model != "opaka"), opal.proto.sel = "batched", opal.proto.zero_cells = TRUE,
        opal.proto.dyn = "lean", opal.proto.dyn_skip0 = TRUE, opal.proto.lik = "lean")
inp2 <- d2; options(opal.proto.state = "random"); inp2 <- opal:::opal_proto_state_setup(inp2, log_sigma_N = log(0.2), init_sd = 0.3)
inp2$data <- opal:::opal_proto_stamp_data(inp2$data, inp2$map, inp2$parameters)
o2 <- state_obj(inp2, TRUE)
lo <- rep(-Inf, length(o2$par)); hi <- rep(Inf, length(o2$par)); i <- names(o2$par) == "log_sigma_N"; lo[i] <- log(0.005); hi[i] <- log(1.5)
p0 <- o2$par; p0[names(p0) == "log_B0"] <- p0[names(p0) == "log_B0"] + 0.3
t0 <- proc.time()[[3]]
fit <- nlminb(p0, function(p) { v <- o2$fn(p); if (is.finite(v)) v else 1e10 }, function(p) { g <- o2$gr(p); g[!is.finite(g)] <- 0; g }, lower = lo, upper = hi, control = list(iter.max = 300, eval.max = 500))
tt <- proc.time()[[3]] - t0
rep2 <- o2$report(o2$env$last.par.best); N2 <- rep2$number_ysa
ssb2 <- sapply(seq_len(ny), function(y) sum(N2[y, 1, ] * sp)); B02 <- exp(fit$par[["log_B0"]])
cat(sprintf("refit: %d iterations, %.1f s, conv %d, max grad %.3g\n", fit$iterations, tt, fit$convergence, max(abs(o2$gr(fit$par)))))
est <- fit$par; tru <- par_true[names(est)]
print(data.frame(par = names(est), est = round(est, 3), true = round(tru, 3)))
cat(sprintf("B0 est %.4g true %.4g; final depletion est %.3f true %.3f; corr(log SSB) %.3f\n", B02, B0_true, ssb2[ny] / B02, ssb_true[ny] / B0_true, cor(log(ssb2), log(ssb_true))))
# OSA: one index (cpue_log_obs), purpose full, simulated data, states integrated (Laplace)
options(opal.proto.purpose = "full")
inp3 <- inp2; inp3$data[["opal_proto"]] <- NULL; inp3$data <- opal:::opal_proto_stamp_data(inp3$data, inp3$map, inp3$parameters)
o3 <- state_obj(inp3, TRUE); o3$env$last.par.best <- o3$env$par; o3$fn(est)
idx <- which(inp3$data$cpue_data$index == 1)
tosa <- system.time(osa <- try(RTMB::oneStepPredict(o3, observation.name = "cpue_log_obs", method = "oneStepGaussian", subset = idx[seq_len(min(30, length(idx)))], discrete = FALSE, trace = FALSE), silent = TRUE))[3]
if (!inherits(osa, "try-error")) {
  z <- osa$residual; z <- z[is.finite(z)]
  cat(sprintf("OSA cpue (index 1, %d obs): %.1f s, mean %.3f, sd %.3f, Shapiro p %.3f\n", length(z), tosa, mean(z), sd(z), shapiro.test(z)$p.value))
} else cat("OSA cpue failed:", conditionMessage(attr(osa, "condition")), "\n")
