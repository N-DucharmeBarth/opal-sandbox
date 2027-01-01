# Models and helpers of the study of averaging over catchability (#444), from the study of #302. opal: a
# checkout of the branch of #444 (OPAL_SRC), loaded with pkgload with its tests' helpers.
source_dir <- Sys.getenv("OPAL_SRC", "/home/user/opal")
sandbox <- Sys.getenv("SANDBOX", "/home/user/opal-sandbox")
suppressPackageStartupMessages({
  library(testthat)
  pkgload::load_all(source_dir, quiet = TRUE, helpers = FALSE)
})
ns <- asNamespace("opal")
helpers <- new.env(parent = ns)
for (f in list.files(file.path(source_dir, "tests/testthat"), "^helper-", full.names = TRUE)) {
  sys.source(f, helpers)
}
quiet <- function(x) suppressWarnings(suppressMessages(x))

from_stored <- function(case, file, name, first_year, dt) {
  fit <- readRDS(file.path(sandbox, "case-studies", case, "vignettes/data", file))[[name]]
  quiet(opal_from_legacy(fit$data, list(first_year = first_year, dt = dt), fit$fit$parameters,
                         fit$map, bounds = fit$bounds, random = fit$random, phases = fit$phases))
}

# The configuration of a model with the default preset's rules of the engine, as in the study of
# #304 (prs/304-length-grid-tails/study).
study_config <- function(model) {
  cfg <- switch(model,
    opakapaka = , io_yft = , opal_baseline = quiet(helpers$walk_config(model)),
    wcpo_bet = {
      x <- get_data("wcpo_bet", include_parameters = TRUE)
      x$parameters$log_B0 <- 15
      quiet(opal_from_legacy(x$data, list(first_year = 1952, dt = 0.25), parameters = x$parameters,
                             map = get_map(x$parameters)))
    },
    npo_swo = from_stored("npo-swo", "npo-swo-opal-fits.rds", "O2b", 1975, 1),
    stop("unknown model ", model))
  cfg$settings$value[cfg$settings$setting == "preset"] <- list("default")
  cfg$legacy <- NULL
  if (model == "npo_swo") {
    # The import has the priors with a weight of 0; with weight 1 only those of the study count.
    cfg <- quiet(weights(cfg, "prior", lambda = 1))
    cfg$parameters$prior <- "none"
    cfg$parameters$prior_par1 <- cfg$parameters$prior_par2 <- NA_real_
    # Three selectivity parameters that every fit takes to a bound, held at the stored fit.
    held <- function(version, slot) {
      one <- ns$.opal_parameter_match_slot(cfg, "study", "selectivity", NULL, version, NULL, NULL,
                                           NULL, slot)$i
      p <- cfg$parameters
      # With the rows of other fleets that share the value.
      one <- one | p$parameter == "selectivity" & p$share %in% stats::na.omit(p$share[one])
      cfg$parameters$estimate[one] <<- FALSE
    }
    held("fleet_01", "descending_width")
    held("fleet_04", "l50")
    held("fleet_07", "peak")
  }
  cfg
}
