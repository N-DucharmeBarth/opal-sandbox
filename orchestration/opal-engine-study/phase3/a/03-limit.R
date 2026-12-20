# Step 3: limit check. (a) identity at a given trajectory; (b) inner modes at small sigma_N.
.libPaths(c("/home/user/lib-proto", .libPaths()))
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a/common.R")
set.seed(1)
set_compress(TRUE)
d <- state_inputs("ioyft", "deterministic")
d$parameters$rdev_y <- rnorm(length(d$parameters$rdev_y), 0, 0.3)
od <- state_obj(d, FALSE); rd <- od$report()
cat("deterministic joint nll", od$fn(), "\n")
comp <- function(r) c(cpue = sum(r$lp_cpue), lf = sum(r$lp_lf), pen = sum(r$lp_penalty))
n_surv <- NULL
set_compress(FALSE)
out <- list()
for (sN in c(1e-3, 1e-2, 0.1)) {
  s <- state_inputs("ioyft", "random", log_sigma_N = log(sN), estimate_sigma_N = FALSE)
  N <- rd$number_ysa; ny <- s$data$n_year
  s$parameters$logN_ta <- log(rbind(matrix(N[1:ny, 1, ], ny, s$data$n_age), N[ny + 1, 1, ]))
  # the state's rdev parameter stays 0; use rdev implied by trajectory in the deterministic reference only
  os <- state_obj(s, FALSE); rs <- os$report()
  data_det <- sum(comp(rd)); data_st <- sum(comp(rs))
  nll_det <- od$fn(); nll_st <- os$fn()
  # nll_state - nll_det at an exact trajectory = (#survivor and init terms) constants
  n_terms <- (ny) * (s$data$n_age - 1) + s$data$n_age   # survivors at year steps + init ages (init sd differs)
  out[[length(out) + 1]] <- data.frame(sigma_N = sN, data_part_det = data_det, data_part_state = data_st,
    data_rel_diff = abs(data_st - data_det) / abs(data_det), nll_state_minus_det = nll_st - nll_det,
    survivor_const = ny * (s$data$n_age - 1) * (log(sN) + 0.5 * log(2 * pi)))
}
print(do.call(rbind, out), digits = 10)
saveRDS(do.call(rbind, out), "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a/output/limit-a.rds")
