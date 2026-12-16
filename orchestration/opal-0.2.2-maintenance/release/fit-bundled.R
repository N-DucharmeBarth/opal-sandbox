# Usage: Rscript --no-init-file fit-bundled.R <lib> <label> <outcsv>
args <- commandArgs(TRUE)
.libPaths(c(args[1], .libPaths()))
suppressPackageStartupMessages(library(opal))
inputs <- list(
  opal_baseline = list(data = opal_baseline_data, parameters = opal_baseline_parameters,
                       map = opal_baseline_map),
  opakapaka = opaka_quickstart_inputs(),
  io_yft = list(data = io_yft_data, parameters = io_yft_parameters, map = io_yft_map))
rows <- lapply(names(inputs), function(m) {
  i <- inputs[[m]]
  t0 <- proc.time()[["elapsed"]]
  warns <- character()
  fit <- withCallingHandlers({
    x <- opal_obj(data = i$data, parameters = i$parameters, map = i$map)
    opal_fit(x, newton_steps = 5L)
  }, warning = function(w) { warns <<- c(warns, conditionMessage(w)); invokeRestart("muffleWarning") })
  v <- fit$validation$fit
  met <- v$metrics
  data.frame(version = args[2], opal = as.character(packageVersion("opal")), model = m,
             objective = sprintf("%.10f", fit$fit$opt$objective %||% NA),
             max_gradient = signif(met$max_gradient %||% NA, 4),
             max_gradient_kkt = signif(met$max_gradient_kkt %||% NA, 4),
             passes = isTRUE(v$passes),
             status = met$status %||% "(none)",
             n_at_bounds = if (is.data.frame(met$at_bounds)) nrow(met$at_bounds) else NA,
             warnings = paste(substr(warns, 1, 120), collapse = " | "),
             seconds = round(proc.time()[["elapsed"]] - t0, 1))
})
out <- do.call(rbind, rows)
print(out[, setdiff(names(out), "warnings")])
write.csv(out, args[3], row.names = FALSE)
