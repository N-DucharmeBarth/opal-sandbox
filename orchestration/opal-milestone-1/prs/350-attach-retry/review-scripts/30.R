lib <- commandArgs(TRUE)[1]; suppressPackageStartupMessages(library(opal, lib.loc = lib))
inputs <- opaka_quickstart_inputs()
out <- list()
for (k in c("fixed", "random")) {
  x <- if (k == "fixed") opal_obj(inputs$data, inputs$parameters, inputs$map) else
    opal_obj(inputs$data, inputs$parameters, inputs$map, random = "rdev_y")
  gc(reset = TRUE); t <- system.time(f <- suppressWarnings(suppressMessages(opal_fit(x))))[["elapsed"]]
  m <- gc()[, 6]   # max used (Mb)
  f$fit$diagnostics$optimisation$elapsed <- NULL
  out[[k]] <- list(fit = f$fit, identity = f$identity, validation_passes = f$validation$fit$passes,
                   size = as.numeric(object.size(f)), ser = length(serialize(f, NULL)), time = t, maxmem = sum(m))
}
saveRDS(out, paste0("/tmp/rv/meas-", basename(lib), ".rds"))
