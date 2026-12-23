.libPaths(c("/home/user/work/lib", .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB)})
bio <- biology(natural_mortality = 0.6,
  growth = c(L1 = 22, L2 = 144, k = 0.5, A1 = 0.25, A2 = 7), growth_cv = 0.1,
  maturity = c(length_50 = 75, length_95 = 100), length_weight = c(a = 2.459e-05, b = 2.9667), steepness = 0.8)
cfg1 <- opal_config(io_yft_obs, dt = 0.25, catch_method = "harvest_rate", biology = bio)
OUT <- "/home/user/work/s/out"
make_cfg_re <- function(cfg = cfg1) {
  cfg$parameters$random[cfg$parameters$parameter == "recruitment_deviation"] <- TRUE
  cfg$parameters$estimate[cfg$parameters$parameter == "sigma_r"] <- TRUE   # sigma_R estimated
  cfg
}
TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")   # needed for random effects at this size (see results)
