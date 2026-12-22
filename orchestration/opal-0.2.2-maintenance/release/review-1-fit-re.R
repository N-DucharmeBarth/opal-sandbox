# Usage: Rscript --no-init-file review-1-fit-re.R <lib> <label> <outdir>
# Random-effect comparison of 0.2.1 and 0.2.2: Opakapaka with rdev_y random
# (phased-estimation article's model, one phase and two phases), plus a
# profile, a jitter and a save/read round trip. Counts start checks and
# runtime constructions, and the cached runtimes after each step.
args <- commandArgs(TRUE)
.libPaths(c(args[1], .libPaths()))
suppressPackageStartupMessages(library(opal))
outdir <- args[3]; dir.create(outdir, showWarnings = FALSE, recursive = TRUE)
ns <- asNamespace("opal")
counts <- new.env(); counts$check <- 0L; counts$make <- 0L
trace(".opal_runtime_start_check", tracer = quote(assign("check", get("check", counts) + 1L, counts)),
      where = ns, print = FALSE)
trace(".opal_obj_make_runtime", tracer = quote(assign("make", get("make", counts) + 1L, counts)),
      where = ns, print = FALSE)
cached <- function() length(ls(ns$.opal_obj_cache, all.names = TRUE)) +
  length(ls(ns$.opal_fit_runtime_cache, all.names = TRUE))
rows <- list()
step <- function(name, expr) {
  counts$check <- 0L; counts$make <- 0L
  warns <- character()
  t0 <- proc.time()[["elapsed"]]
  value <- withCallingHandlers(expr, warning = function(w) {
    warns <<- c(warns, conditionMessage(w)); invokeRestart("muffleWarning")
  })
  secs <- proc.time()[["elapsed"]] - t0
  fit <- if (inherits(value, "opal_obj")) value else NULL
  v <- fit$validation$fit; met <- v$metrics
  rows[[length(rows) + 1L]] <<- data.frame(version = args[2], step = name,
    objective = if (!is.null(fit$fit$opt)) sprintf("%.10f", fit$fit$opt$objective) else NA,
    max_gradient = if (!is.null(met)) signif(met$max_gradient, 4) else NA,
    max_gradient_kkt = if (!is.null(met)) signif(met$max_gradient_kkt, 4) else NA,
    passes = if (!is.null(v)) isTRUE(v$passes) else NA,
    status = if (!is.null(met$status)) met$status else "(none)",
    start_checks = counts$check, runtimes_built = counts$make, cached = cached(),
    seconds = round(secs, 1),
    rss_mb = { gc(); as.numeric(sub("kB", "", sub("VmRSS:", "", grep("^VmRSS", readLines("/proc/self/status"), value = TRUE)))) %/% 1024 },
    warnings = paste(substr(warns, 1, 100), collapse = " | "))
  value
}
inputs <- opaka_quickstart_inputs()
fit_one <- step("FE fit (quickstart, newton 5)",
                opal_fit(opal_obj(inputs$data, inputs$parameters, inputs$map), newton_steps = 5L))
map <- inputs$map; map$log_sigma_r <- NULL
parameters <- fit_one$fit$parameters
parameters$rdev_y[] <- 0
parameters$log_sigma_r <- inputs$parameters$log_sigma_r
x <- opal_obj(inputs$data, parameters, map, random = "rdev_y")
fit_re <- step("RE fit, unbuilt object (check = TRUE)", opal_fit(x))
step("RE fit again, same unfitted object", opal_fit(x))
built <- step("RE opal_build()", opal_build(x))
step("RE fit, built object", opal_fit(built))
phased <- opal_update(built, phases = opal_phases(built, log_sigma_r = 2, rdev_y = 2))
fit_ph <- step("RE phased fit (check = TRUE)", opal_fit(phased))
step("opal_check(RE fit)", opal_check(fit_re))
step("opal_jitter(RE fit, 2)", { opal_jitter(fit_re, 2, seed = 1); NULL })
prof <- step("opal_profile(RE fit, log_sigma_r, 2 values)", {
  p <- opal_profile(fit_re, "log_sigma_r", fit_re$fit$opt$par[["log_sigma_r"]] + c(-0.1, 0.1))
  print(p$table); NULL })
step("refit from fit (start = fit)", opal_fit(fit_re))
saveRDS(list(fe = fit_one$fit$opt$par, re = fit_re$fit$opt$par, re_rdev = fit_re$fit$parameters$rdev_y,
             ph = fit_ph$fit$opt$par),
        file.path(outdir, paste0("par-", args[2], ".rds")))
opal_save(fit_re, file.path(outdir, paste0("fit-re-", args[2], ".rds")), overwrite = TRUE)
opal_save(fit_one, file.path(outdir, paste0("fit-fe-", args[2], ".rds")), overwrite = TRUE)
out <- do.call(rbind, rows)
print(out[, setdiff(names(out), "warnings")], right = FALSE)
write.csv(out, file.path(outdir, paste0("re-", args[2], ".csv")), row.names = FALSE)
