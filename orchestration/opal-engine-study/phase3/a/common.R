# Worker A harness: state-space (opal.proto.state = "random") on opal models.
# Source after .libPaths(c("/home/user/lib-proto", .libPaths())).
suppressMessages({library(opal); library(RTMB); library(Matrix)})
base_inputs <- function(name) {
  if (name == "ioyft") list(data = io_yft_data, parameters = io_yft_parameters, map = io_yft_map,
                            random = character(), bounds = if (exists("io_yft_bounds")) io_yft_bounds else NULL)
  else if (name == "wcpo") list(data = opal_baseline_data, parameters = opal_baseline_parameters,
                                map = opal_baseline_map, random = character(), bounds = opal_baseline_bounds)
  else if (name == "opaka") { i <- opaka_quickstart_inputs()
    list(data = i$data, parameters = i$parameters, map = i$map, random = character(), bounds = i$bounds)
  } else if (grepl("^trunc[0-9]+$", name)) build_trunc(as.integer(sub("trunc", "", name)))
  else if (grepl("^synth", name)) { r <- build_tiled(as.integer(sub("synth", "", name)) %/% 256L); c(r, list(random = character(), bounds = NULL)) }
  else stop("model")
}
# state = "deterministic" or "random" (+ other proto options via options())
state_inputs <- function(name, state = "random", ...) {
  inp <- base_inputs(name)
  options(opal.proto.state = state)
  if (state == "random") inp <- opal:::opal_proto_state_setup(inp, ...)
  inp$data <- opal:::opal_proto_stamp_data(inp$data, inp$map, inp$parameters)
  inp
}
# compression: on for the deterministic state, off for state-space (P2)
set_compress <- function(on) invisible(capture.output(TMB::config(tmbad.sparse_hessian_compress = as.integer(on), DLL = "RTMB")))
state_obj <- function(inp, random = TRUE, keep_sigma_r = TRUE) {
  re <- if (random) intersect(inp$random, names(inp$parameters)) else character()
  M <- inp$map; if (!keep_sigma_r) M$log_sigma_r <- NULL
  RTMB::MakeADFun(func = cmb(opal_model, inp$data), parameters = inp$parameters, map = M,
                  random = if (length(re)) re else NULL, silent = TRUE)
}

# Synthetic mirror-tiled io-yft (S's construction, s-scaling/scripts/00-build.R; observations tiled, not re-simulated)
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


# io-yft truncated to its first n steps (n_season = 1): catch, index and composition observations of steps <= n
build_trunc <- function(n) {
  d <- io_yft_data; p <- io_yft_parameters
  d$catch_obs_ysf <- d$catch_obs_ysf[seq_len(n), , , drop = FALSE]
  d$n_year <- n; d$last_yr <- d$first_yr + n - 1L; d$years <- d$years[seq_len(n)]; d$bias_adj_y <- d$bias_adj_y[seq_len(n)]
  cd <- d$cpue_data; d$cpue_data <- cd[cd$ts <= n, ]; rownames(d$cpue_data) <- NULL
  w <- lf_wide(io_yft_data); w <- w[w$ts <= n, ]
  d <- prep(d, w)
  p$rdev_y <- p$rdev_y[seq_len(n)]
  list(data = d, parameters = p, map = io_yft_map, random = character(), bounds = NULL)
}
