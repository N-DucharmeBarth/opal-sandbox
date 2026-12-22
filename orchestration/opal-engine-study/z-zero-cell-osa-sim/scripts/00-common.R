# Shared set-up for worker Z. Run with R --no-init-file. Z_LIB = opal library to use (default: unpatched 361e3e9).
# Z_SKIP = TRUE/FALSE sets options(opal.skip_zero_cells) (only meaningful with the patched library).
LIB  <- Sys.getenv("Z_LIB", "/home/user/z-lib-base")
.libPaths(c(LIB, .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB)})
SKIP <- Sys.getenv("Z_SKIP", "FALSE") == "TRUE"
options(opal.skip_zero_cells = SKIP)
OUT   <- "/home/user/wt-z/orchestration/opal-engine-study/z-zero-cell-osa-sim/output"
CACHE <- "/home/user/z-cache"
dir.create(OUT, FALSE, TRUE); dir.create(CACHE, FALSE, TRUE)
# Cases on the bundled io_yft model (C2). lf_switch 1 = multinomial on lf_obs_flat, 3 = Dirichlet-multinomial on lf_obs_ints.
case_data <- function(case) {
  d <- io_yft_data
  if (case == "DM") d$lf_switch <- 3L
  if (case == "MN") d$lf_switch <- 1L
  if (case == "MN0") {   # MN with the 1e-10-scale pseudocounts that prep_lf_data() puts in empty cells set to exact 0
    d$lf_switch <- 1L; z <- d$lf_obs_flat < 1e-6; d$lf_obs_flat[z] <- 0
  }
  d
}
CASES <- c("DM", "MN", "MN0")
build_x <- function(case, par = io_yft_parameters)
  suppressMessages(suppressWarnings(opal_obj(case_data(case), par, io_yft_map)))
