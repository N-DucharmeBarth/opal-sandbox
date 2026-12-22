# Evaluate the SC22 WCPO bigeye fits (opal 0.0.3-era caches) on the installed opal.
suppressPackageStartupMessages(library(opal))
cache <- "/home/user/opal-documentation/assets/cached/bet"
cands <- list(
  retained15 = readRDS(file.path(cache, "bet_reweight_directional_moderate", "wf_index_results.rds"))[[1]],
  agg6_dw0p1 = readRDS(file.path(cache, "agg6_dw0p1", "agg6_result.rds"))$result)
mode <- Sys.getenv("BET_MODE", "eval")
out <- list()
for (nm in names(cands)) {
  r <- cands[[nm]]; f <- r$fit
  cat("\n=====", nm, "\n")
  cat("stored objective", format(r$opt$objective, digits = 12), " n_par", length(r$opt$par), " kkt", r$kkt_grad, "\n")
  cat("params:", paste(names(f$parameters), collapse = " "), "\n")
  cat("estimated (unmapped or partly):", paste(names(f$parameters)[!names(f$parameters) %in% names(f$map) | sapply(names(f$parameters), function(k) !is.null(f$map[[k]]) && any(!is.na(f$map[[k]])))], collapse = " "), "\n")
  cat("bounds:\n"); str(f$bounds, max.level = 1, vec.len = 3)
  cat("negative catch cells:", sum(f$data$catch_obs_ysf < 0), "\n")
  start <- r$par_list
  a <- tryCatch(opal_obj(data = f$data, parameters = start, map = f$map,
                         metadata = list(stock = "WCPO bigeye", model = nm)),
                error = function(e) e)
  if (inherits(a, "error")) { cat("opal_obj ERROR:", conditionMessage(a), "\n"); next }
  obj <- tryCatch(opal_rtmb(a, fresh = TRUE), error = function(e) e)
  if (inherits(obj, "error")) { cat("opal_rtmb ERROR:", conditionMessage(obj), "\n"); next }
  same <- identical(names(obj$par), names(r$opt$par))
  cat("par layout identical to stored:", same, "\n")
  v <- obj$fn(obj$par); g <- obj$gr(obj$par)
  cat("0.2.1 objective at stored estimates", format(v, digits = 12), " diff", v - r$opt$objective, " max|gr|", max(abs(g)), " argmax", names(obj$par)[which.max(abs(g))], "\n")
  rep <- obj$report(obj$par)
  dg <- opal:::.opal_diagnose_report(a$data, obj$env$parList(par = obj$par), rep)
  cat("biology checks failing at stored estimates:", names(dg$checks)[!dg$checks], "\n"); str(dg$metrics)
  cat("B0", rep$B0, " final SB/B0", tail(rep$spawning_biomass_y, 1) / rep$B0, "\n")
  if (mode == "fit") {
    lower <- f$bounds$lower; upper <- f$bounds$upper
    for (bset in c("opal_default", "sc22_bounds")) {
      t0 <- proc.time()[["elapsed"]]
      ft <- tryCatch(suppressWarnings(if (bset == "sc22_bounds")
              opal_fit(a, newton_steps = 5L, bounds = list(lower = lower, upper = upper)) else opal_fit(a, newton_steps = 5L)),
              error = function(e) e)
      if (inherits(ft, "error")) { cat(bset, "opal_fit ERROR:", conditionMessage(ft), "\n"); next }
      o <- ft$fit$opt; nw <- ft$fit$diagnostics$optimisation$newton
      cat(sprintf("[%s] refit objective %.6f (stored %.6f) secs %.0f newton max|gr| %s -> %s\n", bset, o$objective, r$opt$objective,
                  proc.time()[["elapsed"]] - t0, format(nw$max_gradient_before), format(nw$max_gradient_after)))
      lb <- o$par[names(o$par) == "log_B0"]; cat("  log_B0", lb, " bounds", ft$bounds$lower[["log_B0"]] %||% NA, ft$bounds$upper[["log_B0"]] %||% NA, "\n")
      atb <- which(abs(o$par - ft$bounds$lower) < 1e-6 | abs(o$par - ft$bounds$upper) < 1e-6)
      cat("  parameters at bounds:", if (length(atb)) paste(unique(names(o$par)[atb]), collapse = " ") else "none", "\n")
      ck <- tryCatch(opal_check(ft), error = function(e) e)
      if (inherits(ck, "error")) cat("  opal_check ERROR:", conditionMessage(ck), "\n") else {
        vf <- ck$validation$fit; cat("  opal_check fit passes:", vf$passes, "\n"); print(vf$checks); str(vf$metrics, max.level = 1)
        vb <- ck$validation$biology %||% ck$validation$biological; if (!is.null(vb)) { cat("  biology passes:", vb$passes, "\n"); print(vb$checks[!vb$checks]); str(vb$metrics) }
      }
      cat("  contract:", ft$contract %||% ft$metadata$contract %||% "?", "\n")
      out[[paste(nm, bset)]] <- ft
    }
  }
}
if (mode == "fit") saveRDS(out, "/tmp/sc22-refits.rds")
