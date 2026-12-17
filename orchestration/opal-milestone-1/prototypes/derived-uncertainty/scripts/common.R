# Shared set-up for the derived-uncertainty prototype (sandbox only).
# Env: LOCAL_LIB = library with the patched engine copy (see engine/README.md),
#      DEV_LIB   = library with unmodified opal dev 5911102.
S <- Sys.getenv("PROTO_SCRATCH", "/tmp/claude-0/s/467175370536/scratchpad")
use_lib <- function(which = c("local", "dev")) {
  which <- match.arg(which)
  .libPaths(c(file.path(S, if (which == "local") "lib-local" else "lib-dev"), .libPaths()))
  suppressPackageStartupMessages({library(opal); library(RTMB)})
}
OUT <- Sys.getenv("PROTO_OUT", file.path(S, "out")); dir.create(OUT, showWarnings = FALSE)
stored_fit <- function() opal_read("/home/user/opal/inst/extdata/io_yft_age_sf_fit.rds")
tm <- function(expr) { t <- system.time(v <- expr)[["elapsed"]]; attr(v, "sec") <- t; v }
# Config hash that excludes the `outputs` stand-in (data$report_extra, data$msy_switch...)
OUTPUT_KEYS <- c("report_extra", "msy_switch", "msy_fleet_weights", "msy_year", "msy_nsteps", "msy_start")
config_hash <- function(x) {
  d <- x$data[setdiff(names(x$data), OUTPUT_KEYS)]
  target <- list(model = x$model[c("name", "schema_version", "scientific_version", "signature")],
    data = d, parameters = x$parameters, map = x$map, random = x$random,
    makeadfun_args = x$makeadfun_args, bounds = x$bounds)
  opal:::.opal_obj_hash(target)
}
