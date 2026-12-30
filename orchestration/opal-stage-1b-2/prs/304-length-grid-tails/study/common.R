# Models and helpers of the study of `length_grid_tails` (#304). opal: the branch of #304 merged
# with `301-fits` (fits on the new engine), installed in ~/lib304 (OPAL_LIB). Its tests' helpers
# (OPAL_SRC) make the configurations of the bundled models.
.libPaths(c(Sys.getenv("OPAL_LIB", "~/lib304"), .libPaths()))
suppressPackageStartupMessages(library(opal))
ns <- asNamespace("opal")
quiet <- function(x) suppressWarnings(suppressMessages(x))
sandbox <- Sys.getenv("SANDBOX", "/home/user/opal-sandbox")
source_dir <- Sys.getenv("OPAL_SRC", "/home/user/opal-fits")

helpers <- new.env(parent = ns)
suppressPackageStartupMessages(library(testthat))
for (f in list.files(file.path(source_dir, "tests/testthat"), "^helper-", full.names = TRUE)) {
  sys.source(f, helpers)
}

stored_fit <- function(case, file, name = NULL) {
  x <- readRDS(file.path(sandbox, "case-studies", case, "vignettes/data", file))
  if (is.null(name)) x else x[[name]]
}

from_stored <- function(fit, first_year, dt) {
  quiet(opal_from_legacy(fit$data, list(first_year = first_year, dt = dt), fit$fit$parameters,
                         fit$map, bounds = fit$bounds, random = fit$random, phases = fit$phases))
}

# The configuration of a model, under the default preset as an import knows it: the source's data,
# likelihoods and priors with the default preset's rules of the engine.
study_config <- function(model) {
  cfg <- switch(model,
    opakapaka = , io_yft = , opal_baseline = quiet(helpers$walk_config(model)),
    wcpo_bet = {
      # As bundled, without length compositions: with those of the tests no engine converges
      # (prs/301-fits/notes.md).
      x <- get_data("wcpo_bet", include_parameters = TRUE)
      x$parameters$log_B0 <- 15
      quiet(opal_from_legacy(x$data, list(first_year = 1952, dt = 0.25), parameters = x$parameters,
                             map = get_map(x$parameters)))
    },
    npo_swo = from_stored(stored_fit("npo-swo", "npo-swo-opal-fits.rds", "O2b"), 1975, 1),
    epo_bet = from_stored(stored_fit("epo-bet", "epo-bet-opal-fits.rds", "O2"), 1975, 0.25),
    stop("unknown model ", model))
  cfg$settings$value[cfg$settings$setting == "preset"] <- list("default")
  cfg
}

with_tails <- function(cfg, tails) quiet(setting(cfg, "length_grid_tails", tails))

# Drop `bottom` and `top` bins of the length grid. The compositions lose nothing: fish of the
# dropped bins count in the last one kept, as a user would do who has chosen the shorter grid.
cut_grid <- function(cfg, bottom = 0L, top = 0L) {
  set <- function(name, value) {
    cfg$settings$value[cfg$settings$setting == name] <<- list(value)
  }
  get <- function(name) ns$.opal_setting(cfg, name)
  width <- get("length_bin_width")
  n <- get("length_bin_count")
  start <- get("length_bin_start") + bottom * width
  end <- get("length_bin_start") + (n - top) * width
  keep <- seq.int(bottom + 1L, n - top)
  set("length_bin_start", start)
  set("length_bin_count", as.integer(n - bottom - top))
  d <- cfg$data$compositions
  l <- d$type == "length"
  mid <- (d$bin_lower + d$bin_upper) / 2
  d$bin_lower[l] <- pmin(pmax(d$bin_lower[l], start), end - width)
  d$bin_upper[l] <- pmin(pmax(d$bin_upper[l], start + width), end)
  key <- do.call(paste, c(d[setdiff(names(d), "count")], sep = "\r"))
  first <- !duplicated(key)
  d$count[first] <- as.numeric(rowsum(d$count, match(key, key[first])))
  cfg$data$compositions <- d[first, , drop = FALSE]
  cfg$data <- opal_data(cfg$data)
  # Vectors at length keep the values of the bins that stay.
  p <- cfg$parameters
  v <- cfg$versions
  at_length <- paste(p$quantity, p$version) %in%
    paste(v$quantity, v$version)[v$basis %in% "length"] &
    p$parameter %in% c("maturity", "fecundity", "weight", "natural_mortality", "sex_ratio",
                       "spawning_potential")
  long <- at_length & ave(p$index, p$parameter, p$version, FUN = length) == n
  p <- p[!long | p$index %in% keep, , drop = FALSE]
  long <- long[!long | cfg$parameters$index %in% keep]
  p$index[long] <- p$index[long] - bottom
  cfg$parameters <- p
  cfg$legacy <- NULL
  cfg
}

engine_inputs <- function(cfg) quiet(ns$.opal_engine_inputs(cfg))

# The part of each age class below and above the length bins.
beyond <- function(e, parameters = e$parameters) {
  row <- e$biology[1, ]
  g <- ns$.opal_engine_growth_at_age(row, parameters, e)
  lower <- min(e$length_bins$lower)
  upper <- max(e$length_bins$upper)
  sd <- abs(as.numeric(g$sd))
  data.frame(age_class = seq_along(g$length), mean = as.numeric(g$length), sd = sd,
             below = pnorm((lower - g$length) / sd),
             above = pnorm((upper - g$length) / sd, lower.tail = FALSE),
             grid = sprintf("%g-%g", lower, upper))
}
