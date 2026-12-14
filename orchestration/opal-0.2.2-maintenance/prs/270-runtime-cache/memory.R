# #270: resident memory and runtime-cache size over a long random-effect session.
suppressPackageStartupMessages(library(opal)); options(opal.runtime_cache_size = as.numeric(Sys.getenv("CACHE_SIZE", "4")))
rss <- function() as.numeric(sub("kB", "", grep("^VmRSS", readLines("/proc/self/status"), value = TRUE)
                                 |> sub(pattern = "VmRSS:", replacement = ""))) / 1024
cache <- function() length(ls(opal:::.opal_obj_cache)) + length(ls(opal:::.opal_fit_runtime_cache))
log <- data.frame()
step <- function(label, expr) {
  t0 <- proc.time()[["elapsed"]]
  force(expr); gc(verbose = FALSE)
  log <<- rbind(log, data.frame(step = label, rss_mb = round(rss()), cache = cache(),
                                seconds = round(proc.time()[["elapsed"]] - t0)))
  print(tail(log, 1), row.names = FALSE)
}
step("start", NULL)
inputs <- opaka_quickstart_inputs()
step("fixed fit", fit_one <- opal_fit(opal_build(opal_obj(inputs$data, inputs$parameters, inputs$map)), check = FALSE))
map <- inputs$map; map$log_sigma_r <- NULL
parameters <- fit_one$fit$parameters; parameters$rdev_y[] <- 0
parameters$log_sigma_r <- inputs$parameters$log_sigma_r
step("RE build", random <- opal_build(opal_obj(inputs$data, parameters, map, random = "rdev_y")))
step("RE fit", fit_random <- opal_fit(random, check = FALSE))
step("RE phased fit", {
  ph <- opal_update(random, phases = opal_phases(random, log_sigma_r = 2, rdev_y = 2))
  fit_ph <- opal_fit(ph, check = FALSE) })
step("RE profile x3", prof <- opal_profile(fit_random, "log_B0",
                                         fit_random$fit$opt$par[["log_B0"]] + c(-0.05, 0, 0.05)))
step("RE multistart x3", ms <- opal_multistart(fit_random, opal_jitter(fit_random, 2, seed = 1)))
step("RE refits x3", for (i in 1:3) opal_fit(random, check = FALSE))
rm(prof, ms, fit_ph, ph); step("drop results", NULL)
rm(list = ls(opal:::.opal_obj_cache), envir = opal:::.opal_obj_cache)
rm(list = ls(opal:::.opal_fit_runtime_cache), envir = opal:::.opal_fit_runtime_cache)
step("clear caches", NULL)
print(log, row.names = FALSE)
saveRDS(log, "memory-log.rds")
