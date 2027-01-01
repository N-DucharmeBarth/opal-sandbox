# Trial (#301, open line "trial on stored fits"): every stored 0.2.0 fit of the case studies and of
# opal's inst/extdata, imported and evaluated on the new engine at its stored optimum.
# Rscript --no-init-file stored-fits-trial.R <library> <sandbox> <opal> [pattern]
a <- commandArgs(TRUE); .libPaths(c(a[1], .libPaths())); suppressMessages(library(opal))
quiet <- function(x) suppressMessages(suppressWarnings(x))
files <- c(list.files(file.path(a[2], "case-studies"), "fits?.*rds$", recursive = TRUE, full.names = TRUE),
           file.path(a[3], "inst/extdata", c("assessment_example.rds", "opaka_quickstart_fit.rds",
                                             "io_yft_age_sf_fit.rds")))
if (length(a) > 3) files <- grep(a[4], files, value = TRUE)
# The opal_obj of 0.2.0 in a stored list, at any depth.
objects <- function(x, name = "") {
  if (!is.list(x)) return(list())
  if (!is.null(x[["object"]]) && inherits(x[["object"]], "opal_obj")) x <- x[["object"]]
  if (inherits(x, "opal_obj") || (!is.null(x$data) && !is.null(x$parameters) && !is.null(x$fit$opt)))
    return(stats::setNames(list(x), name))
  if (is.data.frame(x)) return(list())
  do.call(c, unname(Map(function(e, n) objects(e, paste0(name, "/", n)), x,
                        if (is.null(names(x))) seq_along(x) else names(x))))
}
for (f in files) for (o in { l <- objects(readRDS(f)); Map(function(x, n) list(x = x, n = n), l, names(l)) }) {
  x <- o$x; if (is.null(x$fit$opt)) next
  text <- tryCatch({
    pars <- x$fit$parameters
    dt <- if (is.null(x$data$dt)) if (isTRUE(x$data$n_year > 130)) 0.25 else 1 else x$data$dt
    cfg <- quiet(opal_from_legacy(x$data, list(first_year = 1900, dt = dt), pars, x$map, bounds = x$bounds,
                                  random = if (is.null(x$random)) character() else x$random))
    new <- quiet(opal_rtmb(opal_obj(opal_setup(cfg, engine = "event_walk"))))
    value <- as.numeric(new$fn(new$par)); stored <- x$fit$opt$objective
    sprintf("%d par, stored %.8f, new %.8f, relative %.1e, largest gradient %.2g", length(new$par), stored,
            value, abs(value - stored) / abs(stored), max(abs(new$gr(new$par))))
  }, error = function(e) paste("ERROR", substr(gsub("\n", " ", conditionMessage(e)), 1, 300)))
  cat(basename(f), o$n, "|", text, "\n")
}
