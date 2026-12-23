# Synthetic io-yft-like models with m x 256 time steps (= m x 256 recruitment deviations).
# Construction: mirror tiling of the bundled io_yft inputs (block 1 forward, block 2 reversed, ...), so catch is
# continuous at the joins and the stock stays between depletion ~0.45 and 1 (plain repetition would restart the
# catch history from a depleted stock). Per-step density of catch, index and composition data is unchanged.
# Observations are simulated from the model at the bundled parameters (true deviations = mirror-tiled bundled rdev_y).
LIB <- Sys.getenv("OPAL_LIB", "/home/user/work/lib"); .libPaths(c(LIB, .libPaths()))
suppressPackageStartupMessages({library(opal); library(RTMB)})

lf_wide <- function(d) {  # as data-raw/io-yft-setup.R io_yft_lf_wide()
  n_raw <- d$lf_n * d$lf_var_adjust[d$lf_fishery]; counts <- d$lf_obs_in * n_raw
  colnames(counts) <- as.character(d$len_lower)
  data.frame(fishery = d$lf_fishery, year = d$lf_year, month = 1L, ts = d$lf_year, counts, check.names = FALSE)
}
prep <- function(d, wide) {
  top <- d$len_bin_start + d$n_len * d$len_bin_width
  suppressWarnings(prep_lf_data(d, list(wide), lf_switch = c("multinomial", "dirichlet", "dirichlet_multinomial")[d$lf_switch],
    lf_minbin = d$lf_minbin, lf_maxbin = d$lf_maxbin, lf_var_adjust = d$lf_var_adjust, lf_addtocomp = d$lf_addtocomp, lf_upper_edge = top))
}
# time map of block j (1-based): forward for odd j, reversed for even j
tmap <- function(ts, j, n0 = 256L) if (j %% 2 == 1) (j - 1L) * n0 + ts else j * n0 + 1L - ts

build_tiled <- function(m, b1 = TRUE) {
  d <- io_yft_data; p <- io_yft_parameters; n0 <- d$n_year
  if (m == 1) { if (b1) d$bias_adj_y[] <- 1; return(list(data = d, parameters = p, map = io_yft_map)) }
  n <- m * n0
  cs <- array(0, c(n, 1, d$n_fishery))
  for (j in seq_len(m)) cs[tmap(seq_len(n0), j), , ] <- d$catch_obs_ysf
  d$catch_obs_ysf <- cs; d$n_year <- n; d$last_yr <- n; d$years <- seq_len(n); d$bias_adj_y <- rep(1, n)
  cd <- do.call(rbind, lapply(seq_len(m), function(j) { x <- d$cpue_data_orig <- NULL; y <- io_yft_data$cpue_data; y$ts <- tmap(y$ts, j); y$year <- y$ts; y }))
  d$cpue_data <- cd[order(cd$fishery, cd$ts), ]; rownames(d$cpue_data) <- NULL
  w0 <- lf_wide(io_yft_data)
  w <- do.call(rbind, lapply(seq_len(m), function(j) { x <- w0; x$ts <- tmap(x$ts, j); x$year <- x$ts; x }))
  d <- prep(d, w[order(w$fishery, w$ts), ])
  p$rdev_y <- unlist(lapply(seq_len(m), function(j) if (j %% 2 == 1) io_yft_parameters$rdev_y else rev(io_yft_parameters$rdev_y)))
  list(data = d, parameters = p, map = io_yft_map)
}

# replace the index and composition observations by draws from the model at the inputs' parameters
simulate_obs <- function(x, seed = 1) {
  set.seed(seed); d <- x$data
  obj <- MakeADFun(func = cmb(opal_model, d), parameters = x$parameters, map = x$map, silent = TRUE); r <- obj$report()
  cd <- d$cpue_data; cd$value <- r$cpue_pred * exp(rnorm(length(r$cpue_pred), 0, r$cpue_sigma)); d$cpue_data <- cd
  # compositions: row order of the data frame is fishery-major in lf_fishery order; lf_pred is a list over lf_fishery_f of row matrices
  w <- lf_wide(d); cols <- as.character(d$len_lower); n_raw <- pmax(1, round(d$lf_n * d$lf_var_adjust[d$lf_fishery]))
  for (k in seq_along(d$lf_fishery_f)) { f <- d$lf_fishery_f[k]; rows <- which(d$lf_fishery == f); P <- r$lf_pred[[k]]; stopifnot(nrow(P) == length(rows))
    for (i in seq_along(rows)) w[rows[i], cols] <- rmultinom(1, n_raw[rows[i]], P[i, ] / sum(P[i, ])) }
  d <- prep(d, w); list(data = d, parameters = x$parameters, map = x$map)
}
