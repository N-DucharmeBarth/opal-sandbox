# Hand check of opal_data_weights() on Opakapaka A (defaults, DM) on a local merge of
# ba6b8ab with 242-legacy-preset ae6861b, installed in /home/user/libmerge.
suppressMessages(library(opal, lib.loc = "/home/user/libmerge"))
ns <- asNamespace("opal")
`%||%` <- function(a, b) if (is.null(a)) b else a
i <- opaka_quickstart_inputs()
leg <- suppressMessages(suppressWarnings(opal_from_legacy(i$data, list(first_year = 1949, dt = 1), i$parameters, i$map)))
d <- leg$data
d$indices$sd_log <- sqrt(d$indices$sd_log^2 + 0.1^2)
p <- i$parameters; dd <- i$data
mids <- dd$len_mid %||% (dd$len_bin_start + (seq_len(dd$n_len) - 0.5) * dd$len_bin_width)
vec <- function(x) if (length(x) == dd$n_len && dd$n_len != dd$n_age) data.frame(length = mids, value = x) else x
bio <- biology(natural_mortality = dd$M,
               growth = c(L1 = exp(p$log_L1), L2 = exp(p$log_L2), k = exp(p$log_k), A1 = dd$A1, A2 = dd$A2),
               growth_cv = exp(c(p$log_CV1, p$log_CV2)),
               maturity = vec(dd$maturity), fecundity = vec(dd$fecundity),
               length_weight = c(a = dd$lw_a, b = dd$lw_b),
               steepness = exp(p$log_h), sigma_r = exp(p$log_sigma_r), n_age = dd$n_age)
cfg <- suppressWarnings(suppressMessages(opal_config(d, dt = 1, catch_method = "harvest_rate", biology = bio)))
print(cfg$likelihood[, c("component", "target", "distribution", "origin")])
print(cfg$parameters[cfg$parameters$quantity == "composition_dispersion", c("parameter", "target", "init", "estimate", "lower", "upper", "prior", "prior_par1", "prior_par2")])
a <- ns$.opal_adapter(cfg)
cat("init_rdev_a in parameters:", !is.null(a$parameters$init_rdev_a), " mapped:", 
    if (!is.null(a$map$init_rdev_a)) all(is.na(a$map$init_rdev_a)) else "not in map", "\n")
obj <- suppressWarnings(opal_obj(a$data, a$parameters, a$map, random = a$random, bounds = a$bounds, phases = a$phases))
set.seed(1)
fit <- suppressWarnings(opal_fit(obj, newton_steps = 5L))
for (attempt in 1:3) {
  if (isTRUE(fit$validation$fit$passes)) break
  fit <- suppressWarnings(opal_fit(fit, n_passes = 1L, control = list(eval.max = 10000L, iter.max = 10000L, rel.tol = 1e-10)))
}
cat("passes", isTRUE(fit$validation$fit$passes), "objective", format(fit$fit$opt$objective, digits = 10), "\n")
w <- opal_data_weights(fit, cfg)
print(w)
tm <- opal_rtmb(fit); par <- fit$fit$opt$par
rep <- tm$report(par)
obj_val <- as.numeric(tm$fn(par))
terms <- c("lp_prior_w", "lp_penalty_w", "lp_rec_w", "lp_init_rec_w", "lp_cpue_w", "lp_lf_w", "lp_wf_w")
by_term <- sapply(terms, function(n) sum(as.numeric(rep[[n]] %||% 0)))
print(by_term)
cat(sprintf("fn(par) %.8f | sum of weighted terms %.8f | sum(w$nll) %.8f | attr objective %.8f | diff %.3g\n",
            obj_val, sum(by_term), sum(w$nll), attr(w, "objective"), sum(w$nll) - obj_val))
cat("lp_init_rec", sum(rep$lp_init_rec), "lp_init_rec_w", sum(rep$lp_init_rec_w %||% 0), "\n")
# Per fleet by hand.
ad <- a$data
pl <- tm$env$parList(par)
fishery <- rep(ad$lf_fishery_f, lengths(ad$lf_n_fi))
n <- unlist(ad$lf_n_fi)
for (f in unique(fishery)) {
  k <- fishery == f
  th <- exp(pl$log_lf_tau[f])
  cat(sprintf("fleet %d (%s): nll %.6f, theta %.6g, median n %.6g, median n_eff %.6g, n_obs %d\n", f,
              cfg$data$fleets$fleet[f], sum(rep$lp_lf_w[k]), th, median(n[k]),
              median(n[k] * (1 + th) / (n[k] + th)), sum(k)))
}
cat("dispersion rows' targets:", cfg$parameters$target[cfg$parameters$parameter == "length_comp_theta"], "\n")
cat("fleets:", cfg$data$fleets$fleet, "\n")
# (The Monte Carlo check of the effective n is in review2-data-weights-terms.R.)
