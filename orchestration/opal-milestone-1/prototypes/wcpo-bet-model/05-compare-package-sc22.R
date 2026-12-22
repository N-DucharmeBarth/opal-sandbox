# Compare opal_baseline_* (and wcpo_bet_*) with the SC22 fits' data, parameters and map.
suppressPackageStartupMessages(library(opal))
cache <- "/home/user/opal-documentation/assets/cached/bet"
r15 <- readRDS(file.path(cache, "bet_reweight_directional_moderate", "wf_index_results.rds"))[[1]]
a6 <- readRDS(file.path(cache, "agg6_dw0p1", "agg6_result.rds"))$result
pk <- list(data = opal_baseline_data, parameters = opal_baseline_parameters, map = opal_baseline_map)
cmp <- function(x, y) {
  keys <- union(names(x), names(y)); res <- character()
  for (k in keys) {
    s <- if (!k %in% names(x)) "only SC22" else if (!k %in% names(y)) "only package" else
      if (isTRUE(all.equal(x[[k]], y[[k]], check.attributes = FALSE))) "same" else "DIFFERENT"
    res[k] <- s
  }
  res
}
cat("== data: package vs SC22 retained15\n"); d <- cmp(pk$data, r15$fit$data); print(d[d != "same"]); cat("same:", paste(names(d)[d == "same"], collapse = " "), "\n")
w <- wcpo_bet_data; cat("== wcpo_bet_data vs package data (shared keys)\n"); d2 <- cmp(w, pk$data); print(d2[d2 != "same"])
cat("== priors\n"); print(cmp(pk$data$priors, r15$fit$data$priors))
cat("catch identical:", identical(pk$data$catch_obs_ysf, r15$fit$data$catch_obs_ysf), "\n")
cat("cpue rows pkg/sc22:", nrow(pk$data$cpue_data), nrow(r15$fit$data$cpue_data), " n_index", pk$data$n_index, r15$fit$data$n_index, "\n")
print(head(pk$data$cpue_data, 2)); print(head(r15$fit$data$cpue_data, 2))
cat("lf fisheries pkg:", sort(unique(pk$data$lf_fishery)), " sc22:", sort(unique(r15$fit$data$lf_fishery)), "\n")
cat("wf fisheries pkg:", sort(unique(pk$data$wf_fishery)), " sc22:", sort(unique(r15$fit$data$wf_fishery)), "\n")
cat("lf_var_adjust sc22:", r15$fit$data$lf_var_adjust, "\nwf_var_adjust sc22:", r15$fit$data$wf_var_adjust, "\n")
cat("sel_type_f pkg:", pk$data$sel_type_f, " sc22:", r15$fit$data$sel_type_f, "\n")
cat("removal_switch_f pkg:", pk$data$removal_switch_f, " sc22:", r15$fit$data$removal_switch_f, "\n")
cat("== parameters\n"); p <- cmp(pk$parameters, r15$par_list); print(p)
cat("start values pkg vs SC22 estimates (scalars):\n")
for (k in c("log_B0","log_h","log_sigma_r","log_cpue_tau","log_L1","log_L2","log_k","log_CV1","log_CV2")) cat(k, pk$parameters[[k]], "|", r15$par_list[[k]], "\n")
cat("log_cpue_q sc22:", r15$par_list$log_cpue_q, "\n")
cat("== map: number of free elements\n")
nfree <- function(m, p) sapply(names(p), function(k) if (is.null(m[[k]])) length(p[[k]]) else length(unique(na.omit(as.integer(m[[k]])))))
print(rbind(package = nfree(pk$map, pk$parameters), sc22_15 = nfree(r15$fit$map, r15$par_list), agg6 = nfree(a6$fit$map, a6$par_list)))
cat("sc22 bounds log_B0:", range(r15$fit$bounds$lower[names(r15$opt$par)=="log_B0"]), range(r15$fit$bounds$upper[names(r15$opt$par)=="log_B0"]), "\n")
cat("agg6: n_fishery", a6$fit$data$n_fishery, " lf", sort(unique(a6$fit$data$lf_fishery)), " wf", sort(unique(a6$fit$data$wf_fishery)), " neg catch", sum(a6$fit$data$catch_obs_ysf<0), "\n")
print(readRDS(file.path(cache, "agg6_dw0p1", "agg6_result.rds"))$grouping)
cat("sel_specs retained15:\n"); str(r15$sel_specs[1:3])
