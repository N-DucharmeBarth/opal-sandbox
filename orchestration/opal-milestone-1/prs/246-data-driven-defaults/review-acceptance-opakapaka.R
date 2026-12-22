suppressMessages(library(opal, lib.loc = "/home/user/libmerge"))
ns <- asNamespace("opal")
fitrec <- function(cfg, label) {
  a <- ns$.opal_adapter(cfg)
  obj <- suppressWarnings(opal_obj(a$data, a$parameters, a$map, random = a$random, bounds = a$bounds, phases = a$phases))
  t0 <- opal_rtmb(obj)
  f0 <- t0$fn(t0$par); g0 <- t0$gr(t0$par)
  fit <- suppressWarnings(opal_fit(obj, newton_steps = 5L))
  for (attempt in 1:3) {
    if (isTRUE(fit$validation$fit$passes)) break
    fit <- suppressWarnings(opal_fit(fit, n_passes = 1L, control = list(eval.max = 10000L, iter.max = 10000L, rel.tol = 1e-10)))
  }
  tm <- opal_rtmb(fit); par <- fit$fit$opt$par
  rep <- tm$report(tm$env$last.par.best)
  lb0 <- par[names(par) == "log_B0"]
  cat(sprintf("%s | start finite %s | passes %s | obj %.2f | maxgr %.2g | B0 %.4g | lp_prior %.1f\n",
      label, is.finite(f0) && all(is.finite(g0)), isTRUE(fit$validation$fit$passes), fit$fit$opt$objective,
      max(abs(tm$gr(par))), exp(lb0), sum(rep$lp_prior %||% NA)))
  invisible(fit)
}
`%||%` <- function(a, b) if (is.null(a)) b else a
i <- opaka_quickstart_inputs()
leg <- suppressMessages(suppressWarnings(opal_from_legacy(i$data, list(first_year = 1949, dt = 1), i$parameters, i$map)))
d <- leg$data
d$indices$sd_log <- sqrt(d$indices$sd_log^2 + 0.1^2)
p <- i$parameters; dd <- i$data
mids <- dd$len_mid %||% (dd$len_bin_start + (seq_len(dd$n_len) - 0.5) * dd$len_bin_width)
vec <- function(x) if (length(x) == dd$n_len && dd$n_len != dd$n_age) data.frame(length = mids, value = x) else x
cat("maturity len", length(dd$maturity), "fec len", length(dd$fecundity), "n_age", dd$n_age, "n_len", dd$n_len, "\n")
bio <- biology(natural_mortality = dd$M,
               growth = c(L1 = exp(p$log_L1), L2 = exp(p$log_L2), k = exp(p$log_k), A1 = dd$A1, A2 = dd$A2),
               growth_cv = exp(c(p$log_CV1, p$log_CV2)),
               maturity = vec(dd$maturity), fecundity = vec(dd$fecundity),
               length_weight = c(a = dd$lw_a, b = dd$lw_b),
               steepness = exp(p$log_h), sigma_r = exp(p$log_sigma_r), n_age = dd$n_age)
msgs <- character()
cfg <- withCallingHandlers(opal_config(d, dt = 1, catch_method = "harvest_rate", biology = bio),
  message = function(m) { msgs <<- c(msgs, conditionMessage(m)); invokeRestart("muffleMessage") },
  warning = function(w) invokeRestart("muffleWarning"))
writeLines(substr(msgs, 1, 300))
cfg$parameters[cfg$parameters$parameter %in% c("B0", "catchability"), c("parameter","version","init","lower","upper","prior","prior_par2")] |> print()
set.seed(1)
fitrec(cfg, "opakapaka A")
