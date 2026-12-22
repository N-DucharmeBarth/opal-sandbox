# fn/gr cost of the package model and the SC22 candidates (benchmark impact).
suppressPackageStartupMessages({ library(opal) })
cache <- "/home/user/opal-documentation/assets/cached/bet"
r15 <- readRDS(file.path(cache, "bet_reweight_directional_moderate", "wf_index_results.rds"))[[1]]
a6 <- readRDS(file.path(cache, "agg6_dw0p1", "agg6_result.rds"))$result
m <- list(package = list(opal_baseline_data, opal_baseline_parameters, opal_baseline_map),
          retained15 = list(r15$fit$data, r15$par_list, r15$fit$map),
          agg6_dw0p1 = list(a6$fit$data, a6$par_list, a6$fit$map))
tm <- function(f, n) { t0 <- proc.time()[["elapsed"]]; for (i in seq_len(n)) f(); (proc.time()[["elapsed"]] - t0) / n }
for (k in names(m)) {
  t_build <- system.time(ob <- opal_rtmb(opal_obj(data = m[[k]][[1]], parameters = m[[k]][[2]], map = m[[k]][[3]]), fresh = TRUE))[["elapsed"]]
  p <- ob$par
  cat(sprintf("%-11s n_par %3d  build %.2fs  fn %.1f ms  gr %.1f ms  object %.1f MB\n", k, length(p), t_build,
              1000 * tm(function() ob$fn(p + runif(length(p), -1e-10, 1e-10)), 10),
              1000 * tm(function() ob$gr(p + runif(length(p), -1e-10, 1e-10)), 10),
              as.numeric(object.size(m[[k]])) / 2^20))
}
