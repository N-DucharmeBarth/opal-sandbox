# The two Laplace fits of Opakapaka that end apart (first-laplace.R): both engines at both end
# points, each from the same inner starts (the configured one, and the modes at that point).
# Rscript --no-init-file laplace-end-points.R <library> <opal checkout> <rds: list(new, old) of par>
a <- commandArgs(TRUE); library(opal, lib.loc = a[1]); suppressMessages(library(testthat))
env <- new.env(parent = asNamespace("opal"))
for (f in list.files(file.path(a[2], "tests/testthat"), "^helper-", full.names = TRUE)) sys.source(f, env)
quiet <- function(x) suppressWarnings(suppressMessages(x))
s <- quiet(opal_setup(env$walk_config("opakapaka"))); e <- quiet(opal:::.opal_engine_inputs(s$config)); i <- s$inputs
R <- c("rdev_y", "init_rdev_a"); P <- setNames(readRDS(a[3]), c("new", "old"))
make <- list(new = function() opal:::.opal_engine_object(e, opal:::.opal_engine_objective, random = R, silent = TRUE),
  old = function() quiet(RTMB::MakeADFun(opal:::cmb(opal::opal_model, opal:::.opal_runtime_data(i$data, i$map, i$parameters)),
    i$parameters, map = i$map, random = R, silent = TRUE)))
modes <- list()
for (engine in names(make)) { o <- make[[engine]](); first <- o$env$last.par.best
  for (n in names(P)) for (from in c("configured", "modes")) {
    z <- if (from == "configured") first else modes[[n]]; if (is.null(z)) next
    o$env$last.par.best <- z; o$env$last.par <- z; o$env$value.best <- Inf
    v <- quiet(o$fn(P[[n]]))
    if (is.finite(v) && is.null(modes[[n]])) modes[[n]] <- o$env$last.par
    cat(sprintf("%s engine at the end point of %s, inner start %s: %.12g\n", engine, n, from, v))
  }
  rm(o); gc() }
