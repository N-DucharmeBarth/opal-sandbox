# The SC22 retained 15-fishery model with the -1 catch set to 0, refitted with the
# quickstart settings, (a) opal default bounds and (b) the SC22 bounds, on the installed opal.
suppressPackageStartupMessages(library(opal))
cat("opal", as.character(packageVersion("opal")), "\n")
cache <- "/home/user/opal-documentation/assets/cached/bet"
r <- readRDS(file.path(cache, "bet_reweight_directional_moderate", "wf_index_results.rds"))[[1]]
d <- r$fit$data; d$catch_obs_ysf[d$catch_obs_ysf < 0] <- 0
a <- opal_obj(data = d, parameters = r$par_list, map = r$fit$map)
for (bset in c("sc22_bounds", "opal_default")) {
  x <- a
  if (bset == "sc22_bounds") x <- opal_update(x, bounds = r$fit$bounds)
  t0 <- proc.time()[["elapsed"]]
  ft <- suppressWarnings(opal_fit(x, newton_steps = 5L))
  v <- ft$validation$fit; b <- v$metrics$biology
  cat(sprintf("[%s] objective %.6f (stored %.6f) secs %.0f passes %s max_gr %.3g kkt %.3g masked %s\n", bset, ft$fit$opt$objective, r$opt$objective,
      proc.time()[["elapsed"]] - t0, v$passes, v$metrics$max_gradient, v$metrics$max_gradient_kkt, paste(v$metrics$kkt_masked, collapse = ",")))
  cat("  biology failing:", names(b$checks)[!b$checks], " total_penalty", b$metrics$total_penalty, " max_harvest", b$metrics$max_harvest, "\n")
  rep <- opal_rtmb(ft, fresh = TRUE)$report(); cat("  B0", rep$B0, " final SB/B0", tail(rep$spawning_biomass_y, 1) / rep$B0, "\n")
}
