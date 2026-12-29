# The study's "ss3" on yellowfin counted log(sigma_r) for the 28 initial-age deviations that the map fixes. With them back
# in the slope, this function should give the study's value (data set 3: 0.5303 at its stopping rule).
source(file.path(Sys.getenv("STUDY_DIR"), "lib.R")); quiet <- function(x) suppressWarnings(suppressMessages(x)); sigma <- .6; r <- 3
data(io_yft_data, io_yft_parameters, io_yft_map, package = "opal", envir = environment())
m <- list(data = io_yft_data, par = readRDS(Sys.getenv("STUDY_TRUTH")), map = io_yft_map); osim <- make_obj(m, m$data, m$par)
s <- simulate_rep(m, osim, sigma, 1, seed = 9e6 + r); d <- s$data; d$bias_adj_y <- rep(1, d$n_year); p <- m$par; p$rdev_y[] <- 0; p$log_sigma_r <- log(.53)
first <- quiet(opal_fit(opal_obj(d, p, m$map), newton_steps = 3L, check = FALSE))
right <- opal:::.opal_sigma_ss3_slope; assignInNamespace(".opal_sigma_ss3_slope", function(x, counted, sigma_r) right(x, counted, sigma_r) + 28, "opal")
z <- quiet(opal_tune_sigma_r(first, "ss3", start = .53, tolerance = 5e-3, check = FALSE)); print(z$fit$diagnostics$sigma_r_tuning$path)
