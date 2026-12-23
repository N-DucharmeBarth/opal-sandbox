# Phase 3 harness: the study's models, built by name, for any opal library.
# Source after .libPaths() points at the library to test. Options are taken
# from the `opal.proto.*` R options in force when proto_inputs() is called
# (stamped into the data, so reports re-evaluated later see the same).
#   proto_inputs(name) -> list(data, parameters, map, random, bounds, name)
#   proto_obj(inp, random = TRUE/FALSE) -> RTMB object
# Models: "opaka" (opaka_quickstart_inputs()), "ioyft" (bundled io_yft_*),
# "wcpo" (bundled opal_baseline_*, SC22 bounds), "ioyft_study" (the study's
# io-yft set-up, claude/opal-milestone-1-io-yft-re-mcmc 00-setup.R, if its
# inputs file is present), "synth<k>" (S's mirror-tiled io-yft, k steps;
# s-scaling/scripts/00-build.R output if present).
suppressPackageStartupMessages({library(opal); library(RTMB); library(Matrix)})
`%||%` <- function(a, b) if (is.null(a)) b else a
K_DIR <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/c"
ES_DIR <- "/home/user/opal-sandbox/orchestration/opal-engine-study"

proto_has <- function() exists("opal_proto_stamp_data", envir = asNamespace("opal"), inherits = FALSE)

# Options as a named character vector for logging (only the set ones).
proto_options_string <- function() {
  o <- options()[grepl("^opal\\.proto\\.", names(options()))]
  if (!length(o)) return("none")
  paste(sprintf("%s=%s", sub("^opal\\.proto\\.", "", names(o)), vapply(o, format, "")), collapse = ";")
}

# Compression by state mode (P2): on for the deterministic state, off for state-space.
proto_compress <- function() {
  st <- getOption("opal.proto.state", "deterministic")
  v <- if (identical(st, "deterministic")) 1L else 0L
  invisible(capture.output(TMB::config(tmbad.sparse_hessian_compress = v, DLL = "RTMB")))
  v
}

proto_inputs <- function(name) {
  if (name == "opaka") {
    i <- opaka_quickstart_inputs()
    out <- list(data = i$data, parameters = i$parameters, map = i$map, random = character(), bounds = i$bounds)
  } else if (name == "ioyft") {
    out <- list(data = io_yft_data, parameters = io_yft_parameters, map = io_yft_map, random = character(),
                bounds = if (exists("io_yft_bounds")) io_yft_bounds else NULL)
  } else if (name == "wcpo") {
    out <- list(data = opal_baseline_data, parameters = opal_baseline_parameters, map = opal_baseline_map,
                random = character(), bounds = opal_baseline_bounds)
  } else if (name == "ioyft_study") {
    f <- file.path(K_DIR, "input", "ioyft-study-inputs.rds")
    if (!file.exists(f)) stop("ioyft_study: run k/make-ioyft-study.R first (needs the milestone-1 io-yft-re-mcmc set-up).")
    out <- readRDS(f)
  } else if (grepl("^synth[0-9]+$", name)) {
    f <- file.path(ES_DIR, "s-scaling", "output", sprintf("synth-%s.rds", sub("synth", "", name)))
    if (!file.exists(f)) stop(name, ": build it with s-scaling/scripts/00-build.R.")
    out <- readRDS(f)
  } else stop("unknown model ", name)
  out$name <- name
  # C: variants. K_LIK = "lf=3" (DM), "lf=2" (Dirichlet), "wf=2" ...; K_GROWTH = "free" frees the growth parameters (estimated key);
  # K_SELMULT = "1" gives per-step selectivity (data$sel_mult_fya, a smooth time trend on the selectivity).
  kl <- Sys.getenv("K_LIK", "")
  if (nzchar(kl)) for (kv in strsplit(kl, ",")[[1]]) { z <- strsplit(kv, "=")[[1]]; out$data[[paste0(z[1], "_switch")]] <- as.integer(z[2]) }
  if (Sys.getenv("K_GROWTH", "") == "free")
    for (nm in c("log_L1", "log_L2", "log_k", "log_CV1", "log_CV2", "log_k_mult")) out$map[[nm]] <- NULL
  if (nzchar(Sys.getenv("K_SELMULT", ""))) {
    d <- out$data; fy <- seq_len(d$n_year); mult <- array(1, c(d$n_fishery, d$n_year, d$n_age))
    for (f in seq_len(d$n_fishery)) for (a in seq_len(d$n_age)) mult[f, , a] <- 1 + 0.2 * sin(2 * pi * fy / 40 + f) * (a / d$n_age)
    out$data$sel_mult_fya <- mult
  }
  # rdev = "matrix" without a map given: K_RDEV_MAP = "identity" (default; exact against rdev = "step") or "year4"
  # (one deviation per 4 steps, P1-style annual deviations of a quarterly model).
  if (identical(getOption("opal.proto.rdev"), "matrix") && is.null(out$data$rdev_map)) {
    ny <- out$data$n_year; how <- Sys.getenv("K_RDEV_MAP", "identity")
    M <- if (how == "identity") diag(ny) else opal:::opal_proto_rdev_map_year((seq_len(ny) - 1L) %/% 4L)
    out <- opal:::opal_proto_rdev_setup(out, M)
  }
  if (proto_has()) out$data <- opal:::opal_proto_stamp_data(out$data, out$map, out$parameters)
  out
}

# Joint (random = FALSE) or Laplace with rdev_y random (random = TRUE; sigma_R free unless keep_sigma_map).
proto_obj <- function(inp, random = FALSE, keep_sigma_map = TRUE) {
  M <- inp$map
  re <- if (random) intersect(c("rdev_y", "rdev_z", inp$random), names(inp$parameters)) else character()
  if (random && !keep_sigma_map) M$log_sigma_r <- NULL
  RTMB::MakeADFun(func = cmb(opal_model, inp$data), parameters = inp$parameters, map = M,
                  random = if (length(re)) re else NULL, silent = TRUE)
}
