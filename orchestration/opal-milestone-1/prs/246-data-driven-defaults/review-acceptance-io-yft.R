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
leg <- suppressMessages(suppressWarnings(opal_from_legacy(io_yft_data, list(first_year = 1, dt = 0.25), io_yft_parameters, io_yft_map)))
P <- leg$parameters
val <- function(x) P$init[P$parameter == x][order(P$index[P$parameter == x])]
print(P[P$quantity %in% c("growth","growth_variability","length_weight","stock_recruit"), c("parameter","index","init")])
print(table(P$quantity[P$parameter %in% c("natural_mortality","maturity","fecundity","sex_ratio")]))
print(leg$versions[leg$versions$quantity %in% c("natural_mortality","maturity","fecundity","sex_ratio","growth"), ])
bio <- biology(natural_mortality = val("natural_mortality"),
               growth = c(L1 = val("growth_L1"), L2 = val("growth_L2"), k = val("growth_k"), A1 = val("growth_ref_age_1"), A2 = val("growth_ref_age_2")),
               growth_cv = c(val("growth_cv_1"), val("growth_cv_2")),
               maturity = val("maturity"), fecundity = val("fecundity"), sex_ratio = val("sex_ratio"),
               length_weight = c(a = val("length_weight_a"), b = val("length_weight_b")),
               steepness = val("steepness"), sigma_r = val("sigma_r"), n_age = 28L)
print(bio)
msgs <- character()
cfg <- withCallingHandlers(opal_config(io_yft_obs, dt = 0.25, catch_method = "harvest_rate", biology = bio),
  message = function(m) { msgs <<- c(msgs, conditionMessage(m)); invokeRestart("muffleMessage") },
  warning = function(w) invokeRestart("muffleWarning"))
writeLines(substr(msgs, 1, 400))
cat("dt", ns$.opal_setting(cfg, "dt"), "fleets", nrow(cfg$data$fleets), "\n")
fitrec(cfg, "io_yft A")
