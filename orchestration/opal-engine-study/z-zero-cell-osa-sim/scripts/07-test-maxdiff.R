# Task 3: actual maximum relative differences behind the 1e-12 test (same cases as test-zero-cell-likelihood.R, patched library, shortcut on).
.libPaths(c("/home/user/z-lib-patched", .libPaths())); suppressMessages({library(opal); library(RTMB); library(testthat)})
tf <- "/home/user/wt-z/orchestration/opal-engine-study/z-zero-cell-osa-sim/test-zero-cell-likelihood.R"
ex <- parse(tf); keep <- vapply(ex, function(e) !(is.call(e) && identical(e[[1]], as.name("test_that"))), logical(1)); eval(ex[keep])
get_length_like <- opal::get_length_like; options(opal.skip_zero_cells = TRUE)
rd <- function(a, b) abs(a - b) / max(abs(b), 1e-300); mn <- numeric(); dm <- numeric(); vs_off <- numeric()
for (cs in zc_cases()) { for (lt in c(-1, 0, 1.5, 3)) {
    lp <- get_length_like(lf_obs_flat = cs$counts, lf_obs_ints = as.integer(cs$counts), lf_obs_prop = cs$counts / sum(cs$counts), catch_pred_fya = array(cs$catch, c(1, 1, length(cs$counts))), pla = diag(length(cs$counts)), lf_n_f = 1L, lf_fishery_f = 1L, lf_year_fi = list(1L), lf_n_fi = list(sum(cs$counts)), lf_minbin = 1L, lf_maxbin = length(cs$counts), removal_switch_f = 0L, lf_switch = 3L, n_len = length(cs$counts), n_lf = 1L, log_lf_tau = lt, lf_n_int_fi = list(as.integer(sum(cs$counts))))
    dm <- c(dm, rd(-lp[1], RTMBdist::ddirmult(cs$counts, size = sum(cs$counts), alpha = zc_pred(cs$catch) * exp(lt), log = TRUE))) }
  lp <- do.call(get_length_like, zc_row_args(cs$counts, cs$catch, 0, 1L)); mn <- c(mn, rd(-lp[1], stats::dmultinom(cs$counts, prob = zc_pred(cs$catch), log = TRUE))) }
cat(sprintf("rows %d; DM x4 tau: max rel diff vs RTMBdist::ddirmult %.3e (n=%d); multinomial max rel diff vs stats::dmultinom %.3e (n=%d)\n", length(zc_cases()), max(dm), length(dm), max(mn), length(mn)))
